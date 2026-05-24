# Supabase Vector (pgvector)

Supabase ships pgvector. Treat embeddings as just another column with a specialized index.

## Setup

```sql
create extension if not exists vector;

create table documents (
  id          bigserial primary key,
  owner_id    uuid not null references auth.users(id),
  content     text not null,
  embedding   vector(1536),                -- match your model's dimension
  created_at  timestamptz not null default now()
);

alter table documents enable row level security;
create policy "owner read" on documents for select
  to authenticated using (owner_id = (select auth.uid()));
```

## Indexes: HNSW vs IVFFlat

- **HNSW** — better recall/latency trade-off, no training step, slightly larger on disk. **Default choice.**
- **IVFFlat** — faster to build, smaller, but needs `lists` tuning and a sample of data before it's good.

```sql
-- HNSW (recommended)
create index on documents using hnsw (embedding vector_cosine_ops);

-- IVFFlat (only if you have a reason)
create index on documents using ivfflat (embedding vector_cosine_ops) with (lists = 100);
```

Choose the operator class by your distance metric: `vector_cosine_ops` (cosine), `vector_l2_ops` (L2), `vector_ip_ops` (inner product). Most embedding models (OpenAI, Cohere) want cosine.

## Querying (RPC for RLS-safety)

```sql
create or replace function match_documents(
  query_embedding vector(1536),
  match_count int default 10
)
returns table (id bigint, content text, similarity float)
language sql stable security invoker as $$
  select d.id, d.content, 1 - (d.embedding <=> query_embedding) as similarity
  from documents d
  order by d.embedding <=> query_embedding
  limit match_count
$$;
```

`security invoker` (the default) means RLS still applies — the user only matches against their own rows.

From the client:

```ts
const { data } = await supabase.rpc('match_documents', {
  query_embedding: embedding,
  match_count: 5,
})
```

## Hybrid search (vector + keyword)

Combine pgvector similarity with full-text search (`tsvector`) for better recall on out-of-distribution queries:

```sql
alter table documents add column content_tsv tsvector
  generated always as (to_tsvector('english', content)) stored;
create index on documents using gin (content_tsv);

create or replace function hybrid_search(
  query_text text,
  query_embedding vector(1536),
  match_count int default 10,
  rrf_k int default 50
)
returns table (id bigint, content text)
language sql stable security invoker as $$
  with semantic as (
    select id, row_number() over (order by embedding <=> query_embedding) as rank
    from documents
    order by embedding <=> query_embedding
    limit match_count * 2
  ),
  keyword as (
    select id, row_number() over (order by ts_rank(content_tsv, plainto_tsquery('english', query_text)) desc) as rank
    from documents
    where content_tsv @@ plainto_tsquery('english', query_text)
    limit match_count * 2
  )
  select d.id, d.content
  from documents d
  join (
    select coalesce(s.id, k.id) as id,
           1.0 / (rrf_k + coalesce(s.rank, match_count * 2)) +
           1.0 / (rrf_k + coalesce(k.rank, match_count * 2)) as score
    from semantic s full outer join keyword k using (id)
  ) ranked on ranked.id = d.id
  order by ranked.score desc
  limit match_count
$$;
```

This uses Reciprocal Rank Fusion — robust and tuning-free.

## Embedding pipeline

1. Generate embeddings in an Edge Function (or your backend) using OpenAI / Cohere / your provider.
2. Insert/update via a trigger or directly. For backfills, batch in groups of 50–100 to amortize API latency.
3. For automatic embeddings on write, use a `before insert/update` trigger that calls an HTTP endpoint, or precompute and pass via the client.

## Pitfalls

- Indexing too early. Build HNSW after the initial load; it's faster.
- Wrong dimension. The column type and the model output must match exactly.
- Forgetting RLS. An `rpc` with `security definer` bypasses RLS — only use it when intentional and validate inputs.
- Storing huge documents directly in the row. Chunk first (500–1500 tokens), embed each chunk, retrieve top-K chunks, then assemble.

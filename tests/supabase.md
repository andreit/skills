# Tests: supabase

## Should trigger

- "Design a multi-tenant schema for a SaaS app on Supabase, with RLS for org-scoped access."
- "Write an RLS policy so users can only read their own rows in `documents`."
- "Why does my `supabase.from('posts').select()` return zero rows even though rows exist?"
- "Set up Supabase Auth with Google OAuth in a Next.js App Router project using `@supabase/ssr`."
- "Enforce MFA (AAL2) on the billing routes."
- "Wire up Realtime Postgres Changes for a chat room scoped by `room_id`."
- "Deploy an Edge Function that handles Stripe webhooks and upserts subscriptions."
- "Add pgvector embeddings and a hybrid search RPC on a `documents` table."
- "Generate TypeScript types from the linked Supabase project and update the client."
- "Run the Supabase performance advisor and fix every issue."
- "Inspect Edge Function logs for the last hour to find the 500s on `/stripe-webhook`."
- "Set up Supabase Branching to test a destructive migration before merging to prod."
- "Configure storage RLS so users can only upload to `avatars/<their-uid>/…`."
- "Plan a production-readiness review of this Supabase project."
- "Convert this app from `@supabase/auth-helpers-nextjs` to `@supabase/ssr`."
- "Use the Supabase MCP server to apply a migration that adds a `tenant_id` column to `projects`."

## Should NOT trigger

- "How do I deploy a Postgres database on Neon?" (different platform, no Supabase context).
- "Compare Firebase and AWS Amplify." (no Supabase angle).
- "Write a Prisma schema for a Postgres database." (generic ORM, no Supabase).
- "Why is my self-hosted Postgres slow?" (no Supabase stack).
- "Explain SQL window functions." (generic SQL).
- "Set up Auth0 in a Next.js app." (different auth provider).
- "Deploy a Cloudflare Worker that queries an external API." (not Supabase Edge Functions).

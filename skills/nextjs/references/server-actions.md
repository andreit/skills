# Server Actions

`'use server'` marks a function (or every export of a module) as a Server Action — a server-side function that can be invoked from the client without manually building an API route.

## Defining

Inline in a Server Component:

```tsx
export default function Page() {
  async function createTodo(formData: FormData) {
    'use server'
    const title = String(formData.get('title') ?? '')
    // ... db write
    revalidatePath('/todos')
  }
  return <form action={createTodo}>...</form>
}
```

Module-scoped:

```ts
// app/_actions/todos.ts
'use server'

export async function createTodo(formData: FormData) { ... }
export async function deleteTodo(id: string) { ... }
```

Then import and use in any component (including Client Components).

## Form integration

- `<form action={serverAction}>` — submits the form to the action; supports progressive enhancement (works without JS).
- `useActionState(action, initialState)` — preferred for client-side state with validation feedback.
- `useFormStatus()` — submit-button loading state inside a `<form>`.

## Validation & errors

- **Always validate input on the server.** Use `zod` / `valibot` / hand-written guards. Never trust client-shaped data.
- Throw or return typed error objects. Server Actions can return any serializable value.
- For unrecoverable errors, throw — the nearest `error.tsx` will catch it.

## Revalidation

After a successful mutation, invalidate the relevant caches:

- `revalidatePath('/path')` — invalidate a specific route.
- `revalidateTag('products')` — invalidate every cached entry tagged `products`.

Without revalidation, users see stale data even after a successful action.

## Security

- Actions are **public endpoints** even when defined inline — anyone who can reach the deployment can invoke them. Authenticate inside the action.
- Treat every action body like an API handler: authz checks, rate limits, audit logs as needed.
- Do not embed secrets in the action body (they end up in the server bundle, not client — but still keep them in env vars).

## Debugging via MCP

`get_server_action_by_id` (from `next-devtools-mcp`) resolves an action ID seen in DevTools / network logs back to its source file and function name. Use it when an action fires but you cannot find its definition.

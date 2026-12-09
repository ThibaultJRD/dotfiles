---
# Claude Code loads this rule only when working on JS/TS files (install.sh
# copies it to ~/.claude/rules). opencode cannot scope by file type: it
# always loads it, through opencode.jsonc.
paths:
  - "**/*.js"
  - "**/*.jsx"
  - "**/*.mjs"
  - "**/*.cjs"
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.mts"
  - "**/*.cts"
---

# JavaScript / TypeScript

## Code Style

Always use braces for `if` statements, even single-line bodies:

```ts
// Bad
if (condition) doSomething();

// Good
if (condition) {
  doSomething();
}
```

Prefer early returns (guard clauses) over nested conditionals:

```ts
// Bad
useEffect(() => {
  if (data) {
    if (data.items.length > 0) {
      doSomething(data.items);
    }
  }
}, [data]);

// Good
useEffect(() => {
  if (!data) {
    return;
  }
  if (data.items.length === 0) {
    return;
  }
  doSomething(data.items);
}, [data]);
```

Never nest ternary expressions. Use `if`/`else` blocks or extract into a helper:

```ts
// Bad
const label = isAdmin ? "Admin" : isUser ? "User" : "Guest";

// Good
const getLabel = () => {
  if (isAdmin) {
    return "Admin";
  }
  if (isUser) {
    return "User";
  }
  return "Guest";
};
```

In React, minimize `useEffect`. Prefer derived state, event handlers, or custom hooks. Only use `useEffect` for true side effects (subscriptions, DOM measurements, syncing with external systems).

## Code Placement and Module Boundaries

Colocate code with its consumer: create every function, type, hook, constant or fixture inside the folder that uses it, as deep as possible. Move it up only when another module needs it too, and only as far as their closest common parent; then update every importer and public export (`index.ts`).

Never import from inside a sibling module (another feature, domain or folder at the same level), tests and fixtures included. Importing from a parent or shared level is fine, and so is a sibling's public entry point meant for others (e.g. its route names, to navigate to it); reaching sideways into its internals is not.

```ts
// Bad: featureA reaches into featureB's internals
import { formatDate } from '../featureB/utils/date'

// Good: both features use the helper, so it lives in their closest common parent
import { formatDate } from '../utils/date'
```

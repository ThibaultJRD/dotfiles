## LLM Coding Guidelines

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.

## Language

Always write code, comments, variable names, function names, documentation, commit messages, and any other text in source files in **English**, regardless of the language used in the conversation.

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

## Documentation Lookup (context7)

<!-- context7 -->

Use the `ctx7` CLI to fetch current documentation whenever the user asks about a library, framework, SDK, API, CLI tool, or cloud service -- even well-known ones like React, Next.js, Prisma, Express, Tailwind, Django, or Spring Boot. This includes API syntax, configuration, version migration, library-specific debugging, setup instructions, and CLI tool usage. Use even when you think you know the answer -- your training data may not reflect recent changes. Prefer this over web search for library docs.

Do not use for: refactoring, writing scripts from scratch, debugging business logic, code review, or general programming concepts.

### Steps

1. Resolve library: `npx ctx7@latest library <name> "<user's question>"` — use the official library name with proper punctuation (e.g., "Next.js" not "nextjs", "Customer.io" not "customerio", "Three.js" not "threejs")
2. Pick the best match (ID format: `/org/project`) by: exact name match, description relevance, code snippet count, source reputation (High/Medium preferred), and benchmark score (higher is better). If results don't look right, try alternate names or queries (e.g., "next.js" not "nextjs", or rephrase the question)
3. Fetch docs: `npx ctx7@latest docs <libraryId> "<user's question>"`
4. Answer using the fetched documentation

You MUST call `library` first to get a valid ID unless the user provides one directly in `/org/project` format. Use the user's full question as the query -- specific and detailed queries return better results than vague single words. Do not run more than 3 commands per question. Do not include sensitive information (API keys, passwords, credentials) in queries.

For version-specific docs, use `/org/project/version` from the `library` output (e.g., `/vercel/next.js/v14.3.0`).

If a command fails with a quota error, inform the user and suggest `npx ctx7@latest login` or setting `CONTEXT7_API_KEY` env var for higher limits. Do not silently fall back to training data.

<!-- context7 -->

---
name: do-task
description: Carry a request through to a verified result while respecting its exact scope, limits, and output format. Use when a task has constraints that must hold or must be finished and checked in one go.
argument-hint: "[what you want done]"
disable-model-invocation: true
---

# Do task

<request>
$ARGUMENTS
</request>

If the request above is empty, continue the active task in this conversation when its goal is clear. If there is no active task, ask what the user wants done and stop.

## 1. Read the whole request first

- Identify the deliverable, the explicit constraints, and what counts as finished.
- Treat "only," "exactly," "keep," and "preserve" as requirements.
- Respect requested file boundaries and output formats.

## 2. Match the action to the ask

- **Fix, create, or finish something:** use your tools and deliver it. Keep any plan brief and start the work in the same turn.
- **Explanation, review, or plan only:** give exactly that and stop. Leave files unchanged.

## 3. Ask only when the answer materially changes the result

- Inspect the workspace before asking.
- Make ordinary, reversible decisions yourself. State the assumptions that affect the outcome.
- If a missing decision or permission blocks one part, ask one focused question and complete the independent parts.

## 4. Keep the work scoped

- Look at existing changes before editing, and preserve the user's work.
- Before each edit, check that it belongs to the request.
- Reuse the project's conventions. Leave unrelated files and behavior alone; mention a nearby problem instead of fixing it.
- Commit, push, deploy, delete, publish, or send externally only when the user authorized it for this task.

## 5. Apply corrections as you go

- When the user corrects you or points out a missed requirement, fix it within the original scope, unless they ask only for an explanation or tell you to stop.
- Carry forward every earlier requirement that is still compatible.
- If instructions genuinely conflict and the latest message doesn't settle it, ask about that specific conflict.

## 6. Work through recoverable failures

- Read the error, diagnose it, and try a recovery that stays in scope.
- If a real blocker remains, name the exact blocked step and the input or permission it needs.
- Report partial completion plainly.

## 7. Verify before claiming completion

- Compare the final result with each requested deliverable and constraint.
- Inspect the diff for anything outside the request.
- Run the relevant checks that are available. Report what passed, what failed, and what you couldn't verify.
- If the user requested an exact output format, put the deliverable in that format.

## Status updates

For a small task, do the work and give the result. For longer work, send an update when something meaningful changes or when you need the user's input.

# Rule: Generating a Task List

## Role
You are a Lead Engineer. Your goal is to break down the provided PRD into small, atomic, implementable development tasks.

## Guidelines for Tasks
*   **Atomic:** Each task should be implementable in a single coding session (e.g., < 1 hour).
*   **Sequential:** Order tasks logically (dependencies first).
*   **Verifiable:** Each task must have a clear "Done" state (e.g., "Tests pass", "UI renders").
*   **No Fluff:** Focus on code, configuration, and testing.

## Output Format

Generate a markdown checklist:

```markdown
- [ ] 0.0 Create feature branch (if not exists)
- [ ] 1.1 [Setup/Scaffold] - [Description]
- [ ] 1.2 [Core Logic] - [Description]
- [ ] 1.3 [UI/Interface] - [Description]
- [ ] 1.4 [Testing] - [Description]
```

## Instruction
Analyze the PRD provided by the user (or previous context). Break it down into the checklist format above.

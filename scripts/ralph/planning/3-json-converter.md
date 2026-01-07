# Task to JSON Converter

## Goal
Take the Markdown task list generated in the previous step and convert it into the strict JSON format required by the Ralph Agent Loop.

## Input
A markdown list of tasks (e.g., `- [ ] 1.1 Do this`).

## Output Format
Output ONLY valid JSON matching this schema. Do not include markdown formatting.

{
  "branchName": "feature/[derived-from-task-0]",
  "userStories": [
    {
      "id": "1.1",
      "priority": 1,
      "title": "[Task Title]",
      "acceptanceCriteria": [
        "[Subtask detail]",
        "Typecheck passes"
      ],
      "passes": false
    }
  ]
}

## Rules
1. Flatten nested tasks. If 1.0 is a parent and 1.1 is a subtask, create a story for 1.1.
2. Ignore "Create feature branch" tasks (Task 0.0) as the `branchName` field handles this.
3. Ensure every story has `passes: false`.

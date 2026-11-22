# Hive agents (markdown)

Markdown agents for [hive.nvim](https://github.com/bassamsdata/hive.nvim). Files in this
directory are loaded globally into the hive registry at CodeCompanion startup and become
available in the `task` tool (subagents) and the `consult` tool (advisors with
`is_advisor: true`).

## Template

```markdown
---
name: my-agent          # unique id, used as subagent_type in the task tool
type: subagent          # subagent - for task; agent - primary (switched with ]o)
description: ...        # shown in the roster (task tool description)
tools:                  # list of CodeCompanion v20 tool names
  - read_file
  # or:
tools: inherit          # inherit the parent chat's active toolset
permissions:
  can_spawn_subagents: false
  can_edit_files: false
  can_run_commands: false
opts:
  include_default_system_prompt: false
  include_tools_system_prompt: true
  hidden: true
  auto_submit_errors: true
  auto_submit_success: true
---

Text after the frontmatter becomes the agent system prompt (a leading `# ...` header line is stripped).
```

### Key points

- **`tools: inherit`** — the subagent receives exactly the toolset active in the parent chat
  at spawn time. Used by `generic` (analog of `tools = "inherit"` from
  codecompanion-subagents.nvim). Reviewers get an explicit read-only list.
- **`is_advisor: true`** (add to frontmatter) — the agent goes into the `consult` enum
  instead of `task`.
- **`hidden: true`** — the subagent chat does not open a separate window; status is shown in
  the parent chat (SubAgent line + `]s`/`]S` for navigation).
- Project agents (`<project>/.codecompanion/agents/`) override global agents with the same
  name; `agents.definitions` in the config overrides both.
- Note: subagents only receive the `task` tool's `prompt` parameter — they do NOT see the
  parent conversation history. Describe that honestly in the agent `description`.
- Reload: agents are read on `:Lazy load codecompanion.nvim` / Neovim restart.

## Agents in this directory (superpowers-adapted)

Six subagents ported from codecompanion-subagents.nvim (`lua/plugins/agent/subagents.lua`)
into hive markdown format. Names match, so the `task` tool calls them with the same
`subagent_type`.

| Agent | Purpose | Tools |
|---|---|---|
| `generic` | General-purpose subagent; sees only the prompt | `inherit` |
| `implementer` | Implements ONE task from a plan (TDD, report to file) | explicit write + command list incl. `skill` |
| `task_reviewer` | Review one task: spec compliance + quality, read-only | read/grep/search/changed/diagnostics/list/command/agent_skills/skill |
| `re_reviewer` | Scoped re-review after a fix round: verdicts on findings | read/grep/search/changed/diagnostics/list/command/agent_skills/skill |
| `code_reviewer` | Senior review of a git range BASE..HEAD | read/grep/search/changed/diagnostics/list/command/agent_skills/skill |
| `web_researcher` | Web research with citations | `tavily`, `agent_skills`, `github`, `skill` |

All reviewers/implementers can load superpowers skills (`test-driven-development`,
`requesting-code-review`, ...) via the hive `skill` tool — the agents are pointed to the
right skill in their `[SP adaptation]` prompt sections.

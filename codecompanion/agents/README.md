# Hive agents (markdown)

Markdown-агенты для [hive.nvim](https://github.com/bassamsdata/hive.nvim). Файлы из этого
каталога глобально загружаются в registry hive при старте CodeCompanion и становятся
доступны в `task`-инструменте (субагенты) и `consult`-инструменте (адвайзеры с
`is_advisor: true`).

## Шаблон

```markdown
---
name: my-agent          # уникальный id, его использует task tool (subagent_type)
type: subagent          # subagent — для task; agent — первичный (переключается ]o)
description: ...        # попадает в roster (описание инструмента task)
tools:                  # список имён инструментов CodeCompanion v20
  - read_file
  # или:
tools: inherit          # унаследовать активный набор инструментов родительского чата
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

Текст после frontmatter — системный промпт агента (первый заголовок `# ...` срезается).
```

### Ключевые моменты

- **`tools: inherit`** — субагент получает ровно тот набор инструментов, который активен у
  родительского чата в момент spawn. Используется у `generic` и `implementer`
  (полный арсенал, как у build-агента). `generic` — аналог `tools = "inherit"` из
  `codecompanion-subagents.nvim`.
- **`is_advisor: true`** (добавить в frontmatter) — агент попадает в enum `consult`
  вместо `task`.
- **`hidden: true`** — чат субагента не показывает отдельное окно; статус виден в родительском
  чате (строка SubAgent + `]s`/`]S` для навигации).
- Проектные агенты (`<project>/.codecompanion/agents/`) перезаписывают глобальные с тем же
  именем; `agents.definitions` в конфиге перезаписывает и те, и другие.
- Перезапуск: агенты читаются при `:Lazy load codecompanion.nvim` / рестарте nvim.

## Агенты в этом каталоге (superpowers-адаптация)

Шесть субагентов из `codecompanion-subagents.nvim` (`lua/plugins/agent/subagents.lua`),
перенесённые в markdown-формат hive. Названия совпадают, поэтому `task`-инструмент
вызывает их тем же `subagent_type`.

| Агент | Назначение | Инструменты |
|---|---|---|
| `generic` | Универсальный субагент, видит весь контекст родителя | `inherit` |
| `implementer` | Реализация одной задачи из плана (TDD, отчёт в файл) | `inherit` |
| `task_reviewer` | Ревью одной задачи: spec compliance + качество, read-only | read/grep/search/changed/diagnostics/list/command/agent_skills |
| `re_reviewer` | Scoped re-review после фикс-раунда: вердикты по findings | read/grep/search/changed/diagnostics/list/command/agent_skills |
| `code_reviewer` | Senior-ревью git-диапазона BASE..HEAD | read/grep/search/changed/diagnostics/list/command/agent_skills |
| `web_researcher` | Веб-исследование с цитатами | `tavily`, `agent_skills`, `github` |

Примечания по переносу:

- `context_mode`/`context_spec`/`result_spec` из `codecompanion-subagents.nvim` в hive
  отсутствуют — контекст задаётся промптом задачи (prompt в `task`), а формат ответа —
  системным промптом агента.
- `default_power` (low/medium) не переносится: в hive модель субагента выбирается
  `agents.small_model` (или `:Hive model small <adapter/model>` / `vim.g.HIVE_SMALL_MODEL`).
- `git` из `tools` в `codecompanion-subagents.nvim` заменён на `run_command`
  (hive-инструменты git отсутствуют; ревюеры и так используют `git ...` через shell).
- `mcp_servers = "inherit"` не нужен: MCP-инструменты унаследовываются с чатом.

## Пример: свой субагент

Создайте `<your>.md` с frontmatter выше. После перезагрузки:

- LLM видит его в описании `task` (раздел **Available subagents**) и в enum `subagent_type`;
- вызов: `task(tasks=[{subagent_type: "<your>", description: "...", prompt: "..."}])`;
- проектную переопределение — `<project>/.codecompanion/agents/<your>.md`.

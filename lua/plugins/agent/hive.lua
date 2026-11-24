if vim.g.lazyvim_hive ~= true then
  return {}
end

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      {
        "bassamsdata/hive.nvim",
        -- Локальная разработка: паatched-клон с портом на CC v20
        -- (коммиты "Port to CodeCompanion v20 tool API" +
        --  "make markdown-defined subagents reach the task tool").
        -- Чтобы брать upstream из GitHub, закомментируйте dir ниже.
        dir = "/home/lenow/clone_examples_from_github/hive.nvim",
      },
    },
    opts = {
      extensions = {
        hive = {
          enabled = true,
          opts = {
            -- Встроенные адаптеры groq/cerebras/openriver: flat handlers
            -- молча игнорируются в CC v20 (см. REPORT по v20-порту).
            adapters = { enabled = false },

            -- Кастомные тулы hive, дублирующие встроенные CodeCompanion:
            -- отключаем — используем только CC-версии (run_command с judge,
            -- grep_search, get_diagnostics).
            tools = {
              -- task не блокирует чат: сабагенты стартуют в фоне,
              -- результат приходит отдельным сообщением [task_result batch=...],
              -- когда чат свободен (можно писать уточнения во время работы).
              async_delivery = true,
              cmd_runner = { enabled = false },
              grep_search = { enabled = false },
              get_diagnostics = { enabled = false },
              -- advisors = user-owned markdown-агенты sage/security/performance
              -- из ~/.config/nvim/codecompanion/agents/ (consult).
              consult = { enabled = true },
            },

            agents = {
              -- Markdown-агенты из ~/.config/nvim/codecompanion/agents/
              -- (generic, implementer, task_reviewer, re_reviewer,
              --  code_reviewer, web_researcher - superpowers-адаптация).
              load_default_agents = true,
              -- Проектные агенты: .codecompanion/agents/ в корне проекта.
              load_cwd_agents = true,

              -- Встроенные сабагенты/адвайзеры hive: роли закрывают
              -- markdown-агенты из ~/.config/nvim/codecompanion/agents/.
              -- sage/security/performance возвращены как user-owned
              -- markdown-агенты (см. advisors/consult выше).
              disabled = {
                "explorer",
                "general",
                "analyzer",
                "reviewer",
              },

              -- Fallback task-тула (вместо выключенного explorer).
              default_task_subagent = "generic",

              -- Модель для сабагентов (task): реализаторы, ревьюеры, research.
              small_model = "local_landev/local/Qwen/Qwen3.8-27B-FP8",
              -- Модель для advisors (consult: sage, reviewer, security, performance).
              big_model = "local_landev/local/google/gemma-4-31B-it",

              -- Подтверждение перед дорогими моделями (глоб-паттерны).
              confirm_expensive_models = { "claude-opus*" },

              -- Кarta делегирования: основной build-агент всегда видит,
              -- каких сабагентов может запустить (live-ростер из registry,
              -- включая markdown-агентов из ~/.config/nvim/codecompanion/agents/).
              -- NOTE: system_prompt в definitions ЗАМЕНЯЕТ встроенный промпт
              -- build, поэтому тут минимальная база + ростер.
              definitions = {
                build = {
                  system_prompt = function()
                    local base =
                      [[You are a build agent. You can read, write, and delete files, run shell commands, and delegate work to specialized subagents.

Delegation: use the `task` tool for parallel subagent work and `consult` for expert advisor opinions. The full roster of available subagents and advisors is below. Subagents are fire-and-forget: they only see the `prompt` you pass, not this conversation, so make each prompt self-contained (files, paths, constraints, expected output).]]
                    local ok, agents = pcall(require, "hive.agents")
                    if not ok then
                      return base
                    end
                    local roster = agents.build_subagent_roster_text and agents.build_subagent_roster_text()
                    if not roster or roster == "" then
                      return base
                    end
                    return base .. "\n\n" .. roster
                  end,
                },
              },
            },
          },
        },
      },
    },
  },
}

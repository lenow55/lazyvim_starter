if vim.g.lazyvim_codecompanion ~= true then
  return {}
end

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      {
        "bassamsdata/hive.nvim",
        -- Локальная разработка: раскомментировать, когда работаем по репозиторию.
        -- dir = "~/clone_examples_from_github/hive.nvim",
      },
    },
    opts = {
      extensions = {
        hive = {
          enabled = true,
          opts = {
            agents = {
              -- Маркдаун-агенты из ~/.config/nvim/codecompanion/agents/
              -- (generic, implementer, task_reviewer, re_reviewer,
              --  code_reviewer, web_researcher — superpowers-адаптация).
              load_default_agents = true,
              -- Проектные агенты: .codecompanion/agents/ в корне проекта.
              load_cwd_agents = true,

              -- Модель для субагентов (task). nil = наследовать от родительского чата.
              -- small_model = "local_landev/local/Qwen/Qwen3.8-27B-FP8",
              -- Модель для адвайзеров (consult).
              -- big_model = "local_landev/local/Qwen/Qwen3.8-27B-FP8",

              -- Подтверждение перед spawn на дорогих моделях.
              confirm_expensive_models = { "claude-opus*" },
            },
          },
        },
      },
    },
  },
}

if vim.g.lazyvim_codecompanion ~= true then
  return {}
end

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      {
        "lenow55/codecompanion-mcp-manager",
      },
    },
    opts = {
      extensions = {
        auto_tools = {
          opts = {
            collapse_tools = true,
            individual_tools = {
              "read_file",
              "run_command",
              "subagent_implementer",
              "subagent_web_researcher",
              "subagent_task_reviewer",
              "subagent_re_reviewer",
              "subagent_code_reviewer",
            },
            deny_groups = { "agent*", "mcp", "neovim" },
            no_approval_for = {
              "git",
              "github",
              "files",
              "tavily",
              "fetch",
              "context7",
              "agent_skills",
              "codebase_memory_mcp",
            },
            tool_opts = {
              list_tools = {
                require_approval_before = false,
              },
              enable_tool = {
                require_approval_before = true,
              },
              disable_tool = {
                require_approval_before = false,
              },
            },
          },
        },
      },
    },
  },
}

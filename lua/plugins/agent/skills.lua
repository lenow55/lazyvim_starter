if vim.g.lazyvim_codecompanion ~= true and vim.g.lazyvim_codecompanion_skills ~= true then
  return {}
end

return {
  {
    "olimorris/codecompanion.nvim",
    opts = {
      skills = {
        dirs = {
          "~/.config/codecompanion/skills",
          ".codecompanion/skills",
          ".github/skills",
        },
      },
    },
  },
}

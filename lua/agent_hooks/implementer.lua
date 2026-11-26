-- Superpowers reminder hook for the implementer subagent.
--
-- Registered as a CodeCompanion chat `on_created` callback via the agent's
-- frontmatter (`hooks: { on_created = "agent_hooks.implementer" }`), see
-- lua/hive/agents/hooks.lua in hive.nvim. It runs inside Chat.new — the chat
-- exists but the agent is not yet activated — so the hidden system reminder
-- enters the context before the first submit.
--
-- CodeCompanion core dispatches this in pcall: an error here never breaks
-- child chat creation.
return function(chat)
  if not chat or type(chat.add_message) ~= "function" then return end

  local ok, config = pcall(require, "codecompanion.config")
  if not ok then return end

  chat:add_message({
    role = config.constants.SYSTEM_ROLE,
    content =
      "Before implementing anything, activate the superpowers test-driven-development skill via activate_skill and follow it.",
  }, { visible = false, _meta = { tag = "agent_hook" } })
end

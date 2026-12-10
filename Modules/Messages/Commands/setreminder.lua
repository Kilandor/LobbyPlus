local msgConfig = config.modules.Messages

function Command_setreminder(playerId, username, message, parsed_args, cmd)
	if #parsed_args < 2 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	local entry
	if parsed_args[1] == "normal" then
		entry = msgConfig.reminder
	elseif parsed_args[1] == "stream" then
		entry = msgConfig.streamReminder
	else
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	entry.enabled = toBoolean(parsed_args[2])
	Settings_MarkDirty()
	sendPrivateMessage(playerId, (parsed_args[1] == "normal" and "Normal" or "Stream") .. " reminders updated.")
end

CommandManager.Register("!setreminder", Command_setreminder, {
	admin = true,
	module = "Messages",
	help = "Updates the periodic round reminders" .. "\n!setreminder <normal|stream> <true|false>" .. "\nExample\t!setreminder stream true"
})

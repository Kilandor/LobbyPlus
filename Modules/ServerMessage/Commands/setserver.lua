local smConfig = config.modules.ServerMessage

-- No module flag: this command turns the module back on, so it can't be blocked by it
function Command_setserver(playerId, username, message, parsed_args, cmd)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	if parsed_args[2] then
		smConfig.message = parsed_args[2]
		Settings_MarkDirty()
	end
	if not ModuleManager.SetEnabled("ServerMessage", toBoolean(parsed_args[1])) then
		return
	end
	ServerMessage_Refresh()
end

CommandManager.Register("!setserver", Command_setserver, {
	admin = true,
	help = "Updates the server message shown at the top of the screen." .. "\n!setserver <true|false> [\"message\"]" .. "\nExample\t!setserver true \"Join the stream at https://twitch.tv/kilandor\""
})

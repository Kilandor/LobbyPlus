function Command_setserver(playerId, username, message, parsed_args, cmd, args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	config.messages.enabled.server = toBoolean(parsed_args[1])
	if parsed_args[2] then
		config.messages.server = parsed_args[2]
	end
	if config.messages.enabled.server then
		setServerMessage(config.messages.server, 0)
	else
		RoomService.RemoveServerMessage()
	end
end

CommandManager.Register("!setserver", Command_setserver, {
	admin = true,
	help = "Updates the server message shown at the top of the screen." .. "\n!setserver <true|false> [\"message\"]" .. "\nExample\t!setserver true \"Join the stream at https://twitch.tv/kilandor\""
})

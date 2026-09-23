function Command_setserver(playerID, username, message, parsed_args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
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

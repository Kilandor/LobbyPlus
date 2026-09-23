function Command_setreminder(playerID, username, message, parsed_args)
	if #parsed_args < 2 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	if parsed_args[1] == "normal" then
		config.messages.enabled.roundsBetween = toBoolean(parsed_args[2])
		if parsed_args[3] == "random" then
			config.messages.override.roundsBetween = nil
		elseif parsed_args[3] then
			config.messages.override.roundsBetween = parsed_args[3]
		end
		sendPrivateMessage(playerId, "Normal reminders updated.")
	elseif parsed_args[1] == "stream" then
		config.messages.enabled.roundsBetweenStream = toBoolean(parsed_args[2])
		if parsed_args[3] == "random" then
			config.messages.override.roundsBetweenStream = nil
		elseif parsed_args[3] then
			config.messages.override.roundsBetweenStream = parsed_args[3]
		end
		sendPrivateMessage(playerId, "Stream reminders updated.")
	else
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
end

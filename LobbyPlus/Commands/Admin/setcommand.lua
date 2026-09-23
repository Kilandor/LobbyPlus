function Command_setcommand(playerID, username, message, parsed_args)
	if #parsed_args < 2 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	if not commandExists(parsed_args[1]) then
		sendPrivateMessage(playerId, formatByIndex("Command <i>%1</i> not found.\nAvailable commands\n" .. listCommands(playerID)))
	end
	if commandToggle(parsed_args[1], toBoolean(parsed_args[2])) then
		sendPrivateMessage(playerId, "Command updated.")
	else
		sendPrivateMessage(playerId, "Unkown error?")
	end
end

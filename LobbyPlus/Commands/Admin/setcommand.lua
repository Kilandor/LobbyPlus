function Command_setcommand(playerId, username, message, parsed_args, cmd, args)
	if #parsed_args < 2 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	local targetCmd = string.lower(parsed_args[1])
	if not commandExists(targetCmd) then
		sendPrivateMessage(playerId, formatByIndex("Command <i>%1</i> not found.\nAvailable commands\n", targetCmd) .. listCommands(playerId))
		return
	end
	if commandToggle(targetCmd, toBoolean(parsed_args[2])) then
		sendPrivateMessage(playerId, "Command updated.")
	else
		sendPrivateMessage(playerId, "Unkown error?")
	end
end

CommandManager.Register("!setcommand", Command_setcommand, {
	admin = true,
	help = "Allows to enable or disable commands." .. "\n!setcommand <command> <true|false>" .. "\nExample:\t!setcommand !coin false"
})

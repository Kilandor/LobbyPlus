function Command_help(playerId, username, message, parsed_args, cmd, args)
	if #parsed_args == 0 then
		sendPrivateMessage(playerId, getHelp(cmd, playerId) .. "\n" .. listCommands(playerId))
	else
		sendPrivateMessage(playerId, getHelp(parsed_args[1], playerId))
	end
end

CommandManager.Register("!help", Command_help, {
	admin = false,
	help = "List commands and provide extra help for specific commands." .. "\nArugments with <> indicate required, [] is optional" .. "\n!help <command>" .. "\nExample:\t!help !coin"
})

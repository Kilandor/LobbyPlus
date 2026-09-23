function Command_help(playerID, username, message, parsed_args)
	if #parsed_args == 0 then
		sendPrivateMessage(playerId, getHelp(cmd, playerId, "public") .. "\n" .. listCommands(playerId))
	else
		sendPrivateMessage(playerId, getHelp(parsed_args[1], playerId))
	end
end

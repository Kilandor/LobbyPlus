function Command_setlobby(playerId, username, message, parsed_args, cmd, args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	local newLobbyName = parsed_args[1]
	if newLobbyName == "random" then
		newLobbyName = config.lobby.names[RoomService.GenerateRandomNumber(1, #config.lobby.names)]
	end
	setLobbyName(newLobbyName, toBoolean(parsed_args[2]))
	sendPrivateMessage(playerId, "Lobby name updated.")
end

CommandManager.Register("!setlobby", Command_setlobby, {
	admin = true,
	help = "Updates the lobby name and showTrack setting." .. "\n!setlobby <\"name\"|random> [true|false(Show Track)]" .. "\nExample:\t!setlobby \"My Awesome Lobby\" true" .. "\n\t!setlobby random true"
})

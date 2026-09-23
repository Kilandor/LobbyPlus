function Command_setlobby(playerID, username, message, parsed_args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	local newLobbyName = parsed_args[1]
	if newLobbyName == "random" then
		newLobbyName = lobbyNames[RoomService.GenerateRandomNumber(1, #lobbyNames)]
	end
	setLobbyName(newLobbyName, toBoolean(parsed_args[2]))
	sendPrivateMessage(playerId, "Lobby name updated.")
end

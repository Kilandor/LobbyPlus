local lobbyConfig = config.modules.Lobby

function Command_setlobby(playerId, username, message, parsed_args, cmd)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	local newLobbyName = parsed_args[1]
	if newLobbyName == "random" then
		newLobbyName = lobbyConfig.names[RoomService.GenerateRandomNumber(1, #lobbyConfig.names)]
	end
	Lobby_SetName(newLobbyName)
	sendPrivateMessage(playerId, "Lobby name updated.")
end

CommandManager.Register("!setlobby", Command_setlobby, {
	admin = true,
	module = "Lobby",
	help = "Updates the lobby name." .. "\n!setlobby <\"name\"|random>" .. "\nExample:\t!setlobby \"My Awesome Lobby\"" .. "\n\t!setlobby random"
})

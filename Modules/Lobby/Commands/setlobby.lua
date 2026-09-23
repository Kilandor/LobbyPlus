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
	Lobby_SetName(newLobbyName, toBoolean(parsed_args[2]))
	sendPrivateMessage(playerId, "Lobby name updated.")
end

CommandManager.Register("!setlobby", Command_setlobby, {
	admin = true,
	module = "Lobby",
	help = "Updates the lobby name and showTrack setting." .. "\n!setlobby <\"name\"|random> [true|false(Show Track)]" .. "\nExample:\t!setlobby \"My Awesome Lobby\" true" .. "\n\t!setlobby random true"
})

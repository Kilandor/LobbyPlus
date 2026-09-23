function Command_changeplaylist(playerID, username, message, parsed_args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	if parsed_args[1] and tonumber(parsed_args[1]) <= 0 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	DedicatedLobby.ChangePlaylist(tonumber(parsed_args[1]))
	sendPrivateMessage(playerId, "Playlist changed.")
end

function Command_changeplaylist(playerId, username, message, parsed_args, cmd)
	local playlistIndex = tonumber(parsed_args[1])
	if not playlistIndex or playlistIndex <= 0 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	DedicatedLobby.ChangePlaylist(playlistIndex)
	sendPrivateMessage(playerId, "Playlist changed.")
end

CommandManager.Register("!changeplaylist", Command_changeplaylist, {
	admin = true,
	module = "DedicatedLobby",
	help = "Changes the playlist to another, use !listplaylists to get the ID to use" .. "\n!changeplaylist <\"index\">" .. "\nExample\t!changeplaylist 13"
})

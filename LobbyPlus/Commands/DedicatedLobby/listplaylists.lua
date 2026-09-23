function Command_listplaylists(playerID, username, message, parsed_args)
	pageIndex = 1
	if parsed_args[1] and tonumber(parsed_args[1]) >= 1 then
		pageIndex = tonumber(parsed_args[1])
	end
	playlists = DedicatedLobby.ListPlaylists(pageIndex)
	playlistFormatted = "Playlist page " .. pageIndex .. "\n"
	for k, v in pairs(playlists) do
		playlistFormatted = playlistFormatted .. (((pageIndex - 1) * 10) + tonumber(k)) .. " - " .. v .. "\n"
	end
	sendPrivateMessage(playerId, playlistFormatted)
end

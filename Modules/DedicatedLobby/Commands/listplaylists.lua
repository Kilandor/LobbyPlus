function Command_listplaylists(playerId, username, message, parsed_args, cmd)
	local pageIndex = 1
	local page = tonumber(parsed_args[1])
	if page and page >= 1 then
		pageIndex = page
	end
	local playlists = DedicatedLobby.ListPlaylists(pageIndex)
	local playlistFormatted = "Playlist page " .. pageIndex .. "\n"
	for k, v in pairs(playlists) do
		playlistFormatted = playlistFormatted .. (((pageIndex - 1) * 10) + tonumber(k)) .. " - " .. v .. "\n"
	end
	sendPrivateMessage(playerId, playlistFormatted)
end

CommandManager.Register("!listplaylists", Command_listplaylists, {
	admin = false,
	module = "DedicatedLobby",
	help = "Shows a list of all playlists that can be loaded" .. "\n!listplaylists [\"page\"]" .. "\nExample\t!listplaylists 2"
})

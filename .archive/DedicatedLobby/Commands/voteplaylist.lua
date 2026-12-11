local dlState = global.modules.DedicatedLobby

function Command_voteplaylist(playerId, username, message, parsed_args, cmd)
	local pageIndex = tonumber(parsed_args[1])
	if not pageIndex or pageIndex < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	if dlState.inProgress then
		sendPrivateMessage(playerId, "Vote is already in progress.")
		return
	end
	if dlState.cooldown > 0 then
		sendPrivateMessage(playerId, "Playlist voting is on cooldown for " .. seconds_to_human_readable(dlState.cooldown) .. ".")
		return
	end
	local playlist = DedicatedLobby.GetPlaylistByIndex(pageIndex)
	if not playlist then
		sendPrivateMessage(playerId, "Invalid playlist please check !listplaylists.")
		return
	end
	dlState.playlistIndex = pageIndex
	dlState.playlistName = playlist.name
	dlState.inProgress = true
	dlState.voteEnds = config.modules.DedicatedLobby.voteDuration
	DedicatedLobby_ShowProgress()
	sendChatMessage("Voting has started.\nSwitch to new playlist " .. playlist.name)
end

CommandManager.Register("!voteplaylist", Command_voteplaylist, {
	admin = false,
	module = "DedicatedLobby",
	help = "Star a lobby vote to change playlists" .. "\n!voteplaylist [\"index\"]" .. "\nExample\t!voteplaylist 13"
})

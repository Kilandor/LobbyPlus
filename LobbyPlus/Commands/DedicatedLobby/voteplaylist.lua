function Command_voteplaylist(playerId, username, message, parsed_args, cmd)
	local pageIndex = tonumber(parsed_args[1])
	if not pageIndex or pageIndex < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	if global.voting.inProgress then
		sendPrivateMessage(playerId, "Vote is already in progress.")
		return
	end
	local playlist = DedicatedLobby.GetPlaylistByIndex(pageIndex)
	if not playlist then
		sendPrivateMessage(playerId, "Invalid playlist please check !listplaylists.")
		return
	end
	global.voting.playlistIndex = pageIndex
	global.voting.playlistName = playlist.name
	global.voting.inProgress = true
	global.voting.voteEnds = config.voting.voteDuration
	handleVotingMessage(config.messages.server_voting_playlist, true, 0)
	sendChatMessage("Voting has started.\nSwitch to new playlist " .. playlist.name)
end

CommandManager.Register("!voteplaylist", Command_voteplaylist, {
	admin = false,
	help = "Star a lobby vote to change playlists" .. "\n!voteplaylist [\"index\"]" .. "\nExample\t!voteplaylist 13"
})

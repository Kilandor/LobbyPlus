function Command_voteplaylist(playerID, username, message, parsed_args)
	if #parsed_args < 1 or tonumber(parsed_args[1]) < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "public"))
		return
	end
	local pageIndex = 0;
	if parsed_args[1] and tonumber(parsed_args[1]) >= 1 then
		pageIndex = tonumber(parsed_args[1])
	end
	if global.voting.inProgress then
		sendPrivateMessage(playerId, "Vote is already in progress.")
		return
	end
	global.voting.playlistIndex = pageIndex
	playlist = DedicatedLobby.GetPlaylistByIndex(pageIndex)
	if not playlist then
		sendPrivateMessage(playerId, "Invalid playlist please check !listplaylists.")
	end
	global.voting.inProgress = true;
	global.voting.voteEnds = config.voting.voteDuration
	handleVotingMessage(config.messages.server_voting_playlist, true, 0)
	sendChatMessage("Voting has started.\nSwitch to new playlist " .. playlist.name)
end

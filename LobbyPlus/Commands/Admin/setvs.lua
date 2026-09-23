function Command_setvs(playerID, username, message, parsed_args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId, "admin"))
		return
	end
	config.lobby.voteSkip = toBoolean(parsed_args[1])
	if parsed_args[2] and tonumber(parsed_args[2]) then
		config.lobby.voteSkipPercent = tonumber(parsed_args[2])
	end
	RoomService.SetVoteskip(config.lobby.voteSkip)
	if config.lobby.voteSkip then
		RoomService.SetVoteskipPercentage(config.lobby.voteSkipPercent)
	end
end

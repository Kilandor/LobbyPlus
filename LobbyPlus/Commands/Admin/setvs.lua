function Command_setvs(playerId, username, message, parsed_args, cmd, args)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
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

CommandManager.Register("!setvs", Command_setvs, {
	admin = true,
	help = "Updates VoteSkip settings" .. "\n!setvs <true|false> [percentage]" .. "\nExample:\t!setvs true 75\n\t!setvs false"
})

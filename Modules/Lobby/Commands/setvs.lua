local lobbyConfig = config.modules.Lobby

function Command_setvs(playerId, username, message, parsed_args, cmd)
	if #parsed_args < 1 then
		sendPrivateMessage(playerId, "Invalid Arguments\n" .. getHelp(cmd, playerId))
		return
	end
	lobbyConfig.voteSkip = toBoolean(parsed_args[1])
	if parsed_args[2] and tonumber(parsed_args[2]) then
		lobbyConfig.voteSkipPercent = tonumber(parsed_args[2])
	end
	Settings_MarkDirty()
	Lobby_ApplyVoteskip()
end

CommandManager.Register("!setvs", Command_setvs, {
	admin = true,
	module = "Lobby",
	help = "Updates VoteSkip settings" .. "\n!setvs <true|false> [percentage]" .. "\nExample:\t!setvs true 75\n\t!setvs false"
})

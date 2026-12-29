local voteOptions = { ["!vr1"] = "short", ["!vr2"] = "long", ["!vr3"] = "reset", ["!vr"] = "reset" }

function Command_vr(playerId, username, message, parsed_args, cmd)
	local ok, reason = VoteManager.Cast("TimeVote", playerId, voteOptions[cmd])
	local tvConfig = config.modules.TimeVote
	if ok then
		if tvConfig.thanksChatEnabled then
			sendPrivateMessage(playerId, tvConfig.thanksChat)
		end
	elseif reason == "none" then
		sendPrivateMessage(playerId, tvConfig.notOpenChat)
	else
		sendPrivateMessage(playerId, tvConfig.alreadyVotedChat)
	end
end

CommandManager.Register({ "!vr1", "!vr2", "!vr3", "!vr" }, Command_vr, {
	admin = false,
	module = "TimeVote",
	-- Each option has its own toggle in the Time Vote tab
	available = function(cmd) return config.modules.TimeVote[voteOptions[string.lower(cmd)] .. "Enabled"] end,
	help = "Votes while the time vote is open near the end of a round" .. "\n!vr1 short extra time\n!vr2 long extra time\n!vr3 or !vr reset the round time"
})

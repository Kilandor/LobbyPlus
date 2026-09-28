local voteOptions = { ["!vr1"] = "short", ["!vr2"] = "long", ["!vr3"] = "reset", ["!vr"] = "reset" }

function Command_vr(playerId, username, message, parsed_args, cmd)
	local ok, reason = VoteManager.Cast("TimeVote", playerId, voteOptions[cmd])
	if ok then
		sendPrivateMessage(playerId, "Thanks for your vote!")
	elseif reason == "none" then
		sendPrivateMessage(playerId, "The time vote is not open.")
	else
		sendPrivateMessage(playerId, "You have already voted.")
	end
end

CommandManager.Register({ "!vr1", "!vr2", "!vr3", "!vr" }, Command_vr, {
	admin = false,
	module = "TimeVote",
	help = "Votes while the time vote is open near the end of a round" .. "\n!vr1 short extra time\n!vr2 long extra time\n!vr3 or !vr reset the round time"
})

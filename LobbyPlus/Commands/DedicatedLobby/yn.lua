function Command_yn(playerId, username, message, parsed_args, cmd, args)
	if not global.voting.inProgress then
		sendPrivateMessage(playerId, "There is currently no vote in progress.")
		return
	end
	local currentVote = (cmd == "!y") and "yes" or "no"
	if hasVoted(playerId) then
		if currentVote == global.voting.hasVoted[playerId] then
			sendPrivateMessage(playerId, "You have already voted " .. currentVote .. ".")
			return
		end
		handleVote(playerId, currentVote, true)
	else
		handleVote(playerId, currentVote, false)
	end
	sendPrivateMessage(playerId, "Thank you for voting!")
end

CommandManager.Register({ "!y", "!n" }, Command_yn, {
	admin = false,
	help = "Used to vote yes (!y) or no (!n) when a vote is ongoing" .. "\n!y\n!n"
})

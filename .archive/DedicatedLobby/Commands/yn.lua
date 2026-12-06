local dlState = global.modules.DedicatedLobby

function Command_yn(playerId, username, message, parsed_args, cmd)
	if not dlState.inProgress then
		sendPrivateMessage(playerId, "There is currently no vote in progress.")
		return
	end
	local currentVote = (cmd == "!y") and "yes" or "no"
	if currentVote == dlState.hasVoted[playerId] then
		sendPrivateMessage(playerId, "You have already voted " .. currentVote .. ".")
		return
	end
	DedicatedLobby_HandleVote(playerId, currentVote)
	sendPrivateMessage(playerId, "Thank you for voting!")
end

CommandManager.Register({ "!y", "!n" }, Command_yn, {
	admin = false,
	module = "DedicatedLobby",
	help = "Used to vote yes (!y) or no (!n) when a vote is ongoing" .. "\n!y\n!n"
})

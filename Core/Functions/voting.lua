-- Check to see if a player has voted
function hasVoted(steamId)
	if not global.voting.hasVoted then
		return false
	end
	for playerId, _ in pairs(global.voting.hasVoted) do
		if playerId == steamId then
			return true
		end
	end
	return false
end
-- Check if vote passed
function checkVoteResult()
	local votesNeeded = math.floor(((RoomService.GetPlayerCount() * config.voting.playlistPercent) / 100) + 0.5)
	if global.voting.votes.yes >= votesNeeded then
		return true
	end
	return false
end

--- Handles the voting process for a given player.
-- @param steamId string The unique identifier for the player (e.g., SteamID).
-- @param voteType string The vote cast by the player ("yes" or "no").
-- @param doSwitch boolean If true, a previous vote will be swapped.
function handleVote(steamId, voteType, doSwitch)
	
	local currentVote = global.voting.hasVoted[steamId]
	if doSwitch then
		global.voting.votes[currentVote] = global.voting.votes[currentVote] - 1
		global.voting.votes[voteType] = global.voting.votes[voteType] + 1
		global.voting.hasVoted[steamId] = voteType
	else
		global.voting.votes[voteType] = global.voting.votes[voteType] + 1
		global.voting.hasVoted[steamId] = voteType
	end
end
-- Just a wrapper mostly to pass the extraParams
function handleVotingMessage(message, server, duration)
	local extraParams = {
		vote_reason = global.voting.playlistName,
		votes_yes = global.voting.votes.yes,
		votes_no = global.voting.votes.no,
		votes_needed = math.floor(((RoomService.GetPlayerCount() * config.voting.playlistPercent) / 100) + 0.5),
		vote_percent = config.voting.playlistPercent,
		time_remaining = seconds_to_human_readable(global.voting.voteEnds)
	}
	if server and config.voting.serverMessage then
		setServerMessage(message, duration, extraParams)
	else
		extraParams.vote_outcome = checkVoteResult() and config.messages.vote_success or config.messages.vote_failed
		sendChatMessage(formatByKey(message, extraParams))
	end
end

-- Reset system for new vote
function resetVoting(resetCooldown)
	if resetCooldown then
		global.voting.cooldown = 0
	end
	global.voting.hasVoted = {}
	global.voting.votes = { yes = 0, no = 0 }
	global.voting.inProgress = false
	global.voting.voteEnds = 0
	global.voting.playlistIndex = 0
	global.voting.playlistName = nil
end

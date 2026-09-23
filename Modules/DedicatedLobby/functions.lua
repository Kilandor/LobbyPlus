local dlConfig = config.modules.DedicatedLobby
local dlState = global.modules.DedicatedLobby

-- Number of yes votes needed to pass
function DedicatedLobby_VotesNeeded()
	return math.floor(((RoomService.GetPlayerCount() * dlConfig.playlistPercent) / 100) + 0.5)
end

-- Check if vote passed
function DedicatedLobby_CheckVoteResult()
	return dlState.votes.yes >= DedicatedLobby_VotesNeeded()
end

--- Handles the voting process for a given player.
-- @param steamId string The unique identifier for the player (e.g., SteamID).
-- @param voteType string The vote cast by the player ("yes" or "no").
function DedicatedLobby_HandleVote(steamId, voteType)
	local currentVote = dlState.hasVoted[steamId]
	if currentVote then
		dlState.votes[currentVote] = dlState.votes[currentVote] - 1
	end
	dlState.votes[voteType] = dlState.votes[voteType] + 1
	dlState.hasVoted[steamId] = voteType
end

-- Placeholders for the voting messages
function DedicatedLobby_VotingParams()
	return {
		vote_reason = dlState.playlistName,
		votes_yes = dlState.votes.yes,
		votes_no = dlState.votes.no,
		votes_needed = DedicatedLobby_VotesNeeded(),
		vote_percent = dlConfig.playlistPercent,
		time_remaining = seconds_to_human_readable(dlState.voteEnds)
	}
end

-- Shows the vote progress in the server message
function DedicatedLobby_ShowProgress()
	if dlConfig.serverMessage then
		ServerMessage_SetOverride(dlConfig.votingMessage, DedicatedLobby_VotingParams())
	end
end

-- Sends the vote result to chat
function DedicatedLobby_SendResult()
	local params = DedicatedLobby_VotingParams()
	params.vote_outcome = DedicatedLobby_CheckVoteResult() and dlConfig.voteSuccess or dlConfig.voteFailed
	sendChatMessage(formatByKey(dlConfig.votingEnded, params))
end

-- Reset system for new vote
function DedicatedLobby_ResetVoting(resetCooldown)
	if resetCooldown then
		dlState.cooldown = 0
	end
	dlState.hasVoted = {}
	dlState.votes = { yes = 0, no = 0 }
	dlState.inProgress = false
	dlState.voteEnds = 0
	dlState.playlistIndex = 0
	dlState.playlistName = nil
	ServerMessage_ClearOverride()
end

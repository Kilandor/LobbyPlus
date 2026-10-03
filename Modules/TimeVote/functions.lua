local tvConfig = config.modules.TimeVote
local tvState = global.modules.TimeVote

-- Round length the reset option goes back to
function TimeVote_BaseLength()
	return Lobby_RoundLength()
end

-- Round time an option sets
function TimeVote_OptionTime(id)
	if id == "short" then
		return tvConfig.shortTime
	elseif id == "long" then
		return tvConfig.longTime
	end
	return TimeVote_BaseLength()
end

-- Seconds left in the round when the vote opens
function TimeVote_StartAt()
	local length = TimeVote_BaseLength()
	local startAt = math.max(tvConfig.minStart, math.ceil(global.level.current.TimeAuthor * tvConfig.startMulti))
	-- Short rounds would vote right away, open at 80% instead
	if startAt >= length - 10 then
		startAt = math.floor(length * 0.8)
	end
	if startAt <= tvConfig.closeAt then
		startAt = tvConfig.closeAt + 5
	end
	return startAt
end

function TimeVote_Params(vote)
	return {
		short_time = seconds_to_human_readable(tvConfig.shortTime),
		long_time = seconds_to_human_readable(tvConfig.longTime),
		reset_time = seconds_to_human_readable(TimeVote_BaseLength()),
		votes_short = vote.counts.short,
		votes_long = vote.counts.long,
		votes_reset = vote.counts.reset,
		votes_total = VoteManager.Total(vote),
		votes_needed = VoteManager.Needed(vote),
		time_remaining = seconds_to_human_readable(math.max(vote.remaining, 0))
	}
end

VoteManager.Register("TimeVote", {
	-- Ties go to the later option, so more time wins
	options = {
		{ id = "short", label = "!vr1" },
		{ id = "long", label = "!vr2" },
		{ id = "reset", label = "!vr3" }
	},
	needed = function()
		local players = RoomService.GetPlayerCount()
		if players > tvConfig.minVotes then
			return tvConfig.minVotes
		end
		return math.max(1, players - 1)
	end,
	onUpdate = function(vote)
		ServerMessage_SetOverride(tvConfig.votingMessage, TimeVote_Params(vote), tvConfig.appendMessage)
		if not tvState.minReachedSent and VoteManager.Total(vote) >= VoteManager.Needed(vote) then
			tvState.minReachedSent = true
			if tvConfig.minReachedChatEnabled then
				sendChatMessage(tvConfig.minReachedChat)
			end
		end
	end,
	onEnd = function(vote, result)
		tvState.done = true
		local params = TimeVote_Params(vote)
		local text, toChat
		if result.total == 0 then
			text, toChat = tvConfig.noVotesText, tvConfig.noVotesChat
		elseif result.passed then
			local time = TimeVote_OptionTime(result.winner)
			RoomService.SetRoundLength(time)
			local label = seconds_to_human_readable(time)
			if result.winner == "reset" then
				label = "Reset " .. label
			end
			text, toChat = formatByKey(tvConfig.passedText, { winner = label }), tvConfig.passedChat
		else
			text, toChat = formatByKey(tvConfig.failedText, params), tvConfig.failedChat
		end
		params.vote_result = text
		if toChat then
			sendChatMessage(text)
		end
		tvState.resultTicks = tvConfig.resultDuration
		if tvState.resultTicks > 0 then
			ServerMessage_SetOverride(tvConfig.resultMessage, params, tvConfig.appendMessage)
		else
			ServerMessage_ClearOverride()
		end
	end,
	onCancel = function()
		ServerMessage_ClearOverride()
	end
})

-- Opens the vote until closeAt, returns false if it is running or there is no time left
function TimeVote_Start(time)
	local duration = time - tvConfig.closeAt
	if duration <= 0 or VoteManager.Get("TimeVote") then
		return false
	end
	tvState.minReachedSent = false
	tvState.resultTicks = 0
	if tvConfig.startChatEnabled then
		sendChatMessage(tvConfig.startChat)
	end
	VoteManager.Start("TimeVote", duration)
	return true
end

-- Resets for a new round, the start is -1 until a level is known
function TimeVote_Setup()
	tvState.done = false
	tvState.startAt = -1
	if global.level and global.level.current then
		tvState.startAt = TimeVote_StartAt()
	end
end

-- Cancels the vote and removes the result (level loaded, module disabled)
function TimeVote_Stop()
	VoteManager.Cancel("TimeVote")
	tvState.resultTicks = 0
	ServerMessage_ClearOverride()
end

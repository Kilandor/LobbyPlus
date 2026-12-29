local tvConfig = config.modules.TimeVote
local tvState = global.modules.TimeVote

-- Full round length, the reset option goes back to it unless it has its own time
function TimeVote_BaseLength()
	return Lobby_RoundLength()
end

-- Round time an option sets
function TimeVote_OptionTime(id)
	if id == "short" then
		return tvConfig.shortTime
	elseif id == "long" then
		return tvConfig.longTime
	elseif not tvConfig.resetFull then
		return tvConfig.resetTime
	end
	return TimeVote_BaseLength()
end

-- Time of an option as text, "reset 5:00" when it goes back to the full round
function TimeVote_OptionText(id, resetWord)
	local text = seconds_to_human_readable(TimeVote_OptionTime(id))
	if id == "reset" and tvConfig.resetFull then
		text = resetWord .. " " .. text
	end
	return text
end

-- Command players use for an option, nil when it is off here or in the Commands tab
function TimeVote_OptionCommand(id)
	if id == "short" then
		return commandEnabled("!vr1") and "!vr1" or nil
	elseif id == "long" then
		return commandEnabled("!vr2") and "!vr2" or nil
	end
	return commandEnabled("!vr3") and "!vr3" or commandEnabled("!vr") and "!vr" or nil
end

-- Enabled options in order, { { id = "short", cmd = "!vr1" }, ... }
function TimeVote_Options()
	local options = {}
	for _, id in ipairs({ "short", "long", "reset" }) do
		local cmd = TimeVote_OptionCommand(id)
		if cmd then
			table.insert(options, { id = id, cmd = cmd })
		end
	end
	return options
end

-- "!vr1, !vr2 or !vr3" with only the enabled commands
function TimeVote_CommandList()
	local text = ""
	local options = TimeVote_Options()
	for i, option in ipairs(options) do
		if i > 1 then
			text = text .. (i == #options and " or " or ", ")
		end
		text = text .. option.cmd
	end
	return text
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
	local optionTexts, countTexts = {}, {}
	for _, option in ipairs(TimeVote_Options()) do
		table.insert(optionTexts, "<#90EE90>" .. option.cmd .. "</color> = " .. TimeVote_OptionText(option.id, "reset"))
		table.insert(countTexts, "<#90EE90>" .. vote.counts[option.id] .. "</color>")
	end
	return {
		vote_options = table.concat(optionTexts, " | "),
		vote_counts = table.concat(countTexts, "/"),
		short_time = seconds_to_human_readable(tvConfig.shortTime),
		long_time = seconds_to_human_readable(tvConfig.longTime),
		reset_time = seconds_to_human_readable(TimeVote_OptionTime("reset")),
		votes_short = vote.counts.short,
		votes_long = vote.counts.long,
		votes_reset = vote.counts.reset,
		votes_total = VoteManager.Total(vote),
		votes_needed = VoteManager.Needed(vote),
		time_remaining = seconds_to_human_readable(math.max(vote.remaining, 0))
	}
end

VoteManager.Register("TimeVote", {
	-- Ties go to the later option
	options = {
		{ id = "short", label = "!vr1", enabled = function() return TimeVote_OptionCommand("short") ~= nil end },
		{ id = "long", label = "!vr2", enabled = function() return TimeVote_OptionCommand("long") ~= nil end },
		{ id = "reset", label = "!vr3", enabled = function() return TimeVote_OptionCommand("reset") ~= nil end }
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
			local label = TimeVote_OptionText(result.winner, "Reset")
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
		sendChatMessage(formatByKey(tvConfig.startChat, { vote_commands = TimeVote_CommandList() }))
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

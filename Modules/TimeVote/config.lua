local tvConfig, tvState = ModuleManager.Register("TimeVote", {
	label = "Time Vote",
	description = "Near the end of a round players vote for more time or to reset the round time",
	enabled = false,
	-- Turned on mid round (or script loaded mid round), work out this round's start
	onEnable = function() TimeVote_Setup() end,
	onDisable = function() TimeVote_Stop() end
})

EventManager.Register("RoomService_OnLobbyTimer", "TimeVote_OnLobbyTimer", "TimeVote")
EventManager.Register("RacingApi_OnLevelLoaded", "TimeVote_OnLevelLoaded", "TimeVote")

----------------------------------------
-- When the vote opens, in seconds left in the round
-- It opens at the author time x startMulti, but never earlier than minStart
tvConfig.startMulti = 1.5
tvConfig.minStart = 90
-- Seconds left in the round when the vote closes
tvConfig.closeAt = 2
-- Votes needed to pass, with this many players or fewer it is players - 1
tvConfig.minVotes = 4
-- Options players can vote for, no vote opens with all of them off
tvConfig.shortEnabled = true
tvConfig.longEnabled = true
tvConfig.resetEnabled = true
-- Round time each option sets, in seconds
tvConfig.shortTime = 60
tvConfig.longTime = 180
-- !vr3 goes back to the full round length, off uses resetTime instead
tvConfig.resetFull = true
tvConfig.resetTime = 300
-- How long the result stays in the server message, in seconds
tvConfig.resultDuration = 5

-- Add the vote below the normal server message, off replaces it
tvConfig.appendMessage = true
-- Shown in the server message while the vote runs (needs the Server Message module)
-- {vote_options} the enabled options with their times
-- {vote_counts} votes for each enabled option
-- {short_time} {long_time} {reset_time} time each option sets
-- {votes_short} {votes_long} {votes_reset} votes for each option
-- {votes_total} {votes_needed} {time_remaining}
tvConfig.votingMessage = "<align=left><size=2em><b><#FFD700>Need more time?</color></b> <#ADD8E6>[{time_remaining}]</color></size><br><size=1.2em>{vote_options}<br>Votes ({vote_counts}) - Total <#ffae42>{votes_total}</color>/<#ffae42>{votes_needed}</color></size></align>"
-- Shown in the server message when the vote ends
-- {vote_result} one of the texts below, plus the voting message placeholders
tvConfig.resultMessage = "<align=left><size=2em><b>{vote_result}</b></size><br><size=1.2em>Votes ({vote_counts}) - Total <#ffae42>{votes_total}</color>/<#ffae42>{votes_needed}</color></size></align>"
-- Result texts, shown in the result message
-- each Chat setting also sends that result to chat
-- {winner} the winning option
tvConfig.passedChat = true
tvConfig.failedChat = true
tvConfig.noVotesChat = true
tvConfig.passedText = "Winner: <#90EE90>{winner}</color>"
tvConfig.failedText = "<#ff5252>Vote failed, {votes_needed} votes needed</color>"
tvConfig.noVotesText = "<#cccccc>No votes, ending the round</color>"
-- Chat messages, each can be turned off
-- {vote_commands} the enabled commands, for the vote started message
tvConfig.startChatEnabled = true
tvConfig.minReachedChatEnabled = true
tvConfig.startChat = "<b><#FFD700>Need more time? Vote with {vote_commands}</color></b>"
tvConfig.minReachedChat = "<b><#90EE90>Enough votes!</color></b> The round time changes when the vote closes."
-- Private messages to the player voting
tvConfig.thanksChatEnabled = true
tvConfig.thanksChat = "Thanks for your vote!"
tvConfig.notOpenChat = "The time vote is not open."
tvConfig.alreadyVotedChat = "You have already voted."

-- Time Vote module state
-- Seconds left when the vote opens this round, -1 until a level loads
tvState.startAt = -1
-- Already voted this round
tvState.done = false
-- Seconds the result is still shown
tvState.resultTicks = 0
tvState.minReachedSent = false

SettingsManager.Register("TimeVote", tvConfig, {
	{ key = "startMulti", section = "Timing", type = "number", label = "Opens at author time x", min = 0 },
	{ key = "minStart", type = "int", label = "Opens no earlier than (s left)", min = 5 },
	{ key = "closeAt", type = "int", label = "Closes at (s left)", min = 0 },
	{ key = "minVotes", type = "int", label = "Votes needed", min = 1, help = "With this many players or fewer, players - 1" },
	{ key = "shortEnabled", section = "Options", type = "bool", label = "!vr1 enabled" },
	{ key = "shortTime", type = "int", label = "!vr1 round time (s)", min = 10 },
	{ key = "longEnabled", type = "bool", label = "!vr2 enabled" },
	{ key = "longTime", type = "int", label = "!vr2 round time (s)", min = 10 },
	{ key = "resetEnabled", type = "bool", label = "!vr3 enabled", help = "Also turns !vr on or off" },
	{ key = "resetFull", type = "bool", label = "!vr3 uses the full round time", help = "Off uses the round time below" },
	{ key = "resetTime", type = "int", label = "!vr3 round time (s)", min = 10, help = "Only used when the full round time is off" },
	{ key = "resultDuration", section = "Server message", type = "int", label = "Result shown for (s)", min = 0 },
	{ key = "appendMessage", type = "bool", label = "Add vote below the server message", help = "Off replaces the server message while the vote shows" },
	{ key = "votingMessage", section = "Voting message", type = "text", multiline = true, label = "Voting message", oldDefaults = { "<align=left><size=2em><b><#FFD700>Need more time?</color></b> <#ADD8E6>[{time_remaining}]</color></size><br><size=1.2em><#90EE90>!vr1</color> = {short_time} | <#90EE90>!vr2</color> = {long_time} | <#90EE90>!vr3</color> = reset {reset_time}<br>Votes (<#90EE90>{votes_short}</color>/<#90EE90>{votes_long}</color>/<#90EE90>{votes_reset}</color>) - Total <#ffae42>{votes_total}</color>/<#ffae42>{votes_needed}</color></size></align>" }, placeholders = {
		{ "{vote_options}", "Enabled options with their times" },
		{ "{vote_counts}", "Votes for each enabled option" },
		{ "{short_time} {long_time} {reset_time}", "Time each option sets" },
		{ "{votes_short} {votes_long} {votes_reset}", "Votes for each option" },
		{ "{votes_total} {votes_needed}", "Total votes and votes needed" },
		{ "{time_remaining}", "Time left to vote" }
	} },
	{ key = "resultMessage", section = "Result message", type = "text", multiline = true, label = "Result message", oldDefaults = { "<align=left><size=2em><b>{vote_result}</b></size><br><size=1.2em>Votes (<#90EE90>{votes_short}</color>/<#90EE90>{votes_long}</color>/<#90EE90>{votes_reset}</color>) - Total <#ffae42>{votes_total}</color>/<#ffae42>{votes_needed}</color></size></align>" }, placeholders = {
		{ "{vote_result}", "Passed, failed or no votes text" },
		{ "{vote_counts} {votes_short} {votes_long} {votes_reset} {votes_total} {votes_needed}", "Same as the voting message" }
	} },
	{ key = "passedChat", section = "Result: passed", type = "bool", label = "Send to chat" },
	{ key = "passedText", type = "text", label = "Passed", placeholders = { { "{winner}", "The winning option" } } },
	{ key = "failedChat", section = "Result: failed", type = "bool", label = "Send to chat" },
	{ key = "failedText", type = "text", label = "Failed", placeholders = { { "{votes_needed}", "Votes needed" } } },
	{ key = "noVotesChat", section = "Result: no votes", type = "bool", label = "Send to chat" },
	{ key = "noVotesText", type = "text", label = "No votes" },
	{ key = "startChatEnabled", section = "Chat: vote started", type = "bool", label = "Enabled" },
	{ key = "startChat", type = "text", label = "Message", oldDefaults = { "<b><#FFD700>Need more time? Vote with !vr1, !vr2 or !vr3</color></b>" }, placeholders = {
		{ "{vote_commands}", "Enabled commands, e.g. !vr1, !vr2 or !vr3" }
	} },
	{ key = "minReachedChatEnabled", section = "Chat: enough votes", type = "bool", label = "Enabled" },
	{ key = "minReachedChat", type = "text", label = "Message" },
	{ key = "thanksChatEnabled", section = "Private: voted", type = "bool", label = "Enabled" },
	{ key = "thanksChat", type = "text", label = "Thanks for voting" },
	{ key = "notOpenChat", section = "Private: errors", type = "text", label = "Vote not open" },
	{ key = "alreadyVotedChat", type = "text", label = "Already voted" }
})

local dlConfig, dlState = ModuleManager.Register("DedicatedLobby", {
	label = "Dedicated Lobby",
	description = "Playlist voting and commands for the DedicatedLobby plugin (deprecated, not maintained)",
	enabled = false,
	deprecated = true,
	onDisable = function() DedicatedLobby_ResetVoting(true) end
})

EventManager.Register("RoomService_OnLobbyTimer", "DedicatedLobby_OnLobbyTimer", "DedicatedLobby")

----------------------------------------
-- Voting
-- The perecent of players required to change playlist
dlConfig.playlistPercent = 60
-- The cooldown between being able to change playlists
-- Time in seconds
dlConfig.playlistCooldown = 600
-- How long for the vote to last
-- Time in seconds
dlConfig.voteDuration = 180
-- Show voting progress in the server message (replaces it while the vote runs)
dlConfig.serverMessage = true

-- Message to use when voting
-- refer to the Server Message module for default parameters
-- {vote_reason} playlist being voted on
-- {votes_yes} number of yes votes
-- {votes_no}  number of no votes
-- {votes_needed} number of votes needed (based on percent/players)
-- {vote_percent} percentage of votes needed
-- {time_remaining} amount of time left to vote
dlConfig.votingMessage = "<align=left><size=1.7em>Voting has started.<br>Switch to new playlist <color=#ADD8E6>{vote_reason}</color>?<br>Vote Progress <color=#90EE90>{votes_yes}</color> / <color=#ffae42>{votes_needed}</color> <size=1.0em>(<color=#ffae42>{vote_percent}%</color>)</size><br>To vote use <color=#90EE90>!y</color> or <color=#ff5252>!n</color><br>Time remaining <color=#ADD8E6>{time_remaining}</color></size></align>"
-- {vote_outcome} results of the vote
dlConfig.voteSuccess = "<color=#90EE90>Vote success!</color>"
dlConfig.voteFailed = "<color=#ff5252>Vote failed!</color>"
dlConfig.votingEnded = "Voting has ended!<br>Switch to new playlist <color=#ADD8E6>{vote_reason}</color>?<br>{vote_outcome}<br>Votes <color=#90EE90>{votes_yes}</color> / <color=#ffae42>{votes_needed}</color> <size=0.6em>(<color=#ffae42>{vote_percent}%</color>)</size> - <color=#ff5252>{votes_no}</color>"

-- Dedicated Lobby module state
dlState.shutdownCode = string.format("%04d", RoomService.GenerateRandomNumber(1, 9999))
dlState.cooldown = 0
dlState.voteEnds = 0
dlState.inProgress = false
dlState.hasVoted = {}
dlState.votes = { yes = 0, no = 0 }
dlState.playlistIndex = 0
dlState.playlistName = nil

SettingsManager.Register("DedicatedLobby", dlConfig, {
	{ key = "playlistPercent", type = "int", label = "Vote percent needed", min = 1, max = 100 },
	{ key = "playlistCooldown", type = "int", label = "Vote cooldown (s)", min = 0 },
	{ key = "voteDuration", type = "int", label = "Vote duration (s)", min = 1 },
	{ key = "serverMessage", type = "bool", label = "Show vote in server message" },
	{ key = "votingMessage", type = "text", multiline = true, label = "Voting message", placeholders = {
		{ "{vote_reason}", "Playlist being voted on" },
		{ "{votes_yes}", "Number of yes votes" },
		{ "{votes_no}", "Number of no votes" },
		{ "{votes_needed}", "Yes votes needed to pass" },
		{ "{vote_percent}", "Percent of players needed" },
		{ "{time_remaining}", "Time left to vote" },
		{ "{playlist_index} {playlist_length} {author_time}", "Same as the Server Message" }
	} },
	{ key = "voteSuccess", type = "text", label = "Vote success" },
	{ key = "voteFailed", type = "text", label = "Vote failed" },
	{ key = "votingEnded", type = "text", multiline = true, label = "Voting ended", placeholders = {
		{ "{vote_outcome}", "Vote success or Vote failed text" },
		{ "{vote_reason} {votes_yes} {votes_no} {votes_needed} {vote_percent}", "Same as the voting message" }
	} }
})

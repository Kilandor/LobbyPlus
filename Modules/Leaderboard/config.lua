local lbConfig, lbState = ModuleManager.Register("Leaderboard", {
	label = "Leaderboard",
	description = "Colored usernames, medal times and position change arrows on the leaderboard",
	onDisable = function() Leaderboard_ClearOverrides() end
})

EventManager.Register("RoomService_OnPlayerSetTime", "Leaderboard_OnPlayerSetTime", "Leaderboard")
EventManager.Register("RoomService_OnLobbyTimer", "Leaderboard_OnLobbyTimer", "Leaderboard")
EventManager.Register("MultiplayerApi_OnPlayerLeft", "Leaderboard_OnPlayerLeft", "Leaderboard")
EventManager.Register("MultiplayerApi_OnPlayerJoined", "Leaderboard_OnPlayerJoined", "Leaderboard")
EventManager.Register("RacingApi_OnLevelLoaded", "Leaderboard_OnLevelLoaded", "Leaderboard")

-- Enable colored usernames on leaderboard
lbConfig.showUsername = true
-- Enable AT, Gold, Silver, Bronze, None colored times on leaderbaord
lbConfig.showMedals = true

-- Leaderboard module state
-- Reset fields in place (Leaderboard_ResetState), don't replace this table
lbState.playerPositions = {}
lbState.playerTimes = {}
lbState.playerInfo = {}
lbState.resetTimers = {}
lbState.overridesDisabled = false

SettingsManager.Register("Leaderboard", lbConfig, {
	{ key = "showUsername", type = "bool", label = "Colored usernames", onChange = function() Leaderboard_RefreshAll() end },
	{ key = "showMedals", type = "bool", label = "Medal times", onChange = function() Leaderboard_RefreshAll() end }
})

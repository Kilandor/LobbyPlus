EventManager.Register("RoomService_OnPlayerSetTime", "Leaderboard_OnPlayerSetTime")
EventManager.Register("RoomService_OnLobbyTimer", "Leaderboard_OnLobbyTimer")
EventManager.Register("RacingApi_OnLevelLoaded", "Leaderboard_OnLevelLoaded")

config.modules.Leaderboard = {}

-- Enable colored usernames on leaderboard
config.modules.Leaderboard.showUsername = true
-- Enable AT, Gold, Silver, Bronze, None colored times on leaderbaord
config.modules.Leaderboard.showMedals = true

-- Leaderboard module state
-- Reset fields in place (Leaderboard_ResetState), don't replace this table
global.modules.Leaderboard = {
	playerPositions = {},
	playerTimes = {},
	playerInfo = {},
	resetTimers = {},
	overridesDisabled = false
}

EventManager.Register("RoomService_OnPlayerSetTime", "Leaderboard_OnPlayerSetTime")
EventManager.Register("RoomService_OnLobbyTimer", "Leaderboard_OnLobbyTimer")

-- Leaderboard module state, added to global scope
global.playerPositions = {}
global.playerTimes = {}
global.playerInfo = {}
global.lastImprovement = nil
global.leaderboardResetTimers = {}
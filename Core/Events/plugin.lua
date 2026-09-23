----------------------------------------
-- Called when script is loaded/reloaded
function OnLoad()
	
	-- RoomService Events
	Zua.ListenTo("RoomService_OnLobbyTimer")
	Zua.ListenTo("RoomService_LeaderboardLogging") -- Required by RoomService to track leaderboard changes, no Lua callback
	Zua.ListenTo("RoomService_OnPlayerSetTime")
	
	-- SDK Events
	Zua.ListenTo("ChatApi_OnChatMessageReceived")
	Zua.ListenTo("MultiplayerApi_OnPlayerJoined")
	
	Zua.ListenTo("RacingApi_OnRoundEnded")
	Zua.ListenTo("RacingApi_OnLevelLoaded")
	
	-- Clear the logger on start.
	RoomService.ClearLogger()
	
	updateLevelInfo()
	
	-- Apply settings of every enabled module (lobby name, voteskip, server message, ...)
	ModuleManager.Startup()
	
	-- Show a local message to indicate we loaded succesfully.
	sendLocalMessage(config.messages.load, "green")
end

----------------------------------------
--Called when we unload the script
function OnUnload()
	-- Let every enabled module reset what it changed (voteskip, points, server message, lobby name, ...)
	ModuleManager.Shutdown()
	
	--Show a local message to indicate we unloaded succesfully.
	sendLocalMessage(config.messages.unload, "red")
end

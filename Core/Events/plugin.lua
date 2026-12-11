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
	Zua.ListenTo("MultiplayerApi_OnPlayerLeft")
	
	Zua.ListenTo("RacingApi_OnRoundEnded")
	Zua.ListenTo("RacingApi_OnLevelLoaded")
	
	-- Config window
	if SOAP then
		Zua.ListenTo("SOAP_OnEvent")
	end
	
	-- Clear the logger on start.
	RoomService.ClearLogger()
	
	updateLevelInfo()
	
	-- Saved settings replace the config file defaults
	Settings_Load()
	
	-- An empty admin list gets the SteamID of the player running the script
	Admins_FillEmpty()
	
	-- Apply settings of every enabled module (lobby name, voteskip, server message, ...)
	ModuleManager.Startup()
	
	-- Create the config window (starts closed, opened with !lpconfig)
	ConfigWindow_Load()
	
	-- Show a local message to indicate we loaded succesfully.
	sendLocalMessage("Loaded Script", "green")
end

----------------------------------------
--Called when we unload the script
function OnUnload()
	-- Apply text edits still waiting for the next tick, without rebuilding the window
	ConfigWindow.reopen = false
	ConfigWindow_FlushPending()
	ConfigWindow.reopen = false
	-- Catches changes made by commands that write config directly
	Settings_Save()
	
	-- Let every enabled module reset what it changed (voteskip, points, server message, lobby name, ...)
	ModuleManager.Shutdown()
	
	-- SOAP rejects a duplicate window id, so it has to go before a reload
	ConfigWindow_Remove()
	
	--Show a local message to indicate we unloaded succesfully.
	sendLocalMessage("Unloaded Script", "red")
end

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
	
	-- Set Lobby Properties.
	setLobbyName(config.lobby.currentName, config.lobby.showTrack)
	--RoomService.SetRoundLength(roundLength)
	
	-- Set Championship properties.
	RoomService.SetPointsDistribution(config.championship.pointsDistribution, config.championship.pointsBaseline, config.championship.dnfPoints)
	
	-- Clear the logger on start.
	RoomService.ClearLogger()
	
	--Reset the round counter on load.
	global.roundCounter = 0
	
	-- Gets the AT time for current track
	if config.level.authorTime == 0 then
		config.level.authorTime = math.ceil(config.level.current.TimeAuthor)
	end
	
	-- Sets server message
	if config.messages.enabled.server then
		setServerMessage(config.messages.server, 0)
	end
	
	-- Sets Voteskip
	RoomService.SetVoteskip(config.lobby.voteSkip)
	if config.lobby.voteSkip then
		RoomService.SetVoteskipPercentage(config.lobby.voteSkipPercent)
	end
	
	-- Show a local message to indicate we loaded succesfully.
	sendLocalMessage(config.messages.load, "green")
end

----------------------------------------
--Called when we unload the script
function OnUnload()
	--Reset some values back to normal if needed, like leaderboard sorting, points, voteskip etc.
	RoomService.SetSmallLeaderboardSortingMethod(false)
	RoomService.SetVoteskip(false)
	RoomService.ResetPointsDistribution()
	RoomService.RemoveServerMessage()
	
	if config.lobby.unloadName then
		setLobbyName(config.lobby.unloadName, false)
	end
	
	--Show a local message to indicate we unloaded succesfully.
	sendLocalMessage(config.messages.unload, "red")
end

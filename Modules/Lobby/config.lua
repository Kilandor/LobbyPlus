local lobbyConfig, lobbyState = ModuleManager.Register("Lobby", {
	label = "Lobby",
	description = "Lobby name, voteskip, championship points and round timer",
	onEnable = function() Lobby_Apply() end,
	onDisable = function() Lobby_Reset() end
})

EventManager.Register("RacingApi_OnLevelLoaded", "Lobby_OnLevelLoaded", "Lobby")

--[[ Message array formatting

Example Just one static message
    lobbyConfig.names = { "Streaming!" }

Example Multiple Messages
    lobbyConfig.names = {
        "Cozy Kart Cruise",
        "Chillax Racers",
        "Smooth Glide Squad",
        "Laid-Back Laps",
        "Cruisin’ & Snoozin’",
        "Breezy Speedsters",
        "Relax & Roll",
        "Mellow Motion",
        "Zen Drift Club",
        "Easy Breezy Racing"
    }

Each new message ends with a comma at the end
except for the very last item in the list

]]--

-- List of lobby names, one is picked at random on load
lobbyConfig.names = { "Stream Engaged!" }
-- Sets the name to use when you unload the script, like before you leave
-- Set value to empty "" or nil to leave disable
lobbyConfig.unloadName = "Cozy Kart Cruise"
-- Adds the track name to the lobby name
lobbyConfig.showTrack = true

-- Enables voteskip
lobbyConfig.voteSkip = true
-- Voteskip percentage
lobbyConfig.voteSkipPercent = 60

----------------------------------------
-- Championship properties
-- Points can be negative to subtract
-- How many points are awarded from first to X place based on number of entries
-- Last item should be higher than baseline
lobbyConfig.pointsDistribution = { 32, 28, 24, 20, 16, 12, 8, 4 }
-- Lowest amount of points earned for finishing
lobbyConfig.pointsBaseline = 2
-- Points given when not finishing
lobbyConfig.dnfPoints = 0

----------------------------------------
-- Round Timers
-- Use the dynamic round length based on the tracks AT
lobbyConfig.dynamicTime = true
-- Sets the time of a round if not using dynamicTime, in seconds
lobbyConfig.staticTime = 300
-- How much to multiple the AT by which roughly gives X attempts to complete
lobbyConfig.multi = 8
-- Minimum time a track to be, in seconds
lobbyConfig.minTime = 240
-- Maximum time a track to be, in seconds
lobbyConfig.maxTime = 480

-- Lobby module state
-- Name currently in use (changed with !setlobby)
lobbyState.currentName = lobbyConfig.names[RoomService.GenerateRandomNumber(1, #lobbyConfig.names)]

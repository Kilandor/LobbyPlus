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
-- Sets the name to use when you unload the script, like before you leave
-- Set value to empty "" or nil to leave disable
lobbyConfig.unloadName = ""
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
-- Picked when the module applies, after saved settings have loaded
lobbyState.currentName = nil

local function ifEnabled(fn)
	return function()
		if ModuleManager.IsEnabled("Lobby") then fn() end
	end
end
local applyPoints = ifEnabled(function()
	RoomService.SetPointsDistribution(lobbyConfig.pointsDistribution, lobbyConfig.pointsBaseline, lobbyConfig.dnfPoints)
end)
local applyName = ifEnabled(function() Lobby_SetName(lobbyState.currentName, lobbyConfig.showTrack) end)
-- New list: keep the current name if it is still in it, otherwise pick again
local applyNames = ifEnabled(function()
	for _, name in ipairs(lobbyConfig.names) do
		if name == lobbyState.currentName then return end
	end
	Lobby_SetName(Lobby_PickName(), lobbyConfig.showTrack)
end)
local applyVoteskip = ifEnabled(function() Lobby_ApplyVoteskip() end)

SettingsManager.Register("Lobby", lobbyConfig, {
	{ key = "names", section = "Name", type = "list", label = "Lobby names", help = "One is picked at random on load", onChange = applyNames },
	{ key = "showTrack", type = "bool", label = "Show track in name", onChange = applyName },
	{ key = "unloadName", type = "text", label = "Unload name", help = "Lobby name set when the script unloads, empty to leave it" },
	{ key = "voteSkip", section = "Voteskip", type = "bool", label = "Voteskip", onChange = applyVoteskip },
	{ key = "voteSkipPercent", type = "int", label = "Voteskip percent", min = 1, max = 100, onChange = applyVoteskip },
	{ key = "pointsDistribution", section = "Championship", type = "list", itemType = "int", label = "Points distribution", help = "Points from first place down, numbers", onChange = applyPoints },
	{ key = "pointsBaseline", type = "int", label = "Points baseline", help = "Lowest points for finishing", onChange = applyPoints },
	{ key = "dnfPoints", type = "int", label = "DNF points", onChange = applyPoints },
	{ key = "dynamicTime", section = "Round timer", type = "bool", label = "Dynamic round time", help = "Round length from the AT, applies next level" },
	{ key = "staticTime", type = "int", label = "Static round time (s)", min = 1 },
	{ key = "multi", type = "number", label = "AT multiplier", min = 1, max = 20 },
	{ key = "minTime", type = "int", label = "Minimum round time (s)", min = 1 },
	{ key = "maxTime", type = "int", label = "Maximum round time (s)", min = 1 }
})

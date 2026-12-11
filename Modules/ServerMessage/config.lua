local smConfig, smState = ModuleManager.Register("ServerMessage", {
	label = "Server Message",
	description = "Message shown at the top of the screen in the lobby, with optional rotating tips",
	onEnable = function() ServerMessage_Refresh() end,
	onDisable = function() RoomService.RemoveServerMessage() end
})

EventManager.Register("RoomService_OnLobbyTimer", "ServerMessage_OnLobbyTimer", "ServerMessage")
-- Round end and level load track the pause even while the module is off,
-- so turning it back on mid level doesn't leave tips frozen until the next level
EventManager.Register("RacingApi_OnRoundEnded", "ServerMessage_OnRoundEnded")
EventManager.Register("RacingApi_OnLevelLoaded", "ServerMessage_OnLevelLoaded")

-- {playlist_index} current playlist index
-- {playlist_length} number of items in the playlist
-- {author_time}
-- {tip}
-- {tip_timer}
-- {stream} {links} {collabs} from the Streamer module

smConfig.message = "<align=left><size=125%><b>Welcome to the lobby!</b></size><br>\n<color=#d400b4>Author time</color>: {author_time}<br>"

-- Updates the server message every second, only needed for {tip_timer}
-- Tips rotate either way
smConfig.updateOnTimer = false

----------------------------------------
-- Tips, shown with {tip} in the message
smConfig.showTips = false
-- How long till we rotate the tips, in seconds
smConfig.tipDuration = 25
-- Message array of tips to use
smConfig.tips = {}

-- Server Message module state
-- Server message can error if changed during round end, so updates pause until the next level
smState.paused = false
smState.tipIndex = 1
-- Set by other modules (e.g. voting) to temporarily replace the message: { message = "...", params = {} }
smState.override = nil

local refresh = function() ServerMessage_Refresh() end
SettingsManager.Register("ServerMessage", smConfig, {
	{ key = "message", type = "text", multiline = true, height = 160, label = "Message", onChange = refresh, preview = function()
		sendLocalMessage(formatServerMessage(smConfig.message, { tip = smConfig.tips[1] or "", tip_timer = 0 }))
	end, placeholders = {
		{ "{playlist_index}", "Position of the current level in the playlist" },
		{ "{playlist_length}", "Number of levels in the playlist" },
		{ "{author_time}", "Author time of the current level" },
		{ "{tip}", "Current tip from the Tips list" },
		{ "{tip_timer}", "Seconds the current tip has been shown" },
		{ "{stream}", "Primary stream link (Streamer module)" },
		{ "{links}", "Extra stream links, after the separator (Streamer module)" },
		{ "{collabs}", "Collab line, e.g. Collab with: A, B (Streamer module)" }
	} },
	{ key = "updateOnTimer", type = "bool", label = "Update every second", help = "Only needed for {tip_timer}" },
	{ key = "showTips", section = "Tips", type = "bool", label = "Show tips", onChange = refresh },
	{ key = "tipDuration", type = "int", label = "Tip duration (s)", min = 1 },
	{ key = "tips", type = "list", label = "Tips", height = 330 }
})

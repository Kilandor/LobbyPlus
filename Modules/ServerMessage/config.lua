local smConfig, smState = ModuleManager.Register("ServerMessage", {
	label = "Server Message",
	description = "Message shown at the top of the screen in the lobby, with optional rotating tips",
	onEnable = function() ServerMessage_Refresh() end,
	onDisable = function() RoomService.RemoveServerMessage() end
})

EventManager.Register("RoomService_OnLobbyTimer", "ServerMessage_OnLobbyTimer", "ServerMessage")
EventManager.Register("RacingApi_OnRoundEnded", "ServerMessage_OnRoundEnded", "ServerMessage")
EventManager.Register("RacingApi_OnLevelLoaded", "ServerMessage_OnLevelLoaded", "ServerMessage")

-- {playlist_index} current playlist index
-- {playlist_length} number of items in the playlist
-- {author_time}
-- {tip}
-- {tip_timer}

--smConfig.message = "<color=#a8e0f0>Track: {playlist_index}/{playlist_length}</color>"
--smConfig.message = "<size=15em><color=red>Test Lobby may close at any time</color></size>"
smConfig.message = "<align=left><size=200%><voffset=-1em>" .. "<nobr><b>Streaming on <color=#9146FF>twitch.tv/kilandor</color></b></nobr><margin-right=50%><br></voffset>" .. "<size=125%><color=#d400b4>Authortime</color>: {author_time}<br></size>"

-- Updates the server message every second, only needed for {tip_timer}
-- Tips rotate either way
smConfig.updateOnTimer = false

----------------------------------------
-- Tips, shown with {tip} in the message
smConfig.showTips = true
-- How long till we rotate the tips, in seconds
smConfig.tipDuration = 25
-- Message array of tips to use
smConfig.tips = {
	"Wanna express yourself more in chat? Try use emotes like :Yannicsmile: " .. "-> Written like <color=#00FFFF>:emotename:</color> (Try to replace <color=#00FFFF>emotename</color> with the word <color=#00FFFF>smile</color>)<br><br>",
	"Did you know you can change your <color=#00FFFF>Chat Color</color> in " .. "<color=#FFFF00>Settings > Online</color>? (Takes effect on rejoin or next map)<br><br><br>",
	"<color=#FFFF00>Braking</color> in the air <b>only</b> stops your rotation " .. "(not if you have a glider).<br><br><br><br>",
	"<color=#FFFF00>Arms Up</color> is meant for <color=#FFAA00>Air Control</color> only! " .. "It straightens out your Zeepkist mid-air and increases airtime, but " .. "<color=#FF0000>slows you down</color> if used all the time!<br><br><br>",
	"Seeing <color=#FFFFFF>smoke</color> from your tires? You're <color=#FF0000>oversteering</color>! " .. "It costs traction and speed! Tap steer or set steering limits in " .. "<color=#FFFF00>Settings > Input Bindings</color>.<br><br><br>",
	"Only <color=#FF66FF>14%</color> can read :Yannicsmile:<br><br><br><br>",
	"Move freely in <color=#00FFFF>Photomode</color>! Press <color=#FFFF00>ESC</color> " .. "and go to <color=#FFFF00>Photomode</color>. Use keys 1-7 (not numpad) to switch cameras. " .. "Press <color=#FFAA00>N/M</color> to view different players!<br><br><br>",
	"Press <color=#FFFF00>F1</color> for useful commands! (Most are <color=#FF0000>host-only</color>)<br><br><br><br>", "<color=#FFFF00>Braking</color> only blocks your rear wheels.<br><br><br><br>", "<color=#FFFF00>\"o7\"</color> is a salute emote and is mostly used for saying \"Good Bye!\" " .. "while<br><color=#FFFF00>\"o/\"</color> represents a waving person that is usually used for \"Hello!\"<br><br><br>",
	"Ask <color=#FFDD00>Coin?</color> in chat and see if it’s <color=#AAFFAA>Heads</color> " .. "or <color=#FFAAAA>Tails</color>!<br><br><br><br>",
	"Typing <color=#ffff00>!reset</color> removes your time from the leaderboard.<br><br><br><br>",
	"See colors behind your times? Those are the medal colors! purple for <color=#d400b4>Authortime</color> " .. "followed by <color=#ffcc00>gold</color>/<color=#cecdd5>silver</color>/<color=#e3974b>bronze</color><br><br><br>",
	"<color=#FFFF00>Braking</color> also stops your rotation on <color=#ff00ff>soap</color> " .. "and gives you a small boost!<br><br><br><br>", "If you see <color=#00aca5>Not That Guy</color> you gotta immediately make them host :smile:<br><br><br><br>",
	"Did you know that <color=#ff00ff>schmxrg</color> likes skateboards a lot?<br><br><br><br>",
	"<color=#f0a365>Freckles</color> is the name of <color=#ffcc00>R0nanCs'</color> pet lizard. He rules the world<br><br><br><br>",
	"Did you know that you can change your camera? On keyboard it's bound on <color=#ff0000>C</color> as a default. You need to rebind it for controller. Just have a look in <color=#FFFF00>Settings > Input Bindings</color> <br><br><br>"
}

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
		{ "{tip_timer}", "Seconds the current tip has been shown" }
	} },
	{ key = "updateOnTimer", type = "bool", label = "Update every second", help = "Only needed for {tip_timer}" },
	{ key = "showTips", section = "Tips", type = "bool", label = "Show tips", onChange = refresh },
	{ key = "tipDuration", type = "int", label = "Tip duration (s)", min = 1 },
	{ key = "tips", type = "list", label = "Tips", height = 330 }
})

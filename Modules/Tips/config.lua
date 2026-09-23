local tipsConfig, tipsState = ModuleManager.Register("Tips", {
	label = "Tips",
	description = "Rotating tips shown in the server message"
})

EventManager.Register("RoomService_OnLobbyTimer", "Tips_OnLobbyTimer", "Tips")
EventManager.Register("RacingApi_OnRoundEnded", "Tips_OnRoundEnded", "Tips")
EventManager.Register("RacingApi_OnLevelLoaded", "Tips_OnLevelLoaded", "Tips")

-- Tips module state
-- Server message can error if changed during round end, so tips pause until the next level
tipsState.paused = false
tipsState.index = 1

-- How long till we rotate the tips, in seconds
tipsConfig.duration = 25

-- Message array of tips to use
tipsConfig.messages = {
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

-- Provide the first tip until the timer starts updating it
global.serverMessageParams.tip = tipsConfig.messages[1]
global.serverMessageParams.tip_timer = 0

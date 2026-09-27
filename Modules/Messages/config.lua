local msgConfig, msgState = ModuleManager.Register("Messages", {
	label = "Messages",
	description = "Chat notifications: welcome, round end, warnings and reminders. Each can be turned off on its own"
})

EventManager.Register("MultiplayerApi_OnPlayerJoined", "Messages_OnPlayerJoined", "Messages")
EventManager.Register("RacingApi_OnRoundEnded", "Messages_OnRoundEnded", "Messages")
EventManager.Register("RoomService_OnLobbyTimer", "Messages_OnLobbyTimer", "Messages")
EventManager.Register("RacingApi_OnLevelLoaded", "Messages_OnLevelLoaded", "Messages")

-- Each message has
--   enabled  turn this message on/off
--   color    Color Hex Format Including #
--   messages list, one is picked at random

----------------------------------------
-- Private message sent when a player joins
-- %1 is replaced with the username
msgConfig.welcome = {
	enabled = true,
	color = "#f0a8a8",
	-- Color to highlight username in the message
	userColor = "#d4c5ef",
	messages = {
		"Welcome, human %1! Ready to assist!",
		"Greetings, %1! At your service!",
		"Hello, traveler %1! Welcome you aboard!",
		"Welcome, %1! Circuits are warmed up!",
		"Greetings, commander %1! Here to help!",
		"Welcome to the future, %1! At your command!",
		"Hello, user, %1! By your command!",
		"Hello, %1! System is fully online and ready!",
		"Welcome, %1! Fully charged and awaiting orders!",
		"Greetings, %1! Initilization completed!"
	}
}

----------------------------------------
-- Message sent when the round ends
msgConfig.roundEnd = {
	enabled = false,
	color = "#f0a8a8",
	messages = {
		"Game Over! Circuits Failed!",
		"System Failure: Time’s Out!",
		"Time’s Up!!",
		"Final Tick! Shutdown Complete!",
		"POP!",
		"Round Over! Lights Dimmed!",
		"Round Ends !",
		"Time Expired! Clearing Cache!",
		"End of Round! Powering Down!",
		"Energy Depleted."
	}
}

----------------------------------------
-- Message sent near the end of the round as a warning
msgConfig.roundEndWarning = {
	enabled = false,
	color = "#f0eba8",
	-- At what time remaining to show the end warning, in seconds
	time = 30,
	-- Use AT time for end warning instead of flat timer
	useAT = true,
	messages = {
		"Warning! 30 Seconds left!",
		"Losing Power: 30 Seconds remain!",
		"<i>ZORP-BLEEP!</i> 30 Seconds!",
		"Low Battery: 30 Seconds remain!",
		"<i>BZZZT!</i> 30 Seconds to finish!",
		"Power Drain Detected! 30 Seconds!",
		"Final Countdown! 30 Seconds!",
		"Warning! Self Destruct in 30 Seconds!",
		"Power Dwindling – 30 Seconds!",
		"<i>KRRR-TICK!</i> 30 Seconds!"
	}
}

----------------------------------------
-- Message sent when its the last chance to reset based on AT
msgConfig.reset = {
	enabled = true,
	color = "#f0a8a8",
	-- Amount of extra time to add on AT, in seconds
	-- this allows people ot see the message and have time to reset
	extraTime = 10,
	messages = {
		"Last reboot chance.",
		"Final reset opportunity detected.",
		"Reset now or face the unknown!",
		"This is your last shot to recalibrate.",
		"Warning: Last chance to realign circuits.",
		"Initiate reset protocol or proceed to maximum efficiency.",
		"Final warning: Reset now or take your chances. ",
		"This is your final opportunity to optimize systems.",
		"Last call for a system refresh!",
		"Final reset phase approaching critical!"
	}
}

----------------------------------------
-- Reminder sent every few rounds
msgConfig.reminder = {
	enabled = false,
	color = "#00bfff",
	-- How many rounds between reminder messages
	every = 4,
	-- Overrides the normal hostname, set to nil to use the normal one
	hostname = "<color=#51A9BB>H</color><color=#47A4C3>2</color><color=#3C9FCB>0</color><color=#319AD3>B</color><color=#2695DB>o</color><color=#2196F3>t</color>",
	messages = {
		"H2O levels low. Refill your fluid tank.",
		"Initiating hydration protocol. Drink depleted: 0ml.",
		"Warning: Coolant reserves critical.",
		"Internal cooling system overheating. Apply water.",
		"System recommends: 1 unit of water.",
		"Moisture required. Sip to stabilize.",
		"failed... Try drinking real water.",
		"This unit detects dryness. Water your human form.",
		"Vital fluids low. Refill with H₂O immediately.",
		"Internal sensors detect dehydration. Engage drinking subroutine."
	}
}

----------------------------------------
-- Stream reminder sent every few rounds
-- Hostname examples
-- Twitch <color=#9146FF>T</color><color=#8A44F3>w</color><color=#8343E7>i</color><color=#7C42DB>t</color><color=#7541CF>c</color><color=#6E40C3>h</color>
-- Youtube <color=#FF0000>Y</color><color=#F12911>o</color><color=#E35222>u</color><color=#D57B33>T</color><color=#C7A444>u</color><color=#C4302B>b</color><color=#C4302B>e</color>
-- Stream <color=#FFA500>S</color><color=#FF9B1C>t</color><color=#FF902F>r</color><color=#FF853F>e</color><color=#FF793F>a</color><color=#FF6A00>m</color>
msgConfig.streamReminder = {
	enabled = true,
	color = "#FF6A00",
	-- How many rounds between stream reminder messages
	every = 2,
	hostname = "<color=#FFA500>S</color><color=#FF9B1C>t</color><color=#FF902F>r</color><color=#FF853F>e</color><color=#FF793F>a</color><color=#FF6A00>m</color>",
	messages = {
		"Engaging stream protocol initiated... Connect to the source at <color=#9146FF>twitch.tv/kilandor</color>",
		"Your favorite robot-approved stream is online. Access point: <color=#9146FF>twitch.tv/kilandor</color>",
		"Power surge detected... Must be Kilandor going live at <color=#9146FF>twitch.tv/kilandor</color>",
		"Audio interface engaged. Your stream operator: Kilandor — now live! <color=#9146FF>twitch.tv/kilandor</color>",
		"Recalibrating boredom... Solution: <color=#9146FF>twitch.tv/kilandor</color>"
	}
}

-- Messages module state
msgState.roundCounter = 0

local settings = {}
-- Preview in local chat, %1 is filled with a sample username
local function preview(key)
	return function()
		local entry = msgConfig[key]
		local message = Messages_Pick(entry)
		if entry.userColor then
			message = formatByIndex(message, "<color=" .. entry.userColor .. "><b><i>Player</i></b></color>")
		end
		sendLocalMessage(message, entry.color, entry.hostname)
	end
end
local function describe(key, label, extra, placeholders)
	table.insert(settings, { key = key .. ".enabled", type = "bool", label = "Enabled", section = label })
	table.insert(settings, { key = key .. ".color", type = "color", label = "Color" })
	for _, s in ipairs(extra or {}) do
		s.key = key .. "." .. s.key
		table.insert(settings, s)
	end
	table.insert(settings, { key = key .. ".messages", type = "list", label = "Messages", help = "One is picked at random, add just one to always use it", placeholders = placeholders, preview = preview(key) })
end
describe("welcome", "Welcome", {
	{ key = "userColor", type = "color", label = "Username color" }
}, { { "%1", "Username of the player who joined" } })
describe("roundEnd", "Round end")
describe("roundEndWarning", "End warning", {
	{ key = "useAT", type = "bool", label = "Warn at AT time" },
	{ key = "time", type = "int", label = "Warning time (s)", min = 1 }
})
describe("reset", "Reset reminder", {
	{ key = "extraTime", type = "int", label = "Extra time after AT (s)", min = 0 }
})
describe("reminder", "Reminder", {
	{ key = "every", type = "int", label = "Every X rounds", min = 1 },
	{ key = "hostname", type = "text", label = "Host name" }
})
describe("streamReminder", "Stream reminder", {
	{ key = "every", type = "int", label = "Every X rounds", min = 1 },
	{ key = "hostname", type = "text", label = "Host name" }
})
SettingsManager.Register("Messages", msgConfig, settings)

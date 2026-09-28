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
		"Welcome, %1!",
		"Hello, %1, glad you're here!",
		"Hi %1, welcome to the lobby!",
		"Welcome aboard, %1!",
		"Good to see you, %1!",
		"Hey %1, have fun racing!",
		"Welcome, %1! Good luck out there!",
		"Hi %1! Enjoy the tracks!"
	}
}

----------------------------------------
-- Message sent when the round ends
msgConfig.roundEnd = {
	enabled = false,
	color = "#f0a8a8",
	messages = {
		"Round over!",
		"Time's up!",
		"That's the round!",
		"Round finished!",
		"The round has ended."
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
		"Round ending soon!",
		"Not much time left!",
		"Final stretch, finish up!",
		"Time is almost up!",
		"Last chance to set a time!"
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
		"Last chance to reset!",
		"Final chance to reset for a better time.",
		"Reset now if you want another run.",
		"This is your last chance to reset.",
		"Last call for a reset!"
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
	hostname = "<color=#00bfff>Reminder</color>",
	messages = {
		"Remember to drink some water.",
		"Take a moment to stretch.",
		"Stay hydrated!",
		"Don't forget to take a short break.",
		"Quick reminder: grab some water."
	}
}

----------------------------------------
-- Stream reminder sent every few rounds
-- Hostname examples
-- Twitch <color=#9146FF>T</color><color=#8A44F3>w</color><color=#8343E7>i</color><color=#7C42DB>t</color><color=#7541CF>c</color><color=#6E40C3>h</color>
-- Youtube <color=#FF0000>Y</color><color=#F12911>o</color><color=#E35222>u</color><color=#D57B33>T</color><color=#C7A444>u</color><color=#C4302B>b</color><color=#C4302B>e</color>
-- Stream <color=#FFA500>S</color><color=#FF9B1C>t</color><color=#FF902F>r</color><color=#FF853F>e</color><color=#FF793F>a</color><color=#FF6A00>m</color>
msgConfig.streamReminder = {
	enabled = false,
	color = "#FF6A00",
	-- How many rounds between stream reminder messages
	every = 2,
	hostname = "<color=#FFA500>S</color><color=#FF9B1C>t</color><color=#FF902F>r</color><color=#FF853F>e</color><color=#FF793F>a</color><color=#FF6A00>m</color>",
	messages = {
		"Catch the stream at your-link-here",
		"Watch live at your-link-here",
		"The stream is live at your-link-here"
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

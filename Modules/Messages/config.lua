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
--   color    hex color, e.g. #f0a8a8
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
		"Welcome, %1"
	}
}

----------------------------------------
-- Message sent when the round ends
msgConfig.roundEnd = {
	enabled = false,
	color = "#f0a8a8",
	messages = {
		"Time’s Up!"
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
		"Times almost up!"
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
		"Last chance to Reset!"
	}
}

----------------------------------------
-- Reminder sent every few rounds
msgConfig.reminder = {
	enabled = false,
	color = "#00bfff",
	-- How many rounds between reminder messages
	every = 4,
	-- Host name used for this message instead of the normal one
	hostname = "<color=#009eff>H</color><color=#29bdfd>2</color><color=#51dbfb>0</color>",
	messages = {
		"Don't forget to hydrate"
	}
}

----------------------------------------
-- Stream reminder sent every few rounds
msgConfig.streamReminder = {
	enabled = false,
	color = "#FF6A00",
	-- How many rounds between stream reminder messages
	every = 2,
	hostname = "<color=#ffb300>S</color><color=#fea608>t</color><color=#fc9810>r</color><color=#fb8b19>e</color><color=#f97d21>a</color><color=#f87029>m</color>",
	messages = {
		"Live at {stream}"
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
		if not message then
			sendLocalMessage("No messages in the list", "red")
			return
		end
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
local streamPlaceholders = {
	{ "{stream}", "Primary stream link (Streamer module)" },
	{ "{links}", "Extra stream links, after the separator (Streamer module)" },
	{ "{collabs}", "Collab line, e.g. Collab with: A, B (Streamer module)" }
}
describe("reminder", "Reminder", {
	{ key = "every", type = "int", label = "Every X rounds", min = 3, help = "Sent on round 2, then every X rounds. The stream reminder is skipped on those rounds" },
	{ key = "hostname", type = "text", label = "Host name" }
}, streamPlaceholders)
describe("streamReminder", "Stream reminder", {
	{ key = "every", type = "int", label = "Every X rounds", min = 1 },
	{ key = "hostname", type = "text", label = "Host name" }
}, streamPlaceholders)
SettingsManager.Register("Messages", msgConfig, settings)

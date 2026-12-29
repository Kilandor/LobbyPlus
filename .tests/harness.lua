-- Loads the compiled LobbyPlus build with stubbed game APIs and runs basic checks.
-- Usage (from the project root, after compile.ps1):
--   .tools\lua52\lua52.exe .tests\harness.lua .build\LobbyPlus.lua
-- Game APIs (RoomService, ChatApi, ...) are stubs, so this checks script logic, not game behaviour.
local calls = {}
local function stubApi(name)
	return setmetatable({}, { __index = function(_, key)
		return function(...)
			table.insert(calls, name .. "." .. key)
			if key == "GenerateRandomNumber" then return 1 end
			if key == "CurrentLevel" then return { Name = "Test", TimeAuthor = 30, TimeGold = 40, TimeSilver = 50, TimeBronze = 60 } end
			if key == "GetLeaderboard" then return {} end
			if key == "GetPlaylistIndex" or key == "GetPlaylistLength" or key == "GetPlayerCount" then return 0 end
			if key == "SecondsToTime" then return "0:00" end
			return nil
		end
	end })
end
local logs = {}
Zua = { LogInfo = function(m) end, LogWarning = function(m) table.insert(logs, "WARN " .. m) end,
        LogError = function(m) table.insert(logs, "ERR " .. m) end, ListenTo = function() end }
-- SOAP stub keeps loaded windows and rejects duplicate ids like the real one
local soapWindows, soapOpen, soapSet = {}, {}, {}
SOAP = {
	LoadWindow = function(w) assert(not soapWindows[w.id], "duplicate window " .. w.id); soapWindows[w.id] = w end,
	Remove = function(id) soapWindows[id] = nil end,
	Open = function(id) soapOpen[id] = true end, Close = function() end, Toggle = function() end,
	Set = function(win, id, v) soapSet[id] = v end
}
RoomService = stubApi("RoomService"); ChatApi = stubApi("ChatApi"); LevelApi = stubApi("LevelApi")
-- In-memory RoomService storage, copies like a JSON round trip would
local storage = {}
local function deepCopy(v)
	if type(v) ~= "table" then return v end
	local c = {}
	for k, x in pairs(v) do c[k] = deepCopy(x) end
	return c
end
RoomService.SaveData = function(name, data) storage[name] = deepCopy(data); return true end
RoomService.LoadData = function(name) return deepCopy(storage[name]) end

dofile(arg[1])

local failures = 0
local function check(label, cond)
	print((cond and "PASS " or "FAIL ") .. label)
	if not cond then failures = failures + 1 end
end

-- Game lifecycle entry points run without errors
check("OnLoad runs", (pcall(OnLoad)))
check("level load runs", (pcall(RacingApi_OnLevelLoaded)))
check("lobby timer tick runs", (pcall(RoomService_OnLobbyTimer, 100)))
check("round end runs", (pcall(RacingApi_OnRoundEnded)))
check("player join runs", (pcall(MultiplayerApi_OnPlayerJoined, { SteamID = "1", GetTaggedUsername = function() return "u" end })))
local lbReset
RoomService.SetPlayerLeaderboardOverrides = function(id, t) if t == "" then lbReset = id end end
check("player left resets leaderboard", (pcall(MultiplayerApi_OnPlayerLeft, { SteamID = "7" })) and lbReset == "7")
-- Rejoin: a leftover override is reset, nothing is sent when there is none
lbReset = nil
RoomService.GetLeaderboardOverride = function(id) return { SteamID = id, overrideTimeText = "0:30", overrideNameText = "", overridePositionText = "" } end
check("rejoin resets leftover leaderboard time", (pcall(MultiplayerApi_OnPlayerJoined, { SteamID = "7", GetTaggedUsername = function() return "u" end })) and lbReset == "7")
lbReset = nil
RoomService.GetLeaderboardOverride = function() return { SteamID = "0", overrideTimeText = "", overrideNameText = "", overridePositionText = "" } end
check("join without override sends no reset", (pcall(MultiplayerApi_OnPlayerJoined, { SteamID = "7", GetTaggedUsername = function() return "u" end })) and lbReset == nil)
check("no errors logged by lifecycle", #logs == 0)

-- Registration
check("Leaderboard registered", ModuleManager.Get("Leaderboard") ~= nil)
check("all modules registered", #ModuleManager.Order == 6 and ModuleManager.Get("ServerMessage") and ModuleManager.Get("Lobby") and ModuleManager.Get("Messages") and ModuleManager.Get("Streamer"))
check("config table shared", config.modules.Leaderboard.showMedals == true)
check("enabled by default", ModuleManager.IsEnabled("Leaderboard") and config.modules.Leaderboard.enabled == true)
check("unknown/core counts as enabled", ModuleManager.IsEnabled(nil) and ModuleManager.IsEnabled("Nope"))

-- Event gating: wrap handlers to count calls
local hits = { lb = 0, tips = 0 }
local lbOrig, tipsOrig = Leaderboard_OnLevelLoaded, Messages_OnLevelLoaded
Leaderboard_OnLevelLoaded = function() hits.lb = hits.lb + 1; lbOrig() end
Messages_OnLevelLoaded = function() hits.tips = hits.tips + 1; tipsOrig() end

EventManager.Invoke("RacingApi_OnLevelLoaded")
check("both listeners run when enabled", hits.lb == 1 and hits.tips == 1)

ModuleManager.SetEnabled("Messages", false)
EventManager.Invoke("RacingApi_OnLevelLoaded")
check("disabled module skipped", hits.lb == 2 and hits.tips == 1)

ModuleManager.SetEnabled("Messages", true)
EventManager.Invoke("RacingApi_OnLevelLoaded")
check("re-enabled module runs again", hits.lb == 3 and hits.tips == 2)

-- onEnable / onDisable callbacks
local toggled = {}
ModuleManager.Register("TestMod", { onEnable = function() table.insert(toggled, "on") end, onDisable = function() table.insert(toggled, "off") end })
ModuleManager.SetEnabled("TestMod", false)
ModuleManager.SetEnabled("TestMod", false) -- no change, no callback
ModuleManager.SetEnabled("TestMod", true)
check("onDisable/onEnable fire once each", #toggled == 2 and toggled[1] == "off" and toggled[2] == "on")

-- Command gating by module
local ran = 0
CommandManager.Register("!testcmd", function() ran = ran + 1 end, { module = "TestMod" })
CommandManager.Execute("!testcmd", "123", "user", "!testcmd", {})
check("module command runs when module enabled", ran == 1)
ModuleManager.SetEnabled("TestMod", false)
CommandManager.Execute("!testcmd", "123", "user", "!testcmd", {})
check("module command blocked when module disabled", ran == 1 and not commandEnabled("!testcmd"))
check("disabled module command hidden from list", not listCommands("123"):find("!testcmd", 1, true))

-- Existing commands unaffected
check("core command still enabled", commandEnabled("!coin"))

-- Capture the server message for the checks below
local serverMsg
RoomService.SetServerMessage = function(m) serverMsg = m end

-- !setserver can turn the module back on
config.adminList = { "1" }
CommandManager.Execute("!setserver", "1", "u", "!setserver false", { "false" })
check("setserver disables module", not ModuleManager.IsEnabled("ServerMessage"))
CommandManager.Execute("!setserver", "1", "u", "!setserver true", { "true" })
check("setserver re-enables module", ModuleManager.IsEnabled("ServerMessage"))

-- Settings descriptions
check("settings groups registered", SettingsManager.Order[1] == "Core" and #SettingsManager.Order == 7)
check("nested get", SettingsManager.Get("Messages", "welcome.enabled") == true)
check("nested set", SettingsManager.Set("Messages", "reset.extraTime", "15") and config.modules.Messages.reset.extraTime == 15)
check("range rejected", not SettingsManager.Set("Lobby", "voteSkipPercent", 150) and config.modules.Lobby.voteSkipPercent == 60)
check("bad color rejected", not SettingsManager.Set("Messages", "welcome.color", "red"))
check("unknown setting rejected", not SettingsManager.Set("Lobby", "nope", 1))
local vsCalls = 0
RoomService.SetVoteskipPercentage = function() vsCalls = vsCalls + 1 end
SettingsManager.Set("Lobby", "voteSkipPercent", 70)
check("onChange applies setting", vsCalls == 1)

-- Config window
local win = soapWindows["lobbyplus.config"]
check("config window loaded on start", win ~= nil)
local ids, dupes, missing = {}, 0, 0
local function walk(list)
	for _, c in ipairs(list or {}) do
		if not c.id or not c.type then missing = missing + 1 end
		if c.id then if ids[c.id] then dupes = dupes + 1 end ids[c.id] = c end
		walk(c.children)
		for _, t in ipairs(c.tabs or {}) do walk(t.children) end
	end
end
walk(win.controls)
check("window controls have unique ids", dupes == 0 and missing == 0)
check("tabs: core, commands, modules", #win.controls[1].tabs == 2 + 6 and win.controls[1].tabs[2].label == "Commands")
check("text setting uses textedit", ids["s|Core|hostName"].type == "textedit" and ids["r|s|Core|hostName"].type == "horizontal")
check("list setting joined by lines", ids["s|Lobby|names"].value:find("^Cozy Kart Cruise\nChillax Racers\n") ~= nil)

SOAP_OnEvent("lobbyplus.config", "m|Leaderboard", "ValueChanged", false)
check("module checkbox disables module", not ModuleManager.IsEnabled("Leaderboard"))
SOAP_OnEvent("lobbyplus.config", "m|Leaderboard", "ValueChanged", true)
SOAP_OnEvent("lobbyplus.config", "c|!coin", "ValueChanged", false)
check("command checkbox toggles command", not commandEnabled("!coin"))
SOAP_OnEvent("lobbyplus.config", "s|Lobby|voteSkipPercent", "ValueChanged", 55)
check("numeric applies immediately", config.modules.Lobby.voteSkipPercent == 55)
SOAP_OnEvent("lobbyplus.config", "s|Lobby|pointsDistribution", "TextChanged", "10\n5\n\n")
check("text edit waits for tick", config.modules.Lobby.pointsDistribution[1] == 32)
RoomService_OnLobbyTimer(40)
check("list applied on tick as numbers", config.modules.Lobby.pointsDistribution[1] == 10 and #config.modules.Lobby.pointsDistribution == 2)
SOAP_OnEvent("lobbyplus.config", "s|Core|hostName", "TextChanged", "Bot")
RoomService_OnLobbyTimer(39)
check("text applied on tick", config.hostName == "Bot")
check("color uses coloredit", ids["s|Messages|welcome.color"].type == "coloredit" and math.abs(ids["s|Messages|welcome.color"].value.r - 0xf0 / 255) < 0.001)
SOAP_OnEvent("lobbyplus.config", "s|Messages|welcome.color", "ValueChanged", { r = 0, g = 0.5, b = 1, a = 1 })
check("color event stored as hex", config.modules.Messages.welcome.color == "#0080ff")
check("hex round trip", colorToHex(hexToColor("#010203")) == "#010203" and colorToHex(hexToColor("#11223380")) == "#11223380")
SOAP_OnEvent("lobbyplus.config", "x|Messages|welcome.color", "TextChanged", "#12ab3")
RoomService_OnLobbyTimer(38)
check("partial hex ignored", config.modules.Messages.welcome.color == "#0080ff")
SOAP_OnEvent("lobbyplus.config", "x|Messages|welcome.color", "TextChanged", "#12AB34")
RoomService_OnLobbyTimer(37)
check("hex box applies", config.modules.Messages.welcome.color == "#12ab34")
check("hex box updates picker", soapSet["s|Messages|welcome.color"] and math.abs(soapSet["s|Messages|welcome.color"].g - 0xab / 255) < 0.001)
SOAP_OnEvent("lobbyplus.config", "s|Messages|welcome.color", "ValueChanged", { r = 1, g = 1, b = 0, a = 1 })
check("picker updates hex box", soapSet["x|Messages|welcome.color"] == "#ffff00")
SOAP_OnEvent("lobbyplus.config", "t|Messages|pick", "ValueChanged", { r = 1, g = 0, b = 0, a = 1 })
check("helper picker updates hex and tag", soapSet["t|Messages|hex"] == "#ff0000" and soapSet["t|Messages|tag"] == "<color=#ff0000>")
SOAP_OnEvent("lobbyplus.config", "t|ServerMessage|hex", "TextChanged", "#00FF00")
check("helper hex updates picker and tag", soapSet["t|ServerMessage|pick"].g == 1 and soapSet["t|ServerMessage|tag"] == "<color=#00ff00>")

-- Gradient helper
SOAP_OnEvent("lobbyplus.config", "g|from|hex", "TextChanged", "#ff0000")
SOAP_OnEvent("lobbyplus.config", "g|to|hex", "TextChanged", "#0000ff")
SOAP_OnEvent("lobbyplus.config", "g|text", "TextChanged", "A B")
check("gradient output", soapSet["g|out"] == "<color=#ff0000>A</color> <color=#0000ff>B</color>")
SOAP_OnEvent("lobbyplus.config", "g|apply", "Clicked", nil)
check("gradient applies host name", config.hostName == soapSet["g|out"])

-- Preview buttons send to local chat with placeholders filled
local localMsg
ChatApi.AddLocalMessage = function(m) localMsg = m end
config.modules.Messages.welcome.messages = { "Hi %1" }
SOAP_OnEvent("lobbyplus.config", "p|Messages|welcome.messages", "Clicked", nil)
check("welcome preview fills %1", localMsg ~= nil and localMsg:find("Hi <color=", 1, true) ~= nil and not localMsg:find("%1", 1, true))
config.modules.ServerMessage.message = "Track {playlist_index}/{playlist_length}"
localMsg = nil
SOAP_OnEvent("lobbyplus.config", "p|ServerMessage|message", "Clicked", nil)
check("server message preview fills tags", localMsg ~= nil and not localMsg:find("{", 1, true))
check("!lpconfig opens window", (function() CommandManager.Execute("!lpconfig", "1", "u", "!lpconfig", {}); return soapOpen["lobbyplus.config"] end)())
-- With the local SteamID known, only the host opens the window and is always admin
RoomService.GetLocalSteamID = function() return "999" end
soapOpen["lobbyplus.config"] = nil
CommandManager.Execute("!lpconfig", "1", "u", "!lpconfig", {})
check("!lpconfig refused for non-host admin", not soapOpen["lobbyplus.config"])
CommandManager.Execute("!lpconfig", "999", "u", "!lpconfig", {})
check("!lpconfig opens for host", soapOpen["lobbyplus.config"] == true)
check("host is always admin", isAdmin("999"))
SOAP_OnEvent("lobbyplus.config", "p|Core|adminList", "Clicked", nil)
check("add my SteamID appends", config.adminList[#config.adminList] == "999" and soapSet["s|Core|adminList"]:find("999", 1, true) ~= nil)
local count = #config.adminList
SOAP_OnEvent("lobbyplus.config", "p|Core|adminList", "Clicked", nil)
check("add my SteamID skips duplicates", #config.adminList == count)
check("!lpconfig can't be disabled", commandToggle("!lpconfig", false) == false and commandEnabled("!testrepeat"))

-- Storage: settings saved on tick, presets round trip
SettingsManager.Set("Core", "hostName", "Saved")
RoomService_OnLobbyTimer(5)
check("settings saved on tick", storage.lobbyplus_settings and storage.lobbyplus_settings.settings.Core.hostName == "Saved")
SOAP_OnEvent("lobbyplus.config", "P|name", "TextChanged", "Test|One")
SOAP_OnEvent("lobbyplus.config", "P|save", "Clicked", nil)
check("preset saved with clean name", storage.lobbyplus_presets and storage.lobbyplus_presets.TestOne ~= nil)
SettingsManager.Set("Core", "hostName", "Changed")
ModuleManager.SetEnabled("Messages", false)
SOAP_OnEvent("lobbyplus.config", "P|load|TestOne", "Clicked", nil)
check("preset load restores", config.hostName == "Saved" and ModuleManager.IsEnabled("Messages"))
check("current preset after load", Presets_CurrentLabel() == "TestOne")
RoomService_OnLobbyTimer(4)
local presetRow = false
local function findId(t) if type(t) ~= "table" then return end if t.id == "P|load|TestOne" then presetRow = true end for _, v in pairs(t) do findId(v) end end
findId(soapWindows["lobbyplus.config"])
check("window rebuilt with preset row", presetRow and soapOpen["lobbyplus.config"])
SettingsManager.Set("Core", "hostName", "Updated")
check("change marks preset modified", Presets_CurrentLabel() == "TestOne (modified)" and soapSet["P|current"] == "TestOne (modified)")
SOAP_OnEvent("lobbyplus.config", "P|update|TestOne", "Clicked", nil)
check("update needs a second press", storage.lobbyplus_presets.TestOne.settings.Core.hostName == "Saved")
SOAP_OnEvent("lobbyplus.config", "P|update|TestOne", "Clicked", nil)
check("second press updates preset", storage.lobbyplus_presets.TestOne.settings.Core.hostName == "Updated")
check("update clears modified", Presets_CurrentLabel() == "TestOne")
SOAP_OnEvent("lobbyplus.config", "P|delete|TestOne", "Clicked", nil)
check("preset deleted", storage.lobbyplus_presets.TestOne == nil)
check("deleting current preset shows none", Presets_CurrentLabel() == "none")

-- Load defaults puts back the shipped values after two presses
SettingsManager.Set("Core", "hostName", "Custom")
SOAP_OnEvent("lobbyplus.config", "P|defaults", "Clicked", nil)
check("defaults needs a second press", config.hostName == "Custom")
SOAP_OnEvent("lobbyplus.config", "P|defaults", "Clicked", nil)
check("defaults restores shipped value", config.hostName:find("L</color>", 1, true) ~= nil and Presets_CurrentLabel() == "none")
SettingsManager.Set("Core", "hostName", "Updated")

check("unload runs", (pcall(OnUnload)))
check("unload removes config window", soapWindows["lobbyplus.config"] == nil)
check("reload works (no duplicate window)", (pcall(OnLoad)))
check("reload restores saved settings", config.hostName == "Updated")

-- Generic votes: changing votes and ties
VoteManager.Register("TestVote", { options = { { id = "yes", label = "Yes" }, { id = "no", label = "No" } }, allowChange = true, tieFirst = true,
	needed = function() return 2 end, onEnd = function(v, r) testVoteResult = r end })
VoteManager.Start("TestVote", 3)
check("vote can't start twice", VoteManager.Start("TestVote", 3) == nil)
VoteManager.Cast("TestVote", "a", "no")
VoteManager.Cast("TestVote", "a", "yes")
VoteManager.Cast("TestVote", "b", "no")
check("changed vote moves the count", VoteManager.Get("TestVote").counts.yes == 1 and VoteManager.Get("TestVote").counts.no == 1)
check("unknown option refused", select(2, VoteManager.Cast("TestVote", "c", "maybe")) == "option")
VoteManager_OnLobbyTimer(); VoteManager_OnLobbyTimer(); VoteManager_OnLobbyTimer()
check("vote ends after its duration", VoteManager.Get("TestVote") == nil and testVoteResult and testVoteResult.passed and testVoteResult.winner == "yes")

-- Time vote
local roundLength
RoomService.SetRoundLength = function(t) roundLength = t end
RoomService.GetPlayerCount = function() return 6 end
ModuleManager.SetEnabled("TimeVote", true)
check("time vote set up when enabled mid round", global.modules.TimeVote.startAt == 90)
EventManager.Invoke("RacingApi_OnLevelLoaded")
local tvState = global.modules.TimeVote
check("time vote opens at 90s", tvState.startAt == 90)
RoomService_OnLobbyTimer(91)
check("time vote not open early", VoteManager.Get("TimeVote") == nil)
RoomService_OnLobbyTimer(90)
check("time vote opens", VoteManager.Get("TimeVote") ~= nil)
check("time vote added below the server message", global.modules.ServerMessage.override and global.modules.ServerMessage.override.append == true)
CommandManager.Execute("!vr2", "p1", "u", "!vr2", {})
CommandManager.Execute("!vr2", "p2", "u", "!vr2", {})
CommandManager.Execute("!vr", "p3", "u", "!vr", {})
CommandManager.Execute("!vr3", "p4", "u", "!vr3", {})
CommandManager.Execute("!vr1", "p4", "u", "!vr1", {})
local tv = VoteManager.Get("TimeVote")
check("time vote counts, one vote each", tv.counts.long == 2 and tv.counts.reset == 2 and tv.counts.short == 0 and tvState.minReachedSent)
for t = 89, 2, -1 do RoomService_OnLobbyTimer(t) end
check("tie resets the round time", VoteManager.Get("TimeVote") == nil and roundLength == Lobby_RoundLength() and tvState.done)
RoomService_OnLobbyTimer(roundLength)
RoomService_OnLobbyTimer(80)
check("one time vote per round", VoteManager.Get("TimeVote") == nil)
EventManager.Invoke("RacingApi_OnLevelLoaded")
RoomService_OnLobbyTimer(90)
RoomService_OnLobbyTimer(200)
check("raised round time cancels the vote", VoteManager.Get("TimeVote") == nil)

-- Time vote options: toggles and the !vr3 time
local tvConfig = config.modules.TimeVote
local function tvOpen()
	EventManager.Invoke("RacingApi_OnLevelLoaded")
	RoomService_OnLobbyTimer(90)
	return VoteManager.Get("TimeVote")
end
local function tvFinish()
	for t = 89, 2, -1 do RoomService_OnLobbyTimer(t) end
end
local tvParams = TimeVote_Params(tvOpen())
check("all options listed", tvParams.vote_options:find("!vr1</color> = 1:00 | <#90EE90>!vr2</color> = 3:00 | <#90EE90>!vr3</color> = reset ", 1, true) and TimeVote_CommandList() == "!vr1, !vr2 or !vr3")
SettingsManager.Set("TimeVote", "shortEnabled", false)
SettingsManager.Set("TimeVote", "resetFull", false)
SettingsManager.Set("TimeVote", "resetTime", 240)
tv = tvOpen()
CommandManager.Execute("!vr1", "p1", "u", "!vr1", {})
check("disabled option can't be voted for", tv.counts.short == 0 and tv.voters.p1 == nil and not listCommands("p1"):find("!vr1", 1, true))
check("disabled option hidden from the messages", TimeVote_Params(tv).vote_options == "<#90EE90>!vr2</color> = 3:00 | <#90EE90>!vr3</color> = 4:00"
	and TimeVote_Params(tv).vote_counts == "<#90EE90>0</color>/<#90EE90>0</color>" and TimeVote_CommandList() == "!vr2 or !vr3")
for i = 1, 4 do CommandManager.Execute("!vr3", "p" .. i, "u", "!vr3", {}) end
tvFinish()
check("!vr3 sets its own time", roundLength == 240)
tvOpen()
roundLength = nil
for i = 1, 4 do CommandManager.Execute("!vr3", "p" .. i, "u", "!vr3", {}) end
SettingsManager.Set("TimeVote", "resetEnabled", false)
tvFinish()
check("option turned off mid vote can't win", roundLength == nil and not commandEnabled("!vr") and not commandEnabled("!vr3"))
SettingsManager.Set("TimeVote", "resetEnabled", true)
tv = tvOpen()
CommandManager.Execute("!vr2", "p1", "u", "!vr2", {})
CommandManager.Execute("!vr3", "p1", "u", "!vr3", {})
check("one vote each while the option is on", tv.voters.p1 == "long" and tv.counts.reset == 0)
SettingsManager.Set("TimeVote", "longEnabled", false)
CommandManager.Execute("!vr3", "p1", "u", "!vr3", {})
check("can vote again after the option was turned off", tv.voters.p1 == "reset" and tv.counts.reset == 1 and tv.counts.long == 0)
SettingsManager.Set("TimeVote", "resetEnabled", false)
check("no vote with every option off", tvOpen() == nil)
for _, key in ipairs({ "shortEnabled", "longEnabled", "resetEnabled", "resetFull" }) do SettingsManager.Set("TimeVote", key, true) end
commandToggle("!vr3", false)
check("Commands tab toggle falls back to !vr", TimeVote_CommandList() == "!vr1, !vr2 or !vr")
commandToggle("!vr3", true)
local shipped = tvConfig.startChat
Settings_Import({ settings = { TimeVote = { startChat = SettingsManager.Groups.TimeVote.byKey.startChat.oldDefaults[1], thanksChat = "Custom" } } }, true)
check("old default message moves to the new one", tvConfig.startChat == shipped and shipped:find("{vote_commands}", 1, true) and tvConfig.thanksChat == "Custom")
ModuleManager.SetEnabled("TimeVote", false)

-- Repeated chat message works again after the next tick
local opened = 0
CommandManager.Register("!testrepeat", function() opened = opened + 1 end, { admin = false })
ChatApi_OnChatMessageReceived("1", "u", "!testrepeat")
ChatApi_OnChatMessageReceived("1", "u", "!testrepeat")
check("duplicate chat in the same tick ignored", opened == 1)
EventManager.Invoke("RacingApi_OnLevelLoaded")
RoomService_OnLobbyTimer(300)
ChatApi_OnChatMessageReceived("1", "u", "!testrepeat")
check("repeat allowed after the timer goes up", opened == 2)

-- Lobby name comes from the saved names list, not the shipped one
local lobbyName
RoomService.SetLobbyName = function(n) lobbyName = n end
OnUnload()
storage.lobbyplus_settings.settings.Lobby.names = { "Saved Name" }
-- Removed setting left in old saves is skipped
storage.lobbyplus_settings.settings.Lobby.showTrack = true
global.modules.Lobby.currentName = nil
OnLoad()
check("lobby name picked from saved names", lobbyName == "Saved Name" and config.modules.Lobby.showTrack == nil)

-- Streamer: placeholders, collabs in the server message, stream in the lobby name
global.modules.ServerMessage.paused = false
config.modules.ServerMessage.message = "Hi {stream}"
config.modules.Streamer.primary = "twitch.tv/test"
config.modules.Streamer.links = { "a.tv", "b.tv" }
ServerMessage_Refresh()
check("{stream} in server message", serverMsg:find("twitch.tv/test", 1, true) ~= nil and not serverMsg:find("Collab", 1, true))
check("{links} joined after the primary", Streamer_Params().links == " | a.tv | b.tv")
config.modules.Streamer.links = { "<color=#ff0000>a.tv</color>", "b.tv" }
check("tagged link still gets the separator", formatServerMessage("{stream}{links}"):find("twitch.tv/test</color> | <color=#ff0000>a.tv</color> | b.tv", 1, true) ~= nil)
CommandManager.Execute("!collab", "999", "u", "!collab add", { "add", "Pal", "twitch.tv/pal" })
check("collab added to server message", serverMsg:find("Collab with:", 1, true) ~= nil and serverMsg:find("Pal</color> (twitch.tv/pal)", 1, true) ~= nil)
CommandManager.Execute("!collab", "999", "u", "!collab add", { "add", "Buddy" })
check("second collab without link", serverMsg:find("Pal</color> (twitch.tv/pal), <color=", 1, true) ~= nil and serverMsg:find("Buddy</color>", 1, true) ~= nil)
CommandManager.Execute("!collab", "999", "u", "!collab remove", { "remove", "pal" })
check("collab removed by name", #global.modules.Streamer.collabs == 1 and not serverMsg:find("Pal", 1, true))
config.modules.ServerMessage.message = "Team: {collabs}"
ServerMessage_Refresh()
check("{collabs} placeholder skips the extra line", select(2, serverMsg:gsub("Collab with:", "")) == 1 and serverMsg:find("Buddy", 1, true) ~= nil)
check("chat {collabs} has the collab line", Messages_Pick({ messages = { "{collabs}" } }):find("^Collab with: <color=") ~= nil)
check("chat messages fill {stream}", Messages_Pick({ messages = { "Live at {stream}" } }):find("twitch.tv/test", 1, true) ~= nil)
SettingsManager.Set("Streamer", "appendToLobbyName", true)
check("stream added to lobby name", lobbyName == "Saved Name | twitch.tv/test" and global.modules.Lobby.currentName == "Saved Name")
CommandManager.Execute("!setlobby", "999", "u", "!setlobby", { "Other" })
check("setlobby keeps the stream", lobbyName == "Other | twitch.tv/test")
ModuleManager.SetEnabled("Streamer", false)
check("disabled streamer clears name and placeholders", lobbyName == "Other" and Streamer_Params().stream == "" and not serverMsg:find("Buddy", 1, true))
check("!collab blocked while disabled", not commandEnabled("!collab"))
ModuleManager.SetEnabled("Streamer", true)
check("re-enabled streamer restores name", lobbyName == "Other | twitch.tv/test")
OnUnload()
check("unload leaves the name without the stream", lobbyName == "Other")
OnLoad()
CommandManager.Execute("!collab", "999", "u", "!collab clear", { "clear" })
check("collabs cleared", #global.modules.Streamer.collabs == 0 and not serverMsg:find("Buddy", 1, true))

-- Chat path: empty message and duplicate
local ok = pcall(ChatApi_OnChatMessageReceived, "1", "u", "   ")
check("whitespace message does not error", ok)

-- Empty lists
check("empty message list picks nothing", Messages_Pick({ messages = {} }) == nil)
check("empty message list sends nothing", pcall(Messages_Send, { enabled = true, messages = {} }))
config.modules.Lobby.names = {}
CommandManager.Execute("!setlobby", "999", "u", "!setlobby random", { "random" })
check("setlobby random with no names falls back", global.modules.Lobby.currentName == "LobbyPlus")

-- Presets and defaults cover module commands
check("export includes module commands", Settings_Export().commands["!collab"] == true and Settings_Export().commands["!lpconfig"] == nil)
commandToggle("!collab", false)
Settings_LoadDefaults()
check("load defaults turns module commands back on", commandEnabled("!collab"))

-- Chat commands mark settings for saving
Storage.dirty = false
CommandManager.Execute("!setvs", "999", "u", "!setvs true 50", { "true", "50" })
check("!setvs marks settings changed", Storage.dirty == true)

-- A failed save stays dirty and is retried
local realSave = RoomService.SaveData
RoomService.SaveData = function() return false end
Storage.dirty = true
Storage_OnLobbyTimer()
check("failed save stays dirty", Storage.dirty == true)
RoomService.SaveData = realSave
Storage_OnLobbyTimer()
check("save retried on the next tick", Storage.dirty == false)

-- Failed preset delete keeps the current preset
Presets_Save("Keep")
RoomService.SaveData = function() return false end
check("failed delete reports failure", Presets_Delete("Keep") == false and Storage.preset and Storage.preset.name == "Keep")
RoomService.SaveData = realSave
check("delete clears the current preset", Presets_Delete("Keep") and Storage.preset == nil)

-- A preset from an older version doesn't have the newer settings
SettingsManager.Set("TimeVote", "shortTime", 75)
Presets_Save("Old")
for _, key in ipairs({ "shortEnabled", "longEnabled", "resetEnabled", "resetFull", "resetTime" }) do
	storage[Storage.presetsFile].Old.settings.TimeVote[key] = nil
end
SettingsManager.Set("TimeVote", "shortTime", 90)
SettingsManager.Set("TimeVote", "shortEnabled", false)
SettingsManager.Set("TimeVote", "resetFull", false)
SettingsManager.Set("TimeVote", "resetTime", 200)
Presets_Load("Old")
do
	local tv = config.modules.TimeVote
	check("old preset sets newer settings to their defaults", tv.shortEnabled and tv.resetFull and tv.resetTime == Storage.defaults.settings.TimeVote.resetTime)
	check("old preset keeps its own values", tv.shortTime == 75 and Presets_CurrentLabel() == "Old")
end
Presets_Delete("Old")
SettingsManager.Set("TimeVote", "shortTime", 60)

-- Empty admin list gets the local SteamID
config.adminList = {}
Admins_FillEmpty()
check("empty admin list filled with local SteamID", config.adminList[1] == "999")
config.adminList = { "5" }
Admins_FillEmpty()
check("non-empty admin list left alone", #config.adminList == 1 and config.adminList[1] == "5")

-- Unload applies pending text edits
ConfigWindow.pending["s|Core|hostName"] = { group = "Core", key = "hostName", value = "Pending Host" }
OnUnload()
check("unload applies pending edits", config.hostName == "Pending Host" and storage.lobbyplus_settings.settings.Core.hostName == "Pending Host")
OnLoad()

-- Whole-number lists round decimals
check("int list items rounded", SettingsManager.Set("Lobby", "pointsDistribution", { "10.5", "4" }) and config.modules.Lobby.pointsDistribution[1] == 11)

-- Server message waits during round end
serverMsg = nil
RacingApi_OnRoundEnded()
ServerMessage_Refresh()
check("no server message update during round end", serverMsg == nil)
RacingApi_OnLevelLoaded()
check("server message refreshed on level load", serverMsg ~= nil)

-- !reset forgets the player's leaderboard data, toggles redraw right away
local lbState = global.modules.Leaderboard
lbState.playerPositions["42"] = 1
lbState.playerTimes["42"] = 20
lbState.playerInfo["42"] = { chatColor = "#ffffff", fullName = "P" }
local lastOverride
RoomService.SetPlayerLeaderboardOverrides = function(id, t, n) lastOverride = { id = id, time = t, name = n } end
SettingsManager.Set("Leaderboard", "showUsername", false)
check("leaderboard toggle redraws rows", lastOverride and lastOverride.id == "42" and lastOverride.name == "")
SettingsManager.Set("Leaderboard", "showUsername", true)
CommandManager.Execute("!reset", "42", "u", "!reset", {})
check("!reset forgets leaderboard data", lbState.playerPositions["42"] == nil and lbState.playerTimes["42"] == nil)

-- Server message turned off over a level load doesn't stay paused
RacingApi_OnRoundEnded()
ModuleManager.SetEnabled("ServerMessage", false)
RacingApi_OnLevelLoaded()
ModuleManager.SetEnabled("ServerMessage", true)
check("server message unpaused after a level load while off", global.modules.ServerMessage.paused == false)

-- Turning Lobby off drops the stream link (or sets the unload name)
config.modules.Streamer.primary = "twitch.tv/test"
SettingsManager.Set("Streamer", "appendToLobbyName", true)
Lobby_SetName("Plain")
config.modules.Lobby.unloadName = ""
ModuleManager.SetEnabled("Lobby", false)
check("lobby off removes the stream link", lobbyName == "Plain")
ModuleManager.SetEnabled("Lobby", true)
config.modules.Lobby.unloadName = "Closed"
ModuleManager.SetEnabled("Lobby", false)
check("lobby off sets the unload name", lobbyName == "Closed")
ModuleManager.SetEnabled("Lobby", true)

-- Leaderboard arrows only for the visible top 10
local lbTimes, lbSent, lbReads = {}, {}, 0
RoomService.GetLeaderboard = function()
	lbReads = lbReads + 1
	local list = {}
	for id, t in pairs(lbTimes) do table.insert(list, { SteamID = id, Time = t }) end
	table.sort(list, function(a, b) return a.Time < b.Time end)
	return list
end
RoomService.SetPlayerLeaderboardOverrides = function(id, t, n, pos) table.insert(lbSent, { id = id, time = t, name = n, pos = pos }) end
-- Sets a time like a real finish (leaderboard first), returns the updates sent
local function lbFinish(id, time)
	lbTimes[id], lbSent = time, {}
	RoomService_OnPlayerSetTime({ SteamID = id, Time = time, chatColor = "#ffffff", FullName = id })
	return lbSent
end
-- Runs the lobby timer until all arrows are cleared, returns the updates sent
local function lbClear()
	lbSent = {}
	for t = 304, 300, -1 do RoomService_OnLobbyTimer(t) end
	return lbSent
end
local function lbArrow(id)
	for _, o in ipairs(lbSent) do if o.id == id then return (o.pos:gsub("<[^>]*>", "")) end end
end
-- Fresh level with players p1 to pN on positions 1 to N
local function lbFill(n)
	lbTimes = {}
	RacingApi_OnLevelLoaded()
	for i = 1, n do lbFinish("p" .. i, 100 + i) end
	lbClear()
end

lbFill(64)
lbReads = 0
local sentNow = #lbFinish("p64", 50)
local arrowFirst, arrowTenth, arrowOut = lbArrow("p64"), lbArrow("p9"), lbArrow("p10")
local sentLater = #lbClear()
print("  64 players, last to 1st: " .. sentNow .. " updates at once, " .. sentLater .. " on the clear")
check("last to 1st updates only the top 10", sentNow == 10 and sentLater == 10)
check("last to 1st arrows", arrowFirst == "+63" and arrowTenth == "-1")
check("10th pushed to 11th gets no update", arrowOut == nil)
check("leaderboard read once per time", lbReads == 1)

lbFill(20)
lbFinish("p20", 111.5)
check("new time outside the top 10 sends one plain update", #lbSent == 1 and lbSent[1].id == "p20" and lbSent[1].pos == "" and lbSent[1].name:find("p20", 1, true) ~= nil and lbSent[1].time ~= "" and not lbSent[1].time:find("<color", 1, true))
check("nothing sent later outside the top 10", #lbClear() == 0)
check("first time outside the top 10 sends one plain update", #lbFinish("new", 200) == 1 and lbSent[1].pos == "" and #lbClear() == 0)
check("slower time outside the top 10 sends nothing", (function()
	lbSent = {}
	RoomService_OnPlayerSetTime({ SteamID = "p19", Time = 300, chatColor = "#ffffff", FullName = "p19" })
	return #lbSent == 0
end)())

-- p20 moved to 12th above, so p15 is 16th: its arrow is only right if that was tracked
lbFinish("p15", 104.5)
check("entering the top 10 shows the right arrow", lbArrow("p15") == "+11" and lbArrow("p5") == "-1" and lbArrow("p9") == "-1" and lbArrow("p10") == nil and #lbSent == 6)
check("entering the top 10 clears the arrows", #lbClear() == 6)

-- An arrow that is running when its player drops out is still cleared once
lbFill(12)
lbFinish("p12", 108.5)
check("9th to 10th gets an arrow", lbArrow("p9") == "-1")
lbFinish("p11", 107.5)
check("dropping out with a running arrow sends no new arrow", lbArrow("p9") == nil)
local dropClears = 0
for _, o in ipairs(lbClear()) do if o.id == "p9" and o.pos == "" then dropClears = dropClears + 1 end end
check("running arrow cleared once after dropping out", dropClears == 1)
-- A new time while dropped out replaces the running arrow
lbFill(12)
lbFinish("p12", 108.5)
lbFinish("p11", 107.5)
lbFinish("p9", 108.7)
check("new time after dropping out sends one plain update", #lbSent == 1 and lbSent[1].id == "p9" and lbSent[1].pos == "")
check("dropped arrow timer sends nothing more", (function() lbClear() return lbArrow("p9") == nil end)())

for _, l in ipairs(logs) do print("  log: " .. l) end
print(failures == 0 and "ALL PASSED" or (failures .. " FAILED"))
os.exit(failures == 0 and 0 or 1)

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
RoomService = stubApi("RoomService"); ChatApi = stubApi("ChatApi"); LevelApi = stubApi("LevelApi"); DedicatedLobby = stubApi("DedicatedLobby")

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
check("no errors logged by lifecycle", #logs == 0)

-- Registration
check("Leaderboard registered", ModuleManager.Get("Leaderboard") ~= nil)
check("all modules registered", #ModuleManager.Order == 5 and ModuleManager.Get("ServerMessage") and ModuleManager.Get("Lobby") and ModuleManager.Get("Messages") and ModuleManager.Get("DedicatedLobby"))
check("config table shared", config.modules.Leaderboard.showMedals == true)
check("enabled by default", ModuleManager.IsEnabled("Leaderboard") and config.modules.Leaderboard.enabled == true)
check("unknown/core counts as enabled", ModuleManager.IsEnabled(nil) and ModuleManager.IsEnabled("Nope"))

-- Event gating: wrap handlers to count calls
local hits = { lb = 0, tips = 0 }
local lbOrig, tipsOrig = Leaderboard_OnLevelLoaded, ServerMessage_OnLevelLoaded
Leaderboard_OnLevelLoaded = function() hits.lb = hits.lb + 1; lbOrig() end
ServerMessage_OnLevelLoaded = function() hits.tips = hits.tips + 1; tipsOrig() end

EventManager.Invoke("RacingApi_OnLevelLoaded")
check("both listeners run when enabled", hits.lb == 1 and hits.tips == 1)

ModuleManager.SetEnabled("ServerMessage", false)
EventManager.Invoke("RacingApi_OnLevelLoaded")
check("disabled module skipped", hits.lb == 2 and hits.tips == 1)

ModuleManager.SetEnabled("ServerMessage", true)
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

-- DedicatedLobby is off by default, its commands are blocked
check("DedicatedLobby disabled by default", not ModuleManager.IsEnabled("DedicatedLobby") and not commandEnabled("!voteplaylist"))

-- Voting overrides the server message and restores it after
local serverMsg
RoomService.SetServerMessage = function(m) serverMsg = m end
ModuleManager.SetEnabled("DedicatedLobby", true)
DedicatedLobby.GetPlaylistByIndex = function() return { name = "PL" } end
CommandManager.Execute("!voteplaylist", "1", "u", "!voteplaylist 3", { "3" })
check("vote shows in server message", serverMsg and serverMsg:find("PL", 1, true))
global.modules.DedicatedLobby.voteEnds = 0
RoomService_OnLobbyTimer(50)
check("vote end restores server message", serverMsg and not serverMsg:find("PL", 1, true) and global.modules.DedicatedLobby.cooldown > 0)

-- !setserver can turn the module back on
config.adminList = { "1" }
CommandManager.Execute("!setserver", "1", "u", "!setserver false", { "false" })
check("setserver disables module", not ModuleManager.IsEnabled("ServerMessage"))
CommandManager.Execute("!setserver", "1", "u", "!setserver true", { "true" })
check("setserver re-enables module", ModuleManager.IsEnabled("ServerMessage"))

-- Settings descriptions
check("settings groups registered", SettingsManager.Order[1] == "Core" and #SettingsManager.Order == 6)
check("nested get", SettingsManager.Get("Messages", "welcome.enabled") == true)
check("nested set", SettingsManager.Set("Messages", "reset.extraTime", "15") and config.modules.Messages.reset.extraTime == 15)
check("range rejected", not SettingsManager.Set("Lobby", "voteSkipPercent", 150) and config.modules.Lobby.voteSkipPercent == 60)
check("bad color rejected", not SettingsManager.Set("Messages", "welcome.color", "red"))
check("unknown setting rejected", not SettingsManager.Set("Lobby", "nope", 1))
local vsCalls = 0
RoomService.SetVoteskipPercentage = function() vsCalls = vsCalls + 1 end
SettingsManager.Set("Lobby", "voteSkipPercent", 70)
check("onChange applies setting", vsCalls == 1)

check("unload runs", (pcall(OnUnload)))

-- Chat path: empty message and duplicate
local ok = pcall(ChatApi_OnChatMessageReceived, "1", "u", "   ")
check("whitespace message does not error", ok)

for _, l in ipairs(logs) do print("  log: " .. l) end
print(failures == 0 and "ALL PASSED" or (failures .. " FAILED"))
os.exit(failures == 0 and 0 or 1)

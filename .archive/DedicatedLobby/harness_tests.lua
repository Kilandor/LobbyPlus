-- Harness checks removed from .tests/harness.lua when the module was archived.
-- Needs DedicatedLobby = stubApi("DedicatedLobby") with the other API stubs,
-- and the module/settings counts in "all modules registered" and "settings groups registered" bumped by one,
-- plus the module tab count in "tabs: core, commands, modules". Uses serverMsg captured by the harness.

-- DedicatedLobby is off by default, its commands are blocked
check("DedicatedLobby disabled by default", not ModuleManager.IsEnabled("DedicatedLobby") and not commandEnabled("!voteplaylist"))

-- Voting overrides the server message and restores it after
ModuleManager.SetEnabled("DedicatedLobby", true)
DedicatedLobby.GetPlaylistByIndex = function() return { name = "PL" } end
CommandManager.Execute("!voteplaylist", "1", "u", "!voteplaylist 3", { "3" })
check("vote shows in server message", serverMsg and serverMsg:find("PL", 1, true))
global.modules.DedicatedLobby.voteEnds = 0
RoomService_OnLobbyTimer(50)
check("vote end restores server message", serverMsg and not serverMsg:find("PL", 1, true) and global.modules.DedicatedLobby.cooldown > 0)

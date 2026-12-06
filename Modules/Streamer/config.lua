local streamerConfig, streamerState = ModuleManager.Register("Streamer", {
	label = "Streamer",
	description = "Stream links and collab streamers for the server message, chat and lobby name",
	onEnable = function()
		global.modules.Streamer.active = true
		Streamer_Apply()
	end,
	onDisable = function()
		global.modules.Streamer.active = false
		Streamer_Apply()
	end
})

-- Placeholders, usable in the server message and chat messages
-- {stream} primary stream link
-- {links} extra links, starts with the separator when there is a primary
-- {collabs} collab line from collabFormat, empty without collabs

-- Primary stream link, e.g. twitch.tv/name
streamerConfig.primary = "twitch.tv/kilandor"
-- Color of the primary link in messages
streamerConfig.primaryColor = "#9146FF"
-- Extra links, e.g. youtube.com/@name
streamerConfig.links = {}
-- Text between extra links
streamerConfig.linkSeparator = " | "

----------------------------------------
-- Lobby name
-- Adds the primary link to the lobby name
streamerConfig.appendToLobbyName = false
-- {name} lobby name, {stream} primary link (no color)
streamerConfig.lobbyNameFormat = "{name} | {stream}"

----------------------------------------
-- Collab streamers, added with !collab, not saved
-- Adds the collab line below the server message while there are collabs
streamerConfig.showCollabsInServerMessage = true
-- Collab line, used below the server message and for {collabs}
streamerConfig.collabFormat = "Collab with: {collabs}"
-- Color of collab names
streamerConfig.collabColor = "#d4c5ef"

-- Streamer module state
-- Collab streamers { { name = "", link = "" }, ... }, cleared on reload
streamerState.collabs = {}
-- False while the module shuts down, so the lobby name loses the link
streamerState.active = false

local apply = function() Streamer_Apply() end
SettingsManager.Register("Streamer", streamerConfig, {
	{ key = "primary", section = "Links", type = "text", label = "Primary stream", help = "Shown with {stream}, e.g. twitch.tv/name", onChange = apply },
	{ key = "primaryColor", type = "color", label = "Primary color", onChange = apply },
	{ key = "links", type = "list", label = "Extra links", help = "Shown with {links}, use {stream}{links} for one list", onChange = apply },
	{ key = "linkSeparator", type = "text", label = "Link separator", onChange = apply },
	{ key = "appendToLobbyName", section = "Lobby name", type = "bool", label = "Add stream to lobby name", onChange = apply },
	{ key = "lobbyNameFormat", type = "text", label = "Lobby name format", onChange = apply, placeholders = {
		{ "{name}", "Lobby name" },
		{ "{stream}", "Primary stream link" }
	} },
	{ key = "showCollabsInServerMessage", section = "Collabs", type = "bool", label = "Show collabs in server message", help = "Added below it while there are collabs, add them with !collab", onChange = apply },
	{ key = "collabFormat", type = "text", label = "Collab line", onChange = apply, placeholders = {
		{ "{collabs}", "Collab streamers, Name (link), joined by commas" }
	} },
	{ key = "collabColor", type = "color", label = "Collab name color", onChange = apply }
})

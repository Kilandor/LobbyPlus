-- Global variables don't modify
config = {
	messages = {},
	commands = {
		public = {},
		admin = {}
	},
	-- Per-module settings, config.modules.<ModuleName>
	modules = {}
}
global = {
	version = "1.0",
	time = 0,
	-- Current level info, updated by Core before modules are notified
	level = {
		current = nil,
		authorTime = 0
	},
	lastReceived = {
		message = "",
		playerId = "",
		time = 0
	},
	-- Per-module runtime state, global.modules.<ModuleName>
	modules = {}
}
-- End Globals


----------------------------------------
-- Configuration Section
-- Anything below this point that starts with config can be modified

-- This is the Name/Title of the Bot
--config.hostName = "<color=#87CEEB>B</color><color=#7EC8E3>y</color><color=#75C2DB>t</color><color=#6CBBD3>e</color><color=#63B5CB>B</color><color=#5AAFC3>o</color><color=#51A9BB>t</color>"
config.hostName = "<color=#ff69b4>B</color><color=#e970b2>y</color><color=#d278ad>t</color><color=#bf8199>e</color><color=#b37893>_</color><color=#a87e8d>B</color><color=#9f7487>0</color><color=#956a81>t</color>"

--[[ This is just used for the version command, so if you customize it you can display the name
     Supports rich tags, please only use color, for example the hostname
Example 
    config.variant = "freckles"
    config.variant = config.hostName
]]--
config.variant = "original"

-- These are just the local messages used to confirm loading/unloading
config.messages.load = "<color=green>Loaded Script</color>"
config.messages.unload = "<color=red>Unloaded Script</color>"

-- Your steamid to allow using the admin commands
-- these allow for changing the script without reloading
-- Example Steamid 76561197993793009
-- You can use the following website and the steamID64 (Dec)
-- https://www.steamidfinder.com/
config.adminList = {
	"76561197993793009"
}

----------------------------------------
-- Commands
-- Public commands can be used by any player
-- Admin commands can only be used by those matching a admin steamid
-- If you don't want to allow a command simply set it to false
-- Each command needs to be lowercase
--
-- Each command requires a comma after the true or false except for the very last item in the list
config.commands = {
	public = {
		["!help"] = true, -- Displays list of available comamnds
		["!coin"] = true, -- Does a random coinflip
		["coin?"] = true, -- Does a random coinflip
		["!reset"] = true, -- Resets and removes the players time from leaderboard
		["!version"] = true, -- Shows version of script
	},
	admin = {
		["!config"] = true, -- Opens the config window
		["!setlobby"] = true, -- Sets the lobby name and show track setting
		["!setvs"] = true, -- Sets the VoteSkip settings
		["!setcommand"] = true, -- Sets commands to be enable/disabled
		["!setserver"] = true, -- Sets the server message
		["!setreminder"] = true, -- Sets round reminder notifications
		["!settime"] = true, -- Sets rount timer
	}
}


----------------------------------------
-- Settings descriptions used by the config window
SettingsManager.Register("Core", config, {
	{ key = "hostName", type = "text", label = "Host name", help = "Name the bot uses in chat, supports color tags" },
	{ key = "variant", type = "text", label = "Variant", help = "Shown by !version" },
	{ key = "messages.load", type = "text", label = "Load message" },
	{ key = "messages.unload", type = "text", label = "Unload message" },
	{ key = "adminList", type = "list", label = "Admins", help = "SteamID64 of players allowed to use admin commands" }
})

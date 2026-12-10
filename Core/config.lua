-- Global variables don't modify
config = {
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
	-- Last chat message, repeats are ignored until the next timer tick
	lastReceived = {},
	-- Per-module runtime state, global.modules.<ModuleName>
	modules = {}
}
-- End Globals


----------------------------------------
-- Defaults, changed in the config window (!lpconfig) and saved there

-- Name the bot uses in chat
config.hostName = "<color=#69f8ff>L</color><color=#66f8ec>o</color><color=#63f9d9>b</color><color=#60f9c5>b</color><color=#5dfab2>y</color><color=#5afa9f>P</color><color=#57fa8b>l</color><color=#54fb78>u</color><color=#51fb65>s</color>"

-- SteamID64s allowed to use admin commands, the host always can
config.adminList = {
	"76561197993793009"
}

----------------------------------------
-- Commands, enabled or not, toggled in the Commands tab
-- Admin commands can only be used by admins
config.commands = {
	public = {
		["!help"] = true, -- Displays list of available comamnds
		["!coin"] = true, -- Does a random coinflip
		["coin?"] = true, -- Does a random coinflip
		["!reset"] = true, -- Resets and removes the players time from leaderboard
		["!version"] = true, -- Shows version of script
	},
	admin = {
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
	{ key = "adminList", type = "list", label = "Admins", help = "SteamID64 of players allowed to use admin commands, the host always is",
		previewLabel = "Add my SteamID", previewHelp = "Adds your own SteamID to the list", preview = function()
			local id = getLocalSteamID()
			if not id then
				sendLocalMessage("Needs a RoomService version with GetLocalSteamID", "red")
				return
			end
			local list = {}
			for i, item in ipairs(config.adminList) do
				if item == id then
					sendLocalMessage("Your SteamID is already an admin", "yellow")
					return
				end
				list[i] = item
			end
			table.insert(list, id)
			SettingsManager.Set("Core", "adminList", list)
			sendLocalMessage("Added your SteamID to the admins", "green")
		end }
})

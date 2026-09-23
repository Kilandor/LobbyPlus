-- Global variables don't modify
local config = {
	level = {
		authorTime = 0
	},
	round = {
		counter = 0
	},
	commands = {
		public = {},
		admin = {}
	},
	lobby = {},
	championship = {},
	messages = {
		enabled = {},
		hostname = {},
		override = {}
	},
	colors = {},
	voting = {}
}
local global = {
	version = "1.0",
	time = 0,
	roundCounter = 0,
	lastReceived = {
		message = "",
		playerId = "",
		time = 0
	},
	voting = {
		cooldown = 0,
		voteEnds = 0,
		inProgress = false,
		hasVoted = {},
		votes = {
			yes = 0,
			no = 0
		},
		playlistIndex = 0
	},
	shutdownCode = string.format("%04d", RoomService.GenerateRandomNumber(1, 9999))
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

--[[ Message array formatting

Example Just one static message
    local lobbyName = { "Streaming!" }

Example Multiple Messages
    local lobbyNames = {
        "Cozy Kart Cruise",
        "Chillax Racers",
        "Smooth Glide Squad",
        "Laid-Back Laps",
        "Cruisin’ & Snoozin’",
        "Breezy Speedsters",
        "Relax & Roll",
        "Mellow Motion",
        "Zen Drift Club",
        "Easy Breezy Racing"
    }

Each new message ends with a comma at the end
except for the very last item in the list

]]--

-- List of lobby names
--[[
config.lobby.names = {
    "Cozy Kart Cruise",
    "Chillax Racers",
    "Smooth Glide Squad",
    "Laid-Back Laps",
    "Cruisin’ & Snoozin’",
    "Breezy Speedsters",
    "Relax & Roll",
    "Mellow Motion",
    "Zen Drift Club",
    "Easy Breezy Racing"
}
]]--
config.lobby.names = { "Stream Engaged!" }
-- Randomly selects a lobby name from the list
config.lobby.currentName = config.lobby.names[RoomService.GenerateRandomNumber(1, #config.lobby.names)]
-- Sets the name to use when you unload the script, like before you leave
-- Set value to empty "" or nil to leave disable
--config.lobby.unloadName = config.lobby.names[RoomService.GenerateRandomNumber(1,#config.lobby.names)]
config.lobby.unloadName = "Cozy Kart Cruise"


-- Adds the track name to the lobby name
config.lobby.showTrack = true

-- Enables voteskip
config.lobby.voteSkip = true
-- Voteskip percentage
config.lobby.voteSkipPercent = 60

-- Enable colored usernames on leaderboard
config.lobby.leaderboardUsername = true
-- Enable AT, Gold, Silver, Bronze, None colored times on leaderbaord
config.lobby.leaderboardMedals = true


----------------------------------------
-- Enable this message being sent
config.messages.enabled.welcome = true
-- Message sent when a player joins
-- Color Hex Format Including #
config.colors.welcome = "#f0a8a8"
-- Color to highlight username in the message
config.colors.welcome_user = "#d4c5ef"
-- %1 is replaced with the username
config.messages.welcome = {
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

----------------------------------------
-- Enable this message being sent
config.messages.enabled.roundEnd = false
-- Message sent when the round ends
-- Color Hex Format Including #
config.colors.roundEnd = "#f0a8a8"
config.messages.roundEnd = {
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

----------------------------------------
-- Enable this message being sent
config.messages.enabled.roundEndWarning = false
-- Message sent when the at 30 seconds for warning
-- Color Hex Format Including #
config.colors.roundEndWarning = "#f0eba8"
config.messages.roundEndWarning = {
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

----------------------------------------
-- Enable this message being sent
config.messages.enabled.reset = true
-- Message sent when its the last chance to reset based on AT
-- Color Hex Format Including #
config.colors.reset = "#f0a8a8"
config.messages.reset = {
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

----------------------------------------
-- Enable this message being sent
config.messages.enabled.roundsBetween = false
-- Message sent when its the last chance to reset based on AT
-- Color Hex Format Including #
config.colors.roundsBetween = "#00bfff"
config.messages.roundsBetween = {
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

----------------------------------------
-- Enable this message being sent
config.messages.enabled.roundsBetweenStream = true
-- Message sent when its the last chance to reset based on AT
-- Color Hex Format Including #
config.colors.roundsBetweenStream = "#FF6A00"
config.messages.roundsBetweenStream = {
	"Engaging stream protocol initiated... Connect to the source at <color=#9146FF>twitch.tv/kilandor</color>",
	"Your favorite robot-approved stream is online. Access point: <color=#9146FF>twitch.tv/kilandor</color>",
	"Power surge detected... Must be Kilandor going live at <color=#9146FF>twitch.tv/kilandor</color>",
	"Audio interface engaged. Your stream operator: Kilandor — now live! <color=#9146FF>twitch.tv/kilandor</color>",
	"Recalibrating boredom... Solution: <color=#9146FF>twitch.tv/kilandor</color>"
}
-- This is to override the normal hostname
-- Twitch <color=#9146FF>T</color><color=#8A44F3>w</color><color=#8343E7>i</color><color=#7C42DB>t</color><color=#7541CF>c</color><color=#6E40C3>h</color>
-- Youtube <color=#FF0000>Y</color><color=#F12911>o</color><color=#E35222>u</color><color=#D57B33>T</color><color=#C7A444>u</color><color=#C4302B>b</color><color=#C4302B>e</color>
-- Stream <color=#FFA500>S</color><color=#FF9B1C>t</color><color=#FF902F>r</color><color=#FF853F>e</color><color=#FF793F>a</color><color=#FF6A00>m</color>

-- This is to override the normal hostname
-- to disable hostname just set it to nil
config.messages.hostname.roundsBetween = "<color=#51A9BB>H</color><color=#47A4C3>2</color><color=#3C9FCB>0</color><color=#319AD3>B</color><color=#2695DB>o</color><color=#2196F3>t</color>"
config.messages.hostname.roundsBetweenStream = "<color=#FFA500>S</color><color=#FF9B1C>t</color><color=#FF902F>r</color><color=#FF853F>e</color><color=#FF793F>a</color><color=#FF6A00>m</color>"


----------------------------------------
-- Message shown at the top of the screen in the lobby
-- Enable this message being sent
config.messages.enabled.server = true
-- {playlist_index} current playlist index
-- {playlist_length} number of items in the playlist
-- {author_time}
-- {tip}
-- {tip_timer}

--config.messages.server = "<color=#a8e0f0>Track: {playlist_index}/{playlist_length}</color>"
--config.messages.server = "<size=15em><color=red>Test Lobby may close at any time</color></size>"
config.messages.server = "<align=left><size=200%><voffset=-1em>" .. "<nobr><b>Streaming on <color=#9146FF>twitch.tv/kilandor</color></b></nobr><margin-right=50%><br></voffset>" .. "<size=125%><color=#d400b4>Authortime</color>: {author_time}<br></size>"

-- Enables updating the server message every seconds, only needed for things with timer like tips
-- required to make tips rotate
config.updateServerOnTimer = false


----------------------------------------
-- Championship properties
-- Points can be negative to subtract
-- How many points are awarded from first to X place based on number of entries
-- Last item should be higher than baseline
config.championship.pointsDistribution = { 32, 28, 24, 20, 16, 12, 8, 4 }
-- Lowest amount of points earned for finishing
config.championship.pointsBaseline = 2
-- Points given when not finishing
config.championship.dnfPoints = 0

----------------------------------------
-- Round Timers
-- Use the dynamic round length based on the tracks AT
-- This will use the value set with minTime
config.round.dynamicTime = true
-- Sets the time of a round if not using dynamicTime, in seconds
config.round.staticTime = 300
-- How much to multiple the AT by which roughly gives X attempts to complete
config.round.multi = 8
-- Minimum time a track to be, in seconds
config.round.minTime = 240
-- Maximum time a track to be, in seconds
config.round.maxTime = 480
-- At what time remaining to show the end warning, in seconds
config.round.endWarningTime = 30
-- Use AT time for end warning instead of flat timer
config.round.endWarningUseAT = true
-- Amount of extra time to add on AT warning, in seconds
-- this allows people ot see the message and have time to reset
config.round.authorTimeExtra = 10
-- How many rounds between reminder messages
config.round.betweenReminder = 4
-- How many rounds between stream reminder messages
config.round.betweenStreamReminder = 2

----------------------------------------
-- Voting
-- The perecent of players required to change playlist
config.voting.playlistPercent = 60
-- The cooldown between being able to change playlists
-- Time in seconds
config.voting.playlistCooldown = 600
-- How long for the vote to last
-- Time in seconds
config.voting.voteDuration = 180
-- Use Server message for voting progress
-- will simply add this to the end of the message while in progress
config.voting.serverMessage = true
-- This will override the message with this one while in progress
-- Normal message will return after
config.voting.overrideServerMessage = true

-- Message to use when voting
-- refer to config.messages.server for default parameters
-- {votes_yes} number of yes votes
-- {votes_no}  number of no votes
-- {votes_needed} number of votes needed (based on percent/players)
-- {vote_percent} percentage of votes needed
-- {time_remaining} amount of time left to vote
config.messages.server_voting_playlist = "<align=left><size=1.7em>Voting has started.<br>Switch to new playlist <color=#ADD8E6>{vote_reason}</color>?<br>Vote Progress <color=#90EE90>{votes_yes}</color> / <color=#ffae42>{votes_needed}</color> <size=1.0em>(<color=#ffae42>{vote_percent}%</color>)</size><br>To vote use <color=#90EE90>!y</color> or <color=#ff5252>!n</color><br>Time remaining <color=#ADD8E6>{time_remaining}</color></size></align>"
-- {vote_outcome} results of the vote
config.messages.vote_success = "<color=#90EE90>Vote success!</color>"
config.messages.vote_failed = "<color=#ff5252>Vote failed!</color>"
config.messages.voting_ended = "Voting has ended!<br>Switch to new playlist <color=#ADD8E6>{vote_reason}</color>?<br>{vote_outcome}<br>Votes <color=#90EE90>{votes_yes}</color> / <color=#ffae42>{votes_needed}</color> <size=0.6em>(<color=#ffae42>{vote_percent}%</color>)</size> - <color=#ff5252>{votes_no}</color>"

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
		
		--The following are related to DedicatedLobby Plugin
		["!listplaylists"] = false, -- Lists all of the available playlists
		["!voteplaylist"] = false, -- Start a vote on a playlist
		["!y"] = false, -- Used to make a yes vote
		["!n"] = false, -- Used to make a no vote
	},
	admin = {
		["!setlobby"] = true, -- Sets the lobby name and show track setting
		["!setvs"] = true, -- Sets the VoteSkip settings
		["!setcommand"] = true, -- Sets commands to be enable/disabled
		["!setserver"] = true, -- Sets the server message
		["!setreminder"] = true, -- Sets round reminder notifications
		["!settime"] = true, -- Sets rount timer
		
		--The following are related to DedicatedLobby Plugin
		["!reloadzua"] = false,
		["!changeplaylist"] = false,
		["!shutdown"] = false,
	}
}

----------------------------------------
-- Allows for more detailed listing of instructions for using commands
-- You don't need to modify this
config.command_help = {
	public = {
		["!help"] = "List commands and provide extra help for specific commands." .. "\nArugments with <> indicate required, [] is optional" .. "\n!help <command>" .. "\nExample:\t!help !coin",
		["!coin"] = "Flips a coin and randomly provides heads or tails",
		["coin?"] = "Flips a coin and randomly provides heads or tails",
		["!reset"] = "Allows you to reset and remove your time from the leaderboard.",
		["!version"] = "Displays verison of the script and details.",
		--The following are related to DedicatedLobby Plugin
		["!listplaylists"] = "Shows a list of all playlists that can be loaded" .. "\n!listplaylists [\"page\"]" .. "\nExample\t!listplaylists 2",
		["!voteplaylist"] = "Star a lobby vote to change playlists" .. "\n!voteplaylist [\"index\"]" .. "\nExample\t!voteplaylist 13",
		["!y"] = "Used to vote yes when a vote is ongoing" .. "\n!y",
		["!n"] = "Used to vote no when a vote is ongoing" .. "\n!n",
	},
	admin = {
		["!setlobby"] = "Updates the lobby name and showTrack setting." .. "\n!setlobby <\"name\"|random> [true|false(Show Track)]" .. "\nExample:\t!setlobby \"My Awesome Lobby\" true" .. "\n\t!setlobby random true",
		["!setvs"] = "Updates VoteSkip settings" .. "\n!setvs <true|false> [percentage]" .. "\nExample:\t!setvs true 75\n\t!setvs false",
		["!setcommand"] = "Allows to enable or disable commands." .. "\n!setcommand <command> <true|false>" .. "\nExample:\t!setcommand !coin false",
		["!setserver"] = "Updates the server message shown at the top of the screen." .. "\n!setserver <true|false> [\"message\"]" .. "\nExample\t!setserver true \"Join the stream at https://twitch.tv/kilandor\"",
		["!setreminder"] = "Updates the periodic round reminders" .. "\n!setreminder <normal|stream> <true|false> [\"message|random\"]" .. "\nExample\t!setreminder stream true \"Join the stream at https://twitch.tv/kilandor\"",
		["!settime"] = "Updates to use static round time, or back to dynamic configured." .. "\n!settime <dynamic|static)> [timeInSeconds] " .. "\nExample\t!settime static 300",
		
		--The following are related to DedicatedLobby Plugin
		["!reloadzua"] = "Reloads the core Zua Script",
		["!changeplaylist"] = "Changes the playlist to another, use !listplaylist to get the ID to use" .. "\n!listplaylists [\"index\"]" .. "\nExample\t!changeplaylist 13",
		["!shutdown"] = "Shuts down the bot, and will close the backend." .. "\nShould only be used as result of a problem." .. "\n!shutdown <code>" .. "\nShutdown code is <color=red>" .. global.shutdownCode .. "</color>",
	}
}
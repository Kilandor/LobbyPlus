----------------------------------------
-- Called when a player sends a message
function ChatApi_OnChatMessageReceived(playerId, username, message)
	-- Sometimes this is triggered multiple times, this prevents processing it multiple times
	-- A repeat is ignored until the next lobby timer tick
	-- (comparing timer values blocked repeats forever once the timer went up on a new level)
	local last = global.lastReceived
	if last.message == message and last.playerId == playerId then
		return
	end
	global.lastReceived = {
		message = message,
		playerId = playerId
	}

	EventManager.Invoke("ChatApi_OnChatMessageReceived", playerId, username, message)

	-- Command parsing section
	-- Remove <noparse> tags
	local clean_message = message:gsub("</?noparse>", "")

	-- Extract command and argument string
	local cmd, args = clean_message:match("^(%S+)%s*(.*)$")
	if not cmd then
		return
	end
	cmd = string.lower(cmd)
	
	local parsed_args = {}
	
	-- Match quoted arguments OR normal words while keeping order
	for quoted, non_quoted in ('""' .. args):gmatch '(%b"")([^"]*)' do
		table.insert(parsed_args, quoted ~= '""' and quoted:sub(2, -2) or nil)
		for word in non_quoted:gmatch '%S+' do
			table.insert(parsed_args, word)
		end
	end
	
	-- End Command parsing section

	-- Runs the registered command if it exists, is enabled, and the player has access
	CommandManager.Execute(cmd, playerId, username, message, parsed_args)
end

----------------------------------------
-- Called when a player joins the game
function MultiplayerApi_OnPlayerLeft(player)
	EventManager.Invoke("MultiplayerApi_OnPlayerLeft", player)
end

function MultiplayerApi_OnPlayerJoined(player)
	EventManager.Invoke("MultiplayerApi_OnPlayerJoined", player)
end

----------------------------------------
-- The timer has run out or the level is skipped.
function RacingApi_OnRoundEnded()
	global.lastReceived = {}
	EventManager.Invoke("RacingApi_OnRoundEnded")
end

----------------------------------------
-- Called when a new level has loaded.
function RacingApi_OnLevelLoaded()
	--Clear the logger (we are not using it be we need it for events)
	RoomService.ClearLogger()
	
	updateLevelInfo()
	global.lastReceived = {}
	
	EventManager.Invoke("RacingApi_OnLevelLoaded")
end

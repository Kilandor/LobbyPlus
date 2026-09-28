----------------------------------------
-- Called when a player sets a time for the first time or improves their time.
function RoomService_OnPlayerSetTime(playerTime)
	EventManager.Invoke("RoomService_OnPlayerSetTime", playerTime)
end

----------------------------------------
--Called each time the lobby timer changes. Use this for timed events.
function RoomService_OnLobbyTimer(time)
	--Simply stores the round time so it can be used anywhere (set before Invoke so listeners see the current time)
	global.time = time
	-- Repeated chat messages are allowed again from the next tick
	global.lastReceived = {}
	EventManager.Invoke("RoomService_OnLobbyTimer", time)
end

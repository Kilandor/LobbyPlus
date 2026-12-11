local lobbyConfig = config.modules.Lobby
local lobbyState = global.modules.Lobby

----------------------------------------
-- Random name from the names list
function Lobby_PickName()
	local names = lobbyConfig.names
	if #names == 0 then
		return "LobbyPlus"
	end
	return names[RoomService.GenerateRandomNumber(1, #names)]
end

----------------------------------------
-- Sets the lobby name, the Streamer module can add the stream link
function Lobby_SetName(lobbyName)
	lobbyState.currentName = lobbyName
	RoomService.SetLobbyName(Streamer_LobbyName(lobbyName))
end

----------------------------------------
-- Applies voteskip settings
function Lobby_ApplyVoteskip()
	RoomService.SetVoteskip(lobbyConfig.voteSkip)
	if lobbyConfig.voteSkip then
		RoomService.SetVoteskipPercentage(lobbyConfig.voteSkipPercent)
	end
end

----------------------------------------
-- Round length for the current level, dynamic from the AT or static
function Lobby_RoundLength()
	local roundLength
	if lobbyConfig.dynamicTime then
		roundLength = math.ceil(global.level.current.TimeAuthor * lobbyConfig.multi)
		if roundLength < lobbyConfig.minTime then
			roundLength = lobbyConfig.minTime
		elseif roundLength > lobbyConfig.maxTime then
			roundLength = lobbyConfig.maxTime
		end
	else
		roundLength = lobbyConfig.staticTime
	end
	return roundLength
end

-- Sets the round length for the current level
function Lobby_ApplyRoundLength()
	RoomService.SetRoundLength(Lobby_RoundLength())
end

----------------------------------------
-- Applies all lobby settings (script load / module enabled)
-- Round length is applied from the next level on, like before
function Lobby_Apply()
	if not lobbyState.currentName then
		lobbyState.currentName = Lobby_PickName()
	end
	Lobby_SetName(lobbyState.currentName)
	RoomService.SetPointsDistribution(lobbyConfig.pointsDistribution, lobbyConfig.pointsBaseline, lobbyConfig.dnfPoints)
	Lobby_ApplyVoteskip()
end

----------------------------------------
-- Undoes lobby settings (script unload / module disabled)
function Lobby_Reset()
	RoomService.SetVoteskip(false)
	RoomService.ResetPointsDistribution()
	if lobbyConfig.unloadName and lobbyConfig.unloadName ~= "" then
		RoomService.SetLobbyName(lobbyConfig.unloadName)
	elseif lobbyState.currentName then
		-- No unload name: keep the name, but without the stream link
		RoomService.SetLobbyName(lobbyState.currentName)
	end
end

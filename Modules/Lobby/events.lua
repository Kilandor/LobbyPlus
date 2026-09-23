local lobbyConfig = config.modules.Lobby
local lobbyState = global.modules.Lobby

function Lobby_OnLevelLoaded()
	--Players in the lobby can now see what map is being played :coolorange:
	Lobby_SetName(lobbyState.currentName, lobbyConfig.showTrack)
	Lobby_ApplyRoundLength()
end

function Command_reset(playerID, username, message, parsed_args)
	RoomService.RemovePlayerFromLeaderboard(playerId, false)
	RoomService.SetPlayerLeaderboardOverrides(playerId, "", "", "", "", "")
	sendPrivateMessage(playerId, "Your leaderboard time has been reset")
end

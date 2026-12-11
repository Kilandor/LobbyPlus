function Command_reset(playerId, username, message, parsed_args, cmd)
	RoomService.RemovePlayerFromLeaderboard(playerId, false)
	RoomService.SetPlayerLeaderboardOverrides(playerId, "", "", "", "", "")
	Leaderboard_ForgetPlayer(playerId)
	sendPrivateMessage(playerId, "Your leaderboard time has been reset")
end

CommandManager.Register("!reset", Command_reset, {
	admin = false,
	help = "Allows you to reset and remove your time from the leaderboard."
})

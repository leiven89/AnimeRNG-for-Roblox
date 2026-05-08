local PvpConfig = {
	DefaultLobbyType = "Battle",
	DefaultFormat = "1v1",
	LoadoutSize = 3,
	LoadoutSizeByFormat = {
		["1v1"] = 3,
		["2v2"] = 1,
	},
	PrivateLobbyMaxMembers = {
		["1v1"] = 2,
		["2v2"] = 4,
	},
	BattleQueueNeededPlayers = {
		["1v1"] = 2,
		["2v2"] = 4,
	},
	Rewards = {
		Private = {
			Win = 5,
			Lose = 1,
		},
		Battle = {
			Win = 10,
			Lose = 2,
		},
	},
}

function PvpConfig.GetNeededPlayerCount(formatName)
	return PvpConfig.BattleQueueNeededPlayers[formatName] or PvpConfig.BattleQueueNeededPlayers[PvpConfig.DefaultFormat]
end

function PvpConfig.GetLoadoutSize(formatName)
	return PvpConfig.LoadoutSizeByFormat[formatName] or PvpConfig.LoadoutSize
end

function PvpConfig.GetPrivateLobbyCapacity(formatName)
	return PvpConfig.PrivateLobbyMaxMembers[formatName] or PvpConfig.PrivateLobbyMaxMembers[PvpConfig.DefaultFormat]
end

function PvpConfig.GetRewards(lobbyType)
	return PvpConfig.Rewards[lobbyType] or PvpConfig.Rewards.Battle
end

return PvpConfig

local BeginnerMissionConfig = {
	Id = "BeginnerPath01",
	DisplayName = "\u{521D}\u{5FC3}\u{8005}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}",
	DisplayNameEn = "Beginner Missions",
	Missions = {
		{
			Id = "Roll25",
			DisplayName = "\u{30ED}\u{30FC}\u{30EB}\u{3059}\u{308B} x25",
			DisplayNameEn = "Roll x25",
			ProgressType = "TotalRolls",
			Target = 25,
			Rewards = {
				{ Type = "Item", ItemId = "LuckPotion30m", Amount = 3 },
			},
		},
		{
			Id = "EquipProfileCharacter",
			DisplayName = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{30AD}\u{30E3}\u{30E9}\u{3092}\u{8A2D}\u{5B9A}\u{3059}\u{308B}",
			DisplayNameEn = "Set a profile character",
			ProgressType = "HasEquippedCharacter",
			Target = 1,
			Rewards = {
				{ Type = "Currency", Currency = "PVP", Amount = 5 },
			},
		},
		{
			Id = "PlayDungeon1",
			DisplayName = "\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{306B}1\u{56DE}\u{6311}\u{6226}\u{3059}\u{308B}",
			DisplayNameEn = "Challenge a dungeon once",
			ProgressType = "DungeonPlays",
			Target = 1,
			Rewards = {
				{ Type = "Currency", Currency = "Shards", Amount = 250 },
			},
		},
		{
			Id = "PlayRaid1",
			DisplayName = "\u{30EC}\u{30A4}\u{30C9}\u{306B}1\u{56DE}\u{6311}\u{6226}\u{3059}\u{308B}",
			DisplayNameEn = "Challenge a raid once",
			ProgressType = "RaidPlays",
			Target = 1,
			Rewards = {
				{ Type = "Currency", Currency = "JJK", Amount = 50 },
			},
		},
		{
			Id = "ShopPurchase3",
			DisplayName = "\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3067}\u{4EFB}\u{610F}\u{306E}\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{3092}3\u{56DE}\u{8CFC}\u{5165}",
			DisplayNameEn = "Buy any shop item 3 times",
			ProgressType = "ShopPurchases",
			Target = 3,
			Rewards = {
				{ Type = "Character", ModelName = "saber" },
			},
		},
	},
	CompletionReward = {
		Rewards = {
			{ Type = "Item", ItemId = "LelouchPotion", Amount = 3 },
			{ Type = "Item", ItemId = "LuckPotion1h", Amount = 5 },
			{ Type = "Character", ModelName = "saber" },
			{ Type = "Character", ModelName = "saber" },
		},
	},
}

function BeginnerMissionConfig.GetMissions()
	return BeginnerMissionConfig.Missions
end

function BeginnerMissionConfig.GetMissionById(missionId)
	for _, mission in ipairs(BeginnerMissionConfig.Missions) do
		if mission.Id == missionId then
			return mission
		end
	end
	return nil
end

return BeginnerMissionConfig

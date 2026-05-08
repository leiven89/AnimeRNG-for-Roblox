local SeasonPassConfig = {
	Id = "Season01",
	DisplayName = "\u{30B7}\u{30FC}\u{30BA}\u{30F3}\u{30D1}\u{30B9}",
	DisplayNameEn = "Season Pass",
	MaxLevel = 10,
	XPPerLevel = 100,
	BaseXPRewards = {
		Roll = 2,
		DungeonClear = 35,
		RaidPlay = 45,
	},
	Rewards = {
		{ Level = 1, Reward = { Type = "Item", ItemId = "LuckPotion30m", Amount = 1 } },
		{ Level = 2, Reward = { Type = "Currency", Currency = "Shards", Amount = 100 } },
		{ Level = 3, Reward = { Type = "Currency", Currency = "Shards", Amount = 250 } },
		{ Level = 4, Reward = { Type = "Currency", Currency = "PVP", Amount = 5 } },
		{ Level = 5, Reward = { Type = "Character", ModelName = "Shinra" } },
		{ Level = 6, Reward = { Type = "Currency", Currency = "JJK", Amount = 50 } },
		{ Level = 7, Reward = { Type = "Currency", Currency = "JJK", Amount = 100 } },
		{ Level = 8, Reward = { Type = "Currency", Currency = "Shards", Amount = 500 } },
		{ Level = 9, Reward = { Type = "Currency", Currency = "Shards", Amount = 1000 } },
		{ Level = 10, Reward = { Type = "Character", ModelName = "Benimaru" } },
	},
	DailyMissionPool = {
		{
			Id = "BuyPotion1",
			DisplayName = "\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{3092}1\u{500B}\u{8CFC}\u{5165}",
			DisplayNameEn = "Buy 1 potion",
			ProgressType = "LuckPotionPurchases",
			Target = 1,
			ExpReward = 40,
		},
		{
			Id = "Roll100",
			DisplayName = "\u{30ED}\u{30FC}\u{30EB}\u{3059}\u{308B} x100",
			DisplayNameEn = "Roll x100",
			ProgressType = "TotalRolls",
			Target = 100,
			ExpReward = 90,
		},
		{
			Id = "GetLegend3",
			DisplayName = "\u{30EC}\u{30B8}\u{30A7}\u{30F3}\u{30C9}\u{3092}3\u{4F53}\u{5165}\u{624B}",
			DisplayNameEn = "Obtain 3 Legends",
			ProgressType = "LegendaryObtained",
			Target = 3,
			ExpReward = 80,
		},
		{
			Id = "PlayRaid1",
			DisplayName = "\u{30EC}\u{30A4}\u{30C9}\u{3092}1\u{56DE}\u{30D7}\u{30EC}\u{30A4}",
			DisplayNameEn = "Play 1 raid",
			ProgressType = "RaidPlays",
			Target = 1,
			ExpReward = 55,
		},
		{
			Id = "ClearDungeon1",
			DisplayName = "\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3092}1\u{56DE}\u{30AF}\u{30EA}\u{30A2}",
			DisplayNameEn = "Clear 1 dungeon",
			ProgressType = "DungeonClears",
			Target = 1,
			ExpReward = 55,
		},
		{
			Id = "GetMythic1",
			DisplayName = "\u{30DF}\u{30B7}\u{30C3}\u{30AF}\u{3092}1\u{4F53}\u{5165}\u{624B}",
			DisplayNameEn = "Obtain 1 Mythic",
			ProgressType = "MythicObtained",
			Target = 1,
			ExpReward = 95,
		},
		{
			Id = "GetSP1",
			DisplayName = "SP\u{3092}1\u{4F53}\u{5165}\u{624B}",
			DisplayNameEn = "Obtain 1 SP",
			ProgressType = "SPObtained",
			Target = 1,
			ExpReward = 110,
		},
	},
}

function SeasonPassConfig.GetCurrentLevel(expAmount)
	local normalizedExp = math.max(math.floor(tonumber(expAmount) or 0), 0)
	return math.clamp(math.floor(normalizedExp / SeasonPassConfig.XPPerLevel) + 1, 1, SeasonPassConfig.MaxLevel)
end

function SeasonPassConfig.GetLevelStartExp(level)
	local normalizedLevel = math.clamp(math.floor(tonumber(level) or 1), 1, SeasonPassConfig.MaxLevel)
	return (normalizedLevel - 1) * SeasonPassConfig.XPPerLevel
end

function SeasonPassConfig.GetLevelEndExp(level)
	local normalizedLevel = math.clamp(math.floor(tonumber(level) or 1), 1, SeasonPassConfig.MaxLevel)
	if normalizedLevel >= SeasonPassConfig.MaxLevel then
		return SeasonPassConfig.GetLevelStartExp(SeasonPassConfig.MaxLevel)
	end
	return normalizedLevel * SeasonPassConfig.XPPerLevel
end

function SeasonPassConfig.GetRewardForLevel(level)
	for _, entry in ipairs(SeasonPassConfig.Rewards) do
		if entry.Level == level then
			return entry
		end
	end
	return nil
end

function SeasonPassConfig.GetDailyMissionPool()
	return SeasonPassConfig.DailyMissionPool
end

return SeasonPassConfig

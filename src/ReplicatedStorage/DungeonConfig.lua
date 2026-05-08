local DungeonConfig = {
	DefaultSkillCooldown = 4,
	MaxTeamSize = 3,
	Stages = {
		{
			Id = "FrierenDungeon",
			DisplayName = "\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}",
			DisplayNameEn = "Frieren Dungeon",
			Description = "\u{30B9}\u{30D4}\u{30FC}\u{30C9}\u{9806}\u{306E}\u{30BF}\u{30FC}\u{30F3}\u{30D0}\u{30C8}\u{30EB}\u{3002}\u{30B9}\u{30C6}\u{30FC}\u{30B8}\u{30AF}\u{30EA}\u{30A2}\u{6642}20%\u{3067}\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "A speed-based turn battle. Clearing the stage gives a 20% chance to obtain Frieren.",
			RewardModelName = "Frieren",
			RewardChance = 0.20,
			EnemyModelNames = {
				"IchigoWhite",
				"Fern",
				"Luffy",
			},
		},
		{
			Id = "GarakutaDungeon",
			DisplayName = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}",
			DisplayNameEn = "Scrap Dungeon",
			Description = "\u{5EC3}\u{6750}\u{3068}\u{5371}\u{967A}\u{306A}\u{5EC3}\u{5177}\u{304C}\u{3046}\u{3054}\u{3081}\u{304F}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3002}\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{7D20}\u{6750}\u{3092}\u{96C6}\u{3081}\u{3066}\u{5F37}\u{529B}\u{306A}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{306B}\u{3064}\u{306A}\u{3052}\u{3088}\u{3046}\u{3002}",
			DescriptionEn = "A junk-filled dungeon packed with dangerous scrap. Gather scrap materials for a powerful craft.",
			RewardModelName = "",
			RewardChance = 0,
			EnemyModelNames = {
				"Twice",
				"Kaneki",
				"Reze",
			},
			ExtraRewards = {
				{
					Type = "Item",
					ItemId = "ScrapGlove",
					Amount = 1,
					Chance = 0.50,
				},
				{
					Type = "Item",
					ItemId = "ScrapShard",
					Amount = 5,
					Chance = 1,
				},
				{
					Type = "Item",
					ItemId = "ActaProof",
					Amount = 1,
					Chance = 0.05,
				},
			},
		},
	},
}

function DungeonConfig.GetDefaultStage()
	return DungeonConfig.Stages[1]
end

function DungeonConfig.GetStageById(stageId)
	for _, stage in ipairs(DungeonConfig.Stages) do
		if stage.Id == stageId then
			return stage
		end
	end
	return nil
end

return DungeonConfig

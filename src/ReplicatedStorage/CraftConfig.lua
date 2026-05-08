local CraftConfig = {
	Recipes = {
		{
			Id = "HogyokuRecipe",
			DisplayName = "\u{5D29}\u{7389}",
			DisplayNameEn = "Hogyoku",
			Description = "\u{7981}\u{65AD}\u{306E}\u{7D20}\u{6750}\u{3092}\u{96C6}\u{3081}\u{3066}\u{3001}\u{85CD}\u{67D3}\u{3078}\u{306E}\u{9053}\u{3092}\u{958B}\u{304F}\u{3002}",
			DescriptionEn = "Gather the forbidden materials and open the path to Aizen.",
			ResultItemId = "Hogyoku",
			ResultAmount = 1,
			PreviewModelName = "Aizen",
			RequiredCharacters = {
				{ ModelName = "UraharaKisuke", Count = 1 },
				{ ModelName = "IchigoWhite", Count = 3 },
				{ ModelName = "Byakuya", Count = 5 },
			},
			Quest = {
				Id = "AizenQuest",
				DisplayName = "\u{85CD}\u{67D3}\u{89E3}\u{653E}\u{30AF}\u{30A8}\u{30B9}\u{30C8}",
				DisplayNameEn = "Aizen Awakening Quest",
				RewardModelName = "Aizen",
				Objectives = {
					{
						Id = "Rolls",
						DisplayName = "\u{30ED}\u{30FC}\u{30EB}\u{3059}\u{308B}",
						DisplayNameEn = "Roll",
						Target = 100,
						ProgressType = "TotalRolls",
					},
					{
						Id = "PotionPurchases",
						DisplayName = "\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{3092}\u{8CFC}\u{5165}\u{3059}\u{308B}",
						DisplayNameEn = "Purchase any Luck Potion",
						Target = 3,
						ProgressType = "PotionPurchases",
					},
					{
						Id = "GojoRaid",
						DisplayName = "\u{4E94}\u{6761}\u{609F}\u{30EC}\u{30A4}\u{30C9}\u{3092}\u{30AF}\u{30EA}\u{30A2}\u{3059}\u{308B}",
						DisplayNameEn = "Clear the Gojo Raid",
						Target = 1,
						ProgressType = "GojoRaidClears",
					},
					{
						Id = "FrierenDungeon",
						DisplayName = "\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3092}\u{30AF}\u{30EA}\u{30A2}\u{3059}\u{308B}",
						DisplayNameEn = "Clear the Frieren Dungeon",
						Target = 3,
						ProgressType = "FrierenDungeonClears",
					},
				},
			},
		},
		{
			Id = "RudoRecipe",
			DisplayName = "\u{5EC3}\u{5177}\u{5C11}\u{5E74}\u{30EB}\u{30AB}",
			DisplayNameEn = "Luka Scrapborne",
			Description = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3067}\u{96C6}\u{3081}\u{305F}\u{7D20}\u{6750}\u{304B}\u{3089}\u{5EC3}\u{5177}\u{5C11}\u{5E74}\u{30EB}\u{30AB}\u{3092}\u{751F}\u{307F}\u{51FA}\u{3059}\u{3002}",
			DescriptionEn = "Craft Luka Scrapborne from materials gathered in the Scrap Dungeon.",
			ResultModelName = "Rudo",
			PreviewModelName = "Rudo",
			RequiredItems = {
				{ ItemId = "ScrapGlove", Count = 2 },
				{ ItemId = "ScrapShard", Count = 25 },
				{ ItemId = "ActaProof", Count = 1 },
			},
		},
	},
}

function CraftConfig.GetRecipes()
	return CraftConfig.Recipes
end

function CraftConfig.GetRecipeById(recipeId)
	for _, recipe in ipairs(CraftConfig.Recipes) do
		if recipe.Id == recipeId then
			return recipe
		end
	end
	return nil
end

function CraftConfig.GetPrimaryRecipe()
	return CraftConfig.Recipes[1]
end

return CraftConfig

local TitleConfig = {
	ItemDefinitions = {
		LuckPotion30m = {
			DisplayName = "\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}30min",
			DisplayNameEn = "Luck Potion 30m",
			DurationSeconds = 30 * 60,
			LuckPercent = 25,
			IconImage = "rbxassetid://121827366236923",
			Description = "\u{30ED}\u{30FC}\u{30EB}\u{30E9}\u{30C3}\u{30AF}\u{3092}30\u{5206}\u{9593}\u{4E0A}\u{6607}\u{3055}\u{305B}\u{308B}\u{3002}",
			DescriptionEn = "Boosts roll luck for 30 minutes.",
		},
		LuckPotion1h = {
			DisplayName = "\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}1h",
			DisplayNameEn = "Luck Potion 1H",
			DurationSeconds = 60 * 60,
			LuckPercent = 50,
			IconImage = "rbxassetid://117925523222082",
			Description = "\u{30ED}\u{30FC}\u{30EB}\u{30E9}\u{30C3}\u{30AF}\u{3092}1\u{6642}\u{9593}\u{4E0A}\u{6607}\u{3055}\u{305B}\u{308B}\u{3002}",
			DescriptionEn = "Boosts roll luck for 1 hour.",
		},
		Hogyoku = {
			DisplayName = "\u{5D29}\u{7389}",
			DisplayNameEn = "Hogyoku",
			IconImage = "",
			Description = "\u{85CD}\u{67D3}\u{89E3}\u{653E}\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{3092}\u{958B}\u{304F}\u{7279}\u{5225}\u{306A}\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{3002}",
			DescriptionEn = "A special item that unlocks the Aizen quest.",
		},
		LelouchPotion = {
			DisplayName = "\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}",
			DisplayNameEn = "Lelouch Potion",
			IconImage = "rbxassetid://84292776729814",
			UseAction = "GrantSpecialRoll",
			RollMode = "Lelouch",
			RollCharges = 1,
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30ED}\u{30FC}\u{30EB}\u{3092}1\u{56DE}\u{5F15}\u{3051}\u{308B}\u{3002}",
			DescriptionEn = "Use it to gain 1 Lelouch Roll.",
		},
		ScrapGlove = {
			DisplayName = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{624B}\u{888B}",
			DisplayNameEn = "Scrap Glove",
			IconImage = "",
			Description = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3067}\u{624B}\u{306B}\u{5165}\u{308B}\u{7279}\u{6B8A}\u{306A}\u{7D20}\u{6750}\u{3002}",
			DescriptionEn = "A special material found in the Scrap Dungeon.",
		},
		ScrapShard = {
			DisplayName = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{306E}\u{304B}\u{3051}\u{3089}",
			DisplayNameEn = "Scrap Fragment",
			IconImage = "",
			Description = "\u{5EC3}\u{6750}\u{304B}\u{3089}\u{751F}\u{307E}\u{308C}\u{305F}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{7D20}\u{6750}\u{3002}",
			DescriptionEn = "A crafting fragment born from broken scrap.",
		},
		ActaProof = {
			DisplayName = "\u{30A2}\u{30AF}\u{30BF}\u{306E}\u{8A3C}",
			DisplayNameEn = "Acta Proof",
			IconImage = "",
			Description = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{306E}\u{6DF1}\u{90E8}\u{3067}\u{3054}\u{304F}\u{307E}\u{308C}\u{306B}\u{624B}\u{306B}\u{5165}\u{308B}\u{8A3C}\u{3002}",
			DescriptionEn = "A rare proof obtained from deep within the Scrap Dungeon.",
		},
		Quick10Roll = {
			DisplayName = "\u{30AF}\u{30A4}\u{30C3}\u{30AF}10\u{9023}",
			DisplayNameEn = "Quick 10 Roll",
			IconImage = "",
			UseAction = "QuickMultiRoll",
			RollCount = 10,
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30A2}\u{30CB}\u{30E1}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{306A}\u{3057}\u{3067}10\u{9023}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{4E00}\u{77AC}\u{3067}\u{5B9F}\u{884C}\u{3059}\u{308B}\u{3002}",
			DescriptionEn = "Instantly performs a 10-pull without playing the full roll animation.",
		},
		Quick30Roll = {
			DisplayName = "\u{30AF}\u{30A4}\u{30C3}\u{30AF}30\u{9023}",
			DisplayNameEn = "Quick 30 Roll",
			IconImage = "",
			UseAction = "QuickMultiRoll",
			RollCount = 30,
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30A2}\u{30CB}\u{30E1}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{306A}\u{3057}\u{3067}30\u{9023}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{4E00}\u{77AC}\u{3067}\u{5B9F}\u{884C}\u{3059}\u{308B}\u{3002}",
			DescriptionEn = "Instantly performs a 30-pull without playing the full roll animation.",
		},
		Quick50Roll = {
			DisplayName = "\u{30AF}\u{30A4}\u{30C3}\u{30AF}50\u{9023}",
			DisplayNameEn = "Quick 50 Roll",
			IconImage = "",
			UseAction = "QuickMultiRoll",
			RollCount = 50,
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30A2}\u{30CB}\u{30E1}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{306A}\u{3057}\u{3067}50\u{9023}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{4E00}\u{77AC}\u{3067}\u{5B9F}\u{884C}\u{3059}\u{308B}\u{3002}",
			DescriptionEn = "Instantly performs a 50-pull without playing the full roll animation.",
		},
		AutoRollGift = {
			DisplayName = "\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "Auto Roll Ticket",
			IconImage = "",
			UseAction = "GrantPremiumOwnership",
			EntitlementKey = "AutoRoll",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{6C38}\u{7D9A}\u{89E3}\u{653E}\u{3059}\u{308B}\u{3002}",
			DescriptionEn = "Use it to permanently unlock Auto Roll.",
		},
		QuickRollGift = {
			DisplayName = "\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "Quick Roll Ticket",
			IconImage = "",
			UseAction = "GrantPremiumOwnership",
			EntitlementKey = "QuickRoll",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{6C38}\u{7D9A}\u{89E3}\u{653E}\u{3059}\u{308B}\u{3002}",
			DescriptionEn = "Use it to permanently unlock Quick Roll.",
		},
		DoubleCurrencyGift = {
			DisplayName = "\u{4E8C}\u{500D}\u{901A}\u{8CA8}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "Double Currency Ticket",
			IconImage = "",
			UseAction = "GrantPremiumOwnership",
			EntitlementKey = "DoubleCurrency",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{5168}\u{901A}\u{8CA8}\u{306E}\u{7372}\u{5F97}\u{91CF}\u{3092}\u{6C38}\u{7D9A}\u{3067}2\u{500D}\u{306B}\u{3059}\u{308B}\u{3002}",
			DescriptionEn = "Use it to permanently double earned currencies.",
		},
		StarterPackGift = {
			DisplayName = "\u{30B9}\u{30BF}\u{30FC}\u{30BF}\u{30FC}\u{30D1}\u{30C3}\u{30AF}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "Starter Pack Ticket",
			IconImage = "",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "StarterPack",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{30B9}\u{30BF}\u{30FC}\u{30BF}\u{30FC}\u{30D1}\u{30C3}\u{30AF}\u{306E}\u{5831}\u{916C}\u{3092}\u{53D7}\u{3051}\u{53D6}\u{308C}\u{308B}\u{3002}",
			DescriptionEn = "Use it to claim the Starter Pack rewards.",
		},
		ShardPack100Gift = {
			DisplayName = "\u{304B}\u{3051}\u{3089}100\u{500B}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "100 Shards Ticket",
			IconImage = "rbxassetid://83886571953474",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "ShardPack100",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{304B}\u{3051}\u{3089}100\u{500B}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "Use it to claim 100 shards.",
		},
		ShardPack500Gift = {
			DisplayName = "\u{304B}\u{3051}\u{3089}500\u{500B}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "500 Shards Ticket",
			IconImage = "rbxassetid://83886571953474",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "ShardPack500",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{304B}\u{3051}\u{3089}500\u{500B}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "Use it to claim 500 shards.",
		},
		ShardPack1000Gift = {
			DisplayName = "\u{304B}\u{3051}\u{3089}1000\u{500B}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "1000 Shards Ticket",
			IconImage = "rbxassetid://83886571953474",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "ShardPack1000",
			Description = "\u{4F7F}\u{3046}\u{3068}\u{304B}\u{3051}\u{3089}1000\u{500B}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "Use it to claim 1000 shards.",
		},
		JJKCoinPack10Gift = {
			DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}10\u{679A}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "10 JJK Coins Ticket",
			IconImage = "rbxassetid://123408411536618",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "JJKCoinPack10",
			Description = "\u{4F7F}\u{3046}\u{3068}JJK\u{30B3}\u{30A4}\u{30F3}10\u{679A}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "Use it to claim 10 JJK Coins.",
		},
		JJKCoinPack50Gift = {
			DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}50\u{679A}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "50 JJK Coins Ticket",
			IconImage = "rbxassetid://123408411536618",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "JJKCoinPack50",
			Description = "\u{4F7F}\u{3046}\u{3068}JJK\u{30B3}\u{30A4}\u{30F3}50\u{679A}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "Use it to claim 50 JJK Coins.",
		},
		JJKCoinPack100Gift = {
			DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}100\u{679A}\u{30C1}\u{30B1}\u{30C3}\u{30C8}",
			DisplayNameEn = "100 JJK Coins Ticket",
			IconImage = "rbxassetid://123408411536618",
			UseAction = "GrantConfiguredRewards",
			RewardBundleId = "JJKCoinPack100",
			Description = "\u{4F7F}\u{3046}\u{3068}JJK\u{30B3}\u{30A4}\u{30F3}100\u{679A}\u{3092}\u{7372}\u{5F97}\u{3002}",
			DescriptionEn = "Use it to claim 100 JJK Coins.",
		},
	},

	CurrencyDefinitions = {
		Shards = {
			DisplayName = "\u{304B}\u{3051}\u{3089}",
			DisplayNameEn = "Shards",
			IconImage = "rbxassetid://83886571953474",
		},
		JJK = {
			DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}",
			DisplayNameEn = "JJK Coins",
			IconImage = "rbxassetid://123408411536618",
		},
		PVP = {
			DisplayName = "PVP\u{30B3}\u{30A4}\u{30F3}",
			DisplayNameEn = "PVP Coins",
			IconImage = "",
		},
	},

	LeaderboardReward = {
		RewardModelName = "Kirara",
		TopRankRequired = 1,
	},

	Titles = {
		{
			Id = "FrierenLegacy",
			DisplayName = "\u{846C}\u{9001}\u{306E}\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}",
			DisplayNameEn = "Frieren of Farewell",
			Description = "\u{300C}\u{3082}\u{3046}\u{3001}\u{6B74}\u{53F2}\u{306B}\u{79C1}\u{306E}\u{540D}\u{306F}\u{5341}\u{5206}\u{523B}\u{307E}\u{308C}\u{3066}\u{3044}\u{308B}\u{3088}\u{300D}",
			DescriptionEn = "\"My name is already etched deeply enough into history.\"",
			UnlockDescription = "\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3092}5\u{56DE}\u{30AF}\u{30EA}\u{30A2}\u{3001}\u{307E}\u{305F}\u{306F}\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}\u{3092}\u{7372}\u{5F97}",
			UnlockDescriptionEn = "Clear the Frieren Dungeon 5 times or obtain Frieren.",
			LuckPercent = 75,
		},
		{
			Id = "SukunaVessel",
			DisplayName = "\u{4E21}\u{9762}\u{5BBF}\u{513A}\u{306E}\u{5668}",
			DisplayNameEn = "Vessel of Two Faces",
			Description = "\u{300C}\u{81EA}\u{5206}\u{304C}\u{6B7B}\u{306C}\u{6642}\u{306E}\u{3053}\u{3068}\u{306F}\u{5206}\u{304B}\u{3089}\u{3093}\u{3051}\u{3069}\u{3001}\u{751F}\u{304D}\u{69D8}\u{3067}\u{5F8C}\u{6094}\u{306F}\u{3057}\u{305F}\u{304F}\u{306A}\u{3044}\u{300D}",
			DescriptionEn = "\"I may not know how I'll die, but I don't want to regret how I lived.\"",
			UnlockDescription = "\u{864E}\u{6756}\u{60A0}\u{4EC1}\u{3092}2\u{4F53}\u{7372}\u{5F97}",
			UnlockDescriptionEn = "Obtain Yuji Itadori 2 times.",
			LuckPercent = 10,
			EnablesSukunaRoll = true,
		},
		{
			Id = "WhiteKing",
			DisplayName = "\u{672C}\u{80FD}\u{3092}\u{7D71}\u{3079}\u{308B}\u{300C}\u{738B}\u{300D}",
			DisplayNameEn = "The King of Instinct",
			Description = "\u{300C}\u{76F8}\u{68D2}\u{3001}\u{3066}\u{3081}\u{30FC}\u{304C}\u{99AC}\u{306B}\u{306A}\u{3093}\u{306A}\u{3089}\u{3001}\u{4FFA}\u{304C}\u{738B}\u{306B}\u{306A}\u{3063}\u{3066}\u{3084}\u{308B}\u{3088}\u{300D}",
			DescriptionEn = "\"Partner, if you're going to be the horse, I'll become the king.\"",
			UnlockDescription = "\u{767D}\u{4E00}\u{8B77}\u{3092}5\u{4F53}\u{7372}\u{5F97}",
			UnlockDescriptionEn = "Obtain White Reaper 5 times.",
			LuckPercent = 50,
		},
		{
			Id = "KarakuraCandyShop",
			DisplayName = "\u{7A7A}\u{5EA7}\u{753A}\u{306E}\u{3057}\u{304C}\u{306A}\u{3044}\u{99C4}\u{83D3}\u{5B50}\u{5C4B}",
			DisplayNameEn = "The Quiet Candy Shop of Karakura",
			Description = "\u{300C}\u{6B7B}\u{306B}\u{306B}\u{3044}\u{304F}\u{7406}\u{7531}\u{306B}\u{4ED6}\u{4EBA}\u{3092}\u{4F7F}\u{3046}\u{306A}\u{3088}\u{3002}\u{300D}",
			DescriptionEn = "\"Don't use other people as your reason to go die.\"",
			UnlockDescription = "\u{6D66}\u{539F}\u{559C}\u{52A9}\u{3092}3\u{4F53}\u{7372}\u{5F97}",
			UnlockDescriptionEn = "Obtain Kisuke Urahara 3 times.",
			ProcItemId = "LuckPotion1h",
			ProcChance = 0.005,
		},
		{
			Id = "TempestAllianceLeader",
			DisplayName = "\u{30C6}\u{30F3}\u{30DA}\u{30B9}\u{30C8}\u{76DF}\u{4E3B}",
			DisplayNameEn = "Tempest Alliance Leader",
			Description = "\u{30C9}\u{30ED}\u{30C3}\u{30D7}\u{7387}\u{3092}\u{64CD}\u{308B}\u{540C}\u{76DF}\u{306E}\u{4E3B}\u{3002}",
			DescriptionEn = "The leader of an alliance that bends drop rates to its will.",
			UnlockDescription = "PVP\u{30B3}\u{30A4}\u{30F3}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3067}\u{8CFC}\u{5165}",
			UnlockDescriptionEn = "Purchased from the PVP coin shop.",
			DropRateMultiplier = 1.5,
		},
		{
			Id = "PromisedVictoryBlade",
			DisplayName = "\u{7D04}\u{675F}\u{3055}\u{308C}\u{305F}\u{52DD}\u{5229}\u{306E}\u{5263}",
			DisplayNameEn = "The Promised Sword of Victory",
			Description = "\u{300C}\u{554F}\u{304A}\u{3046}\u{3002}\u{8CB4}\u{65B9}\u{304C}\u{3001}\u{79C1}\u{306E}\u{30DE}\u{30B9}\u{30BF}\u{30FC}\u{304B}\u{300D}",
			DescriptionEn = "\"I ask of you. Are you my master?\"",
			UnlockDescription = "\u{738B}\u{5263}\u{306E}\u{5C11}\u{5973}\u{9A0E}\u{58EB}\u{3092}3\u{4F53}\u{7372}\u{5F97}",
			UnlockDescriptionEn = "Obtain Royal Blade Maiden 3 times.",
			LuckPercent = 100,
		},
	},
}

function TitleConfig.GetTitles()
	return TitleConfig.Titles
end

function TitleConfig.GetTitleById(titleId)
	for _, title in ipairs(TitleConfig.Titles) do
		if title.Id == titleId then
			return title
		end
	end
	return nil
end

function TitleConfig.GetItemDefinition(itemId)
	return TitleConfig.ItemDefinitions[itemId]
end

function TitleConfig.GetCurrencyDefinition(currencyName)
	return TitleConfig.CurrencyDefinitions[currencyName]
end

return TitleConfig

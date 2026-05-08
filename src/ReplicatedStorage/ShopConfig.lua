local ShopConfig = {
	MainShop = {
		Id = "UraharaShop",
		DisplayName = "\u{6D66}\u{539F}\u{5546}\u{5E97}",
		DisplayNameEn = "Urahara Shop",
		Currency = "Shards",
		Items = {
			{
				Id = "LuckPotion30m",
				DisplayName = "\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}30min",
				DisplayNameEn = "Luck Potion 30m",
				Price = 500,
				ProductType = "Item",
				RewardItemId = "LuckPotion30m",
				RewardAmount = 1,
			},
			{
				Id = "LuckPotion1h",
				DisplayName = "\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}1h",
				DisplayNameEn = "Luck Potion 1H",
				Price = 900,
				ProductType = "Item",
				RewardItemId = "LuckPotion1h",
				RewardAmount = 1,
			},
			{
				Id = "LelouchPotionShards",
				DisplayName = "\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}",
				DisplayNameEn = "Lelouch Potion",
				Description = "\u{4F7F}\u{3046}\u{3068}\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30ED}\u{30FC}\u{30EB}\u{304C}1\u{56DE}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}",
				DescriptionEn = "Use it to unlock 1 Lelouch Roll.",
				Price = 1000,
				ProductType = "Item",
				RewardItemId = "LelouchPotion",
				RewardAmount = 1,
			},
			{
				Id = "UraharaKisuke",
				DisplayName = "\u{559C}\u{52A9}\u{30A6}\u{30E9}\u{30CF}\u{30E9}",
				DisplayNameEn = "Kisuke Urahara",
				Price = 5000,
				ProductType = "Character",
				RewardModelName = "UraharaKisuke",
			},
		},
	},

	EventShops = {
		{
			Id = "JJKEventShop",
			DisplayName = "JJK\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{30B7}\u{30E7}\u{30C3}\u{30D7}",
			DisplayNameEn = "JJK Event Shop",
			Currency = "JJK",
			Items = {
				{
					Id = "JJKLuckPotion1h",
					DisplayName = "\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}1h",
					DisplayNameEn = "Luck Potion 1H",
					Price = 50,
					ProductType = "Item",
					RewardItemId = "LuckPotion1h",
					RewardAmount = 1,
				},
				{
					Id = "LelouchPotionJJK",
					DisplayName = "\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}",
					DisplayNameEn = "Lelouch Potion",
					Description = "\u{4F7F}\u{3046}\u{3068}\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30ED}\u{30FC}\u{30EB}\u{304C}1\u{56DE}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}",
					DescriptionEn = "Use it to unlock 1 Lelouch Roll.",
					Price = 100,
					ProductType = "Item",
					RewardItemId = "LelouchPotion",
					RewardAmount = 1,
				},
				{
					Id = "YujiItadori",
					DisplayName = "\u{60A0}\u{4EC1}\u{30A4}\u{30BF}\u{30C9}\u{30EA}",
					DisplayNameEn = "Yuji Itadori",
					Price = 1000,
					ProductType = "Character",
					RewardModelName = "YujiItadori",
				},
			},
		},
		{
			Id = "PVPShop",
			DisplayName = "PVP\u{30B3}\u{30A4}\u{30F3}\u{30B7}\u{30E7}\u{30C3}\u{30D7}",
			DisplayNameEn = "PVP Coin Shop",
			Currency = "PVP",
			Items = {
				{
					Id = "Rimuru",
					DisplayName = "\u{30EA}\u{30E0}\u{30EB}",
					DisplayNameEn = "Rimuru",
					Description = "PVP\u{30B3}\u{30A4}\u{30F3}\u{3067}\u{8CFC}\u{5165}\u{3067}\u{304D}\u{308B}\u{9650}\u{5B9A}\u{30AD}\u{30E3}\u{30E9}\u{3002}",
					DescriptionEn = "A limited character purchasable with PVP coins.",
					Price = 50,
					ProductType = "Character",
					RewardModelName = "Rimuru",
				},
				{
					Id = "TempestAllianceLeader",
					DisplayName = "\u{79F0}\u{53F7}\u{300C}\u{30C6}\u{30F3}\u{30DA}\u{30B9}\u{30C8}\u{76DF}\u{4E3B}\u{300D}",
					DisplayNameEn = "Title: Tempest Alliance Leader",
					Description = "\u{88C5}\u{5099}\u{3059}\u{308B}\u{3068}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3068}\u{30EC}\u{30A4}\u{30C9}\u{306E}\u{30C9}\u{30ED}\u{30C3}\u{30D7}\u{7387}\u{304C}1.5\u{500D}\u{3002}",
					DescriptionEn = "Equip it to multiply dungeon and raid drop rates by 1.5.",
					Price = 25,
					ProductType = "Title",
					RewardTitleId = "TempestAllianceLeader",
				},
				{
					Id = "LelouchPotionPVP",
					DisplayName = "\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}",
					DisplayNameEn = "Lelouch Potion",
					Description = "\u{4F7F}\u{3046}\u{3068}\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30ED}\u{30FC}\u{30EB}\u{304C}1\u{56DE}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}",
					DescriptionEn = "Use it to unlock 1 Lelouch Roll.",
					Price = 10,
					ProductType = "Item",
					RewardItemId = "LelouchPotion",
					RewardAmount = 1,
				},
			},
		},
	},

	PremiumShop = {
		Id = "GamePassShop",
		DisplayName = "\u{30B2}\u{30FC}\u{30E0}\u{30D1}\u{30B9}",
		DisplayNameEn = "Game Passes",
		Currency = "Robux",
		Items = {
			{
				Id = "ShardPack100",
				DisplayName = "\u{304B}\u{3051}\u{3089}100\u{500B}",
				DisplayNameEn = "100 Shards",
				Description = "\u{3059}\u{3050}\u{306B}\u{304B}\u{3051}\u{3089}\u{3092}100\u{500B}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Get 100 shards instantly.",
				Price = 5,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583625326,
				GiftProductId = 3583678538,
				Rewards = {
					{ Type = "Currency", Currency = "Shards", Amount = 100 },
				},
			},
			{
				Id = "ShardPack500",
				DisplayName = "\u{304B}\u{3051}\u{3089}500\u{500B}",
				DisplayNameEn = "500 Shards",
				Description = "\u{304B}\u{3051}\u{3089}\u{3092}500\u{500B}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Get 500 shards instantly.",
				Price = 25,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583625563,
				GiftProductId = 3583678699,
				Rewards = {
					{ Type = "Currency", Currency = "Shards", Amount = 500 },
				},
			},
			{
				Id = "ShardPack1000",
				DisplayName = "\u{304B}\u{3051}\u{3089}1000\u{500B}",
				DisplayNameEn = "1000 Shards",
				Description = "\u{304B}\u{3051}\u{3089}\u{3092}1000\u{500B}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Get 1000 shards instantly.",
				Price = 50,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583625933,
				GiftProductId = 3583678818,
				Rewards = {
					{ Type = "Currency", Currency = "Shards", Amount = 1000 },
				},
			},
			{
				Id = "JJKCoinPack10",
				DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}10\u{679A}",
				DisplayNameEn = "10 JJK Coins",
				Description = "JJK\u{30B3}\u{30A4}\u{30F3}\u{3092}10\u{679A}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Get 10 JJK Coins.",
				Price = 5,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583626043,
				GiftProductId = 3583678901,
				Rewards = {
					{ Type = "Currency", Currency = "JJK", Amount = 10 },
				},
			},
			{
				Id = "JJKCoinPack50",
				DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}50\u{679A}",
				DisplayNameEn = "50 JJK Coins",
				Description = "JJK\u{30B3}\u{30A4}\u{30F3}\u{3092}50\u{679A}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Get 50 JJK Coins.",
				Price = 25,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583626163,
				GiftProductId = 3583679048,
				Rewards = {
					{ Type = "Currency", Currency = "JJK", Amount = 50 },
				},
			},
			{
				Id = "JJKCoinPack100",
				DisplayName = "JJK\u{30B3}\u{30A4}\u{30F3}100\u{679A}",
				DisplayNameEn = "100 JJK Coins",
				Description = "JJK\u{30B3}\u{30A4}\u{30F3}\u{3092}100\u{679A}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Get 100 JJK Coins.",
				Price = 50,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583626261,
				GiftProductId = 3583679127,
				Rewards = {
					{ Type = "Currency", Currency = "JJK", Amount = 100 },
				},
			},
			{
				Id = "AutoRoll",
				DisplayName = "\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}",
				DisplayNameEn = "Auto Roll",
				Description = "\u{30ED}\u{30FC}\u{30EB}\u{753B}\u{9762}\u{3067}\u{81EA}\u{52D5}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{30AA}\u{30F3}/\u{30AA}\u{30D5}\u{3067}\u{304D}\u{308B}\u{6C38}\u{7D9A}\u{6A5F}\u{80FD}\u{3002}",
				DescriptionEn = "A permanent feature that lets you toggle auto rolling on the roll screen.",
				Price = 50,
				PurchaseKind = "GamePass",
				GamePassId = 1820960650,
				EntitlementKey = "AutoRoll",
				GiftProductId = 3583679241,
				Rewards = {
					{ Type = "PremiumOwnership", EntitlementKey = "AutoRoll" },
				},
			},
			{
				Id = "QuickRoll",
				DisplayName = "\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}",
				DisplayNameEn = "Quick Roll",
				Description = "\u{30ED}\u{30FC}\u{30EB}\u{30A2}\u{30CB}\u{30E1}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{3092}\u{30B9}\u{30AD}\u{30C3}\u{30D7}\u{3067}\u{304D}\u{308B}\u{6C38}\u{7D9A}\u{6A5F}\u{80FD}\u{3002}",
				DescriptionEn = "A permanent feature that lets you skip roll animations.",
				Price = 100,
				PurchaseKind = "GamePass",
				GamePassId = 0,
				EntitlementKey = "QuickRoll",
				GiftProductId = 0,
				Rewards = {
					{ Type = "PremiumOwnership", EntitlementKey = "QuickRoll" },
				},
			},
			{
				Id = "StarterPack",
				DisplayName = "\u{30B9}\u{30BF}\u{30FC}\u{30BF}\u{30FC}\u{30D1}\u{30C3}\u{30AF}",
				DisplayNameEn = "Starter Pack",
				Description = "\u{559C}\u{52A9}\u{30A6}\u{30E9}\u{30CF}\u{30E9}\u{3001}\u{91D8}\u{5D0E}\u{30CE}\u{30D0}\u{30E9}\u{3001}\u{30E9}\u{30C3}\u{30AF}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}1H x5 \u{3092}\u{307E}\u{3068}\u{3081}\u{3066}\u{5165}\u{624B}\u{3002}",
				DescriptionEn = "Get Kisuke Urahara, Nobara Kugi, and 5 Luck Potion 1H in one bundle.",
				Price = 25,
				PurchaseKind = "DeveloperProduct",
				ProductId = 3583626778,
				GiftProductId = 3583679331,
				PreviewModelName = "Nobara",
				Rewards = {
					{ Type = "Character", ModelName = "UraharaKisuke" },
					{ Type = "Character", ModelName = "Nobara" },
					{ Type = "Item", ItemId = "LuckPotion1h", Amount = 5 },
				},
			},
			{
				Id = "DoubleCurrency",
				DisplayName = "\u{4E8C}\u{500D}\u{901A}\u{8CA8}",
				DisplayNameEn = "Double Currency",
				Description = "JJK\u{30B3}\u{30A4}\u{30F3}\u{3084}\u{304B}\u{3051}\u{3089}\u{306A}\u{3069}\u{3001}\u{734D}\u{5F97}\u{3059}\u{308B}\u{901A}\u{8CA8}\u{304C}\u{4E8C}\u{500D}\u{306B}\u{306A}\u{308B}\u{6C38}\u{7D9A}\u{6A5F}\u{80FD}\u{3002}",
				DescriptionEn = "A permanent feature that doubles shards, JJK coins, and other earned currencies.",
				Price = 50,
				PurchaseKind = "GamePass",
				GamePassId = 1818635010,
				EntitlementKey = "DoubleCurrency",
				GiftProductId = 3583679404,
				Rewards = {
					{ Type = "PremiumOwnership", EntitlementKey = "DoubleCurrency" },
				},
			},
		},
	},
}

function ShopConfig.GetMainShop()
	return ShopConfig.MainShop
end

function ShopConfig.GetEventShops()
	return ShopConfig.EventShops
end

function ShopConfig.GetPremiumShop()
	return ShopConfig.PremiumShop
end

function ShopConfig.GetAllShops()
	local shops = {
		ShopConfig.MainShop,
	}
	for _, eventShop in ipairs(ShopConfig.EventShops) do
		shops[#shops + 1] = eventShop
	end
	shops[#shops + 1] = ShopConfig.PremiumShop
	return shops
end

function ShopConfig.FindPremiumItemByMarketplaceId(purchaseKind, marketplaceId)
	local premiumShop = ShopConfig.GetPremiumShop()
	for _, item in ipairs(premiumShop.Items) do
		if purchaseKind == "DeveloperProduct" and item.PurchaseKind == "DeveloperProduct" and tonumber(item.ProductId) == tonumber(marketplaceId) then
			return item
		end
		if purchaseKind == "GamePass" and item.PurchaseKind == "GamePass" and tonumber(item.GamePassId) == tonumber(marketplaceId) then
			return item
		end
	end
	return nil
end

function ShopConfig.FindPremiumReceiptItem(marketplaceId)
	local premiumShop = ShopConfig.GetPremiumShop()
	for _, item in ipairs(premiumShop.Items) do
		if tonumber(item.ProductId) == tonumber(marketplaceId) then
			return item, "ProductId"
		end
		if tonumber(item.GiftProductId) == tonumber(marketplaceId) then
			return item, "GiftProductId"
		end
	end
	return nil, nil
end

return ShopConfig

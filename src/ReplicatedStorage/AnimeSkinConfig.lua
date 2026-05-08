local AnimeSkinConfig = {
	ModelFolderName = "AnimeSkinModels",
	RemoteFunctionName = "RollAnimeSkin",
	InventoryRemoteFunctionName = "GetAnimeInventory",
	StateRemoteFunctionName = "GetAnimeState",
	EquipRemoteFunctionName = "EquipAnimeSkin",
	ProfileRemoteFunctionName = "GetAnimeProfile",
	PurchaseRemoteFunctionName = "PurchaseAnimeShopItem",
	GiftRemoteFunctionName = "AnimeGiftAction",
	TradeRemoteFunctionName = "TradeAnimeAction",
	CraftRemoteFunctionName = "AnimeCraftAction",
	DungeonRemoteFunctionName = "AnimeDungeonAction",
	RaidRemoteFunctionName = "AnimeRaidAction",
	PvpRemoteFunctionName = "AnimePvpAction",
	SeasonPassRemoteFunctionName = "AnimeSeasonPassAction",
	TutorialRemoteFunctionName = "AnimeTutorialAction",
	CodeRemoteFunctionName = "AnimeCodeAction",
	UseItemRemoteFunctionName = "UseAnimeItem",
	EquipTitleRemoteFunctionName = "EquipAnimeTitle",
	LeaderboardRemoteFunctionName = "GetAnimeLeaderboards",
	AdminRemoteFunctionName = "AnimeAdminAction",
	StateUpdatedRemoteEventName = "AnimeStateUpdated",
	SystemMessageRemoteEventName = "AnimeSystemMessage",

	RollCooldown = 1.25,
	RareChanceThreshold = 5,
	RollAnimationDuration = 2.4,

	DataStoreName = "AnimeSkinRngProfilesV1",
	AdminBanDataStoreName = "AnimeSkinRngAdminBansV1",
	AdminAnalyticsDataStoreName = "AnimeSkinRngAdminAnalyticsV1",
	AutoSaveInterval = 60,
	PlaytimeRewardInterval = 300,
	JJKPlaytimeCoinReward = 50,
	JJKRollCoinReward = 1,
	SukunaChargeRequired = 10,

	GameMessageTopic = "AnimeSkinRngGlobalMessage",
	AdminActionTopic = "AnimeSkinRngAdminAction",

	RareCinematicSoundIds = {
		DioTimeStop = "rbxassetid://130196490801655",
		DioTick = "rbxassetid://110628975496464",
		DioShatter = "rbxassetid://140414748697760",
		DioBoom = "",
		GinSlash = "",
		WhiteMask = "",
		LelouchBird = "",
	},

	RareCinematicImageIds = {
		DioCrack = "rbxassetid://16708450790",
		DioBoom = "rbxassetid://132819356930593",
		WhiteMask = "",
	},

	AdminUserIds = {
		4209779541,
	},

	RarityColors = {
		Common = Color3.fromRGB(148, 163, 184),
		Uncommon = Color3.fromRGB(132, 204, 22),
		Rare = Color3.fromRGB(59, 130, 246),
		Epic = Color3.fromRGB(168, 85, 247),
		Legend = Color3.fromRGB(250, 204, 21),
		Mythic = Color3.fromRGB(239, 68, 68),
		SP = Color3.fromRGB(103, 232, 249),
	},

	RarityOrder = {
		Common = 1,
		Uncommon = 2,
		Rare = 3,
		Epic = 4,
		Legend = 5,
		Mythic = 6,
		SP = 7,
	},

	DuplicateShardRewards = {
		Common = 10,
		Uncommon = 20,
		Rare = 25,
		Epic = 50,
		Legend = 75,
		Mythic = 100,
		SP = 125,
	},

	DefaultAttribute = "Neutral",

	AttributeEffectiveness = {
		Fire = {
			Wood = 1.2,
		},
		Water = {
			Fire = 1.2,
		},
		Wood = {
			Water = 1.2,
		},
		Light = {
			Dark = 1.2,
		},
		Dark = {
			Light = 1.2,
		},
	},

	AttributeDefaultsByModelName = {
		Twice = "Dark",
		momo = "Water",
		Luffy = "Water",
		Fern = "Wood",
		Rukia = "Water",
		Isagi = "Light",
		Himmel = "Light",
		IchigoWhite = "Dark",
		Frieren = "Wood",
		UraharaKisuke = "Light",
		YujiItadori = "Light",
		Sukuna = "Dark",
		Kirara = "Light",
		Gojo = "Light",
		Aizen = "Dark",
		Nobara = "Wood",
		Rimuru = "Water",
		Shinra = "Fire",
		Benimaru = "Fire",
		Lelouch = "Dark",
		Kaneki = "Dark",
		Megumin = "Fire",
		Gin = "Light",
		saber = "Light",
		Reze = "Light",
		Rudo = "Dark",
		Ichigo = "Light",
		Orihime = "Water",
		Byakuya = "Light",
		DIO = "Dark",
	},

	SynergyTagDefaultsByModelName = {
		Twice = { "Double" },
		momo = { "Esper" },
		Luffy = { "Captain" },
		Fern = { "Mage" },
		Rukia = { "Ice" },
		Isagi = { "Captain" },
		Himmel = { "Hero" },
		IchigoWhite = { "Reaper" },
		Frieren = { "Mage" },
		UraharaKisuke = { "Shopkeeper", "Reaper" },
		YujiItadori = { "JJK" },
		Sukuna = { "JJK", "CurseKing" },
		Kirara = { "JJK", "Support" },
		Gojo = { "JJK", "RaidBoss" },
		Aizen = { "Reaper", "Hogyoku" },
		Nobara = { "JJK" },
		Rimuru = { "Tempest" },
		Shinra = { "FireForce" },
		Benimaru = { "FireForce" },
		Lelouch = { "Royal" },
		Kaneki = { "Ghoul" },
		Megumin = { "Explosion" },
		Gin = { "Reaper" },
		saber = { "Knight", "Royal" },
		Reze = { "Bomb", "Assassin" },
		Rudo = { "Scrap", "Breaker" },
		Ichigo = { "Reaper" },
		Orihime = { "Reaper", "Support" },
		Byakuya = { "Reaper" },
		DIO = { "TimeStop" },
	},

	SynergyDefinitions = {},

	Characters = {
		{
			DisplayName = "\u{30C0}\u{30D6}\u{30EB}\u{30DE}\u{30F3}",
			DisplayNameEn = "Doublo",
			ModelName = "Twice",
			Rarity = "Common",
			Chance = 35,
			ATK = 48,
			HP = 240,
			SPD = 52,
			Quote = "",
			Skill = {
				Name = "\u{5206}\u{8EAB}\u{500D}\u{5316}",
				NameEn = "Twin Multiply",
				Description = "\u{0032}\u{30BF}\u{30FC}\u{30F3}\u{306E}\u{9593}\u{3001}\u{901A}\u{5E38}\u{653B}\u{6483}\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{304C}\u{0032}\u{500D}\u{306B}\u{306A}\u{308B}\u{3002}",
				DescriptionEn = "For 2 turns, this unit's normal attacks deal double damage.",
				Cooldown = 4,
				EffectId = "TwiceDouble",
			},
		},
		{
			DisplayName = "\u{6843}\u{57CE}\u{30DF}\u{30B3}",
			DisplayNameEn = "Miko Momoshiro",
			ModelName = "momo",
			Rarity = "Uncommon",
			Chance = 24,
			ATK = 58,
			HP = 280,
			SPD = 60,
			Quote = "",
			Skill = {
				Name = "\u{5FF5}\u{52D5}\u{30A4}\u{30F3}\u{30D1}\u{30AF}\u{30C8}",
				NameEn = "Psy Impact",
				Description = "\u{6575}\u{5358}\u{4F53}\u{306B}ATK130%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{3055}\u{3089}\u{306B}\u{5473}\u{65B9}1\u{4EBA}\u{306B}ATK10%UP\u{3092}\u{4ED8}\u{4E0E}\u{3002}",
				DescriptionEn = "Deals 130% ATK damage to one enemy and grants ATK +10% to one ally.",
				Cooldown = 4,
				EffectId = "MomoPsychic",
			},
		},
		{
			DisplayName = "\u{30E9}\u{30D0}\u{30FC}\u{30DC}\u{30FC}\u{30A4}",
			DisplayNameEn = "Rubber Rookie",
			ModelName = "Luffy",
			Rarity = "Rare",
			Chance = 14,
			ATK = 72,
			HP = 340,
			SPD = 68,
			Quote = "",
			Skill = {
				Name = "\u{4F38}\u{7E2E}\u{30D1}\u{30F3}\u{30C1}",
				NameEn = "Elastic Pistol",
				Description = "ATK125%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{3055}\u{3089}\u{306B}50%\u{306E}\u{78BA}\u{7387}\u{3067}\u{3082}\u{3046}\u{4E00}\u{5EA6}170%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Deals 125% ATK damage, then has a 50% chance to deal another 170% ATK hit.",
				Cooldown = 4,
				EffectId = "LuffyPistol",
			},
		},
		{
			DisplayName = "\u{7D2B}\u{6756}\u{30D5}\u{30A7}\u{30EA}\u{30A2}",
			DisplayNameEn = "Feria Violetwand",
			ModelName = "Fern",
			Rarity = "Epic",
			Chance = 10,
			ATK = 86,
			HP = 330,
			SPD = 80,
			Quote = "\u{305E}\u{30EB}\u{30C8}\u{30E9}\u{30FC}\u{30AF}",
			Skill = {
				Name = "\u{9B54}\u{7A7F}\u{5149}",
				NameEn = "Piercing Mana Ray",
				Description = "\u{6575}\u{5168}\u{4F53}\u{306B}ATK75%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Deals damage equal to 75% ATK to all enemies.",
				Cooldown = 4,
				EffectId = "FernZoltraak",
			},
		},
		{
			DisplayName = "\u{96EA}\u{5BAE}\u{30EB}\u{30AB}",
			DisplayNameEn = "Luka Yukimiya",
			ModelName = "Rukia",
			Rarity = "Epic",
			Chance = 6,
			ATK = 80,
			HP = 345,
			SPD = 74,
			Quote = "You are already too late.",
			Skill = {
				Name = "\u{767D}\u{96EA}\u{5203}",
				NameEn = "White Snow Blade",
				Description = "ATK125%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}25%\u{306E}\u{78BA}\u{7387}\u{3067}\u{51CD}\u{7D50}\u{3092}\u{4ED8}\u{4E0E}\u{3002}",
				DescriptionEn = "Deals 125% ATK damage and has a 25% chance to inflict Freeze.",
				Cooldown = 4,
				EffectId = "RukiaSodeNoShirayuki",
			},
		},
		{
			DisplayName = "\u{4E00}\u{6761}\u{30BB}\u{30A4}",
			DisplayNameEn = "Sei Ichijo",
			ModelName = "Isagi",
			Rarity = "Legend",
			Chance = 4,
			ATK = 88,
			HP = 390,
			SPD = 78,
			Quote = "This is the roll everyone was waiting for.",
			Skill = {
				Name = "\u{4FFA}\u{304C}\u{6C7A}\u{3081}\u{308B}",
				NameEn = "I'll Be the Finisher",
				Description = "\u{5473}\u{65B9}\u{5168}\u{54E1}\u{306E}ATK\u{3092}10%\u{30A2}\u{30C3}\u{30D7}\u{3002}",
				DescriptionEn = "Raises all allies' ATK by 10%.",
				Cooldown = 4,
				EffectId = "IsagiStriker",
			},
		},
		{
			DisplayName = "\u{84BC}\u{5263}\u{30D2}\u{30AB}\u{30EB}",
			DisplayNameEn = "Hikaru Blueblade",
			ModelName = "Himmel",
			Rarity = "Legend",
			Chance = 2,
			ATK = 96,
			HP = 380,
			SPD = 86,
			Quote = "\u{6599}\u{91D1}\u{306E}\u{3044}\u{3089}\u{306A}\u{3044}\u{5192}\u{967A}\u{8B5A}\u{3060}\u{3002}",
			QuoteEn = "An adventure story that asks for no fee.",
			Skill = {
				Name = "\u{52C7}\u{8005}\u{65AC}\u{308A}",
				NameEn = "Heroic Cleave",
				Description = "\u{6575}\u{5358}\u{4F53}\u{306B}ATK200%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Deals damage equal to 200% ATK to one enemy.",
				Cooldown = 4,
				EffectId = "HimmelSlash",
			},
		},
		{
			DisplayName = "\u{767D}\u{7FBD}\u{30A4}\u{30C1}\u{30E4}",
			DisplayNameEn = "White Ichiya",
			ModelName = "IchigoWhite",
			Rarity = "Mythic",
			Chance = 1,
			ATK = 108,
			HP = 440,
			SPD = 90,
			Quote = "The sky itself cracked for this pull.",
			Skill = {
				Name = "\u{4FFA}\u{3053}\u{305D}\u{5F71}\u{6708}",
				NameEn = "I Am the Moonblade",
				Description = "\u{6575}\u{5358}\u{4F53}\u{306B}ATK175%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Deals damage equal to 175% ATK to one enemy.",
				Cooldown = 4,
				EffectId = "WhiteIchigoZangetsu",
			},
		},
		{
			DisplayName = "\u{53E4}\u{6756}\u{30D5}\u{30EA}\u{30CA}",
			DisplayNameEn = "Frina Oldwand",
			ModelName = "Frieren",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 112,
			HP = 460,
			SPD = 88,
			Quote = "\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{306E}\u{5965}\u{3067}\u{5F85}\u{3063}\u{3066}\u{3044}\u{308B}\u{3002}",
			QuoteEn = "Waiting deep within the dungeon.",
			Skill = {
				Name = "\u{9B54}\u{7A7F}\u{5149}\u{30FB}\u{53E4}\u{5F0F}",
				NameEn = "Ancient Mana Pierce",
				Description = "\u{6575}\u{5168}\u{4F53}\u{306B}ATK80%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{6B21}\u{306E}\u{653B}\u{6483}\u{306B}10%\u{30D0}\u{30D5}\u{3002}",
				DescriptionEn = "Deals damage equal to 80% ATK to all enemies and boosts this unit's next attack by 10%.",
				Cooldown = 4,
				EffectId = "FrierenZoltraak",
			},
		},
		{
			DisplayName = "\u{6D66}\u{898B}\u{30AD}\u{30B9}\u{30B1}",
			DisplayNameEn = "Kisuke Urami",
			ModelName = "UraharaKisuke",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 102,
			HP = 430,
			SPD = 84,
			Quote = "A special deal from Urahara Shop.",
			Skill = {
				Name = "\u{7D05}\u{59EB}\u{7E1B}\u{9396}",
				NameEn = "Crimson Bind Chain",
				Description = "\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{76F8}\u{624B}1\u{4EBA}\u{306E}SPD\u{3092}20%\u{30C0}\u{30A6}\u{30F3}\u{3057}\u{3001}ATK150%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Reduces one random enemy's SPD by 20% and deals damage equal to 150% ATK.",
				Cooldown = 4,
				EffectId = "UraharaBenihime",
			},
		},
		{
			DisplayName = "\u{864E}\u{5802}\u{30E6}\u{30A6}\u{30DE}",
			DisplayNameEn = "Yuma Torado",
			ModelName = "YujiItadori",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 98,
			HP = 420,
			SPD = 82,
			Quote = "Earned from the JJK event shop.",
			Skill = {
				Name = "\u{9ED2}\u{96F7}\u{6253}",
				NameEn = "Black Flash Strike",
				Description = "\u{6575}\u{5358}\u{4F53}\u{306B}ATK125%\u{3002}90%\u{3067}\u{5225}\u{306E}\u{6575}\u{306B}\u{9023}\u{9396}\u{3001}60%\u{3067}\u{3055}\u{3089}\u{306B}150%\u{3002}",
				DescriptionEn = "Deals 125% ATK to one enemy, then chains to another with 90% chance and to a third with 60% chance for 150% ATK.",
				Cooldown = 4,
				EffectId = "YujiBlackFlash",
			},
		},
		{
			DisplayName = "\u{53CC}\u{9762}\u{30B9}\u{30AF}\u{30CA}\u{30AE}",
			DisplayNameEn = "Sukunagi Twoface",
			ModelName = "Sukuna",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			SpecialRollOnly = true,
			ATK = 116,
			HP = 470,
			SPD = 90,
			Quote = "\u{547A}\u{3044}\u{306E}\u{738B}\u{304C}\u{8987}\u{304F}\u{3002}",
			QuoteEn = "The king of curses descends.",
			Skill = {
				Name = "\u{708E}\u{9580}\u{958B}\u{653E}",
				NameEn = "Open Flame Gate",
				Description = "\u{6575}\u{5168}\u{4F53}\u{306B}ATK75%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{305D}\u{306E}\u{3046}\u{3061}1\u{4EBA}\u{306B}\u{3084}\u{3051}\u{3069}\u{3092}\u{4ED8}\u{4E0E}\u{3057}\u{3001}\u{6B21}\u{306E}\u{884C}\u{52D5}\u{6642}\u{306B}5%\u{5272}\u{5408}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Deals damage equal to 75% ATK to all enemies, burns one of them, and makes that target take 5% max HP damage on its next action.",
				Cooldown = 4,
				EffectId = "SukunaOpen",
			},
		},
		{
			DisplayName = "\u{661F}\u{5BAE}\u{30AD}\u{30E9}\u{30CA}",
			DisplayNameEn = "Kirana Hoshimiya",
			ModelName = "Kirara",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 92,
			HP = 410,
			SPD = 96,
			Quote = "\u{30E9}\u{30F3}\u{30AD}\u{30F3}\u{30B0}\u{5831}\u{916C}\u{306E}\u{9650}\u{5B9A}\u{30AD}\u{30E3}\u{30E9}\u{3002}",
			QuoteEn = "A limited reward from the rankings.",
			Skill = {
				Name = "\u{661F}\u{604B}\u{63A5}\u{7D9A}",
				NameEn = "Star Love Link",
				Description = "\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{5473}\u{65B9}2\u{4EBA}\u{306B}\u{6B21}\u{306E}\u{653B}\u{6483}\u{30C0}\u{30E1}\u{30FC}\u{30B8}30%\u{30A2}\u{30C3}\u{30D7}\u{3068}\u{6B21}\u{306E}\u{88AB}\u{30C0}\u{30E1}\u{30FC}\u{30B8}50%\u{8EFD}\u{6E1B}\u{3092}\u{4ED8}\u{4E0E}\u{3002}",
				DescriptionEn = "Buffs two random allies with +30% next attack damage and 50% less damage taken on the next hit.",
				Cooldown = 4,
				EffectId = "KiraraLoveRendezvous",
			},
		},
		{
			DisplayName = "\u{767D}\u{76EE}\u{30BD}\u{30E9}\u{30C8}",
			DisplayNameEn = "Sorato Whitegaze",
			ModelName = "Gojo",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 120,
			HP = 640,
			SPD = 94,
			Quote = "\u{30EC}\u{30A4}\u{30C9}\u{30DC}\u{30B9}\u{3002}",
			QuoteEn = "Raid boss.",
			Skill = {
				Name = "\u{865A}\u{7A7A}\u{7D2B}\u{661F}",
				NameEn = "Void Violet Star",
				Description = "\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{6575}1\u{4EBA}\u{306B}ATK200%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{6B21}\u{306B}\u{53D7}\u{3051}\u{308B}\u{653B}\u{6483}\u{3092}20%\u{3067}\u{56DE}\u{907F}\u{3002}",
				DescriptionEn = "Deals damage equal to 200% ATK to one random enemy and grants a 20% chance to evade the next attack.",
				Cooldown = 4,
				EffectId = "GojoPurple",
			},
		},
		{
			DisplayName = "\u{93E1}\u{5802}\u{30A2}\u{30B6}\u{30DF}",
			DisplayNameEn = "Azami Kyodo",
			ModelName = "Aizen",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 124,
			HP = 520,
			SPD = 95,
			Quote = "\u{5D29}\u{7389}\u{306E}\u{9078}\u{3073}\u{3057}\u{8005}\u{3002}",
			QuoteEn = "Chosen by the Hogyoku.",
			Skill = {
				Name = "\u{9ED2}\u{68FA}\u{30CE}\u{8853}",
				NameEn = "Black Coffin Art",
				Description = "ATK175%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{3055}\u{3089}\u{306B}\u{3053}\u{306E}\u{30B2}\u{30FC}\u{30E0}\u{306E}\u{5168}\u{30D0}\u{30D5}\u{304B}\u{3089}\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{3067}\u{0032}\u{3064}\u{7372}\u{5F97}\u{3002}",
				DescriptionEn = "Deals 175% ATK damage and gains 2 random buffs from this game's buff pool.",
				Cooldown = 4,
				EffectId = "AizenHado90",
			},
		},
		{
			DisplayName = "\u{91D8}\u{54B2}\u{30D0}\u{30E9}\u{30AB}",
			DisplayNameEn = "Baraka Kugisaki",
			ModelName = "Nobara",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 101,
			HP = 415,
			SPD = 81,
			Quote = "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{3068}\u{30B3}\u{30FC}\u{30C9}\u{9650}\u{5B9A}\u{30AD}\u{30E3}\u{30E9}\u{3002}",
			QuoteEn = "A tutorial and code exclusive character.",
			Skill = {
				Name = "\u{546A}\u{91D8}\u{5171}\u{632F}",
				NameEn = "Cursed Nail Resonance",
				Description = "ATK150%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}30%\u{306E}\u{78BA}\u{7387}\u{3067}\u{5168}\u{4F53}\u{653B}\u{6483}\u{306B}\u{306A}\u{308B}\u{3002}",
				DescriptionEn = "Deals 150% ATK damage and has a 30% chance to become an all-target attack.",
				Cooldown = 4,
				EffectId = "NobaraResonance",
			},
		},
		{
			DisplayName = "\u{84BC}\u{7C98}\u{30EA}\u{30E0}\u{30E9}",
			DisplayNameEn = "Rimra Slimeborne",
			ModelName = "Rimuru",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 110,
			HP = 500,
			SPD = 92,
			Quote = "PVP\u{30B3}\u{30A4}\u{30F3}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{9650}\u{5B9A}\u{30AD}\u{30E3}\u{30E9}\u{3002}",
			QuoteEn = "A PVP coin shop exclusive character.",
			Skill = {
				Name = "\u{66B4}\u{98DF}\u{5438}\u{53CE}",
				NameEn = "Gluttony Absorb",
				Description = "\u{76F8}\u{624B}\u{306B}ATK125%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{305D}\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{5206}\u{56DE}\u{5FA9}\u{3059}\u{308B}\u{3002}",
				DescriptionEn = "Deals 125% ATK damage to one enemy and heals for the damage dealt.",
				Cooldown = 4,
				EffectId = "RimuruGluttony",
			},
		},
		{
			DisplayName = "\u{7114}\u{811A}\u{30B7}\u{30F3}\u{30E9}",
			DisplayNameEn = "Shinra Flameheel",
			ModelName = "Shinra",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 107,
			HP = 450,
			SPD = 104,
			Quote = "\u{30B7}\u{30FC}\u{30BA}\u{30F3}\u{30D1}\u{30B9}\u{3067}\u{51FA}\u{4F1A}\u{3048}\u{308B}\u{708E}\u{306E}\u{4F7F}\u{3044}\u{624B}\u{3002}",
			QuoteEn = "A fire-wielding hero unlocked through the season pass.",
			Skill = {
				Name = "\u{9B3C}\u{706B}\u{8E74}\u{6483}",
				NameEn = "Devil Flame Kick",
				Description = "\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{6575}\u{306B}3\u{56DE}\u{653B}\u{6483}\u{3059}\u{308B}\u{3002}\u{653B}\u{6483}\u{3054}\u{3068}\u{306B}\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{306F}\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{3002}",
				DescriptionEn = "Hits random enemies 3 times. Each hit chooses its target separately.",
				Cooldown = 4,
				EffectId = "ShinraCorna",
			},
		},
		{
			DisplayName = "\u{7D05}\u{9580}\u{30A2}\u{30AB}\u{30C4}\u{30AD}",
			DisplayNameEn = "Akatsuki Kurenomon",
			ModelName = "Benimaru",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 118,
			HP = 530,
			SPD = 89,
			Quote = "\u{30B7}\u{30FC}\u{30BA}\u{30F3}\u{30D1}\u{30B9}\u{6700}\u{7D42}\u{5831}\u{916C}\u{3002}",
			QuoteEn = "The final reward of the season pass.",
			Skill = {
				Name = "\u{7D05}\u{6708}\u{706B}\u{9583}",
				NameEn = "Crimson Moonfire",
				Description = "\u{6575}1\u{4F53}\u{306B}130%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{3055}\u{3089}\u{306B}30%\u{3067}\u{5168}\u{4F53}\u{306B}75%\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}",
				DescriptionEn = "Deals 130% damage to one enemy, then has a 30% chance to deal 75% damage to all enemies.",
				Cooldown = 4,
				EffectId = "BenimaruKagetsu",
			},
		},
		{
			DisplayName = "\u{767D}\u{55B0}\u{30AB}\u{30CD}\u{30C8}",
			DisplayNameEn = "Kaneto Whitefang",
			ModelName = "Kaneki",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 118,
			HP = 515,
			SPD = 96,
			Attribute = "Dark",
			Quote = "\u{95C7}\u{306B}\u{98E2}\u{3048}\u{308B}\u{65B0}\u{30EC}\u{30A4}\u{30C9}\u{306E}\u{5831}\u{916C}\u{3002}",
			QuoteEn = "A new raid reward born from hunger in the dark.",
			Skill = {
				Name = "\u{50D5}\u{306F}\u{55B0}\u{3089}\u{3046}\u{8005}\u{3060}",
				NameEn = "I Am the Devourer",
				Description = "\u{6575}1\u{4F53}\u{306B}\u{88AB}\u{30C0}\u{30E1}\u{30FC}\u{30B8}20%\u{30A2}\u{30C3}\u{30D7}\u{3092}\u{4ED8}\u{4E0E}\u{3002}\u{3055}\u{3089}\u{306B}2\u{30BF}\u{30FC}\u{30F3}\u{306E}\u{9593}\u{3001}\u{81EA}\u{5206}\u{306E}\u{653B}\u{6483}\u{306E}50%\u{3092}\u{30C9}\u{30EC}\u{30A4}\u{30F3}\u{3059}\u{308B}\u{3002}",
				DescriptionEn = "Inflicts +20% damage taken on one enemy and grants 50% drain on this unit's attacks for 2 turns.",
				Cooldown = 4,
				EffectId = "KanekiGhoul",
			},
		},
		{
			DisplayName = "\u{7D05}\u{9B54}\u{30E1}\u{30B0}\u{30E9}",
			DisplayNameEn = "Megra Crimsonhex",
			ModelName = "Megumin",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 154,
			HP = 335,
			SPD = 72,
			Attribute = "Fire",
			Quote = "\u{30B0}\u{30EB}\u{30FC}\u{30D7}\u{53C2}\u{52A0}\u{5831}\u{916C}\u{306E}\u{7206}\u{88C2}\u{9B54}\u{6CD5}\u{4F7F}\u{3044}\u{3002}",
			QuoteEn = "An explosion mage awarded for joining the group.",
			Skill = {
				Name = "\u{6975}\u{5927}\u{7206}\u{88C2}\u{8853}",
				NameEn = "Mega Crimson Explosion",
				Description = "\u{6575}\u{5168}\u{4F53}\u{306B}ATK200%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{305D}\u{306E}\u{5F8C}\u{3001}\u{81EA}\u{5206}\u{306F}\u{6226}\u{95D8}\u{4E0D}\u{80FD}\u{306B}\u{306A}\u{308B}\u{3002}",
				DescriptionEn = "Deals 200% ATK damage to all enemies, then this unit is defeated.",
				Cooldown = 4,
				EffectId = "MeguminExplosion",
			},
		},
		{
			DisplayName = "\u{9280}\u{88C2}\u{30B7}\u{30ED}\u{30A6}",
			DisplayNameEn = "Shiro Ginretsu",
			ModelName = "Gin",
			Rarity = "Mythic",
			Chance = 0.25,
			ATK = 114,
			HP = 438,
			SPD = 104,
			Attribute = "Light",
			Quote = "\u{3042}\u{3063}\u{3055}\u{308A}\u{7A81}\u{304D}\u{629C}\u{3051}\u{308B}\u{3001}\u{8584}\u{7B11}\u{307F}\u{306E}\u{4E00}\u{6253}\u{3002}",
			QuoteEn = "A smiling strike that slips through before you can react.",
			Skill = {
				Name = "\u{4F38}\u{5203}\u{4E00}\u{9583}",
				NameEn = "Piercing Serpent Blade",
				Description = "\u{6575}1\u{4F53}\u{306B}ATK160%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{81EA}\u{5206}\u{306E}SPD\u{3092}20%\u{30A2}\u{30C3}\u{30D7}\u{3057}\u{3001}\u{6575}\u{30E9}\u{30F3}\u{30C0}\u{30E0}1\u{4EBA}\u{3092}5\u{30BF}\u{30FC}\u{30F3}\u{6BD2}\u{306B}\u{3059}\u{308B}\u{3002}",
				DescriptionEn = "Deals 160% ATK damage to one enemy, raises this unit's SPD by 20%, and poisons one random enemy for 5 turns.",
				Cooldown = 4,
				EffectId = "GinShinso",
			},
		},
		{
			DisplayName = "\u{738B}\u{5263}\u{306E}\u{5C11}\u{5973}\u{9A0E}\u{58EB}",
			DisplayNameEn = "Royal Blade Maiden",
			ModelName = "saber",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 132,
			HP = 485,
			SPD = 92,
			Attribute = "Light",
			Quote = "\u{521D}\u{5FC3}\u{8005}\u{306E}\u{8A66}\u{7DF4}\u{306E}\u{5148}\u{3067}\u{5F85}\u{3064}\u{9A0E}\u{58EB}\u{3002}",
			QuoteEn = "A knight waiting beyond the beginner's trial.",
			Skill = {
				Name = "\u{8056}\u{5149}\u{5263}\u{9583}",
				NameEn = "Holy Light Slash",
				Description = "ATK175%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}50%\u{306E}\u{78BA}\u{7387}\u{3067}\u{5473}\u{65B9}\u{5168}\u{54E1}\u{306E}ATK\u{3092}10%\u{30A2}\u{30C3}\u{30D7}\u{3002}",
				DescriptionEn = "Deals 175% ATK damage and has a 50% chance to raise all allies' ATK by 10%.",
				Cooldown = 4,
				EffectId = "SaberHolyLightSlash",
			},
		},
		{
			DisplayName = "\u{7206}\u{82B1}\u{30EC}\u{30A4}\u{30CA}",
			DisplayNameEn = "Reina Bombloom",
			ModelName = "Reze",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 134,
			HP = 468,
			SPD = 104,
			Attribute = "Light",
			Quote = "\u{721B}\u{3044}\u{3066}\u{6563}\u{308B}\u{307B}\u{3069}\u{3001}\u{7DBA}\u{9E97}\u{306A}\u{3082}\u{306E}\u{306F}\u{306A}\u{3044}\u{3088}\u{306D}\u{3002}",
			QuoteEn = "Nothing blooms brighter than something that explodes beautifully.",
			Skill = {
				Name = "\u{7206}\u{82B1}\u{30AD}\u{30C3}\u{30AF}",
				NameEn = "Bloom Blast Kick",
				Description = "\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{6575}1\u{4F53}\u{306B}ATK150%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3002}\u{305D}\u{306E}\u{6575}\u{304C}\u{6B21}\u{306B}\u{653B}\u{6483}\u{3057}\u{305F}\u{6642}\u{3001}ATK30%\u{306E}\u{5168}\u{4F53}\u{8FFD}\u{6483}\u{304C}\u{767A}\u{751F}\u{3059}\u{308B}\u{3002}",
				DescriptionEn = "Deals 150% ATK damage to one random enemy. When that enemy next attacks, they trigger a 30% ATK AoE follow-up from Reina.",
				Cooldown = 4,
				EffectId = "RezeBloomBlastKick",
			},
		},
		{
			DisplayName = "\u{9ED2}\u{51A0}\u{30EB}\u{30B7}\u{30A2}\u{30B9}",
			DisplayNameEn = "Lucius Blackcrown",
			ModelName = "Lelouch",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 128,
			HP = 455,
			SPD = 97,
			Attribute = "Dark",
			Quote = "\u{305D}\u{308C}\u{3067}\u{3082}\u{3001}\u{4E16}\u{754C}\u{3092}\u{52D5}\u{304B}\u{3059}\u{3002}",
			QuoteEn = "Even then, I will move the world.",
			Skill = {
				Name = "\u{738B}\u{547D}\u{306E}\u{773C}",
				NameEn = "Royal Command Eye",
				Description = "\u{6700}\u{3082}\u{591A}\u{304F}\u{306E}\u{30D0}\u{30D5}\u{3092}\u{6301}\u{3064}\u{6575}\u{31}\u{4F53}\u{306B}ATK150%\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3092}\u{4E0E}\u{3048}\u{3001}\u{305D}\u{306E}\u{30D0}\u{30D5}\u{3092}\u{596A}\u{3046}\u{3002}\u{8AB0}\u{3082}\u{30D0}\u{30D5}\u{3092}\u{6301}\u{3063}\u{3066}\u{3044}\u{306A}\u{3044}\u{5834}\u{5408}\u{306F}\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{6575}\u{3092}\u{653B}\u{6483}\u{3059}\u{308B}\u{3002}",
				DescriptionEn = "Deals 150% ATK damage to the enemy with the most buffs and steals those buffs. If nobody is buffed, attacks a random enemy instead.",
				Cooldown = 4,
				EffectId = "LelouchRoyalCommand",
			},
		},
		{
			DisplayName = "\u{5EC3}\u{5177}\u{5C11}\u{5E74}\u{30EB}\u{30AB}",
			DisplayNameEn = "Luka Scrapborne",
			ModelName = "Rudo",
			Rarity = "SP",
			Chance = 0,
			IsRollable = false,
			ATK = 126,
			HP = 472,
			SPD = 95,
			Attribute = "Dark",
			Quote = "\u{58CA}\u{308C}\u{305F}\u{3082}\u{306E}\u{3060}\u{3063}\u{3066}\u{3001}\u{6226}\u{3044}\u{306E}\u{6B66}\u{5668}\u{306B}\u{306A}\u{308B}\u{3002}",
			QuoteEn = "Even broken things can become weapons in a fight.",
			Skill = {
				Name = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{30D6}\u{30EC}\u{30A4}\u{30AF}",
				NameEn = "Junk Breaker",
				Description = "\u{0033}\u{7A2E}\u{306E}\u{52B9}\u{679C}\u{3092}\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306B}\u{4F7F}\u{3044}\u{5206}\u{3051}\u{308B}\u{3002}\u{5358}\u{4F53}\u{306B}ATK175%\u{3001}\u{81EA}\u{8EAB}\u{306B}\u{6B21}\u{653B}\u{6483}ATK20%UP+\u{6B21}\u{88AB}\u{30C0}\u{30E1}\u{30FC}\u{30B8}20%\u{8EFD}\u{6E1B}\u{3001}\u{307E}\u{305F}\u{306F}\u{5168}\u{4F53}\u{306B}ATK90%\u{3002}",
				DescriptionEn = "Randomly uses 1 of 3 effects: 175% ATK to one enemy, next attack +20% and next damage taken -20%, or 90% ATK to all enemies.",
				Cooldown = 4,
				EffectId = "RudoJunkBreaker",
			},
		},
	},
}

local function cloneCharacterEntryWithDefaults(entry)
	local clone = {}
	for key, value in pairs(entry or {}) do
		if type(value) == "table" then
			local inner = {}
			for innerKey, innerValue in pairs(value) do
				inner[innerKey] = innerValue
			end
			clone[key] = inner
		else
			clone[key] = value
		end
	end

	local modelName = clone.ModelName
	clone.Attribute = clone.Attribute or AnimeSkinConfig.AttributeDefaultsByModelName[modelName] or AnimeSkinConfig.DefaultAttribute
	clone.SynergyTags = clone.SynergyTags or AnimeSkinConfig.SynergyTagDefaultsByModelName[modelName] or {}
	return clone
end

function AnimeSkinConfig.GetCharacters()
	local characters = {}
	for _, entry in ipairs(AnimeSkinConfig.Characters) do
		characters[#characters + 1] = cloneCharacterEntryWithDefaults(entry)
	end
	return characters
end

function AnimeSkinConfig.GetCharacterByModelName(modelName)
	for _, entry in ipairs(AnimeSkinConfig.Characters) do
		if entry.ModelName == modelName then
			return cloneCharacterEntryWithDefaults(entry)
		end
	end
	return nil
end

function AnimeSkinConfig.GetCharacterAttribute(modelName)
	return AnimeSkinConfig.AttributeDefaultsByModelName[modelName] or AnimeSkinConfig.DefaultAttribute
end

function AnimeSkinConfig.GetCharacterSynergyTags(modelName)
	return AnimeSkinConfig.SynergyTagDefaultsByModelName[modelName] or {}
end

function AnimeSkinConfig.GetAttributeEffectivenessMultiplier(attackerAttribute, defenderAttribute)
	if not attackerAttribute or not defenderAttribute then
		return 1
	end
	local matchups = AnimeSkinConfig.AttributeEffectiveness[attackerAttribute]
	if not matchups then
		return 1
	end
	return tonumber(matchups[defenderAttribute]) or 1
end

function AnimeSkinConfig.GetSynergyDefinitions()
	return AnimeSkinConfig.SynergyDefinitions
end

function AnimeSkinConfig.GetRarityColor(rarityName)
	return AnimeSkinConfig.RarityColors[rarityName] or AnimeSkinConfig.RarityColors.Common
end

function AnimeSkinConfig.GetRarityOrder(rarityName)
	return AnimeSkinConfig.RarityOrder[rarityName] or 0
end

function AnimeSkinConfig.GetDuplicateShardReward(rarityName)
	return AnimeSkinConfig.DuplicateShardRewards[rarityName] or 0
end

function AnimeSkinConfig.IsAdminUserId(userId)
	for _, adminUserId in ipairs(AnimeSkinConfig.AdminUserIds) do
		if adminUserId == userId then
			return true
		end
	end
	return false
end

return AnimeSkinConfig

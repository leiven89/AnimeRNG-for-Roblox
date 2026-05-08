local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local messagingService = nil
pcall(function()
	messagingService = game:GetService("MessagingService")
end)

local function waitForChildOrError(parent, childName, timeout)
	local child = parent:WaitForChild(childName, timeout or 15)
	if not child then
		error(("Missing required object '%s' under %s"):format(childName, parent:GetFullName()))
	end
	return child
end

local config = require(waitForChildOrError(ReplicatedStorage, "AnimeSkinConfig"))
local codeConfig = require(waitForChildOrError(ReplicatedStorage, "CodeConfig"))
local eventConfig = require(waitForChildOrError(ReplicatedStorage, "EventConfig"))
local shopConfig = require(waitForChildOrError(ReplicatedStorage, "ShopConfig"))
local craftConfig = require(waitForChildOrError(ReplicatedStorage, "CraftConfig"))
local dungeonConfig = require(waitForChildOrError(ReplicatedStorage, "DungeonConfig"))
local raidConfig = require(waitForChildOrError(ReplicatedStorage, "RaidConfig"))
local pvpConfig = require(waitForChildOrError(ReplicatedStorage, "PvpConfig"))
local seasonPassConfig = require(waitForChildOrError(ReplicatedStorage, "SeasonPassConfig"))
local titleConfig = require(waitForChildOrError(ReplicatedStorage, "TitleConfig"))
local localizationConfig = require(waitForChildOrError(ReplicatedStorage, "LocalizationConfig"))

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage
end

local function getOrCreateRemote(className, remoteName)
	local remote = remotesFolder:FindFirstChild(remoteName)
	if not remote then
		remote = Instance.new(className)
		remote.Name = remoteName
		remote.Parent = remotesFolder
	end
	return remote
end

local rollRemote = getOrCreateRemote("RemoteFunction", config.RemoteFunctionName)
local inventoryRemote = getOrCreateRemote("RemoteFunction", config.InventoryRemoteFunctionName)
local stateRemote = getOrCreateRemote("RemoteFunction", config.StateRemoteFunctionName)
local equipRemote = getOrCreateRemote("RemoteFunction", config.EquipRemoteFunctionName)
local profileRemote = getOrCreateRemote("RemoteFunction", config.ProfileRemoteFunctionName)
local purchaseRemote = getOrCreateRemote("RemoteFunction", config.PurchaseRemoteFunctionName)
local giftRemote = getOrCreateRemote("RemoteFunction", config.GiftRemoteFunctionName)
local tradeRemote = getOrCreateRemote("RemoteFunction", config.TradeRemoteFunctionName)
local craftRemote = getOrCreateRemote("RemoteFunction", config.CraftRemoteFunctionName)
local dungeonRemote = getOrCreateRemote("RemoteFunction", config.DungeonRemoteFunctionName)
local raidRemote = getOrCreateRemote("RemoteFunction", config.RaidRemoteFunctionName)
local pvpRemote = getOrCreateRemote("RemoteFunction", config.PvpRemoteFunctionName)
local seasonPassRemote = getOrCreateRemote("RemoteFunction", config.SeasonPassRemoteFunctionName)
local tutorialRemote = getOrCreateRemote("RemoteFunction", config.TutorialRemoteFunctionName)
local codeRemote = getOrCreateRemote("RemoteFunction", config.CodeRemoteFunctionName)
local useItemRemote = getOrCreateRemote("RemoteFunction", config.UseItemRemoteFunctionName)
local equipTitleRemote = getOrCreateRemote("RemoteFunction", config.EquipTitleRemoteFunctionName)
local leaderboardRemote = getOrCreateRemote("RemoteFunction", config.LeaderboardRemoteFunctionName)
local stateUpdatedRemote = getOrCreateRemote("RemoteEvent", config.StateUpdatedRemoteEventName)
local systemMessageRemote = getOrCreateRemote("RemoteEvent", config.SystemMessageRemoteEventName)
local adminRuntime = {
	Remote = getOrCreateRemote("RemoteFunction", config.AdminRemoteFunctionName),
	BanStore = DataStoreService:GetDataStore(config.AdminBanDataStoreName),
	AnalyticsStore = DataStoreService:GetDataStore(config.AdminAnalyticsDataStoreName),
	Analytics = {
		DateKey = os.date("!%Y-%m-%d"),
		TotalRolls = 0,
		TodayRolls = 0,
		CharacterTotals = {},
		CharacterToday = {},
		Dirty = false,
	},
	Bot = {
		JobsByUserId = {},
		LastResultsByUserId = {},
		DefaultIntervalSeconds = 0.12,
	},
}

local modelFolder = ReplicatedStorage:FindFirstChild(config.ModelFolderName)
if not modelFolder then
	modelFolder = Instance.new("Folder")
	modelFolder.Name = config.ModelFolderName
	modelFolder.Parent = ReplicatedStorage
end

local profileStore = DataStoreService:GetDataStore(config.DataStoreName)
local rollLeaderboardStore = DataStoreService:GetOrderedDataStore(config.DataStoreName .. "_RollRank")
local spLeaderboardStore = DataStoreService:GetOrderedDataStore(config.DataStoreName .. "_SPRank")
local playerProfiles = {}
local playerRuntime = {
	LastRollAtByUserId = {},
	InitializedByUserId = {},
}
local timedEventRuntime = {
	LastSignature = "",
	ForcedState = nil,
}
local pendingPremiumGiftByPurchaserUserId = {}

local pendingTradeRequestsByTargetUserId = {}
local activeTradesById = {}
local playerTradeIdByUserId = {}
local nextTradeId = 1
local activeRaidsById = {}
local playerRaidIdByUserId = {}
local nextRaidId = 1
local activePvpLobbiesById = {}
local playerPvpLobbyIdByUserId = {}
local publicPvpQueueByFormat = {
	["1v1"] = {},
	["2v2"] = {},
}
local nextPvpLobbyId = 1
local activeDungeonBattlesByUserId = {}
local addOwnedCharacter
local updateLeaderboardStores
local getPartnerName
local getProfileContainer
local getProfileContainerByUserId
local tradeApi = {}
local pvpApi = {}
local seasonPassApi = {}
seasonPassApi.BeginnerConfig = require(waitForChildOrError(ReplicatedStorage, "BeginnerMissionConfig"))
local grantConfiguredReward
local createPremiumGiftEntry
local findShopById
local resolveUserIdFromQuery
local deliverGiftEntryToUserId
local claimGiftEntries
local getCurrencyAmount
local spendCurrency
local grantShopReward
local buildTradeStateForUser
local clearPendingTradeRequestForUser
local removeActiveTrade
local finalizeTrade
local validateOffer
local fireStateUpdate
local sendSystemMessageToPlayers
local buildStateSnapshot
local publishGlobalSystemMessage
local markProfileDirty
local fireStateUpdateByUserId
local fireStateUpdateForPlayers
local fireStateUpdateForAllPlayers
local buildGiftInboxPayload
local updateRaidBattleStatus
local processRaidEnemyTurns
local ensureIndexCompletionClaimState
local getIndexCompletionRewards
local buildIndexStatePayload
local getTimedEventDefinitionById
local getCurrentTimedEventState
local buildRollPool

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end

	local clone = {}
	for key, innerValue in pairs(value) do
		clone[key] = deepCopy(innerValue)
	end
	return clone
end

local function getDataStoreKey(userId)
	return ("profile_%d"):format(userId)
end

local function getDefaultProfileData()
	return {
		Version = 1,
		TotalRolls = 0,
		Shards = 0,
		EquippedModelName = "",
		EquippedTitleId = "",
		CountsByModelName = {},
		OwnedTitleIds = {},
		DungeonTeamModelNames = {},
		DungeonClearCounts = {
			FrierenDungeon = 0,
		},
		RaidClearCounts = {
			GojoRaid = 0,
			KanekiRaid = 0,
		},
		EventCurrencies = {
			JJK = 0,
			PVP = 0,
		},
		Items = {
			LuckPotion30m = 0,
			LuckPotion1h = 0,
			Hogyoku = 0,
			LelouchPotion = 0,
			AutoRollGift = 0,
			QuickRollGift = 0,
			DoubleCurrencyGift = 0,
			StarterPackGift = 0,
			ShardPack100Gift = 0,
			ShardPack500Gift = 0,
			ShardPack1000Gift = 0,
			JJKCoinPack10Gift = 0,
			JJKCoinPack50Gift = 0,
			JJKCoinPack100Gift = 0,
		},
		QuestCounters = {
			LuckPotionPurchases = 0,
			RaidPlays = 0,
			DungeonPlays = 0,
			DungeonClears = 0,
			ShopPurchases = 0,
			ProfileCharacterSet = 0,
			LegendaryObtained = 0,
			MythicObtained = 0,
			SPObtained = 0,
		},
		ActiveEffects = {
			LuckPotionItemId = "",
			LuckExpiresAt = 0,
			LuckPercent = 0,
		},
		Admin = {
			ForcedNextRollModelName = "",
			BonusLuckPercent = 0,
			KnownModelNames = {},
		},
		RewardFlags = {
			KiraraLeaderboard = false,
			MeguminGroupReward = false,
		},
		SeasonPass = {
			Exp = 0,
			ClaimedLevels = {},
			DailyDayStamp = 0,
			DailyMissions = {},
		},
		BeginnerMissions = {
			ClaimedMissionIds = {},
			CompletionRewardClaimed = false,
		},
		PvpLoadoutModelNames = {},
		PremiumOwnership = {
			AutoRoll = false,
			DoubleCurrency = false,
			QuickRoll = false,
		},
		GiftedPremiumOwnership = {
			AutoRoll = false,
			DoubleCurrency = false,
			QuickRoll = false,
		},
		GiftInbox = {},
		Tutorial = {
			Active = true,
			Step = "ForceRoll",
			ForcedRollDone = false,
			NormalRollCount = 0,
			RewardsClaimed = false,
			IsReplay = false,
		},
		RedeemedCodes = {},
		Language = "ja",
		LanguageMode = "Auto",
		SukunaCharge = 0,
		LelouchRollCharges = 0,
	}
end

local function reconcileProfileData(loadedData)
	local defaultData = getDefaultProfileData()
	if type(loadedData) ~= "table" then
		return defaultData
	end

	defaultData.Version = loadedData.Version or defaultData.Version
	defaultData.TotalRolls = tonumber(loadedData.TotalRolls) or 0
	defaultData.Shards = tonumber(loadedData.Shards) or 0
	defaultData.EquippedModelName = loadedData.EquippedModelName or ""
	defaultData.EquippedTitleId = loadedData.EquippedTitleId or ""
	defaultData.CountsByModelName = type(loadedData.CountsByModelName) == "table" and loadedData.CountsByModelName or {}
	defaultData.OwnedTitleIds = type(loadedData.OwnedTitleIds) == "table" and loadedData.OwnedTitleIds or {}
	defaultData.DungeonTeamModelNames = type(loadedData.DungeonTeamModelNames) == "table" and loadedData.DungeonTeamModelNames or {}
	defaultData.DungeonClearCounts = type(loadedData.DungeonClearCounts) == "table" and loadedData.DungeonClearCounts or defaultData.DungeonClearCounts
	defaultData.RaidClearCounts = type(loadedData.RaidClearCounts) == "table" and loadedData.RaidClearCounts or defaultData.RaidClearCounts
	defaultData.EventCurrencies = type(loadedData.EventCurrencies) == "table" and loadedData.EventCurrencies or defaultData.EventCurrencies
	defaultData.Items = type(loadedData.Items) == "table" and loadedData.Items or defaultData.Items
	defaultData.QuestCounters = type(loadedData.QuestCounters) == "table" and loadedData.QuestCounters or defaultData.QuestCounters
	defaultData.ActiveEffects = type(loadedData.ActiveEffects) == "table" and loadedData.ActiveEffects or defaultData.ActiveEffects
	defaultData.RewardFlags = type(loadedData.RewardFlags) == "table" and loadedData.RewardFlags or defaultData.RewardFlags
	defaultData.SeasonPass = type(loadedData.SeasonPass) == "table" and loadedData.SeasonPass or defaultData.SeasonPass
	defaultData.BeginnerMissions = type(loadedData.BeginnerMissions) == "table" and loadedData.BeginnerMissions or defaultData.BeginnerMissions
	defaultData.PvpLoadoutModelNames = type(loadedData.PvpLoadoutModelNames) == "table" and loadedData.PvpLoadoutModelNames or {}
	defaultData.PremiumOwnership = type(loadedData.PremiumOwnership) == "table" and loadedData.PremiumOwnership or defaultData.PremiumOwnership
	defaultData.GiftedPremiumOwnership = type(loadedData.GiftedPremiumOwnership) == "table" and loadedData.GiftedPremiumOwnership or defaultData.GiftedPremiumOwnership
	defaultData.GiftInbox = type(loadedData.GiftInbox) == "table" and loadedData.GiftInbox or {}
	defaultData.Tutorial = type(loadedData.Tutorial) == "table" and loadedData.Tutorial or defaultData.Tutorial
	defaultData.RedeemedCodes = type(loadedData.RedeemedCodes) == "table" and loadedData.RedeemedCodes or {}
	defaultData.Language = localizationConfig.NormalizeLanguage(loadedData.Language)
	defaultData.LanguageMode = loadedData.LanguageMode == "Manual" and "Manual" or "Auto"
	defaultData.SukunaCharge = tonumber(loadedData.SukunaCharge) or 0
	defaultData.LelouchRollCharges = tonumber(loadedData.LelouchRollCharges) or 0

	defaultData.EventCurrencies.JJK = tonumber(defaultData.EventCurrencies.JJK) or 0
	defaultData.EventCurrencies.PVP = tonumber(defaultData.EventCurrencies.PVP) or 0
	defaultData.Items.LuckPotion30m = tonumber(defaultData.Items.LuckPotion30m) or 0
	defaultData.Items.LuckPotion1h = tonumber(defaultData.Items.LuckPotion1h) or 0
	defaultData.Items.Hogyoku = tonumber(defaultData.Items.Hogyoku) or 0
	defaultData.Items.LelouchPotion = tonumber(defaultData.Items.LelouchPotion) or 0
	defaultData.Items.AutoRollGift = tonumber(defaultData.Items.AutoRollGift) or 0
	defaultData.Items.QuickRollGift = tonumber(defaultData.Items.QuickRollGift) or 0
	defaultData.Items.DoubleCurrencyGift = tonumber(defaultData.Items.DoubleCurrencyGift) or 0
	defaultData.Items.StarterPackGift = tonumber(defaultData.Items.StarterPackGift) or 0
	defaultData.Items.ShardPack100Gift = tonumber(defaultData.Items.ShardPack100Gift) or 0
	defaultData.Items.ShardPack500Gift = tonumber(defaultData.Items.ShardPack500Gift) or 0
	defaultData.Items.ShardPack1000Gift = tonumber(defaultData.Items.ShardPack1000Gift) or 0
	defaultData.Items.JJKCoinPack10Gift = tonumber(defaultData.Items.JJKCoinPack10Gift) or 0
	defaultData.Items.JJKCoinPack50Gift = tonumber(defaultData.Items.JJKCoinPack50Gift) or 0
	defaultData.Items.JJKCoinPack100Gift = tonumber(defaultData.Items.JJKCoinPack100Gift) or 0
	defaultData.DungeonClearCounts.FrierenDungeon = tonumber(defaultData.DungeonClearCounts.FrierenDungeon) or 0
	defaultData.RaidClearCounts.GojoRaid = tonumber(defaultData.RaidClearCounts.GojoRaid) or 0
	defaultData.RaidClearCounts.KanekiRaid = tonumber(defaultData.RaidClearCounts.KanekiRaid) or 0
	defaultData.QuestCounters.LuckPotionPurchases = tonumber(defaultData.QuestCounters.LuckPotionPurchases) or 0
	defaultData.QuestCounters.RaidPlays = tonumber(defaultData.QuestCounters.RaidPlays) or 0
	defaultData.QuestCounters.DungeonPlays = tonumber(defaultData.QuestCounters.DungeonPlays) or 0
	defaultData.QuestCounters.DungeonClears = tonumber(defaultData.QuestCounters.DungeonClears) or 0
	defaultData.QuestCounters.ShopPurchases = tonumber(defaultData.QuestCounters.ShopPurchases) or 0
	defaultData.QuestCounters.ProfileCharacterSet = tonumber(defaultData.QuestCounters.ProfileCharacterSet) or 0
	defaultData.QuestCounters.LegendaryObtained = tonumber(defaultData.QuestCounters.LegendaryObtained) or 0
	defaultData.QuestCounters.MythicObtained = tonumber(defaultData.QuestCounters.MythicObtained) or 0
	defaultData.QuestCounters.SPObtained = tonumber(defaultData.QuestCounters.SPObtained) or 0
	defaultData.ActiveEffects.LuckPotionItemId = defaultData.ActiveEffects.LuckPotionItemId or ""
	defaultData.ActiveEffects.LuckExpiresAt = tonumber(defaultData.ActiveEffects.LuckExpiresAt) or 0
	defaultData.ActiveEffects.LuckPercent = tonumber(defaultData.ActiveEffects.LuckPercent) or 0
	defaultData.Admin = type(defaultData.Admin) == "table" and defaultData.Admin or {}
	defaultData.Admin.ForcedNextRollModelName = defaultData.Admin.ForcedNextRollModelName or ""
	defaultData.Admin.BonusLuckPercent = tonumber(defaultData.Admin.BonusLuckPercent) or 0
	defaultData.Admin.KnownModelNames = type(defaultData.Admin.KnownModelNames) == "table" and defaultData.Admin.KnownModelNames or {}
	defaultData.RewardFlags.KiraraLeaderboard = defaultData.RewardFlags.KiraraLeaderboard == true
	defaultData.RewardFlags.MeguminGroupReward = defaultData.RewardFlags.MeguminGroupReward == true
	defaultData.SeasonPass.Exp = tonumber(defaultData.SeasonPass.Exp) or 0
	defaultData.SeasonPass.DailyDayStamp = tonumber(defaultData.SeasonPass.DailyDayStamp) or 0
	defaultData.SeasonPass.ClaimedLevels = type(defaultData.SeasonPass.ClaimedLevels) == "table" and defaultData.SeasonPass.ClaimedLevels or {}
	defaultData.SeasonPass.DailyMissions = type(defaultData.SeasonPass.DailyMissions) == "table" and defaultData.SeasonPass.DailyMissions or {}
	defaultData.BeginnerMissions.ClaimedMissionIds = type(defaultData.BeginnerMissions.ClaimedMissionIds) == "table" and defaultData.BeginnerMissions.ClaimedMissionIds or {}
	defaultData.BeginnerMissions.CompletionRewardClaimed = defaultData.BeginnerMissions.CompletionRewardClaimed == true
	defaultData.PremiumOwnership.AutoRoll = defaultData.PremiumOwnership.AutoRoll == true
	defaultData.PremiumOwnership.DoubleCurrency = defaultData.PremiumOwnership.DoubleCurrency == true
	defaultData.PremiumOwnership.QuickRoll = defaultData.PremiumOwnership.QuickRoll == true
	defaultData.GiftedPremiumOwnership.AutoRoll = defaultData.GiftedPremiumOwnership.AutoRoll == true
	defaultData.GiftedPremiumOwnership.DoubleCurrency = defaultData.GiftedPremiumOwnership.DoubleCurrency == true
	defaultData.GiftedPremiumOwnership.QuickRoll = defaultData.GiftedPremiumOwnership.QuickRoll == true
	defaultData.Tutorial.Active = defaultData.Tutorial.Active ~= false
	defaultData.Tutorial.Step = defaultData.Tutorial.Step or "ForceRoll"
	defaultData.Tutorial.ForcedRollDone = defaultData.Tutorial.ForcedRollDone == true
	defaultData.Tutorial.NormalRollCount = tonumber(defaultData.Tutorial.NormalRollCount) or 0
	defaultData.Tutorial.RewardsClaimed = defaultData.Tutorial.RewardsClaimed == true
	defaultData.Tutorial.IsReplay = defaultData.Tutorial.IsReplay == true
	if loadedData.Tutorial == nil and defaultData.TotalRolls > 0 then
		defaultData.Tutorial.Active = false
		defaultData.Tutorial.Step = "Completed"
	end
	do
		local normalizedTeam = {}
		for index = 1, dungeonConfig.MaxTeamSize do
			local value = defaultData.DungeonTeamModelNames[index]
			if type(value) == "string" and value ~= "" then
				normalizedTeam[index] = value
			end
		end
		defaultData.DungeonTeamModelNames = normalizedTeam
	end
	do
		local normalizedPvpLoadout = {}
		for index = 1, pvpConfig.LoadoutSize do
			local value = defaultData.PvpLoadoutModelNames[index]
			if type(value) == "string" and value ~= "" then
				normalizedPvpLoadout[index] = value
			end
		end
		defaultData.PvpLoadoutModelNames = normalizedPvpLoadout
	end

	return defaultData
end

local function buildAllCharacterEntries()
	local characters = {}
	local byModelName = {}

	for _, entry in ipairs(config.GetCharacters()) do
		local clone = deepCopy(entry)
		clone.SourceEventId = nil
		characters[#characters + 1] = clone
		byModelName[clone.ModelName] = clone
	end

	for _, timedEvent in ipairs(eventConfig.GetTimedEvents()) do
		local moduleScript = ReplicatedStorage:FindFirstChild(timedEvent.CharacterModuleName)
		if moduleScript then
			local eventCharacters = require(moduleScript)
			for _, eventCharacter in ipairs(eventCharacters) do
				local clone = deepCopy(eventCharacter)
				clone.SourceEventId = timedEvent.Id
				clone.SourceEventName = timedEvent.DisplayName
				characters[#characters + 1] = clone
				byModelName[clone.ModelName] = clone
			end
		end

		local rareVariantModuleName = timedEvent.RareVariantCharacterModuleName
		if rareVariantModuleName then
			local rareVariantModule = ReplicatedStorage:FindFirstChild(rareVariantModuleName)
			if rareVariantModule then
				local variantCharacters = require(rareVariantModule)
				for _, eventCharacter in ipairs(variantCharacters) do
					local clone = deepCopy(eventCharacter)
					clone.SourceEventId = timedEvent.RareVariantId
					clone.SourceEventName = timedEvent.RareVariantDisplayName
					characters[#characters + 1] = clone
					byModelName[clone.ModelName] = clone
				end
			end
		end
	end

	return characters, byModelName
end

local characterCatalog = {}
characterCatalog.Entries, characterCatalog.ByModelName = buildAllCharacterEntries()

local function getCharacterInfo(modelName)
	return characterCatalog.ByModelName[modelName]
end

local function getTitleInfo(titleId)
	return titleConfig.GetTitleById(titleId)
end

local function getProfileModelCount(profileData, modelName)
	return profileData.CountsByModelName[modelName] or 0
end

local function getTutorialState(profileData)
	return profileData.Tutorial or {}
end

local function hasPremiumOwnership(profileData, entitlementKey)
	return profileData
		and profileData.PremiumOwnership
		and profileData.PremiumOwnership[entitlementKey] == true
end

local function grantCurrencyAmount(profileData, currencyName, amount, allowPremiumMultiplier)
	local baseAmount = math.max(math.floor(tonumber(amount) or 0), 0)
	if baseAmount <= 0 then
		return 0
	end

	local finalAmount = baseAmount
	if allowPremiumMultiplier and hasPremiumOwnership(profileData, "DoubleCurrency") then
		finalAmount *= 2
	end

	if currencyName == "Shards" then
		profileData.Shards += finalAmount
	else
		profileData.EventCurrencies[currencyName] = (profileData.EventCurrencies[currencyName] or 0) + finalAmount
	end

	return finalAmount
end

local function isTutorialActive(profileData)
	local tutorialState = getTutorialState(profileData)
	return tutorialState.Active == true
end

local function resetTutorial(profileData, isReplay)
	profileData.Tutorial = {
		Active = true,
		Step = "ForceRoll",
		ForcedRollDone = false,
		NormalRollCount = 0,
		RewardsClaimed = getTutorialState(profileData).RewardsClaimed == true,
		IsReplay = isReplay == true,
	}
end

local function buildTutorialPayload(profileData)
	local tutorialState = getTutorialState(profileData)
	return {
		Active = tutorialState.Active == true,
		Step = tutorialState.Step or "ForceRoll",
		ForcedRollDone = tutorialState.ForcedRollDone == true,
		NormalRollCount = tutorialState.NormalRollCount or 0,
		RollsRemaining = math.max(3 - (tutorialState.NormalRollCount or 0), 0),
		RewardsClaimed = tutorialState.RewardsClaimed == true,
		IsReplay = tutorialState.IsReplay == true,
	}
end

local function grantTutorialRewards(profileData)
	local tutorialState = getTutorialState(profileData)
	if tutorialState.RewardsClaimed then
		return false
	end

	tutorialState.RewardsClaimed = true
	profileData.CountsByModelName.Nobara = (profileData.CountsByModelName.Nobara or 0) + 1
	grantCurrencyAmount(profileData, "Shards", 1000, true)
	profileData.Items.LuckPotion1h = (profileData.Items.LuckPotion1h or 0) + 1
	return true
end

local function completeTutorial(profileData)
	local tutorialState = getTutorialState(profileData)
	local grantedRewards = grantTutorialRewards(profileData)
	tutorialState.Active = false
	tutorialState.Step = "Completed"
	tutorialState.IsReplay = false
	return grantedRewards
end

local function getLocalizedText(profileData, jaText, enText)
	if profileData.Language == "en" then
		return enText
	end
	return jaText
end

local function resolveLanguageForPlayer(player, profileData)
	if profileData and profileData.LanguageMode == "Manual" then
		return localizationConfig.NormalizeLanguage(profileData.Language)
	end

	return localizationConfig.GetLanguageFromLocale(
		player and player.LocaleId or nil,
		nil
	)
end

local function getTotalSPCount(profileData)
	local total = 0
	for modelName, count in pairs(profileData.CountsByModelName) do
		local entry = getCharacterInfo(modelName)
		if entry and entry.Rarity == "SP" then
			total += tonumber(count) or 0
		end
	end
	return total
end

local function cleanupExpiredEffects(profileData)
	local activeEffects = profileData.ActiveEffects
	if not activeEffects then
		return false
	end

	if (activeEffects.LuckExpiresAt or 0) > 0 and os.time() >= activeEffects.LuckExpiresAt then
		activeEffects.LuckPotionItemId = ""
		activeEffects.LuckExpiresAt = 0
		activeEffects.LuckPercent = 0
		return true
	end

	return false
end

local function getActiveTitleIds(profileData)
	local ownedTitleIds = {}
	for titleId, isOwned in pairs(profileData.OwnedTitleIds or {}) do
		if isOwned then
			ownedTitleIds[#ownedTitleIds + 1] = titleId
		end
	end
	table.sort(ownedTitleIds)
	return ownedTitleIds
end

local function unlockTitle(profileData, titleId)
	if not profileData.OwnedTitleIds[titleId] then
		profileData.OwnedTitleIds[titleId] = true
		return true
	end
	return false
end

local function evaluateTitleUnlocks(profileData)
	local unlockedIds = {}

	if (profileData.DungeonClearCounts.FrierenDungeon or 0) >= 5 or getProfileModelCount(profileData, "Frieren") >= 1 then
		if unlockTitle(profileData, "FrierenLegacy") then
			unlockedIds[#unlockedIds + 1] = "FrierenLegacy"
		end
	end

	if getProfileModelCount(profileData, "YujiItadori") >= 2 then
		if unlockTitle(profileData, "SukunaVessel") then
			unlockedIds[#unlockedIds + 1] = "SukunaVessel"
		end
	end

	if getProfileModelCount(profileData, "IchigoWhite") >= 5 then
		if unlockTitle(profileData, "WhiteKing") then
			unlockedIds[#unlockedIds + 1] = "WhiteKing"
		end
	end

	if getProfileModelCount(profileData, "UraharaKisuke") >= 3 then
		if unlockTitle(profileData, "KarakuraCandyShop") then
			unlockedIds[#unlockedIds + 1] = "KarakuraCandyShop"
		end
	end

	if getProfileModelCount(profileData, "saber") >= 3 then
		if unlockTitle(profileData, "PromisedVictoryBlade") then
			unlockedIds[#unlockedIds + 1] = "PromisedVictoryBlade"
		end
	end

	if profileData.EquippedTitleId ~= "" and not profileData.OwnedTitleIds[profileData.EquippedTitleId] then
		profileData.EquippedTitleId = ""
	end

	return unlockedIds
end

local function getEquippedTitle(profileData)
	if profileData.EquippedTitleId == "" then
		return nil
	end
	if not profileData.OwnedTitleIds[profileData.EquippedTitleId] then
		return nil
	end
	return getTitleInfo(profileData.EquippedTitleId)
end

local function getTotalLuckPercent(profileData)
	local total = 0
	local equippedTitle = getEquippedTitle(profileData)
	if equippedTitle and equippedTitle.LuckPercent then
		total += equippedTitle.LuckPercent
	end
	if profileData.ActiveEffects and (profileData.ActiveEffects.LuckExpiresAt or 0) > os.time() then
		total += profileData.ActiveEffects.LuckPercent or 0
	end
	total += (((profileData.Admin or {}).BonusLuckPercent) or 0)
	return total
end

local function bumpAdminAnalyticsRoll()
	local analytics = adminRuntime.Analytics
	local todayKey = os.date("!%Y-%m-%d")
	if analytics.DateKey ~= todayKey then
		analytics.DateKey = todayKey
		analytics.TodayRolls = 0
		analytics.CharacterToday = {}
	end
	analytics.TotalRolls = (analytics.TotalRolls or 0) + 1
	analytics.TodayRolls = (analytics.TodayRolls or 0) + 1
	analytics.Dirty = true
end

local function bumpAdminAnalyticsCharacter(modelName, amount)
	local analytics = adminRuntime.Analytics
	local todayKey = os.date("!%Y-%m-%d")
	if analytics.DateKey ~= todayKey then
		analytics.DateKey = todayKey
		analytics.TodayRolls = 0
		analytics.CharacterToday = {}
	end
	local normalizedAmount = math.max(math.floor(tonumber(amount) or 0), 0)
	if normalizedAmount <= 0 or modelName == nil or modelName == "" then
		return
	end
	analytics.CharacterTotals[modelName] = (analytics.CharacterTotals[modelName] or 0) + normalizedAmount
	analytics.CharacterToday[modelName] = (analytics.CharacterToday[modelName] or 0) + normalizedAmount
	analytics.Dirty = true
end

local function getDropRateMultiplier(profileData)
	local equippedTitle = getEquippedTitle(profileData)
	if equippedTitle and tonumber(equippedTitle.DropRateMultiplier) then
		return math.max(tonumber(equippedTitle.DropRateMultiplier) or 1, 1)
	end
	return 1
end

local function canUseSukunaRoll(profileData)
	local equippedTitle = getEquippedTitle(profileData)
	if not equippedTitle or not equippedTitle.EnablesSukunaRoll then
		return false
	end
	return (profileData.SukunaCharge or 0) >= config.SukunaChargeRequired
end

local function canUseLelouchRoll(profileData)
	return (tonumber(profileData.LelouchRollCharges) or 0) > 0
end

local function buildTitlePayload(profileData)
	local entries = {}
	for _, titleEntry in ipairs(titleConfig.GetTitles()) do
		entries[#entries + 1] = {
			Id = titleEntry.Id,
			DisplayName = titleEntry.DisplayName,
			Description = titleEntry.Description,
			UnlockDescription = titleEntry.UnlockDescription,
			LuckPercent = titleEntry.LuckPercent or 0,
			Owned = profileData.OwnedTitleIds[titleEntry.Id] == true,
			Equipped = profileData.EquippedTitleId == titleEntry.Id,
			EnablesSukunaRoll = titleEntry.EnablesSukunaRoll == true,
			ProcItemId = titleEntry.ProcItemId or "",
			ProcChance = titleEntry.ProcChance or 0,
			DropRateMultiplier = tonumber(titleEntry.DropRateMultiplier) or 1,
		}
	end
	return entries
end

local function buildItemPayload(profileData)
	local items = {}
	for itemId, definition in pairs(titleConfig.ItemDefinitions) do
		items[#items + 1] = {
			ItemId = itemId,
			DisplayName = definition.DisplayName,
			Count = profileData.Items[itemId] or 0,
			DurationSeconds = definition.DurationSeconds,
			LuckPercent = definition.LuckPercent or 0,
			IconImage = definition.IconImage or "",
			Description = definition.Description or "",
			IsUsable = (tonumber(definition.DurationSeconds) ~= nil and tonumber(definition.DurationSeconds) > 0)
				or (definition.UseAction ~= nil and definition.UseAction ~= ""),
		}
	end
	table.sort(items, function(left, right)
		return left.DisplayName < right.DisplayName
	end)
	return {
		Entries = items,
		ActiveEffect = deepCopy(profileData.ActiveEffects),
	}
end

local function findPremiumShopItemById(itemId)
	local premiumShop = shopConfig.GetPremiumShop and shopConfig.GetPremiumShop() or nil
	if not premiumShop then
		return nil
	end

	for _, premiumItem in ipairs(premiumShop.Items or {}) do
		if premiumItem.Id == itemId then
			return premiumItem
		end
	end

	return nil
end

local function getPremiumGiftInventoryItemId(itemId)
	local premiumItem = findPremiumShopItemById(itemId)
	if not premiumItem then
		return nil
	end

	if premiumItem.Id == "AutoRoll" then
		return "AutoRollGift"
	end
	if premiumItem.Id == "QuickRoll" then
		return "QuickRollGift"
	end
	if premiumItem.Id == "DoubleCurrency" then
		return "DoubleCurrencyGift"
	end
	if premiumItem.Id == "StarterPack" then
		return "StarterPackGift"
	end
	if premiumItem.Id == "ShardPack100" then
		return "ShardPack100Gift"
	end
	if premiumItem.Id == "ShardPack500" then
		return "ShardPack500Gift"
	end
	if premiumItem.Id == "ShardPack1000" then
		return "ShardPack1000Gift"
	end
	if premiumItem.Id == "JJKCoinPack10" then
		return "JJKCoinPack10Gift"
	end
	if premiumItem.Id == "JJKCoinPack50" then
		return "JJKCoinPack50Gift"
	end
	if premiumItem.Id == "JJKCoinPack100" then
		return "JJKCoinPack100Gift"
	end

	return nil
end

local function getRareRollCinematicId(modelName)
	if modelName == "DIO" then
		return "DIO"
	end
	if modelName == "Gin" then
		return "Gin"
	end
	if modelName == "IchigoWhite" then
		return "IchigoWhite"
	end
	if modelName == "Lelouch" then
		return "Lelouch"
	end
	return nil
end

local function buildRareCinematicPreviewPayload(token)
	local normalizedToken = string.lower(tostring(token or ""))
	local modelNameByToken = {
		dio = "DIO",
		dion = "DIO",
		gin = "Gin",
		ichigowhite = "IchigoWhite",
		white = "IchigoWhite",
		hollow = "IchigoWhite",
		lelouch = "Lelouch",
		lucius = "Lelouch",
	}

	local modelName = modelNameByToken[normalizedToken]
	if not modelName then
		return nil
	end

	local characterInfo = getCharacterInfo(modelName)
	return {
		CinematicId = getRareRollCinematicId(modelName) or modelName,
		ModelName = modelName,
		DisplayName = characterInfo and characterInfo.DisplayName or modelName,
		Preview = true,
	}
end

local function getCraftQuestProgressValue(profileData, progressType)
	if progressType == "TotalRolls" then
		return tonumber(profileData.TotalRolls) or 0
	end
	if progressType == "PotionPurchases" then
		return tonumber(profileData.QuestCounters and profileData.QuestCounters.LuckPotionPurchases) or 0
	end
	if progressType == "GojoRaidClears" then
		return tonumber(profileData.RaidClearCounts and profileData.RaidClearCounts.GojoRaid) or 0
	end
	if progressType == "FrierenDungeonClears" then
		return tonumber(profileData.DungeonClearCounts and profileData.DungeonClearCounts.FrierenDungeon) or 0
	end
	return 0
end

do
	local function getSeasonPassDayStamp()
		return math.floor(os.time() / 86400)
	end

	local function getSeasonPassProgressValue(profileData, progressType)
		local counters = profileData.QuestCounters or {}
		if progressType == "TotalRolls" then
			return tonumber(profileData.TotalRolls) or 0
		end
		if progressType == "LuckPotionPurchases" then
			return tonumber(counters.LuckPotionPurchases) or 0
		end
		if progressType == "RaidPlays" then
			return tonumber(counters.RaidPlays) or 0
		end
		if progressType == "DungeonClears" then
			return tonumber(counters.DungeonClears) or 0
		end
		if progressType == "LegendaryObtained" then
			return tonumber(counters.LegendaryObtained) or 0
		end
		if progressType == "MythicObtained" then
			return tonumber(counters.MythicObtained) or 0
		end
		if progressType == "SPObtained" then
			return tonumber(counters.SPObtained) or 0
		end
		return 0
	end

	local function ensureSeasonPassState(profileData)
		profileData.SeasonPass = type(profileData.SeasonPass) == "table" and profileData.SeasonPass or {}
		profileData.SeasonPass.Exp = tonumber(profileData.SeasonPass.Exp) or 0
		profileData.SeasonPass.ClaimedLevels = type(profileData.SeasonPass.ClaimedLevels) == "table" and profileData.SeasonPass.ClaimedLevels or {}
		profileData.SeasonPass.DailyMissions = type(profileData.SeasonPass.DailyMissions) == "table" and profileData.SeasonPass.DailyMissions or {}
		profileData.SeasonPass.DailyDayStamp = tonumber(profileData.SeasonPass.DailyDayStamp) or 0
		return profileData.SeasonPass
	end

	local function rollDailyMissions(profileData)
		local seasonState = ensureSeasonPassState(profileData)
		local pool = seasonPassConfig.GetDailyMissionPool()
		local chosen = {}
		local usedIndices = {}
		local dayStamp = getSeasonPassDayStamp()
		local randomSource = Random.new(dayStamp + (tonumber(profileData.TotalRolls) or 0) + ((tonumber(profileData.Shards) or 0) * 3))
		while #chosen < math.min(3, #pool) do
			local index = randomSource:NextInteger(1, #pool)
			if not usedIndices[index] then
				usedIndices[index] = true
				local missionDefinition = pool[index]
				chosen[#chosen + 1] = {
					Id = missionDefinition.Id,
					Claimed = false,
					StartValue = getSeasonPassProgressValue(profileData, missionDefinition.ProgressType),
				}
			end
		end
		seasonState.DailyDayStamp = dayStamp
		seasonState.DailyMissions = chosen
	end

	local function ensureSeasonPassDailyMissions(profileData)
		local seasonState = ensureSeasonPassState(profileData)
		if seasonState.DailyDayStamp ~= getSeasonPassDayStamp() or #seasonState.DailyMissions == 0 then
			rollDailyMissions(profileData)
			return true
		end
		return false
	end

	seasonPassApi.GrantExp = function(profileContainer, amount)
		if not profileContainer or amount == nil then
			return false
		end
		local normalizedAmount = math.max(math.floor(tonumber(amount) or 0), 0)
		if normalizedAmount <= 0 then
			return false
		end
		local seasonState = ensureSeasonPassState(profileContainer.Data)
		seasonState.Exp += normalizedAmount
		return true
	end

	seasonPassApi.Refresh = function(profileContainer)
		if not profileContainer then
			return false, 0
		end
		local didChange = ensureSeasonPassDailyMissions(profileContainer.Data)
		local seasonState = ensureSeasonPassState(profileContainer.Data)
		local missionPoolById = {}
		for _, mission in ipairs(seasonPassConfig.GetDailyMissionPool()) do
			missionPoolById[mission.Id] = mission
		end
		local completedCount = 0
		for _, missionState in ipairs(seasonState.DailyMissions) do
			local missionDefinition = missionPoolById[missionState.Id]
			if missionDefinition and missionState.Claimed ~= true then
				local startValue = tonumber(missionState.StartValue) or 0
				local currentValue = getSeasonPassProgressValue(profileContainer.Data, missionDefinition.ProgressType)
				local progressValue = math.max(currentValue - startValue, 0)
				if progressValue >= (missionDefinition.Target or 0) then
					missionState.Claimed = true
					seasonState.Exp += math.max(math.floor(tonumber(missionDefinition.ExpReward) or 0), 0)
					completedCount += 1
					didChange = true
				end
			end
		end
		return didChange, completedCount
	end

	seasonPassApi.BuildStatePayload = function(profileData)
		ensureSeasonPassDailyMissions(profileData)
		local seasonState = ensureSeasonPassState(profileData)
		local currentLevel = seasonPassConfig.GetCurrentLevel(seasonState.Exp)
		local rewards = {}
		for _, rewardEntry in ipairs(seasonPassConfig.Rewards) do
			rewards[#rewards + 1] = {
				Level = rewardEntry.Level,
				Claimed = seasonState.ClaimedLevels[tostring(rewardEntry.Level)] == true,
				CanClaim = rewardEntry.Level <= currentLevel and seasonState.ClaimedLevels[tostring(rewardEntry.Level)] ~= true,
				Reward = deepCopy(rewardEntry.Reward),
			}
		end
		local missionPoolById = {}
		for _, missionDefinition in ipairs(seasonPassConfig.GetDailyMissionPool()) do
			missionPoolById[missionDefinition.Id] = missionDefinition
		end
		local dailyMissions = {}
		for _, missionState in ipairs(seasonState.DailyMissions) do
			local missionDefinition = missionPoolById[missionState.Id]
			if missionDefinition then
				local currentValue = getSeasonPassProgressValue(profileData, missionDefinition.ProgressType)
				local progressValue = math.max(currentValue - (tonumber(missionState.StartValue) or 0), 0)
				dailyMissions[#dailyMissions + 1] = {
					Id = missionDefinition.Id,
					DisplayName = missionDefinition.DisplayName,
					DisplayNameEn = missionDefinition.DisplayNameEn,
					Target = missionDefinition.Target,
					Progress = math.min(progressValue, missionDefinition.Target or progressValue),
					ExpReward = missionDefinition.ExpReward,
					Claimed = missionState.Claimed == true,
				}
			end
		end
		return {
			Id = seasonPassConfig.Id,
			DisplayName = seasonPassConfig.DisplayName,
			DisplayNameEn = seasonPassConfig.DisplayNameEn,
			Exp = seasonState.Exp,
			CurrentLevel = currentLevel,
			MaxLevel = seasonPassConfig.MaxLevel,
			XPPerLevel = seasonPassConfig.XPPerLevel,
			CurrentLevelStartExp = seasonPassConfig.GetLevelStartExp(currentLevel),
			NextLevelExp = seasonPassConfig.GetLevelEndExp(currentLevel),
			Rewards = rewards,
			DailyMissions = dailyMissions,
		}
	end

	seasonPassApi.GetBeginnerProgressValue = function(profileData, progressType)
		local counters = profileData.QuestCounters or {}
		if progressType == "TotalRolls" then
			return tonumber(profileData.TotalRolls) or 0
		end
		if progressType == "HasEquippedCharacter" then
			return tonumber(counters.ProfileCharacterSet) or 0
		end
		if progressType == "DungeonPlays" then
			return tonumber(counters.DungeonPlays) or 0
		end
		if progressType == "RaidPlays" then
			return tonumber(counters.RaidPlays) or 0
		end
		if progressType == "ShopPurchases" then
			return tonumber(counters.ShopPurchases) or 0
		end
		return 0
	end

	seasonPassApi.EnsureBeginnerState = function(profileData)
		profileData.BeginnerMissions = type(profileData.BeginnerMissions) == "table" and profileData.BeginnerMissions or {}
		profileData.BeginnerMissions.ClaimedMissionIds = type(profileData.BeginnerMissions.ClaimedMissionIds) == "table"
			and profileData.BeginnerMissions.ClaimedMissionIds
			or {}
		profileData.BeginnerMissions.CompletionRewardClaimed = profileData.BeginnerMissions.CompletionRewardClaimed == true
		return profileData.BeginnerMissions
	end

	seasonPassApi.BuildBeginnerStatePayload = function(profileData)
		local beginnerState = seasonPassApi.EnsureBeginnerState(profileData)
		local missions = {}
		local completedCount = 0
		local claimedCount = 0
		for _, missionDefinition in ipairs(seasonPassApi.BeginnerConfig.GetMissions()) do
			local progress = seasonPassApi.GetBeginnerProgressValue(profileData, missionDefinition.ProgressType)
			local target = tonumber(missionDefinition.Target) or 0
			local isComplete = progress >= target
			local isClaimed = beginnerState.ClaimedMissionIds[missionDefinition.Id] == true
			if isComplete then
				completedCount += 1
			end
			if isClaimed then
				claimedCount += 1
			end
			missions[#missions + 1] = {
				Id = missionDefinition.Id,
				DisplayName = missionDefinition.DisplayName,
				DisplayNameEn = missionDefinition.DisplayNameEn,
				ProgressType = missionDefinition.ProgressType,
				Progress = math.min(progress, target),
				Target = target,
				IsComplete = isComplete,
				IsClaimed = isClaimed,
				Rewards = deepCopy(missionDefinition.Rewards or {}),
			}
		end
		return {
			Id = seasonPassApi.BeginnerConfig.Id,
			DisplayName = seasonPassApi.BeginnerConfig.DisplayName,
			DisplayNameEn = seasonPassApi.BeginnerConfig.DisplayNameEn,
			Missions = missions,
			CompletedCount = completedCount,
			ClaimedCount = claimedCount,
			TotalCount = #missions,
			CanClaimCompletionReward = completedCount >= #missions and beginnerState.CompletionRewardClaimed ~= true,
			CompletionRewardClaimed = beginnerState.CompletionRewardClaimed == true,
			CompletionRewards = deepCopy((seasonPassApi.BeginnerConfig.CompletionReward or {}).Rewards or {}),
		}
	end

	seasonPassApi.ClaimBeginnerMission = function(profileContainer, missionId)
		if not profileContainer then
			return false, "Profile is not loaded."
		end
		local missionDefinition = seasonPassApi.BeginnerConfig.GetMissionById(missionId)
		if not missionDefinition then
			return false, "Mission not found."
		end
		local beginnerState = seasonPassApi.EnsureBeginnerState(profileContainer.Data)
		if beginnerState.ClaimedMissionIds[missionId] == true then
			return false, "This mission reward has already been claimed."
		end
		local progress = seasonPassApi.GetBeginnerProgressValue(profileContainer.Data, missionDefinition.ProgressType)
		if progress < (tonumber(missionDefinition.Target) or 0) then
			return false, "This mission is not complete yet."
		end
		local rewardNames = {}
		for _, reward in ipairs(missionDefinition.Rewards or {}) do
			local rewardName = grantConfiguredReward(profileContainer, reward)
			if rewardName and rewardName ~= "" then
				rewardNames[#rewardNames + 1] = rewardName
			end
		end
		beginnerState.ClaimedMissionIds[missionId] = true
		return true, rewardNames
	end

	seasonPassApi.ClaimBeginnerCompletion = function(profileContainer)
		if not profileContainer then
			return false, "Profile is not loaded."
		end
		local beginnerState = seasonPassApi.EnsureBeginnerState(profileContainer.Data)
		if beginnerState.CompletionRewardClaimed == true then
			return false, "This completion reward has already been claimed."
		end
		for _, missionDefinition in ipairs(seasonPassApi.BeginnerConfig.GetMissions()) do
			local progress = seasonPassApi.GetBeginnerProgressValue(profileContainer.Data, missionDefinition.ProgressType)
			if progress < (tonumber(missionDefinition.Target) or 0) then
				return false, "Complete every beginner mission first."
			end
		end
		local rewardNames = {}
		for _, reward in ipairs((seasonPassApi.BeginnerConfig.CompletionReward or {}).Rewards or {}) do
			local rewardName = grantConfiguredReward(profileContainer, reward)
			if rewardName and rewardName ~= "" then
				rewardNames[#rewardNames + 1] = rewardName
			end
		end
		beginnerState.CompletionRewardClaimed = true
		return true, rewardNames
	end

	seasonPassApi.ClaimReward = function(profileContainer, level)
		if not profileContainer then
			return false, "Profile is not loaded."
		end
		local normalizedLevel = math.max(math.floor(tonumber(level) or 0), 0)
		local rewardEntry = seasonPassConfig.GetRewardForLevel(normalizedLevel)
		if not rewardEntry then
			return false, "Reward not found."
		end
		local seasonState = ensureSeasonPassState(profileContainer.Data)
		local claimKey = tostring(normalizedLevel)
		if seasonState.ClaimedLevels[claimKey] == true then
			return false, "This reward has already been claimed."
		end
		if normalizedLevel > seasonPassConfig.GetCurrentLevel(seasonState.Exp) then
			return false, "This reward is not unlocked yet."
		end
		local rewardName = grantConfiguredReward(profileContainer, rewardEntry.Reward)
		seasonState.ClaimedLevels[claimKey] = true
		return true, rewardName or ("Level " .. tostring(normalizedLevel))
	end
end

local function buildCraftStatePayload(profileData)
	local recipes = {}
	for _, recipe in ipairs(craftConfig.GetRecipes()) do
		local requirementEntries = {}
		local canCraft = true
		for _, requirement in ipairs(recipe.RequiredCharacters or {}) do
			local ownedCount = getProfileModelCount(profileData, requirement.ModelName)
			if ownedCount < (requirement.Count or 0) then
				canCraft = false
			end
			local characterInfo = getCharacterInfo(requirement.ModelName)
			requirementEntries[#requirementEntries + 1] = {
				ModelName = requirement.ModelName,
				DisplayName = characterInfo and characterInfo.DisplayName or requirement.ModelName,
				RequiredCount = requirement.Count or 0,
				OwnedCount = ownedCount,
				Rarity = characterInfo and characterInfo.Rarity or "Common",
			}
		end

		local requiredItems = {}
		for _, requirement in ipairs(recipe.RequiredItems or {}) do
			local ownedCount = profileData.Items[requirement.ItemId] or 0
			if ownedCount < (requirement.Count or 0) then
				canCraft = false
			end
			local itemDefinition = titleConfig.GetItemDefinition(requirement.ItemId)
			requiredItems[#requiredItems + 1] = {
				ItemId = requirement.ItemId,
				DisplayName = itemDefinition and itemDefinition.DisplayName or requirement.ItemId,
				RequiredCount = requirement.Count or 0,
				OwnedCount = ownedCount,
				IconImage = itemDefinition and itemDefinition.IconImage or "",
			}
		end

		local resultItemId = recipe.ResultItemId or ""
		local resultItemDefinition = resultItemId ~= "" and titleConfig.GetItemDefinition(resultItemId) or nil
		local resultItemCount = resultItemId ~= "" and (profileData.Items[resultItemId] or 0) or 0
		local resultCharacter = recipe.ResultModelName and getCharacterInfo(recipe.ResultModelName) or nil
		local questObjectives = {}
		local questComplete = true
		for _, objective in ipairs((recipe.Quest and recipe.Quest.Objectives) or {}) do
			local progressValue = getCraftQuestProgressValue(profileData, objective.ProgressType)
			local targetValue = tonumber(objective.Target) or 0
			if progressValue < targetValue then
				questComplete = false
			end
			questObjectives[#questObjectives + 1] = {
				Id = objective.Id,
				DisplayName = objective.DisplayName,
				Progress = math.min(progressValue, targetValue),
				Target = targetValue,
				IsComplete = progressValue >= targetValue,
			}
		end

		local rewardCharacter = recipe.Quest and getCharacterInfo(recipe.Quest.RewardModelName) or nil
		local questPayload = recipe.Quest and {
			Id = recipe.Quest and recipe.Quest.Id or "",
			DisplayName = recipe.Quest and recipe.Quest.DisplayName or "",
			RewardModelName = recipe.Quest and recipe.Quest.RewardModelName or "",
			RewardDisplayName = rewardCharacter and rewardCharacter.DisplayName or (recipe.Quest and recipe.Quest.RewardModelName or ""),
			RewardRarity = rewardCharacter and rewardCharacter.Rarity or "SP",
			HasCatalyst = resultItemCount > 0,
			RewardOwned = getProfileModelCount(profileData, recipe.Quest and recipe.Quest.RewardModelName or "") > 0,
			CanClaim = resultItemCount > 0 and questComplete and getProfileModelCount(profileData, recipe.Quest and recipe.Quest.RewardModelName or "") == 0,
			Objectives = questObjectives,
		} or nil
		recipes[#recipes + 1] = {
			Id = recipe.Id,
			DisplayName = recipe.DisplayName,
			Description = recipe.Description or "",
			ResultItemId = resultItemId,
			ResultItemDisplayName = resultItemDefinition and resultItemDefinition.DisplayName or resultItemId,
			ResultModelName = recipe.ResultModelName or "",
			ResultDisplayName = resultCharacter and resultCharacter.DisplayName or (resultItemDefinition and resultItemDefinition.DisplayName or recipe.DisplayName),
			ResultItemCount = resultItemCount,
			ResultItemIconImage = resultItemDefinition and resultItemDefinition.IconImage or "",
			PreviewModelName = recipe.PreviewModelName or "",
			CanCraft = canCraft
				and (
					not recipe.Quest
					or (
						(getProfileModelCount(profileData, recipe.Quest and recipe.Quest.RewardModelName or "") == 0)
						and (resultItemCount <= 0)
					)
				),
			RequiredCharacters = requirementEntries,
			RequiredItems = requiredItems,
			Quest = questPayload,
		}
	end

	return {
		Recipes = recipes,
	}
end

local function clampNumber(value, minimum, maximum)
	return math.max(minimum, math.min(value, maximum))
end

local function getDungeonStageDefinition(stageId)
	return dungeonConfig.GetStageById(stageId) or dungeonConfig.GetDefaultStage()
end

local function createDungeonUnitFromEntry(entry, side, index)
	local unit = {
		UnitId = tostring(side) .. "_" .. tostring(entry.ModelName) .. "_" .. tostring(index),
		Side = side,
		ModelName = entry.ModelName,
		DisplayName = entry.DisplayName,
		Rarity = entry.Rarity or "Common",
		Attribute = entry.Attribute or config.GetCharacterAttribute(entry.ModelName),
		SynergyTags = deepCopy(entry.SynergyTags or config.GetCharacterSynergyTags(entry.ModelName) or {}),
		MaxHP = tonumber(entry.HP) or 100,
		HP = tonumber(entry.HP) or 100,
		BaseATK = tonumber(entry.ATK) or 20,
		BaseSPD = tonumber(entry.SPD) or 20,
		AttackBuffMultiplier = 1,
		SpeedBuffMultiplier = 1,
		DamageTakenMultiplier = 0,
		DamageTakenMultiplierTurns = 0,
		NextDamageBonusMultiplier = 0,
		NextDamageReductionMultiplier = 0,
		NormalAttackMultiplier = 1,
		NormalAttackMultiplierTurns = 0,
		DrainPercent = 0,
		DrainTurns = 0,
		EvadeNextHitChance = 0,
		SkipTurnCount = 0,
		FrozenTurnCount = 0,
		BurnNextActionPercent = 0,
		PoisonActionPercent = 0,
		PoisonTurnCount = 0,
		BloomFollowUpPercent = 0,
		BloomFollowUpSourceUnitId = "",
		Skill = entry.Skill and deepCopy(entry.Skill) or nil,
		SkillCooldownRemaining = 0,
		Position = index,
	}

	if unit.Skill and not unit.Skill.Cooldown then
		unit.Skill.Cooldown = dungeonConfig.DefaultSkillCooldown
	end

	return unit
end

local function getDungeonUnitATK(unit)
	return math.max(math.floor(unit.BaseATK * (unit.AttackBuffMultiplier or 1)), 1)
end

local function getDungeonUnitSPD(unit)
	return math.max(math.floor(unit.BaseSPD * (unit.SpeedBuffMultiplier or 1)), 1)
end

local function isDungeonUnitAlive(unit)
	return unit and unit.HP > 0
end

local function appendDungeonLog(battle, text)
	battle.Log[#battle.Log + 1] = text
	if #battle.Log > 10 then
		table.remove(battle.Log, 1)
	end
end

local function getLivingDungeonUnits(team)
	local living = {}
	for _, unit in ipairs(team) do
		if isDungeonUnitAlive(unit) then
			living[#living + 1] = unit
		end
	end
	return living
end

local function findDungeonUnitById(battle, unitId)
	if not unitId then
		return nil
	end

	for _, unit in ipairs(battle.PlayerTeam) do
		if unit.UnitId == unitId then
			return unit
		end
	end

	for _, unit in ipairs(battle.EnemyTeam) do
		if unit.UnitId == unitId then
			return unit
		end
	end

	return nil
end

local function chooseRandomLivingDungeonUnit(team, excludedIds)
	local candidates = {}
	for _, unit in ipairs(team) do
		if isDungeonUnitAlive(unit) and not (excludedIds and excludedIds[unit.UnitId]) then
			candidates[#candidates + 1] = unit
		end
	end

	if #candidates == 0 then
		return nil
	end

	return candidates[math.random(1, #candidates)]
end

local function getFirstLivingDungeonUnit(team)
	for _, unit in ipairs(team) do
		if isDungeonUnitAlive(unit) then
			return unit
		end
	end
	return nil
end

local function consumeDungeonDamageBonus(unit, didDealDamage)
	local bonus = unit.NextDamageBonusMultiplier or 0
	if didDealDamage and bonus > 0 then
		unit.NextDamageBonusMultiplier = 0
	end
	return bonus
end

local function dealDungeonDamage(battle, actor, target, multiplier, reasonText)
	if not actor or not target or not isDungeonUnitAlive(target) then
		return 0
	end

	local pendingBonus = actor.NextDamageBonusMultiplier or 0
	local totalMultiplier = multiplier * (1 + pendingBonus)
	local attributeMultiplier = config.GetAttributeEffectivenessMultiplier(actor.Attribute, target.Attribute)
	if attributeMultiplier > 1 then
		totalMultiplier *= attributeMultiplier
	end
	local damage = math.max(math.floor(getDungeonUnitATK(actor) * totalMultiplier), 1)
	local evadeChance = target.EvadeNextHitChance or 0
	if evadeChance > 0 then
		target.EvadeNextHitChance = 0
		if math.random() <= evadeChance then
			appendDungeonLog(battle, ("%s \u{306F}\u{653B}\u{6483}\u{3092}\u{56DE}\u{907F}\u{3057}\u{305F}"):format(target.DisplayName))
			consumeDungeonDamageBonus(actor, true)
			return 0
		end
	end
	local pendingReduction = target.NextDamageReductionMultiplier or 0
	if pendingReduction > 0 then
		damage = math.max(math.floor(damage * math.max(1 - pendingReduction, 0.1)), 1)
		target.NextDamageReductionMultiplier = 0
		appendDungeonLog(battle, ("%s \u{306F}\u{88AB}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{8EFD}\u{6E1B}\u{3067}\u{8010}\u{3048}\u{305F}"):format(target.DisplayName))
	end
	local damageTakenMultiplier = 1 + math.max(target.DamageTakenMultiplier or 0, 0)
	if damageTakenMultiplier > 1 then
		damage = math.max(math.floor(damage * damageTakenMultiplier), 1)
	end
	target.HP = clampNumber(target.HP - damage, 0, target.MaxHP)

	appendDungeonLog(
		battle,
		("%s%s%s \u{3067} %s \u{306B} %d \u{30C0}\u{30E1}\u{30FC}\u{30B8}"):format(
			actor.DisplayName,
			pendingBonus > 0 and " \u{5F37}\u{5316}" or "",
			reasonText and (" " .. reasonText) or "",
			target.DisplayName,
			damage
		)
	)

	if target.HP <= 0 then
		appendDungeonLog(battle, ("%s \u{306F}\u{5012}\u{308C}\u{305F}"):format(target.DisplayName))
	end

	if (actor.DrainPercent or 0) > 0 and damage > 0 and actor.HP > 0 then
		local healAmount = math.max(math.floor(damage * actor.DrainPercent), 1)
		actor.HP = clampNumber(actor.HP + healAmount, 0, actor.MaxHP)
		appendDungeonLog(battle, ("%s \u{306F}\u{5438}\u{53CE}\u{3067} %d \u{56DE}\u{5FA9}\u{3057}\u{305F}"):format(actor.DisplayName, healAmount))
	end

	if attributeMultiplier > 1 then
		appendDungeonLog(battle, ("%s \u{306E}\u{5C5E}\u{6027}\u{76F8}\u{6027}\u{304C}\u{767A}\u{63EE}\u{3055}\u{308C}\u{305F}"):format(actor.DisplayName))
	end

	consumeDungeonDamageBonus(actor, true)
	return damage
end

local function healDungeonUnit(unit, amount)
	unit.HP = clampNumber(unit.HP + amount, 0, unit.MaxHP)
end

local function buildOwnedDungeonEntries(profileData)
	local ownedEntries = {}
	local equippedModelName = profileData.EquippedModelName

	for _, entry in ipairs(characterCatalog.Entries) do
		if (profileData.CountsByModelName[entry.ModelName] or 0) > 0 then
			ownedEntries[#ownedEntries + 1] = entry
		end
	end

	table.sort(ownedEntries, function(left, right)
		local leftIsEquipped = left.ModelName == equippedModelName
		local rightIsEquipped = right.ModelName == equippedModelName
		if leftIsEquipped ~= rightIsEquipped then
			return leftIsEquipped
		end

		local leftOrder = config.GetRarityOrder(left.Rarity)
		local rightOrder = config.GetRarityOrder(right.Rarity)
		if leftOrder ~= rightOrder then
			return leftOrder > rightOrder
		end

		local leftPower = (tonumber(left.ATK) or 0) + (tonumber(left.HP) or 0) + (tonumber(left.SPD) or 0)
		local rightPower = (tonumber(right.ATK) or 0) + (tonumber(right.HP) or 0) + (tonumber(right.SPD) or 0)
		if leftPower ~= rightPower then
			return leftPower > rightPower
		end

		return left.DisplayName < right.DisplayName
	end)

	return ownedEntries
end

local function buildPlayerDungeonTeamEntries(profileData)
	local ownedEntries = buildOwnedDungeonEntries(profileData)
	local entriesByModelName = {}
	for _, entry in ipairs(ownedEntries) do
		entriesByModelName[entry.ModelName] = entry
	end

	local selected = {}
	local seen = {}
	for index = 1, dungeonConfig.MaxTeamSize do
		local configuredModelName = profileData.DungeonTeamModelNames and profileData.DungeonTeamModelNames[index] or nil
		local configuredEntry = configuredModelName and entriesByModelName[configuredModelName] or nil
		if configuredEntry and not seen[configuredEntry.ModelName] then
			selected[#selected + 1] = configuredEntry
			seen[configuredEntry.ModelName] = true
		end
	end

	for _, entry in ipairs(ownedEntries) do
		if #selected >= dungeonConfig.MaxTeamSize then
			break
		end
		if not seen[entry.ModelName] then
			selected[#selected + 1] = entry
			seen[entry.ModelName] = true
		end
	end

	return selected, ownedEntries
end

local function buildDungeonUnitSnapshot(unit)
	local skillName = unit.Skill and unit.Skill.Name or ""
	local skillCooldown = unit.SkillCooldownRemaining or 0
	return {
		UnitId = unit.UnitId,
		Side = unit.Side,
		ModelName = unit.ModelName,
		DisplayName = unit.DisplayName,
		Attribute = unit.Attribute or config.DefaultAttribute,
		SynergyTags = deepCopy(unit.SynergyTags or {}),
		OwnerUserId = unit.OwnerUserId or 0,
		OwnerName = unit.OwnerName or "",
		Rarity = unit.Rarity,
		HP = unit.HP,
		MaxHP = unit.MaxHP,
		ATK = getDungeonUnitATK(unit),
		SPD = getDungeonUnitSPD(unit),
		BaseATK = unit.BaseATK,
		BaseSPD = unit.BaseSPD,
		IsAlive = isDungeonUnitAlive(unit),
		SkillName = skillName,
		SkillDescription = unit.Skill and unit.Skill.Description or "",
		SkillCooldownRemaining = skillCooldown,
		SkillReady = skillName ~= "" and skillCooldown <= 0,
		AttackBuffPercent = math.floor(((unit.AttackBuffMultiplier or 1) - 1) * 100 + 0.5),
		SpeedBuffPercent = math.floor(((unit.SpeedBuffMultiplier or 1) - 1) * 100 + 0.5),
		DamageTakenBonusPercent = math.floor((unit.DamageTakenMultiplier or 0) * 100 + 0.5),
		DamageTakenBonusTurns = unit.DamageTakenMultiplierTurns or 0,
		NextDamageBonusPercent = math.floor((unit.NextDamageBonusMultiplier or 0) * 100 + 0.5),
		NextDamageReductionPercent = math.floor((unit.NextDamageReductionMultiplier or 0) * 100 + 0.5),
		NormalAttackMultiplierPercent = math.floor(((unit.NormalAttackMultiplier or 1) - 1) * 100 + 0.5),
		NormalAttackMultiplierTurns = unit.NormalAttackMultiplierTurns or 0,
		DrainPercent = math.floor((unit.DrainPercent or 0) * 100 + 0.5),
		DrainTurns = unit.DrainTurns or 0,
		EvadeNextHitPercent = math.floor((unit.EvadeNextHitChance or 0) * 100 + 0.5),
		SkipTurnCount = unit.SkipTurnCount or 0,
		FrozenTurnCount = unit.FrozenTurnCount or 0,
		BurnNextActionPercent = math.floor((unit.BurnNextActionPercent or 0) * 100 + 0.5),
		PoisonActionPercent = math.floor((unit.PoisonActionPercent or 0) * 100 + 0.5),
		PoisonTurnCount = unit.PoisonTurnCount or 0,
	}
end

local function buildDungeonStatePayload(profileData, battle)
	local stage = battle and getDungeonStageDefinition(battle.StageId) or dungeonConfig.GetDefaultStage()
	local rewardCharacter = stage and getCharacterInfo(stage.RewardModelName) or nil
	local suggestedTeam = {}
	local selectedEntries, availableEntries = buildPlayerDungeonTeamEntries(profileData)
	for _, entry in ipairs(selectedEntries) do
		suggestedTeam[#suggestedTeam + 1] = {
			ModelName = entry.ModelName,
			DisplayName = entry.DisplayName,
			Rarity = entry.Rarity,
			Attribute = entry.Attribute or config.GetCharacterAttribute(entry.ModelName),
			ATK = entry.ATK,
			HP = entry.HP,
			SPD = entry.SPD,
			SkillName = entry.Skill and entry.Skill.Name or "",
			SkillDescription = entry.Skill and entry.Skill.Description or "",
		}
	end

	local availableTeam = {}
	for _, entry in ipairs(availableEntries) do
		availableTeam[#availableTeam + 1] = {
			ModelName = entry.ModelName,
			DisplayName = entry.DisplayName,
			Rarity = entry.Rarity,
			Attribute = entry.Attribute or config.GetCharacterAttribute(entry.ModelName),
			ATK = entry.ATK,
			HP = entry.HP,
			SPD = entry.SPD,
			SkillName = entry.Skill and entry.Skill.Name or "",
			SkillDescription = entry.Skill and entry.Skill.Description or "",
		}
	end

	local enemyPreview = {}
	if stage then
		for _, modelName in ipairs(stage.EnemyModelNames or {}) do
			local entry = getCharacterInfo(modelName)
			if entry then
				enemyPreview[#enemyPreview + 1] = {
					ModelName = entry.ModelName,
					DisplayName = entry.DisplayName,
					Rarity = entry.Rarity,
					Attribute = entry.Attribute or config.GetCharacterAttribute(entry.ModelName),
					ATK = entry.ATK,
					HP = entry.HP,
					SPD = entry.SPD,
					SkillName = entry.Skill and entry.Skill.Name or "",
				}
			end
		end
	end

	local extraRewardPreview = {}
	for _, reward in ipairs((stage and stage.ExtraRewards) or {}) do
		local displayName = reward.ItemId or reward.Currency or reward.Type or "Reward"
		local iconImage = ""
		if reward.Type == "Item" and reward.ItemId then
			local itemDefinition = titleConfig.GetItemDefinition(reward.ItemId)
			displayName = itemDefinition and itemDefinition.DisplayName or reward.ItemId
			iconImage = itemDefinition and itemDefinition.IconImage or ""
		elseif reward.Type == "Currency" and reward.Currency then
			local currencyDefinition = titleConfig.GetCurrencyDefinition and titleConfig.GetCurrencyDefinition(reward.Currency) or nil
			displayName = currencyDefinition and currencyDefinition.DisplayName or reward.Currency
			iconImage = currencyDefinition and currencyDefinition.IconImage or ""
		end
		extraRewardPreview[#extraRewardPreview + 1] = {
			Type = reward.Type,
			ItemId = reward.ItemId or "",
			Currency = reward.Currency or "",
			DisplayName = displayName,
			Amount = math.max(math.floor(tonumber(reward.Amount) or 1), 1),
			ChancePercent = math.floor((tonumber(reward.Chance) or 0) * 100 + 0.5),
			IconImage = iconImage,
		}
	end

	if not battle then
		return {
			HasActiveBattle = false,
			Status = "Idle",
			StageId = stage and stage.Id or "",
			StageName = stage and stage.DisplayName or "Dungeon",
			Description = stage and stage.Description or "",
			RewardModelName = rewardCharacter and rewardCharacter.ModelName or "",
			RewardDisplayName = rewardCharacter and rewardCharacter.DisplayName or "",
			RewardChancePercent = math.floor(((stage and stage.RewardChance) or 0) * 100),
			ExtraRewardPreview = extraRewardPreview,
			SuggestedTeam = suggestedTeam,
			AvailableTeam = availableTeam,
			EnemyPreview = enemyPreview,
			Log = {},
		}
	end

	local currentActor = findDungeonUnitById(battle, battle.CurrentActorId)
	local rewardResult = battle.RewardResult

	return {
		HasActiveBattle = true,
		Status = battle.Status,
		StageId = battle.StageId,
		StageName = battle.StageName,
		Description = stage and stage.Description or "",
		RewardModelName = rewardCharacter and rewardCharacter.ModelName or "",
		RewardDisplayName = rewardCharacter and rewardCharacter.DisplayName or "",
		RewardChancePercent = math.floor(((stage and stage.RewardChance) or 0) * 100),
		ExtraRewardPreview = extraRewardPreview,
		SuggestedTeam = suggestedTeam,
		AvailableTeam = availableTeam,
		EnemyPreview = enemyPreview,
		PlayerTeam = table.create(#battle.PlayerTeam),
		EnemyTeam = table.create(#battle.EnemyTeam),
		CurrentActorId = currentActor and currentActor.UnitId or "",
		CurrentActorName = currentActor and currentActor.DisplayName or "",
		PlayerCanAct = battle.Status == "InProgress" and currentActor and currentActor.Side == "Player" or false,
		Log = deepCopy(battle.Log),
		Message = battle.Message or "",
		RewardResult = rewardResult and deepCopy(rewardResult) or nil,
	}
end

local function populateDungeonTeamSnapshots(payload, battle)
	for _, unit in ipairs(battle.PlayerTeam) do
		payload.PlayerTeam[#payload.PlayerTeam + 1] = buildDungeonUnitSnapshot(unit)
	end

	for _, unit in ipairs(battle.EnemyTeam) do
		payload.EnemyTeam[#payload.EnemyTeam + 1] = buildDungeonUnitSnapshot(unit)
	end

	return payload
end

local function getDungeonBattleForUserId(userId)
	return activeDungeonBattlesByUserId[userId]
end

local function setDungeonBattleForUserId(userId, battle)
	activeDungeonBattlesByUserId[userId] = battle
end

local function clearDungeonBattleForUserId(userId)
	activeDungeonBattlesByUserId[userId] = nil
end

local function battleSideIsDefeated(team)
	for _, unit in ipairs(team) do
		if isDungeonUnitAlive(unit) then
			return false
		end
	end
	return true
end

local function rebuildDungeonTurnQueue(battle)
	local allLiving = {}
	for _, unit in ipairs(battle.PlayerTeam) do
		if isDungeonUnitAlive(unit) then
			allLiving[#allLiving + 1] = unit
		end
	end

	for _, unit in ipairs(battle.EnemyTeam) do
		if isDungeonUnitAlive(unit) then
			allLiving[#allLiving + 1] = unit
		end
	end

	table.sort(allLiving, function(left, right)
		local leftSpd = getDungeonUnitSPD(left)
		local rightSpd = getDungeonUnitSPD(right)
		if leftSpd ~= rightSpd then
			return leftSpd > rightSpd
		end

		if left.Side ~= right.Side then
			return left.Side == "Player"
		end

		return left.Position < right.Position
	end)

	battle.TurnQueue = {}
	for _, unit in ipairs(allLiving) do
		battle.TurnQueue[#battle.TurnQueue + 1] = unit.UnitId
	end
end

local function storeBestDungeonTeam(profileData)
	local bestEntries = buildOwnedDungeonEntries(profileData)
	local configured = {}
	local seen = {}
	for _, entry in ipairs(bestEntries) do
		if not seen[entry.ModelName] then
			configured[#configured + 1] = entry.ModelName
			seen[entry.ModelName] = true
		end
		if #configured >= dungeonConfig.MaxTeamSize then
			break
		end
	end
	profileData.DungeonTeamModelNames = configured
end

local function setDungeonTeamSlot(profileData, slotIndex, modelName)
	if type(slotIndex) ~= "number" or slotIndex < 1 or slotIndex > dungeonConfig.MaxTeamSize then
		return false, "Invalid dungeon slot."
	end

	local normalizedModelName = type(modelName) == "string" and modelName or ""
	local ownedEntries = buildOwnedDungeonEntries(profileData)
	local entriesByModelName = {}
	for _, entry in ipairs(ownedEntries) do
		entriesByModelName[entry.ModelName] = entry
	end

	if normalizedModelName ~= "" and not entriesByModelName[normalizedModelName] then
		return false, "You do not own that character."
	end

	local nextTeam = {}
	for index = 1, dungeonConfig.MaxTeamSize do
		local existing = profileData.DungeonTeamModelNames and profileData.DungeonTeamModelNames[index] or nil
		if type(existing) == "string" and existing ~= "" then
			nextTeam[index] = existing
		end
	end
	if normalizedModelName ~= "" then
		for index = 1, dungeonConfig.MaxTeamSize do
			if nextTeam[index] == normalizedModelName then
				nextTeam[index] = nil
			end
		end
	end
	nextTeam[slotIndex] = normalizedModelName ~= "" and normalizedModelName or nil

	local deduped = {}
	local seen = {}
	for index = 1, dungeonConfig.MaxTeamSize do
		local entryModelName = nextTeam[index]
		if entryModelName and not seen[entryModelName] then
			deduped[index] = entryModelName
			seen[entryModelName] = true
		end
	end
	profileData.DungeonTeamModelNames = deduped
	return true, nil
end

local function chooseDefaultDungeonTarget(battle, actor)
	if actor.Side == "Player" then
		return getFirstLivingDungeonUnit(battle.EnemyTeam)
	end
	return getFirstLivingDungeonUnit(battle.PlayerTeam)
end

local function prepareDungeonTurnUnit(battle, unit)
	if (unit.PoisonActionPercent or 0) > 0 and isDungeonUnitAlive(unit) then
		local poisonDamage = math.max(math.floor(unit.MaxHP * unit.PoisonActionPercent), 1)
		unit.HP = clampNumber(unit.HP - poisonDamage, 0, unit.MaxHP)
		appendDungeonLog(battle, ("%s \u{306F}\u{6BD2}\u{3067} %d \u{30C0}\u{30E1}\u{30FC}\u{30B8}"):format(unit.DisplayName, poisonDamage))
		if unit.HP <= 0 then
			appendDungeonLog(battle, ("%s \u{306F}\u{5012}\u{308C}\u{305F}"):format(unit.DisplayName))
		end
		if (unit.PoisonTurnCount or 0) > 0 then
			unit.PoisonTurnCount -= 1
			if unit.PoisonTurnCount <= 0 then
				unit.PoisonActionPercent = 0
				unit.PoisonTurnCount = 0
			end
		end
	end
	if (unit.BurnNextActionPercent or 0) > 0 and isDungeonUnitAlive(unit) then
		local burnDamage = math.max(math.floor(unit.MaxHP * unit.BurnNextActionPercent), 1)
		unit.HP = clampNumber(unit.HP - burnDamage, 0, unit.MaxHP)
		unit.BurnNextActionPercent = 0
		appendDungeonLog(battle, ("%s \u{306F}\u{3084}\u{3051}\u{3069}\u{3067} %d \u{30C0}\u{30E1}\u{30FC}\u{30B8}"):format(unit.DisplayName, burnDamage))
		if unit.HP <= 0 then
			appendDungeonLog(battle, ("%s \u{306F}\u{5012}\u{308C}\u{305F}"):format(unit.DisplayName))
		end
	end
	if unit.SkillCooldownRemaining and unit.SkillCooldownRemaining > 0 then
		unit.SkillCooldownRemaining -= 1
	end
	if (unit.DamageTakenMultiplierTurns or 0) > 0 then
		unit.DamageTakenMultiplierTurns -= 1
		if unit.DamageTakenMultiplierTurns <= 0 then
			unit.DamageTakenMultiplierTurns = 0
			unit.DamageTakenMultiplier = 0
		end
	end
end

local function consumeForcedSkipTurn(battle, unit)
	if not unit or (unit.SkipTurnCount or 0) <= 0 then
		return false
	end

	unit.SkipTurnCount = math.max((unit.SkipTurnCount or 0) - 1, 0)
	appendDungeonLog(battle, ("%s \u{306F}\u{6642}\u{9593}\u{505C}\u{6B62}\u{3067}\u{884C}\u{52D5}\u{3067}\u{304D}\u{306A}\u{3044}"):format(unit.DisplayName))
	return true
end

local function consumeFrozenTurn(battle, unit)
	if not unit or (unit.FrozenTurnCount or 0) <= 0 then
		return false
	end

	unit.FrozenTurnCount = math.max((unit.FrozenTurnCount or 0) - 1, 0)
	appendDungeonLog(battle, ("%s \u{306F}\u{51CD}\u{7D50}\u{3067}\u{884C}\u{52D5}\u{3067}\u{304D}\u{306A}\u{3044}"):format(unit.DisplayName))
	return true
end

local function resolveDungeonBattleResult(profileContainer, battle)
	if battle.Status == "Victory" then
		local stage = getDungeonStageDefinition(battle.StageId)
		local rewardCharacter = stage and getCharacterInfo(stage.RewardModelName) or nil
		profileContainer.Data.DungeonClearCounts[stage.Id] = (profileContainer.Data.DungeonClearCounts[stage.Id] or 0) + 1
		profileContainer.Data.QuestCounters.DungeonClears = (profileContainer.Data.QuestCounters.DungeonClears or 0) + 1
		seasonPassApi.GrantExp(profileContainer, seasonPassConfig.BaseXPRewards.DungeonClear)
		local rewardResult = {
			Awarded = false,
			RewardModelName = rewardCharacter and rewardCharacter.ModelName or "",
			RewardDisplayName = rewardCharacter and rewardCharacter.DisplayName or "",
			ShardReward = 0,
			WasNew = false,
			ExtraRewards = {},
		}

		local dropRateMultiplier = getDropRateMultiplier(profileContainer.Data)
		local rewardChance = math.min((stage and stage.RewardChance or 0) * dropRateMultiplier, 1)
		if stage and rewardCharacter and math.random() <= rewardChance then
			local previousCount = profileContainer.Data.CountsByModelName[rewardCharacter.ModelName] or 0
			profileContainer.Data.CountsByModelName[rewardCharacter.ModelName] = previousCount + 1
			rewardResult.Awarded = true
			rewardResult.WasNew = previousCount == 0
			if previousCount > 0 then
				rewardResult.ShardReward = config.GetDuplicateShardReward(rewardCharacter.Rarity)
				grantCurrencyAmount(profileContainer.Data, "Shards", rewardResult.ShardReward, true)
			end
			if profileContainer then
				profileContainer.Dirty = true
			end
			appendDungeonLog(battle, tostring(rewardCharacter.DisplayName) .. " \u{3092}\u{7372}\u{5F97}\u{3057}\u{305F}")
		elseif rewardCharacter then
			appendDungeonLog(battle, "\u{30D5}\u{30EA}\u{30FC}\u{30EC}\u{30F3}\u{306F}\u{898B}\u{3064}\u{304B}\u{3089}\u{306A}\u{304B}\u{3063}\u{305F}\u{3002}")
		end

		for _, extraReward in ipairs((stage and stage.ExtraRewards) or {}) do
			local dropChance = math.min((tonumber(extraReward.Chance) or 0) * dropRateMultiplier, 1)
			if dropChance > 0 and math.random() <= dropChance then
				local amount = math.max(math.floor(tonumber(extraReward.Amount) or 1), 1)
				local rewardName = ""
				if extraReward.Type == "Item" and extraReward.ItemId then
					profileContainer.Data.Items[extraReward.ItemId] = (profileContainer.Data.Items[extraReward.ItemId] or 0) + amount
					local itemDefinition = titleConfig.GetItemDefinition(extraReward.ItemId)
					rewardName = itemDefinition and itemDefinition.DisplayName or extraReward.ItemId
				elseif extraReward.Type == "Currency" and extraReward.Currency then
					grantCurrencyAmount(profileContainer.Data, extraReward.Currency, amount, true)
					rewardName = extraReward.Currency
				end

				if rewardName ~= "" then
					rewardResult.ExtraRewards[#rewardResult.ExtraRewards + 1] = {
						Type = extraReward.Type,
						ItemId = extraReward.ItemId or "",
						Currency = extraReward.Currency or "",
						DisplayName = rewardName,
						Amount = amount,
					}
					appendDungeonLog(battle, ("%s x%d \u{3092}\u{7372}\u{5F97}\u{3057}\u{305F}"):format(rewardName, amount))
				end
			end
		end

		evaluateTitleUnlocks(profileContainer.Data)
		seasonPassApi.Refresh(profileContainer)
		battle.RewardResult = rewardResult
		local hasExtraRewards = #rewardResult.ExtraRewards > 0
		battle.Message = (rewardResult.Awarded or hasExtraRewards)
			and "\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{30AF}\u{30EA}\u{30A2}\u{FF01}"
			or "\u{30AF}\u{30EA}\u{30A2}\u{3057}\u{305F}\u{304C}\u{30C9}\u{30ED}\u{30C3}\u{30D7}\u{306F}\u{306A}\u{3057}\u{3002}"
	elseif battle.Status == "Defeat" then
		battle.Message = "\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3067}\u{6557}\u{5317}\u{3057}\u{305F}\u{3002}"
	end
end

local function updateDungeonBattleStatus(profileContainer, battle)
	if battleSideIsDefeated(battle.EnemyTeam) then
		battle.Status = "Victory"
		resolveDungeonBattleResult(profileContainer, battle)
		return
	end

	if battleSideIsDefeated(battle.PlayerTeam) then
		battle.Status = "Defeat"
		resolveDungeonBattleResult(profileContainer, battle)
	end
end

local function triggerBloomFollowUpIfNeeded(battle, actingUnit)
	if not actingUnit or (actingUnit.BloomFollowUpPercent or 0) <= 0 then
		return
	end

	local followUpPercent = actingUnit.BloomFollowUpPercent or 0
	local sourceUnitId = actingUnit.BloomFollowUpSourceUnitId or ""
	actingUnit.BloomFollowUpPercent = 0
	actingUnit.BloomFollowUpSourceUnitId = ""
	if sourceUnitId == "" then
		return
	end

	local sourceUnit = findDungeonUnitById(battle, sourceUnitId)
	if not sourceUnit or not isDungeonUnitAlive(sourceUnit) then
		return
	end

	local enemyTeam = sourceUnit.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
	appendDungeonLog(battle, ("%s \u{306E}\u{7206}\u{82B1}\u{8FFD}\u{6483}\u{FF01}"):format(sourceUnit.DisplayName))
	for _, enemy in ipairs(enemyTeam) do
		if isDungeonUnitAlive(enemy) then
			dealDungeonDamage(battle, sourceUnit, enemy, followUpPercent > 0 and followUpPercent or 0.3, "\u{7206}\u{82B1}\u{8FFD}\u{6483}")
		end
	end
end

local function useDungeonSkill(battle, actor, target)
	if not actor.Skill then
		return false, "\u{3053}\u{306E}\u{30AD}\u{30E3}\u{30E9}\u{306F}\u{6280}\u{3092}\u{6301}\u{3063}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
	end

	if (actor.SkillCooldownRemaining or 0) > 0 then
		return false, ("\u{6280}\u{306F}\u{307E}\u{3060} %d \u{30BF}\u{30FC}\u{30F3}\u{3067}\u{3059}\u{3002}"):format(actor.SkillCooldownRemaining)
	end

	local effectId = actor.Skill.EffectId
	local startedWithDrainTurns = actor.DrainTurns or 0
	if effectId == "IsagiStriker" then
		local allyTeam = actor.Side == "Player" and battle.PlayerTeam or battle.EnemyTeam
		for _, ally in ipairs(allyTeam) do
			if isDungeonUnitAlive(ally) then
				ally.AttackBuffMultiplier *= 1.1
			end
		end
		appendDungeonLog(battle, ("%s \u{306E} %s \u{FF01}\u{5473}\u{65B9}\u{5168}\u{54E1}\u{306E}ATK\u{30A2}\u{30C3}\u{30D7}"):format(actor.DisplayName, actor.Skill.Name))
	elseif effectId == "TwiceDouble" then
		actor.NormalAttackMultiplier = 2
		actor.NormalAttackMultiplierTurns = 2
		appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}2\u{30BF}\u{30FC}\u{30F3}\u{306E}\u{9593}\u{3001}\u{901A}\u{5E38}\u{653B}\u{6483}\u{304C}2\u{500D}"):format(actor.DisplayName, actor.Skill.Name))
	elseif effectId == "MomoPsychic" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.3, actor.Skill.Name)
		local allyTeam = actor.Side == "Player" and battle.PlayerTeam or battle.EnemyTeam
		local buffTarget = chooseRandomLivingDungeonUnit(allyTeam)
		if buffTarget then
			buffTarget.AttackBuffMultiplier = math.max(buffTarget.AttackBuffMultiplier or 1, 1.1)
			appendDungeonLog(battle, ("%s \u{306E}ATK\u{304C}10%%\u{4E0A}\u{6607}"):format(buffTarget.DisplayName))
		end
	elseif effectId == "LuffyPistol" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.25, actor.Skill.Name)
		if isDungeonUnitAlive(target) and math.random() <= 0.5 then
			dealDungeonDamage(battle, actor, target, 1.7, "\u{8FFD}\u{6483}")
		end
	elseif effectId == "WhiteIchigoZangetsu" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.75, actor.Skill.Name)
	elseif effectId == "UraharaBenihime" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = chooseRandomLivingDungeonUnit(enemyTeam)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		target.SpeedBuffMultiplier = math.max((target.SpeedBuffMultiplier or 1) * 0.8, 0.4)
		appendDungeonLog(battle, ("%s \u{306E}SPD\u{304C}20%%\u{4F4E}\u{4E0B}"):format(target.DisplayName))
		dealDungeonDamage(battle, actor, target, 1.5, actor.Skill.Name)
	elseif effectId == "YujiBlackFlash" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		local usedTargets = { [target.UnitId] = true }
		dealDungeonDamage(battle, actor, target, 1.25, actor.Skill.Name)
		if math.random() <= 0.9 then
			local secondTarget = chooseRandomLivingDungeonUnit(enemyTeam, usedTargets)
			if secondTarget then
				usedTargets[secondTarget.UnitId] = true
				dealDungeonDamage(battle, actor, secondTarget, 1.25, "\u{9ED2}\u{9583}\u{9023}\u{9396}")
			end
		end
		if math.random() <= 0.6 then
			local thirdTarget = chooseRandomLivingDungeonUnit(enemyTeam, usedTargets)
			if thirdTarget then
				dealDungeonDamage(battle, actor, thirdTarget, 1.5, "\u{9ED2}\u{9583}\u{8FFD}\u{6483}")
			end
		end
	elseif effectId == "FernZoltraak" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		appendDungeonLog(battle, ("%s \u{306E} %s \u{FF01}"):format(actor.DisplayName, actor.Skill.Name))
		for _, enemy in ipairs(enemyTeam) do
			if isDungeonUnitAlive(enemy) then
				dealDungeonDamage(battle, actor, enemy, 0.75)
			end
		end
	elseif effectId == "HimmelSlash" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 2.0, actor.Skill.Name)
	elseif effectId == "FrierenZoltraak" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		appendDungeonLog(battle, ("%s \u{306E} %s \u{FF01}"):format(actor.DisplayName, actor.Skill.Name))
		for _, enemy in ipairs(enemyTeam) do
			if isDungeonUnitAlive(enemy) then
				dealDungeonDamage(battle, actor, enemy, 0.8)
			end
		end
		actor.NextDamageBonusMultiplier = (actor.NextDamageBonusMultiplier or 0) + 0.1
		appendDungeonLog(battle, ("%s \u{306E}\u{6B21}\u{56DE}\u{653B}\u{6483}\u{304C}\u{5F37}\u{5316}\u{3055}\u{308C}\u{305F}"):format(actor.DisplayName))
	elseif effectId == "RukiaSodeNoShirayuki" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.25, actor.Skill.Name)
		if isDungeonUnitAlive(target) and math.random() <= 0.25 then
			target.FrozenTurnCount = math.max(target.FrozenTurnCount or 0, 1)
			appendDungeonLog(battle, ("%s \u{306F}\u{51CD}\u{7D50}\u{3057}\u{305F}"):format(target.DisplayName))
		end
	elseif effectId == "KiraraLoveRendezvous" then
		local allyTeam = actor.Side == "Player" and battle.PlayerTeam or battle.EnemyTeam
		local buffedIds = {}
		local buffCount = 0
		for _ = 1, 2 do
			local ally = chooseRandomLivingDungeonUnit(allyTeam, buffedIds)
			if not ally then
				break
			end
			buffedIds[ally.UnitId] = true
			ally.NextDamageBonusMultiplier = math.max(ally.NextDamageBonusMultiplier or 0, 0.3)
			ally.NextDamageReductionMultiplier = math.max(ally.NextDamageReductionMultiplier or 0, 0.5)
			buffCount += 1
			appendDungeonLog(battle, ("%s \u{306F}%s \u{3067}\u{5F37}\u{5316}\u{3055}\u{308C}\u{305F}"):format(ally.DisplayName, actor.Skill.Name))
		end
		if buffCount == 0 then
			return false, "\u{5F37}\u{5316}\u{5BFE}\u{8C61}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
	elseif effectId == "SukunaOpen" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		appendDungeonLog(battle, ("%s \u{306E} %s \u{FF01}"):format(actor.DisplayName, actor.Skill.Name))
		for _, enemy in ipairs(enemyTeam) do
			if isDungeonUnitAlive(enemy) then
				dealDungeonDamage(battle, actor, enemy, 0.75)
			end
		end
		local burnedTarget = chooseRandomLivingDungeonUnit(enemyTeam)
		if burnedTarget then
			burnedTarget.BurnNextActionPercent = math.max(burnedTarget.BurnNextActionPercent or 0, 0.05)
			appendDungeonLog(battle, ("%s \u{306F}\u{3084}\u{3051}\u{3069}\u{72B6}\u{614B}\u{306B}\u{306A}\u{3063}\u{305F}"):format(burnedTarget.DisplayName))
		end
	elseif effectId == "ByakuyaSenbonzakura" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		for _, enemy in ipairs(enemyTeam) do
			if isDungeonUnitAlive(enemy) then
				enemy.SpeedBuffMultiplier = math.max((enemy.SpeedBuffMultiplier or 1) * 0.8, 0.4)
				enemy.AttackBuffMultiplier = math.max((enemy.AttackBuffMultiplier or 1) * 0.9, 0.4)
			end
		end
		appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}\u{6575}\u{5168}\u{4F53}\u{306E}SPD\u{3068}ATK\u{304C}\u{4F4E}\u{4E0B}"):format(actor.DisplayName, actor.Skill.Name))
	elseif effectId == "OrihimeShield" then
		local allyTeam = actor.Side == "Player" and battle.PlayerTeam or battle.EnemyTeam
		local livingAllies = getLivingDungeonUnits(allyTeam)
		if #livingAllies == 0 then
			return false, "\u{56DE}\u{5FA9}\u{5BFE}\u{8C61}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		for _, ally in ipairs(livingAllies) do
			healDungeonUnit(ally, math.max(math.floor(ally.MaxHP * 0.1), 1))
		end
		local guardedAlly = chooseRandomLivingDungeonUnit(allyTeam)
		if guardedAlly then
			guardedAlly.NextDamageReductionMultiplier = math.max(guardedAlly.NextDamageReductionMultiplier or 0, 0.1)
		end
		appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}\u{5473}\u{65B9}\u{5168}\u{54E1}\u{304C}\u{56DE}\u{5FA9}"):format(actor.DisplayName, actor.Skill.Name))
	elseif effectId == "IchigoZangetsu" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.3, actor.Skill.Name)
	elseif effectId == "GojoPurple" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = chooseRandomLivingDungeonUnit(enemyTeam)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 2.0, actor.Skill.Name)
		actor.EvadeNextHitChance = math.max(actor.EvadeNextHitChance or 0, 0.2)
		appendDungeonLog(battle, ("%s \u{306F}\u{6B21}\u{306E}\u{653B}\u{6483}\u{3092}20%%\u{3067}\u{56DE}\u{907F}\u{3059}\u{308B}"):format(actor.DisplayName))
	elseif effectId == "DioTimeStop" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = chooseRandomLivingDungeonUnit(enemyTeam)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		target.SkipTurnCount = math.max(target.SkipTurnCount or 0, 1)
		actor.NormalAttackMultiplier = math.max(actor.NormalAttackMultiplier or 1, 1.25)
		actor.NormalAttackMultiplierTurns = math.max(actor.NormalAttackMultiplierTurns or 0, 1)
		appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}%s \u{306F}1\u{30BF}\u{30FC}\u{30F3}\u{884C}\u{52D5}\u{4E0D}\u{80FD}"):format(actor.DisplayName, actor.Skill.Name, target.DisplayName))
		appendDungeonLog(battle, ("%s \u{306E}\u{6B21}\u{306E}\u{901A}\u{5E38}\u{653B}\u{6483}\u{304C}125%%\u{306B}\u{5F37}\u{5316}"):format(actor.DisplayName))
	elseif effectId == "NobaraResonance" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		if math.random() <= 0.3 then
			appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}\u{5168}\u{4F53}\u{306B}\u{97FF}\u{304F}"):format(actor.DisplayName, actor.Skill.Name))
			for _, enemy in ipairs(enemyTeam) do
				if isDungeonUnitAlive(enemy) then
					dealDungeonDamage(battle, actor, enemy, 1.5)
				end
			end
		else
			dealDungeonDamage(battle, actor, target, 1.5, actor.Skill.Name)
		end
	elseif effectId == "AizenHado90" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.75, actor.Skill.Name)
		local buffPool = {
			function(unit) unit.AttackBuffMultiplier = math.max(unit.AttackBuffMultiplier or 1, 1.1) end,
			function(unit) unit.SpeedBuffMultiplier = math.max(unit.SpeedBuffMultiplier or 1, 1.2) end,
			function(unit) unit.NextDamageBonusMultiplier = math.max(unit.NextDamageBonusMultiplier or 0, 0.3) end,
			function(unit) unit.NextDamageReductionMultiplier = math.max(unit.NextDamageReductionMultiplier or 0, 0.5) end,
			function(unit) unit.NormalAttackMultiplier = math.max(unit.NormalAttackMultiplier or 1, 1.25); unit.NormalAttackMultiplierTurns = math.max(unit.NormalAttackMultiplierTurns or 0, 1) end,
			function(unit) unit.EvadeNextHitChance = math.max(unit.EvadeNextHitChance or 0, 0.2) end,
		}
		for count = 1, 2 do
			local choiceIndex = math.random(1, #buffPool)
			buffPool[choiceIndex](actor)
		end
		appendDungeonLog(battle, ("%s \u{306F}\u{30E9}\u{30F3}\u{30C0}\u{30E0}\u{306A}\u{30D0}\u{30D5}\u{3092}2\u{3064}\u{7372}\u{5F97}"):format(actor.DisplayName))
	elseif effectId == "RimuruGluttony" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		local damageDealt = dealDungeonDamage(battle, actor, target, 1.25, actor.Skill.Name)
		if damageDealt > 0 then
			healDungeonUnit(actor, damageDealt)
			appendDungeonLog(battle, ("%s \u{306F} %d \u{56DE}\u{5FA9}\u{3057}\u{305F}"):format(actor.DisplayName, damageDealt))
		end
	elseif effectId == "ShinraCorna" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		local hitCount = 0
		for _ = 1, 3 do
			local randomTarget = chooseRandomLivingDungeonUnit(enemyTeam)
			if randomTarget then
				dealDungeonDamage(battle, actor, randomTarget, 0.7, actor.Skill.Name)
				hitCount += 1
			end
		end
		if hitCount == 0 then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
	elseif effectId == "BenimaruKagetsu" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.3, actor.Skill.Name)
		if math.random() <= 0.3 then
			appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}\u{5168}\u{4F53}\u{306B}\u{71C3}\u{3048}\u{5E83}\u{304C}\u{308B}"):format(actor.DisplayName, actor.Skill.Name))
			for _, enemy in ipairs(enemyTeam) do
				if isDungeonUnitAlive(enemy) then
					dealDungeonDamage(battle, actor, enemy, 0.75)
				end
			end
		end
	elseif effectId == "KanekiGhoul" then
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		target.DamageTakenMultiplier = math.max(target.DamageTakenMultiplier or 0, 0.2)
		target.DamageTakenMultiplierTurns = math.max(target.DamageTakenMultiplierTurns or 0, 2)
		actor.DrainPercent = math.max(actor.DrainPercent or 0, 0.5)
		actor.DrainTurns = math.max(actor.DrainTurns or 0, 2)
		appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}%s \u{306E}\u{88AB}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{304C}20%%\u{4E0A}\u{6607}"):format(actor.DisplayName, actor.Skill.Name, target.DisplayName))
		appendDungeonLog(battle, ("%s \u{306F}2\u{30BF}\u{30FC}\u{30F3}\u{306E}\u{9593}\u{3001}\u{653B}\u{6483}\u{306E}50%%\u{3092}\u{5438}\u{53CE}\u{3059}\u{308B}"):format(actor.DisplayName))
	elseif effectId == "MeguminExplosion" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		appendDungeonLog(battle, ("%s \u{306E} %s \u{FF01}"):format(actor.DisplayName, actor.Skill.Name))
		for _, enemy in ipairs(enemyTeam) do
			if isDungeonUnitAlive(enemy) then
				dealDungeonDamage(battle, actor, enemy, 2.0)
			end
		end
		actor.HP = 0
		appendDungeonLog(battle, ("%s \u{306F}\u{529B}\u{3092}\u{4F7F}\u{3044}\u{5207}\u{3063}\u{305F}\u{3002}"):format(actor.DisplayName))
	elseif effectId == "GinShinso" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.6, actor.Skill.Name)
		actor.SpeedBuffMultiplier = math.max(actor.SpeedBuffMultiplier or 1, 1.2)
		appendDungeonLog(battle, ("%s \u{306E}SPD\u{304C}20%%\u{4E0A}\u{6607}"):format(actor.DisplayName))
		local poisonTarget = chooseRandomLivingDungeonUnit(enemyTeam)
		if poisonTarget then
			poisonTarget.PoisonActionPercent = math.max(poisonTarget.PoisonActionPercent or 0, 0.03)
			poisonTarget.PoisonTurnCount = math.max(poisonTarget.PoisonTurnCount or 0, 5)
			appendDungeonLog(battle, ("%s \u{306F}5\u{30BF}\u{30FC}\u{30F3}\u{306E}\u{9593}\u{6BD2}\u{306B}\u{306A}\u{3063}\u{305F}"):format(poisonTarget.DisplayName))
		end
	elseif effectId == "LelouchRoyalCommand" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		local mostBuffedTarget = nil
		local highestBuffCount = 0
		for _, candidate in ipairs(enemyTeam) do
			if isDungeonUnitAlive(candidate) then
				local buffCount = 0
				if (candidate.AttackBuffMultiplier or 1) > 1 then
					buffCount += 1
				end
				if (candidate.SpeedBuffMultiplier or 1) > 1 then
					buffCount += 1
				end
				if (candidate.NextDamageBonusMultiplier or 0) > 0 then
					buffCount += 1
				end
				if (candidate.NextDamageReductionMultiplier or 0) > 0 then
					buffCount += 1
				end
				if (candidate.NormalAttackMultiplier or 1) > 1 then
					buffCount += 1
				end
				if (candidate.EvadeNextHitChance or 0) > 0 then
					buffCount += 1
				end
				if buffCount > highestBuffCount then
					highestBuffCount = buffCount
					mostBuffedTarget = candidate
				end
			end
		end
		target = mostBuffedTarget or chooseRandomLivingDungeonUnit(enemyTeam) or target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.5, actor.Skill.Name)
		if highestBuffCount > 0 then
			local stoleCount = 0
			if (target.AttackBuffMultiplier or 1) > 1 then
				actor.AttackBuffMultiplier = math.max(actor.AttackBuffMultiplier or 1, target.AttackBuffMultiplier or 1)
				target.AttackBuffMultiplier = 1
				stoleCount += 1
			end
			if (target.SpeedBuffMultiplier or 1) > 1 then
				actor.SpeedBuffMultiplier = math.max(actor.SpeedBuffMultiplier or 1, target.SpeedBuffMultiplier or 1)
				target.SpeedBuffMultiplier = 1
				stoleCount += 1
			end
			if (target.NextDamageBonusMultiplier or 0) > 0 then
				actor.NextDamageBonusMultiplier = math.max(actor.NextDamageBonusMultiplier or 0, target.NextDamageBonusMultiplier or 0)
				target.NextDamageBonusMultiplier = 0
				stoleCount += 1
			end
			if (target.NextDamageReductionMultiplier or 0) > 0 then
				actor.NextDamageReductionMultiplier = math.max(actor.NextDamageReductionMultiplier or 0, target.NextDamageReductionMultiplier or 0)
				target.NextDamageReductionMultiplier = 0
				stoleCount += 1
			end
			if (target.NormalAttackMultiplier or 1) > 1 then
				actor.NormalAttackMultiplier = math.max(actor.NormalAttackMultiplier or 1, target.NormalAttackMultiplier or 1)
				actor.NormalAttackMultiplierTurns = math.max(actor.NormalAttackMultiplierTurns or 0, target.NormalAttackMultiplierTurns or 0)
				target.NormalAttackMultiplier = 1
				target.NormalAttackMultiplierTurns = 0
				stoleCount += 1
			end
			if (target.EvadeNextHitChance or 0) > 0 then
				actor.EvadeNextHitChance = math.max(actor.EvadeNextHitChance or 0, target.EvadeNextHitChance or 0)
				target.EvadeNextHitChance = 0
				stoleCount += 1
			end
			appendDungeonLog(battle, ("%s \u{306F}%s \u{3067}%s \u{304B}\u{3089}%d\u{500B}\u{306E}\u{30D0}\u{30D5}\u{3092}\u{596A}\u{3063}\u{305F}"):format(actor.DisplayName, actor.Skill.Name, target.DisplayName, stoleCount))
		else
			appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}\u{596A}\u{3046}\u{30D0}\u{30D5}\u{306F}\u{306A}\u{304B}\u{3063}\u{305F}"):format(actor.DisplayName, actor.Skill.Name))
		end
	elseif effectId == "SaberHolyLightSlash" then
		local allyTeam = actor.Side == "Player" and battle.PlayerTeam or battle.EnemyTeam
		target = target or chooseDefaultDungeonTarget(battle, actor)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.75, actor.Skill.Name)
		if math.random() <= 0.5 then
			for _, ally in ipairs(allyTeam) do
				if isDungeonUnitAlive(ally) then
					ally.AttackBuffMultiplier = math.max(ally.AttackBuffMultiplier or 1, 1.1)
				end
			end
			appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}\u{5473}\u{65B9}\u{5168}\u{54E1}\u{306E}ATK\u{304C}10%%\u{4E0A}\u{6607}"):format(actor.DisplayName, actor.Skill.Name))
		end
	elseif effectId == "RezeBloomBlastKick" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		target = chooseRandomLivingDungeonUnit(enemyTeam)
		if not target then
			return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		dealDungeonDamage(battle, actor, target, 1.5, actor.Skill.Name)
		if isDungeonUnitAlive(target) then
			target.BloomFollowUpPercent = math.max(target.BloomFollowUpPercent or 0, 0.3)
			target.BloomFollowUpSourceUnitId = actor.UnitId
			appendDungeonLog(battle, ("%s \u{304C}\u{6B21}\u{306B}\u{653B}\u{6483}\u{3059}\u{308B}\u{3068}\u{7206}\u{82B1}\u{8FFD}\u{6483}\u{304C}\u{767A}\u{751F}\u{3059}\u{308B}"):format(target.DisplayName))
		end
	elseif effectId == "RudoJunkBreaker" then
		local enemyTeam = actor.Side == "Player" and battle.EnemyTeam or battle.PlayerTeam
		local roll = math.random(1, 3)
		if roll == 1 then
			target = target or chooseDefaultDungeonTarget(battle, actor)
			if not target then
				return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
			end
			dealDungeonDamage(battle, actor, target, 1.75, actor.Skill.Name)
			appendDungeonLog(battle, ("%s \u{306F}\u{58CA}\u{308C}\u{305F}\u{6B66}\u{88C5}\u{3067}\u{5F37}\u{6253}\u{3057}\u{305F}"):format(actor.DisplayName))
		elseif roll == 2 then
			actor.NextDamageBonusMultiplier = math.max(actor.NextDamageBonusMultiplier or 0, 0.2)
			actor.NextDamageReductionMultiplier = math.max(actor.NextDamageReductionMultiplier or 0, 0.2)
			appendDungeonLog(battle, ("%s \u{306F}\u{5EFA}\u{3066}\u{76F4}\u{3057}\u{3001}\u{6B21}\u{306E}\u{653B}\u{6483}\u{3068}\u{9632}\u{5FA1}\u{3092}\u{5F37}\u{5316}\u{3057}\u{305F}"):format(actor.DisplayName))
		else
			appendDungeonLog(battle, ("%s \u{306E}%s \u{FF01}"):format(actor.DisplayName, actor.Skill.Name))
			for _, enemy in ipairs(enemyTeam) do
				if isDungeonUnitAlive(enemy) then
					dealDungeonDamage(battle, actor, enemy, 0.9)
				end
			end
		end
	else
		return false, "\u{672A}\u{5BFE}\u{5FDC}\u{306E}\u{6280}\u{3067}\u{3059}\u{3002}"
	end

	if startedWithDrainTurns > 0 then
		actor.DrainTurns = math.max((actor.DrainTurns or startedWithDrainTurns) - 1, 0)
		if actor.DrainTurns <= 0 then
			actor.DrainTurns = 0
			actor.DrainPercent = 0
		end
	end
	triggerBloomFollowUpIfNeeded(battle, actor)
	actor.SkillCooldownRemaining = actor.Skill.Cooldown or dungeonConfig.DefaultSkillCooldown
	return true, nil
end

local function performDungeonNormalAttack(battle, actor, target)
	target = target or chooseDefaultDungeonTarget(battle, actor)
	if not target then
		return false, "\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}\u{304C}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"
	end

	local startedWithDrainTurns = actor.DrainTurns or 0
	local attackMultiplier = actor.NormalAttackMultiplier or 1
	dealDungeonDamage(battle, actor, target, attackMultiplier, attackMultiplier > 1 and "\u{5F37}\u{5316}\u{901A}\u{5E38}\u{653B}\u{6483}" or "\u{901A}\u{5E38}\u{653B}\u{6483}")
	if (actor.NormalAttackMultiplierTurns or 0) > 1 then
		actor.NormalAttackMultiplierTurns -= 1
	else
		actor.NormalAttackMultiplier = 1
		actor.NormalAttackMultiplierTurns = 0
	end
	if startedWithDrainTurns > 0 then
		actor.DrainTurns = math.max((actor.DrainTurns or startedWithDrainTurns) - 1, 0)
		if actor.DrainTurns <= 0 then
			actor.DrainTurns = 0
			actor.DrainPercent = 0
		end
	end
	triggerBloomFollowUpIfNeeded(battle, actor)
	return true, nil
end

local function processDungeonEnemyTurns(profileContainer, battle)
	while battle.Status == "InProgress" do
		if not battle.TurnQueue or #battle.TurnQueue == 0 then
			rebuildDungeonTurnQueue(battle)
		end

		if #battle.TurnQueue == 0 then
			break
		end

		local nextUnitId = table.remove(battle.TurnQueue, 1)
		local actor = findDungeonUnitById(battle, nextUnitId)
		if not actor or not isDungeonUnitAlive(actor) then
			continue
		end

		prepareDungeonTurnUnit(battle, actor)
		if not isDungeonUnitAlive(actor) then
			updateDungeonBattleStatus(profileContainer, battle)
			battle.CurrentActorId = nil
			continue
		end
		if consumeForcedSkipTurn(battle, actor) or consumeFrozenTurn(battle, actor) then
			updateDungeonBattleStatus(profileContainer, battle)
			battle.CurrentActorId = nil
			continue
		end
		battle.CurrentActorId = actor.UnitId

		if actor.Side == "Player" then
			return
		end

		local target = chooseDefaultDungeonTarget(battle, actor)
		local actionSucceeded = false
		if actor.Skill and (actor.SkillCooldownRemaining or 0) <= 0 then
			actionSucceeded = select(1, useDungeonSkill(battle, actor, target))
		end
		if not actionSucceeded then
			performDungeonNormalAttack(battle, actor, target)
		end

		updateDungeonBattleStatus(profileContainer, battle)
		battle.CurrentActorId = nil
	end
end

local function createDungeonBattle(profileContainer, stageId)
	local stage = getDungeonStageDefinition(stageId)
	local playerEntries = buildPlayerDungeonTeamEntries(profileContainer.Data)
	if #playerEntries == 0 then
		return nil, "\u{307E}\u{305A}\u{306F}\u{30AD}\u{30E3}\u{30E9}\u{3092}\u{6240}\u{6301}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}"
	end

	local battle = {
		StageId = stage.Id,
		StageName = stage.DisplayName,
		Status = "InProgress",
		Message = "\u{30D0}\u{30C8}\u{30EB}\u{958B}\u{59CB}\u{FF01}",
		Log = {},
		PlayerTeam = {},
		EnemyTeam = {},
		TurnQueue = {},
		CurrentActorId = nil,
		RewardResult = nil,
	}

	for index, entry in ipairs(playerEntries) do
		battle.PlayerTeam[#battle.PlayerTeam + 1] = createDungeonUnitFromEntry(entry, "Player", index)
	end

	for index, modelName in ipairs(stage.EnemyModelNames or {}) do
		local entry = getCharacterInfo(modelName)
		if entry then
			battle.EnemyTeam[#battle.EnemyTeam + 1] = createDungeonUnitFromEntry(entry, "Enemy", index)
		end
	end

	appendDungeonLog(battle, ("%s \u{306B}\u{6311}\u{6226}\u{FF01}"):format(stage.DisplayName))
	rebuildDungeonTurnQueue(battle)
	processDungeonEnemyTurns(profileContainer, battle)
	return battle, nil
end

local function getBestOwnedRaidCharacter(profileData)
	local entries = buildOwnedDungeonEntries(profileData)
	return entries[1]
end

local function findRaidById(raidId)
	return raidId and activeRaidsById[raidId] or nil
end

local function getRaidForUserId(userId)
	local raidId = playerRaidIdByUserId[userId]
	return raidId and activeRaidsById[raidId] or nil
end

local function getRaidModeName(modeName)
	if raidConfig.Modes[modeName] then
		return modeName
	end
	return raidConfig.DefaultMode
end

local function getRaidModeDefinition(modeName)
	local normalizedModeName = getRaidModeName(modeName)
	return normalizedModeName, raidConfig.GetMode(normalizedModeName)
end

local function createRaidLobbyMember(userId)
	local profileContainer = getProfileContainerByUserId(userId)
	local bestEntry = profileContainer and getBestOwnedRaidCharacter(profileContainer.Data) or nil
	return {
		SelectedModelName = bestEntry and bestEntry.ModelName or "",
		JoinedAt = os.clock(),
	}
end

local function removeRaidCompletely(raid)
	if not raid then
		return
	end

	for _, memberUserId in ipairs(raid.MemberOrder) do
		playerRaidIdByUserId[memberUserId] = nil
	end

	activeRaidsById[raid.Id] = nil
end

local function leaveRaidInternal(userId, allowDuringBattle)
	local raid = getRaidForUserId(userId)
	if not raid then
		return false, "You are not in a raid."
	end

	if raid.Battle and raid.Battle.Status == "InProgress" and not allowDuringBattle then
		return false, "Cannot leave during an active raid battle."
	end

	playerRaidIdByUserId[userId] = nil
	raid.MembersByUserId[userId] = nil

	local nextOrder = {}
	for _, memberUserId in ipairs(raid.MemberOrder) do
		if memberUserId ~= userId then
			nextOrder[#nextOrder + 1] = memberUserId
		end
	end
	raid.MemberOrder = nextOrder

	if raid.LeaderUserId == userId then
		raid.LeaderUserId = raid.MemberOrder[1] or 0
	end

	if #raid.MemberOrder == 0 then
		removeRaidCompletely(raid)
	else
		if raid.Battle and raid.Battle.Status == "InProgress" then
			local filteredTeam = {}
			for _, unit in ipairs(raid.Battle.PlayerTeam) do
				if unit.OwnerUserId ~= userId then
					filteredTeam[#filteredTeam + 1] = unit
				end
			end
			raid.Battle.PlayerTeam = filteredTeam
			raid.Battle.CurrentActorId = nil
			rebuildDungeonTurnQueue(raid.Battle)
			updateRaidBattleStatus(raid, raid.Battle)
			if raid.Battle.Status == "InProgress" then
				processRaidEnemyTurns(raid, raid.Battle)
			end
		end
	end

	return true, nil
end

local function buildRaidBossEntry(raidDefinitionId, memberCount, modeName)
	local normalizedRaidDefinitionId, raidDefinition = raidConfig.GetRaidDefinition(raidDefinitionId)
	local template = getCharacterInfo(raidDefinition.BossModelName) or {
		DisplayName = raidDefinition.DisplayNameEn or raidDefinition.DisplayName or normalizedRaidDefinitionId,
		ModelName = raidDefinition.BossModelName,
		Rarity = "SP",
		ATK = raidDefinition.BaseBossATK,
		HP = raidDefinition.BaseBossHP,
		SPD = raidDefinition.BaseBossSPD,
		Attribute = config.GetCharacterAttribute(raidDefinition.BossModelName),
	}
	local normalizedModeName, modeDefinition = getRaidModeDefinition(modeName)
	local entry = deepCopy(template)
	entry.Rarity = entry.Rarity or "SP"
	entry.ATK = math.max(math.floor((raidDefinition.BaseBossATK or entry.ATK or 90) * raidConfig.GetPartyAtkScale(memberCount) * (modeDefinition.ATKMultiplier or 1)), 1)
	entry.HP = math.max(math.floor((raidDefinition.BaseBossHP or entry.HP or 900) * raidConfig.GetPartyHpScale(memberCount) * (modeDefinition.HPMultiplier or 1)), 1)
	entry.SPD = math.max(math.floor((raidDefinition.BaseBossSPD or entry.SPD or 80) * raidConfig.GetPartySpdScale(memberCount) * (modeDefinition.SPDMultiplier or 1)), 1)
	entry.ModeName = normalizedModeName
	entry.RaidDefinitionId = normalizedRaidDefinitionId
	return entry
end

local function appendRaidLog(battle, text)
	appendDungeonLog(battle, text)
end

local function resolveRaidBattleResult(raid, battle)
	local normalizedRaidDefinitionId, raidDefinition = raidConfig.GetRaidDefinition(raid and raid.RaidDefinitionId or nil)
	local rewardCharacter = getCharacterInfo(raidDefinition.RewardModelName)
	local bossDisplayName = rewardCharacter and rewardCharacter.DisplayName or raidDefinition.DisplayName or normalizedRaidDefinitionId
	if battle.Status == "Victory" then
		battle.Message = ("%s \u{3092}\u{6483}\u{7834}\u{3057}\u{305F}\u{FF01}"):format(bossDisplayName)
		appendRaidLog(battle, "\u{30EC}\u{30A4}\u{30C9}\u{30AF}\u{30EA}\u{30A2}\u{FF01}")
		battle.RewardResultsByUserId = {}
		for _, memberUserId in ipairs(raid and raid.MemberOrder or {}) do
			local profileContainer = getProfileContainerByUserId(memberUserId)
			if profileContainer then
				profileContainer.Data.RaidClearCounts[normalizedRaidDefinitionId] = (profileContainer.Data.RaidClearCounts[normalizedRaidDefinitionId] or 0) + 1
				local rewardResult = {
					Awarded = false,
					RewardModelName = raidDefinition.RewardModelName,
					RewardDisplayName = rewardCharacter and rewardCharacter.DisplayName or raidDefinition.RewardModelName,
					ShardReward = 0,
					WasNew = false,
				}
				local rewardChance = math.min((tonumber(raidDefinition.RewardChance) or 0.10) * getDropRateMultiplier(profileContainer.Data), 1)
				if math.random() <= rewardChance then
					local previousCount = addOwnedCharacter(profileContainer, raidDefinition.RewardModelName)
					rewardResult.Awarded = true
					rewardResult.WasNew = previousCount == 0
					if previousCount > 0 then
						rewardResult.ShardReward = config.GetDuplicateShardReward("SP")
						grantCurrencyAmount(profileContainer.Data, "Shards", rewardResult.ShardReward, true)
					end
				end
				seasonPassApi.Refresh(profileContainer)
				evaluateTitleUnlocks(profileContainer.Data)
				markProfileDirty(profileContainer)
				updateLeaderboardStores(profileContainer)
				battle.RewardResultsByUserId[memberUserId] = rewardResult
			end
		end
	elseif battle.Status == "Defeat" then
		battle.Message = "\u{30EC}\u{30A4}\u{30C9}\u{306B}\u{6557}\u{5317}\u{3057}\u{305F}\u{3002}"
		appendRaidLog(battle, ("%s \u{306B}\u{6297}\u{3048}\u{306A}\u{304B}\u{3063}\u{305F}\u{3002}"):format(bossDisplayName))
	end
	if raid then
		raid.Status = battle.Status
	end
end

updateRaidBattleStatus = function(raid, battle)
	if battleSideIsDefeated(battle.EnemyTeam) then
		battle.Status = "Victory"
		resolveRaidBattleResult(raid, battle)
		return
	end

	if battleSideIsDefeated(battle.PlayerTeam) then
		battle.Status = "Defeat"
		resolveRaidBattleResult(raid, battle)
	end
end

processRaidEnemyTurns = function(raid, battle)
	if battle.IsResolvingEnemyTurns then
		return
	end

	battle.IsResolvingEnemyTurns = true
	while battle.Status == "InProgress" do
		if not battle.TurnQueue or #battle.TurnQueue == 0 then
			rebuildDungeonTurnQueue(battle)
		end

		if #battle.TurnQueue == 0 then
			break
		end

		local nextUnitId = table.remove(battle.TurnQueue, 1)
		local actor = findDungeonUnitById(battle, nextUnitId)
		if not actor or not isDungeonUnitAlive(actor) then
			continue
		end

		prepareDungeonTurnUnit(battle, actor)
		if not isDungeonUnitAlive(actor) then
			updateRaidBattleStatus(raid, battle)
			battle.CurrentActorId = nil
			continue
		end
		if consumeForcedSkipTurn(battle, actor) or consumeFrozenTurn(battle, actor) then
			updateRaidBattleStatus(raid, battle)
			battle.CurrentActorId = nil
			continue
		end
		battle.CurrentActorId = actor.UnitId

		if actor.Side == "Player" then
			battle.IsResolvingEnemyTurns = false
			return
		end

		local target = chooseDefaultDungeonTarget(battle, actor)
		local actionSucceeded = false
		if actor.Skill and (actor.SkillCooldownRemaining or 0) <= 0 then
			actionSucceeded = select(1, useDungeonSkill(battle, actor, target))
		end
		if not actionSucceeded then
			performDungeonNormalAttack(battle, actor, target)
		end

		updateRaidBattleStatus(raid, battle)
		battle.CurrentActorId = nil
	end
	battle.IsResolvingEnemyTurns = false
end

local function createRaidBattle(raid)
	local participantEntries = {}

	for _, memberUserId in ipairs(raid.MemberOrder) do
		local profileContainer = getProfileContainerByUserId(memberUserId)
		local memberState = raid.MembersByUserId[memberUserId]
		if profileContainer and memberState then
			local selectedModelName = memberState.SelectedModelName
			local selectedEntry = selectedModelName ~= "" and getCharacterInfo(selectedModelName) or nil
			if selectedEntry and (profileContainer.Data.CountsByModelName[selectedModelName] or 0) > 0 then
				participantEntries[#participantEntries + 1] = {
					UserId = memberUserId,
					UserName = getPartnerName(memberUserId),
					Entry = selectedEntry,
				}
			else
				local fallbackEntry = getBestOwnedRaidCharacter(profileContainer.Data)
				if fallbackEntry then
					memberState.SelectedModelName = fallbackEntry.ModelName
					participantEntries[#participantEntries + 1] = {
						UserId = memberUserId,
						UserName = getPartnerName(memberUserId),
						Entry = fallbackEntry,
					}
				end
			end
		end
	end

	if #participantEntries == 0 then
		return nil, "At least one player with a valid character is required."
	end

	local bossEntry = buildRaidBossEntry(raid.RaidDefinitionId, #participantEntries, raid.ModeName)
	local battle = {
		RaidId = raid.Id,
		RaidDefinitionId = raid.RaidDefinitionId,
		ModeName = getRaidModeName(raid.ModeName),
		Status = "InProgress",
		Message = "\u{30EC}\u{30A4}\u{30C9}\u{958B}\u{59CB}\u{FF01}",
		Log = {},
		PlayerTeam = {},
		EnemyTeam = {},
		TurnQueue = {},
		CurrentActorId = nil,
		ActionLocked = false,
		IsResolvingEnemyTurns = false,
		RewardResultsByUserId = {},
	}

	for index, participant in ipairs(participantEntries) do
		local unit = createDungeonUnitFromEntry(participant.Entry, "Player", index)
		unit.OwnerUserId = participant.UserId
		unit.OwnerName = participant.UserName
		battle.PlayerTeam[#battle.PlayerTeam + 1] = unit
		local profileContainer = getProfileContainerByUserId(participant.UserId)
		if profileContainer then
			profileContainer.Data.QuestCounters.RaidPlays = (profileContainer.Data.QuestCounters.RaidPlays or 0) + 1
			seasonPassApi.GrantExp(profileContainer, seasonPassConfig.BaseXPRewards.RaidPlay)
			seasonPassApi.Refresh(profileContainer)
			markProfileDirty(profileContainer)
		end
	end

	local bossUnit = createDungeonUnitFromEntry(bossEntry, "Enemy", 1)
	bossUnit.OwnerUserId = 0
	bossUnit.OwnerName = bossEntry.DisplayName
	battle.EnemyTeam[1] = bossUnit

	appendRaidLog(battle, "\u{30EC}\u{30A4}\u{30C9}\u{30DC}\u{30B9} " .. tostring(bossEntry.DisplayName) .. " \u{304C}\u{7ACB}\u{3061}\u{306F}\u{3060}\u{304B}\u{3063}\u{305F}\u{FF01}")
	appendRaidLog(battle, "Mode " .. tostring(battle.ModeName) .. "  |  Party " .. tostring(#participantEntries))

	rebuildDungeonTurnQueue(battle)
	processRaidEnemyTurns(raid, battle)
	return battle, nil
end

local function buildRaidLobbyDirectory()
	local entries = {}
	for _, raid in pairs(activeRaidsById) do
		local normalizedRaidDefinitionId, raidDefinition = raidConfig.GetRaidDefinition(raid.RaidDefinitionId)
		entries[#entries + 1] = {
			RaidId = raid.Id,
			RaidDefinitionId = normalizedRaidDefinitionId,
			RaidDisplayName = raidDefinition.DisplayName or normalizedRaidDefinitionId,
			BossModelName = raidDefinition.BossModelName,
			LeaderUserId = raid.LeaderUserId,
			LeaderName = getPartnerName(raid.LeaderUserId),
			ModeName = getRaidModeName(raid.ModeName),
			Status = raid.Battle and raid.Battle.Status or "Lobby",
			MemberCount = #raid.MemberOrder,
			MaxPartySize = raidConfig.MaxPartySize,
			IsJoinable = raid.Battle == nil and #raid.MemberOrder < raidConfig.MaxPartySize,
		}
	end

	table.sort(entries, function(left, right)
		if left.IsJoinable ~= right.IsJoinable then
			return left.IsJoinable
		end
		return left.RaidId < right.RaidId
	end)

	return entries
end

local function buildRaidStatePayload(player)
	local playerUserId = player.UserId
	local raid = getRaidForUserId(playerUserId)
	local payload = {
		AvailableRaids = {},
		Lobbies = buildRaidLobbyDirectory(),
		CurrentRaid = nil,
	}

	for _, raidDefinition in ipairs(raidConfig.GetRaidDefinitions()) do
		payload.AvailableRaids[#payload.AvailableRaids + 1] = {
			Id = raidDefinition.Id,
			DisplayName = raidDefinition.DisplayName,
			DisplayNameEn = raidDefinition.DisplayNameEn,
			BossModelName = raidDefinition.BossModelName,
			RewardModelName = raidDefinition.RewardModelName,
		}
	end

	if not raid then
		return payload
	end

	local modeName, modeDefinition = getRaidModeDefinition(raid.ModeName)
	local normalizedRaidDefinitionId, raidDefinition = raidConfig.GetRaidDefinition(raid.RaidDefinitionId)
	local currentRaid = {
		RaidId = raid.Id,
		RaidDefinitionId = normalizedRaidDefinitionId,
		RaidDisplayName = raidDefinition.DisplayName or normalizedRaidDefinitionId,
		LeaderUserId = raid.LeaderUserId,
		LeaderName = getPartnerName(raid.LeaderUserId),
		IsLeader = raid.LeaderUserId == playerUserId,
		ModeName = modeName,
		ModeDisplayName = modeDefinition.DisplayName or modeName,
		Status = raid.Battle and raid.Battle.Status or "Lobby",
		MemberCount = #raid.MemberOrder,
		MaxPartySize = raidConfig.MaxPartySize,
		BossModelName = raidDefinition.BossModelName,
		BossDisplayName = (getCharacterInfo(raidDefinition.BossModelName) and getCharacterInfo(raidDefinition.BossModelName).DisplayName) or raidDefinition.DisplayName or normalizedRaidDefinitionId,
		YourSelectedModelName = raid.MembersByUserId[playerUserId] and raid.MembersByUserId[playerUserId].SelectedModelName or "",
		Members = {},
		Battle = {
			HasActiveBattle = false,
			Status = "Lobby",
			Log = {},
		},
	}

	for _, memberUserId in ipairs(raid.MemberOrder) do
		local memberState = raid.MembersByUserId[memberUserId]
		local selectedEntry = memberState and getCharacterInfo(memberState.SelectedModelName) or nil
		currentRaid.Members[#currentRaid.Members + 1] = {
			UserId = memberUserId,
			UserName = getPartnerName(memberUserId),
			SelectedModelName = memberState and memberState.SelectedModelName or "",
			SelectedDisplayName = selectedEntry and selectedEntry.DisplayName or "None",
			SelectedRarity = selectedEntry and selectedEntry.Rarity or "Common",
			SelectedATK = selectedEntry and selectedEntry.ATK or 0,
			SelectedHP = selectedEntry and selectedEntry.HP or 0,
			SelectedSPD = selectedEntry and selectedEntry.SPD or 0,
			IsLeader = memberUserId == raid.LeaderUserId,
		}
	end

	if raid.Battle then
		local battle = raid.Battle
		local currentActor = findDungeonUnitById(battle, battle.CurrentActorId)
		local enemyBoss = battle.EnemyTeam[1]
		currentRaid.Battle = {
			HasActiveBattle = battle.Status == "InProgress",
			Status = battle.Status,
			Log = deepCopy(battle.Log),
			Message = battle.Message or "",
			ModeName = battle.ModeName,
			PlayerTeam = {},
			EnemyTeam = {},
			CurrentActorId = currentActor and currentActor.UnitId or "",
			CurrentActorName = currentActor and currentActor.DisplayName or "",
			CurrentActorOwnerUserId = currentActor and currentActor.OwnerUserId or 0,
			CurrentActorOwnerName = currentActor and currentActor.OwnerName or "",
			PlayerCanAct = battle.Status == "InProgress" and currentActor and currentActor.Side == "Player" and currentActor.OwnerUserId == playerUserId or false,
			BossDisplayName = enemyBoss and enemyBoss.DisplayName or currentRaid.BossDisplayName,
			RewardResult = battle.RewardResultsByUserId and deepCopy(battle.RewardResultsByUserId[playerUserId]) or nil,
		}

		for _, unit in ipairs(battle.PlayerTeam) do
			currentRaid.Battle.PlayerTeam[#currentRaid.Battle.PlayerTeam + 1] = buildDungeonUnitSnapshot(unit)
		end
		for _, unit in ipairs(battle.EnemyTeam) do
			currentRaid.Battle.EnemyTeam[#currentRaid.Battle.EnemyTeam + 1] = buildDungeonUnitSnapshot(unit)
		end
	end

	payload.CurrentRaid = currentRaid
	return payload
end

do
local function buildOwnedPvpEntries(profileData)
	return buildOwnedDungeonEntries(profileData)
end

pvpApi.StoreBestLoadout = function(profileData)
	local bestEntries = buildOwnedPvpEntries(profileData)
	local configured = {}
	local seen = {}
	for _, entry in ipairs(bestEntries) do
		if not seen[entry.ModelName] then
			configured[#configured + 1] = entry.ModelName
			seen[entry.ModelName] = true
		end
		if #configured >= pvpConfig.LoadoutSize then
			break
		end
	end
	profileData.PvpLoadoutModelNames = configured
end

local function buildPlayerPvpLoadoutEntries(profileData)
	local ownedEntries = buildOwnedPvpEntries(profileData)
	local entriesByModelName = {}
	for _, entry in ipairs(ownedEntries) do
		entriesByModelName[entry.ModelName] = entry
	end

	local selectedEntries = {}
	local used = {}
	for index = 1, pvpConfig.LoadoutSize do
		local selectedModelName = profileData.PvpLoadoutModelNames and profileData.PvpLoadoutModelNames[index] or nil
		local selectedEntry = selectedModelName and entriesByModelName[selectedModelName] or nil
		if selectedEntry and not used[selectedEntry.ModelName] then
			selectedEntries[#selectedEntries + 1] = selectedEntry
			used[selectedEntry.ModelName] = true
		end
	end

	local availableEntries = {}
	for _, entry in ipairs(ownedEntries) do
		availableEntries[#availableEntries + 1] = entry
	end

	return selectedEntries, availableEntries
end

pvpApi.SetLoadoutSlot = function(profileData, slotIndex, modelName)
	if type(slotIndex) ~= "number" or slotIndex < 1 or slotIndex > pvpConfig.LoadoutSize then
		return false, "Invalid PVP slot."
	end

	local normalizedModelName = type(modelName) == "string" and modelName or ""
	local ownedEntries = buildOwnedPvpEntries(profileData)
	local entriesByModelName = {}
	for _, entry in ipairs(ownedEntries) do
		entriesByModelName[entry.ModelName] = entry
	end

	if normalizedModelName ~= "" and not entriesByModelName[normalizedModelName] then
		return false, "You do not own that character."
	end

	local nextLoadout = {}
	for index = 1, pvpConfig.LoadoutSize do
		local existing = profileData.PvpLoadoutModelNames and profileData.PvpLoadoutModelNames[index] or nil
		if type(existing) == "string" and existing ~= "" then
			nextLoadout[index] = existing
		end
	end
	if normalizedModelName ~= "" then
		for index = 1, pvpConfig.LoadoutSize do
			if nextLoadout[index] == normalizedModelName then
				nextLoadout[index] = nil
			end
		end
	end
	nextLoadout[slotIndex] = normalizedModelName ~= "" and normalizedModelName or nil

	local deduped = {}
	local seen = {}
	for index = 1, pvpConfig.LoadoutSize do
		local entryModelName = nextLoadout[index]
		if entryModelName and not seen[entryModelName] then
			deduped[index] = entryModelName
			seen[entryModelName] = true
		end
	end
	profileData.PvpLoadoutModelNames = deduped
	return true, nil
end

pvpApi.FindLobbyById = function(lobbyId)
	return lobbyId and activePvpLobbiesById[lobbyId] or nil
end

pvpApi.GetLobbyForUserId = function(userId)
	local lobbyId = playerPvpLobbyIdByUserId[userId]
	return lobbyId and activePvpLobbiesById[lobbyId] or nil
end

pvpApi.ClearPlayerFromPublicQueues = function(userId)
	for _, queuedUserIds in pairs(publicPvpQueueByFormat) do
		for index = #queuedUserIds, 1, -1 do
			if queuedUserIds[index] == userId then
				table.remove(queuedUserIds, index)
			end
		end
	end
end

pvpApi.GetQueueFormatForUser = function(userId)
	for formatName, queuedUserIds in pairs(publicPvpQueueByFormat) do
		for _, queuedUserId in ipairs(queuedUserIds) do
			if queuedUserId == userId then
				return formatName
			end
		end
	end
	return ""
end

pvpApi.GetSideUserLists = function(lobby)
	local capacity = pvpConfig.GetPrivateLobbyCapacity(lobby.Format)
	local sideSize = math.max(math.floor(capacity / 2), 1)
	local teamAUserIds = {}
	local teamBUserIds = {}
	for index, memberUserId in ipairs(lobby.MemberOrder) do
		if index <= sideSize then
			teamAUserIds[#teamAUserIds + 1] = memberUserId
		else
			teamBUserIds[#teamBUserIds + 1] = memberUserId
		end
	end
	return teamAUserIds, teamBUserIds
end

pvpApi.RebuildSideMaps = function(lobby)
	lobby.TeamAUserIds = {}
	lobby.TeamBUserIds = {}
	local teamAUserIds, teamBUserIds = pvpApi.GetSideUserLists(lobby)
	for _, userId in ipairs(teamAUserIds) do
		lobby.TeamAUserIds[userId] = true
	end
	for _, userId in ipairs(teamBUserIds) do
		lobby.TeamBUserIds[userId] = true
	end
end

pvpApi.CreateLobbyMember = function(userId)
	local profileContainer = getProfileContainerByUserId(userId)
	if profileContainer and #(profileContainer.Data.PvpLoadoutModelNames or {}) == 0 then
		pvpApi.StoreBestLoadout(profileContainer.Data)
	end
	return {
		SelectedModelNames = profileContainer and deepCopy(profileContainer.Data.PvpLoadoutModelNames) or {},
		JoinedAt = os.clock(),
	}
end

pvpApi.RemoveLobbyCompletely = function(lobby)
	for _, memberUserId in ipairs(lobby.MemberOrder) do
		playerPvpLobbyIdByUserId[memberUserId] = nil
	end
	activePvpLobbiesById[lobby.Id] = nil
end

pvpApi.CreateLobbyBase = function(leaderUserId, lobbyType, formatName, passwordText)
	local lobbyId = nextPvpLobbyId
	nextPvpLobbyId += 1
	local lobby = {
		Id = lobbyId,
		LobbyType = lobbyType,
		LeaderUserId = leaderUserId,
		Format = (formatName == "2v2") and "2v2" or "1v1",
		Password = type(passwordText) == "string" and passwordText or "",
		Status = "Lobby",
		MemberOrder = {},
		MembersByUserId = {},
		TeamAUserIds = {},
		TeamBUserIds = {},
		Battle = nil,
	}
	activePvpLobbiesById[lobbyId] = lobby
	return lobby
end

pvpApi.CreatePrivateLobby = function(player, formatName, passwordText)
	local lobby = pvpApi.CreateLobbyBase(player.UserId, "Private", formatName, passwordText)
	lobby.MemberOrder[1] = player.UserId
	lobby.MembersByUserId[player.UserId] = pvpApi.CreateLobbyMember(player.UserId)
	playerPvpLobbyIdByUserId[player.UserId] = lobby.Id
	pvpApi.RebuildSideMaps(lobby)
	return lobby
end

pvpApi.CreatePublicBattleLobby = function(formatName, memberUserIds)
	local lobby = pvpApi.CreateLobbyBase(memberUserIds[1], "Battle", formatName, "")
	for _, memberUserId in ipairs(memberUserIds) do
		lobby.MemberOrder[#lobby.MemberOrder + 1] = memberUserId
		lobby.MembersByUserId[memberUserId] = pvpApi.CreateLobbyMember(memberUserId)
		playerPvpLobbyIdByUserId[memberUserId] = lobby.Id
	end
	pvpApi.RebuildSideMaps(lobby)
	return lobby
end

pvpApi.BuildLobbyDirectory = function()
	local entries = {}
	for _, lobby in pairs(activePvpLobbiesById) do
		if lobby.LobbyType == "Private" and not lobby.Battle then
			entries[#entries + 1] = {
				PvpLobbyId = lobby.Id,
				LeaderUserId = lobby.LeaderUserId,
				LeaderName = getPartnerName(lobby.LeaderUserId),
				Format = lobby.Format,
				LobbyType = lobby.LobbyType,
				Status = lobby.Status,
				MemberCount = #lobby.MemberOrder,
				Capacity = pvpConfig.GetPrivateLobbyCapacity(lobby.Format),
				PasswordProtected = lobby.Password ~= "",
			}
		end
	end
	table.sort(entries, function(left, right)
		return left.PvpLobbyId < right.PvpLobbyId
	end)
	return entries
end

pvpApi.BuildLoadoutPayloadFromModelNames = function(profileData, modelNames)
	local entries = {}
	local used = {}
	for index = 1, pvpConfig.LoadoutSize do
		local modelName = modelNames[index]
		local entry = modelName and getCharacterInfo(modelName) or nil
		if entry and (profileData.CountsByModelName[modelName] or 0) > 0 and not used[modelName] then
			entries[#entries + 1] = {
				SlotIndex = index,
				ModelName = entry.ModelName,
				DisplayName = entry.DisplayName,
				Rarity = entry.Rarity,
				ATK = tonumber(entry.ATK) or 0,
				HP = tonumber(entry.HP) or 0,
				SPD = tonumber(entry.SPD) or 0,
				SkillName = entry.Skill and entry.Skill.Name or "",
				SkillDescription = entry.Skill and entry.Skill.Description or "",
			}
			used[modelName] = true
		end
	end
	return entries
end

pvpApi.BuildAvailableLoadoutEntries = function(profileData)
	local entries = {}
	for _, entry in ipairs(buildOwnedPvpEntries(profileData)) do
		entries[#entries + 1] = {
			ModelName = entry.ModelName,
			DisplayName = entry.DisplayName,
			Rarity = entry.Rarity,
			ATK = tonumber(entry.ATK) or 0,
			HP = tonumber(entry.HP) or 0,
			SPD = tonumber(entry.SPD) or 0,
			SkillName = entry.Skill and entry.Skill.Name or "",
			SkillDescription = entry.Skill and entry.Skill.Description or "",
		}
	end
	return entries
end
end

do
pvpApi.CreateBattleFromLobby = function(lobby)
	local battle = {
		PvpLobbyId = lobby.Id,
		LobbyType = lobby.LobbyType,
		Format = lobby.Format,
		Status = "InProgress",
		WinnerSide = "",
		Message = "PVP battle started.",
		Log = {},
		PlayerTeam = {},
		EnemyTeam = {},
		TurnQueue = {},
		CurrentActorId = nil,
		RewardResultsByUserId = {},
	}

	local function appendUnitsForSide(userIdList, sideName, targetTeam)
		local position = 1
		for _, memberUserId in ipairs(userIdList) do
			local profileContainer = getProfileContainerByUserId(memberUserId)
			local memberState = lobby.MembersByUserId[memberUserId]
			if profileContainer and memberState then
				local selectedEntries = pvpApi.BuildLoadoutPayloadFromModelNames(profileContainer.Data, memberState.SelectedModelNames or {})
				if #selectedEntries == 0 then
					if #(profileContainer.Data.PvpLoadoutModelNames or {}) == 0 then
						pvpApi.StoreBestLoadout(profileContainer.Data)
					end
					selectedEntries = pvpApi.BuildLoadoutPayloadFromModelNames(profileContainer.Data, profileContainer.Data.PvpLoadoutModelNames or {})
				end
				local allowedCount = pvpConfig.GetLoadoutSize(lobby.Format)
				if #selectedEntries > allowedCount then
					local trimmedEntries = {}
					for index = 1, allowedCount do
						trimmedEntries[index] = selectedEntries[index]
					end
					selectedEntries = trimmedEntries
				end
				for _, selectedEntry in ipairs(selectedEntries) do
					local baseEntry = getCharacterInfo(selectedEntry.ModelName)
					if baseEntry then
						local unit = createDungeonUnitFromEntry(baseEntry, sideName, position)
						unit.OwnerUserId = memberUserId
						unit.OwnerName = getPartnerName(memberUserId)
						targetTeam[#targetTeam + 1] = unit
						position += 1
					end
				end
			end
		end
	end

	local teamAUserIds, teamBUserIds = pvpApi.GetSideUserLists(lobby)
	appendUnitsForSide(teamAUserIds, "Player", battle.PlayerTeam)
	appendUnitsForSide(teamBUserIds, "Enemy", battle.EnemyTeam)

	if #battle.PlayerTeam == 0 or #battle.EnemyTeam == 0 then
		return nil, "Both sides need at least one valid character."
	end

	appendDungeonLog(battle, "PVP battle start!")
	appendDungeonLog(battle, ("Format %s  |  %s"):format(lobby.Format, lobby.LobbyType))
	rebuildDungeonTurnQueue(battle)
	return battle, nil
end

local function resolvePvpBattleResult(lobby, battle)
	if battle.WinnerSide == "" then
		return
	end

	local rewardDefinition = pvpConfig.GetRewards(lobby.LobbyType)
	local winningUserIdMap = battle.WinnerSide == "A" and lobby.TeamAUserIds or lobby.TeamBUserIds
	for _, memberUserId in ipairs(lobby.MemberOrder) do
		local profileContainer = getProfileContainerByUserId(memberUserId)
		if profileContainer then
			local wonBattle = winningUserIdMap[memberUserId] == true
			local coinReward = wonBattle and rewardDefinition.Win or rewardDefinition.Lose
			grantCurrencyAmount(profileContainer.Data, "PVP", coinReward, true)
			evaluateTitleUnlocks(profileContainer.Data)
			markProfileDirty(profileContainer)
			updateLeaderboardStores(profileContainer)
			battle.RewardResultsByUserId[memberUserId] = {
				Result = wonBattle and "Win" or "Lose",
				CoinReward = coinReward,
			}
		end
	end

	battle.Status = "Finished"
	battle.Message = battle.WinnerSide == "A" and "Team A wins!" or "Team B wins!"
	lobby.Status = "Finished"
end

pvpApi.UpdateBattleStatus = function(lobby, battle)
	if battleSideIsDefeated(battle.EnemyTeam) then
		battle.WinnerSide = "A"
		resolvePvpBattleResult(lobby, battle)
		return
	end
	if battleSideIsDefeated(battle.PlayerTeam) then
		battle.WinnerSide = "B"
		resolvePvpBattleResult(lobby, battle)
	end
end

pvpApi.AdvanceBattleTurn = function(lobby, battle)
	while battle.Status == "InProgress" do
		if not battle.TurnQueue or #battle.TurnQueue == 0 then
			rebuildDungeonTurnQueue(battle)
		end
		if #battle.TurnQueue == 0 then
			battle.CurrentActorId = nil
			return
		end

		local nextUnitId = table.remove(battle.TurnQueue, 1)
		local actor = findDungeonUnitById(battle, nextUnitId)
		if not actor or not isDungeonUnitAlive(actor) then
			continue
		end

		prepareDungeonTurnUnit(battle, actor)
		if not isDungeonUnitAlive(actor) then
			pvpApi.UpdateBattleStatus(lobby, battle)
			battle.CurrentActorId = nil
			continue
		end
		if consumeForcedSkipTurn(battle, actor) or consumeFrozenTurn(battle, actor) then
			pvpApi.UpdateBattleStatus(lobby, battle)
			battle.CurrentActorId = nil
			continue
		end

		battle.CurrentActorId = actor.UnitId
		battle.Message = ("%s's turn."):format(actor.DisplayName)
		return
	end
	battle.CurrentActorId = nil
end

pvpApi.FireStateUpdateForLobby = function(lobby)
	for _, memberUserId in ipairs(lobby.MemberOrder) do
		fireStateUpdateByUserId(memberUserId)
	end
end

local function buildPvpBattlePayloadForViewer(lobby, viewerUserId)
	local battle = lobby and lobby.Battle or nil
	if not battle then
		return {
			HasActiveBattle = false,
			Status = "Lobby",
			Message = "Waiting for battle start.",
			Log = {},
			MyTeam = {},
			OpponentTeam = {},
			CurrentActorId = nil,
			CurrentActorName = "",
			CurrentActorOwnedByYou = false,
			RewardResult = nil,
		}
	end

	local isTeamA = lobby.TeamAUserIds[viewerUserId] == true
	local actor = battle.CurrentActorId and findDungeonUnitById(battle, battle.CurrentActorId) or nil
	local myTeam = isTeamA and battle.PlayerTeam or battle.EnemyTeam
	local opponentTeam = isTeamA and battle.EnemyTeam or battle.PlayerTeam
	local rewardResult = battle.RewardResultsByUserId[viewerUserId]

	local payload = {
		HasActiveBattle = battle.Status == "InProgress",
		Status = battle.Status,
		Message = battle.Message,
		Log = deepCopy(battle.Log),
		MyTeam = {},
		OpponentTeam = {},
		CurrentActorId = battle.CurrentActorId,
		CurrentActorName = actor and actor.DisplayName or "",
		CurrentActorOwnedByYou = actor and actor.OwnerUserId == viewerUserId or false,
		RewardResult = rewardResult and deepCopy(rewardResult) or nil,
	}
	for _, unit in ipairs(myTeam) do
		payload.MyTeam[#payload.MyTeam + 1] = buildDungeonUnitSnapshot(unit)
	end
	for _, unit in ipairs(opponentTeam) do
		payload.OpponentTeam[#payload.OpponentTeam + 1] = buildDungeonUnitSnapshot(unit)
	end
	return payload
end

pvpApi.BuildStatePayload = function(player)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Lobbies = {},
			QueuedForBattle = false,
			QueuedFormat = "",
			CurrentLobby = nil,
			SelectedLoadout = {},
			AvailableLoadout = {},
		}
	end

	if #(profileContainer.Data.PvpLoadoutModelNames or {}) == 0 then
		pvpApi.StoreBestLoadout(profileContainer.Data)
	end

	local selectedLoadout = pvpApi.BuildLoadoutPayloadFromModelNames(profileContainer.Data, profileContainer.Data.PvpLoadoutModelNames or {})
	local currentLobby = pvpApi.GetLobbyForUserId(player.UserId)
	local payload = {
		Lobbies = pvpApi.BuildLobbyDirectory(),
		QueuedForBattle = pvpApi.GetQueueFormatForUser(player.UserId) ~= "",
		QueuedFormat = pvpApi.GetQueueFormatForUser(player.UserId),
		SelectedLoadout = selectedLoadout,
		AvailableLoadout = pvpApi.BuildAvailableLoadoutEntries(profileContainer.Data),
		CurrentLobby = nil,
	}

	if currentLobby then
		local capacity = pvpConfig.GetPrivateLobbyCapacity(currentLobby.Format)
		local memberEntries = {}
		for _, memberUserId in ipairs(currentLobby.MemberOrder) do
			local memberState = currentLobby.MembersByUserId[memberUserId]
			local memberProfile = getProfileContainerByUserId(memberUserId)
			memberEntries[#memberEntries + 1] = {
				UserId = memberUserId,
				UserName = getPartnerName(memberUserId),
				IsLeader = memberUserId == currentLobby.LeaderUserId,
				IsTeamA = currentLobby.TeamAUserIds[memberUserId] == true,
				SelectedLoadout = memberProfile and pvpApi.BuildLoadoutPayloadFromModelNames(memberProfile.Data, memberState and memberState.SelectedModelNames or {}) or {},
			}
		end

		payload.CurrentLobby = {
			PvpLobbyId = currentLobby.Id,
			LobbyType = currentLobby.LobbyType,
			Format = currentLobby.Format,
			Status = currentLobby.Status,
			IsLeader = currentLobby.LeaderUserId == player.UserId,
			PasswordProtected = currentLobby.Password ~= "",
			MemberCount = #currentLobby.MemberOrder,
			Capacity = capacity,
			Members = memberEntries,
			Battle = buildPvpBattlePayloadForViewer(currentLobby, player.UserId),
		}
	end

	return payload
end

pvpApi.JoinPrivateLobby = function(player, lobbyId, passwordText)
	if pvpApi.GetLobbyForUserId(player.UserId) or pvpApi.GetQueueFormatForUser(player.UserId) ~= "" then
		return false, "You are already queued or in a PVP lobby."
	end
	local lobby = pvpApi.FindLobbyById(lobbyId)
	if not lobby or lobby.LobbyType ~= "Private" or lobby.Battle then
		return false, "Private lobby not found."
	end
	if lobby.Password ~= "" and lobby.Password ~= (type(passwordText) == "string" and passwordText or "") then
		return false, "Password is incorrect."
	end
	if #lobby.MemberOrder >= pvpConfig.GetPrivateLobbyCapacity(lobby.Format) then
		return false, "Private lobby is full."
	end
	lobby.MemberOrder[#lobby.MemberOrder + 1] = player.UserId
	lobby.MembersByUserId[player.UserId] = pvpApi.CreateLobbyMember(player.UserId)
	playerPvpLobbyIdByUserId[player.UserId] = lobby.Id
	pvpApi.RebuildSideMaps(lobby)
	return true, nil
end

pvpApi.LeaveLobbyInternal = function(userId, allowDuringBattle)
	pvpApi.ClearPlayerFromPublicQueues(userId)
	local lobby = pvpApi.GetLobbyForUserId(userId)
	if not lobby then
		return true, nil
	end
	if lobby.Battle and lobby.Battle.Status == "InProgress" and not allowDuringBattle then
		return false, "Cannot leave during an active PVP battle."
	end

	playerPvpLobbyIdByUserId[userId] = nil
	lobby.MembersByUserId[userId] = nil

	local nextOrder = {}
	for _, memberUserId in ipairs(lobby.MemberOrder) do
		if memberUserId ~= userId then
			nextOrder[#nextOrder + 1] = memberUserId
		end
	end
	lobby.MemberOrder = nextOrder
	if lobby.LeaderUserId == userId then
		lobby.LeaderUserId = lobby.MemberOrder[1] or 0
	end
	pvpApi.RebuildSideMaps(lobby)

	if lobby.Battle and lobby.Battle.Status == "InProgress" then
		local filteredPlayerTeam = {}
		for _, unit in ipairs(lobby.Battle.PlayerTeam) do
			if unit.OwnerUserId ~= userId then
				filteredPlayerTeam[#filteredPlayerTeam + 1] = unit
			end
		end
		lobby.Battle.PlayerTeam = filteredPlayerTeam
		local filteredEnemyTeam = {}
		for _, unit in ipairs(lobby.Battle.EnemyTeam) do
			if unit.OwnerUserId ~= userId then
				filteredEnemyTeam[#filteredEnemyTeam + 1] = unit
			end
		end
		lobby.Battle.EnemyTeam = filteredEnemyTeam
		lobby.Battle.CurrentActorId = nil
		pvpApi.UpdateBattleStatus(lobby, lobby.Battle)
		if lobby.Battle.Status == "InProgress" then
			pvpApi.AdvanceBattleTurn(lobby, lobby.Battle)
		end
	end

	if #lobby.MemberOrder == 0 then
		pvpApi.RemoveLobbyCompletely(lobby)
	end
	return true, nil
end

pvpApi.TryResolvePublicQueue = function(formatName)
	local queuedUserIds = publicPvpQueueByFormat[formatName]
	if not queuedUserIds then
		return nil
	end
	local neededCount = pvpConfig.GetNeededPlayerCount(formatName)
	if #queuedUserIds < neededCount then
		return nil
	end

	local chosenUserIds = {}
	while #chosenUserIds < neededCount and #queuedUserIds > 0 do
		local nextUserId = table.remove(queuedUserIds, 1)
		local player = Players:GetPlayerByUserId(nextUserId)
		if player and not pvpApi.GetLobbyForUserId(nextUserId) then
			chosenUserIds[#chosenUserIds + 1] = nextUserId
		end
	end
	if #chosenUserIds < neededCount then
		for _, userId in ipairs(chosenUserIds) do
			queuedUserIds[#queuedUserIds + 1] = userId
		end
		return nil
	end

	local lobby = pvpApi.CreatePublicBattleLobby(formatName, chosenUserIds)
	local battle, errorMessage = pvpApi.CreateBattleFromLobby(lobby)
	if not battle then
		for _, userId in ipairs(chosenUserIds) do
			playerPvpLobbyIdByUserId[userId] = nil
		end
		activePvpLobbiesById[lobby.Id] = nil
		return nil, errorMessage
	end
	lobby.Battle = battle
	lobby.Status = "InProgress"
	pvpApi.AdvanceBattleTurn(lobby, battle)
	return lobby, nil
end
end

local raidLobbyOps = {}

raidLobbyOps.Create = function(player, modeName, raidDefinitionId)
	local normalizedModeName = getRaidModeName(modeName)
	local normalizedRaidDefinitionId = select(1, raidConfig.GetRaidDefinition(raidDefinitionId))
	local raidId = nextRaidId
	nextRaidId += 1

	local raid = {
		Id = raidId,
		LeaderUserId = player.UserId,
		ModeName = normalizedModeName,
		RaidDefinitionId = normalizedRaidDefinitionId,
		MemberOrder = { player.UserId },
		MembersByUserId = {
			[player.UserId] = createRaidLobbyMember(player.UserId),
		},
		Battle = nil,
		Status = "Lobby",
	}

	activeRaidsById[raidId] = raid
	playerRaidIdByUserId[player.UserId] = raidId
	return raid
end

raidLobbyOps.Join = function(player, raidId)
	local raid = findRaidById(raidId)
	if not raid then
		return false, "Raid not found."
	end

	if raid.Battle then
		return false, "This raid is not accepting new members right now."
	end

	if #raid.MemberOrder >= raidConfig.MaxPartySize then
		return false, "Raid is already full."
	end

	if playerRaidIdByUserId[player.UserId] then
		return false, "You are already in a raid."
	end

	raid.MemberOrder[#raid.MemberOrder + 1] = player.UserId
	raid.MembersByUserId[player.UserId] = createRaidLobbyMember(player.UserId)
	playerRaidIdByUserId[player.UserId] = raid.Id
	return true, nil
end

getProfileContainer = function(player)
	return playerProfiles[player.UserId]
end

getProfileContainerByUserId = function(userId)
	return playerProfiles[userId]
end

local function syncPremiumOwnershipForProfile(userId, profileContainer)
	if not profileContainer then
		return {}
	end

	local premiumOwnership = profileContainer.Data.PremiumOwnership or {}
	local giftedPremiumOwnership = profileContainer.Data.GiftedPremiumOwnership or {}
	local didChange = false
	local premiumShop = shopConfig.GetPremiumShop and shopConfig.GetPremiumShop() or nil
	if not premiumShop then
		return premiumOwnership
	end

	for _, item in ipairs(premiumShop.Items or {}) do
		if item.PurchaseKind == "GamePass" and item.EntitlementKey then
			local currentlyOwned = giftedPremiumOwnership[item.EntitlementKey] == true
			local gamePassId = tonumber(item.GamePassId) or 0
			if gamePassId > 0 then
				local success, ownsPass = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(userId, gamePassId)
				end)
				if success then
					currentlyOwned = currentlyOwned or ownsPass == true
				end
			end
			if premiumOwnership[item.EntitlementKey] ~= currentlyOwned then
				premiumOwnership[item.EntitlementKey] = currentlyOwned
				didChange = true
			end
		end
	end

	profileContainer.Data.PremiumOwnership = premiumOwnership
	profileContainer.Data.GiftedPremiumOwnership = giftedPremiumOwnership
	if didChange then
		profileContainer.Dirty = true
	end
	return premiumOwnership
end

do
	local function getDefaultTimedEventState()
		return {
			Status = "Inactive",
			SecondsRemaining = 0,
			ActiveEventId = nil,
			ActiveEventName = "",
			NextEventId = nil,
			NextEventName = "",
			Description = "",
			ServerAgeSeconds = workspace.DistributedGameTime,
			IsForced = false,
		}
	end

	getTimedEventDefinitionById = function(eventId)
		for _, timedEvent in ipairs(eventConfig.GetTimedEvents()) do
			if timedEvent.Id == eventId then
				return timedEvent
			end
			if timedEvent.RareVariantId == eventId then
				local clone = deepCopy(timedEvent)
				clone.Id = timedEvent.RareVariantId
				clone.DisplayName = timedEvent.RareVariantDisplayName or timedEvent.DisplayName
				clone.CharacterModuleName = timedEvent.RareVariantCharacterModuleName or timedEvent.CharacterModuleName
				clone.Description = timedEvent.RareVariantDescription or timedEvent.Description
				return clone
			end
		end
		return nil
	end

	local function getEventCycleVariantTimedEvent(timedEvent, cycleIndex)
		if not timedEvent or not timedEvent.RareVariantId or not timedEvent.RareVariantChance then
			return timedEvent
		end

		local serverSeed = 0
		local seedSource = game.JobId ~= "" and game.JobId or "studio"
		for index = 1, #seedSource do
			serverSeed = (serverSeed + string.byte(seedSource, index) * index) % 100000
		end

		local randomSource = Random.new(serverSeed + (cycleIndex * 7919))
		if randomSource:NextNumber() > timedEvent.RareVariantChance then
			return timedEvent
		end

		local clone = deepCopy(timedEvent)
		clone.Id = timedEvent.RareVariantId
		clone.DisplayName = timedEvent.RareVariantDisplayName or timedEvent.DisplayName
		clone.CharacterModuleName = timedEvent.RareVariantCharacterModuleName or timedEvent.CharacterModuleName
		clone.Description = timedEvent.RareVariantDescription or timedEvent.Description
		return clone
	end

	getCurrentTimedEventState = function()
		if timedEventRuntime.ForcedState and os.clock() < timedEventRuntime.ForcedState.EndsAt then
			return {
				Status = "Active",
				SecondsRemaining = math.ceil(timedEventRuntime.ForcedState.EndsAt - os.clock()),
				ActiveEventId = timedEventRuntime.ForcedState.Id,
				ActiveEventName = timedEventRuntime.ForcedState.DisplayName,
				NextEventId = nil,
				NextEventName = "",
				Description = timedEventRuntime.ForcedState.Description,
				ServerAgeSeconds = workspace.DistributedGameTime,
				IsForced = true,
			}
		end

		timedEventRuntime.ForcedState = nil

		local timedEvents = eventConfig.GetTimedEvents()
		if #timedEvents == 0 then
			return getDefaultTimedEventState()
		end

		local cycleLength = 0
		for _, timedEvent in ipairs(timedEvents) do
			cycleLength += timedEvent.QueueDelay + timedEvent.Duration
		end

		local serverAge = workspace.DistributedGameTime
		local cycleIndex = math.floor(serverAge / cycleLength)
		local cursor = serverAge % cycleLength

		for index, timedEvent in ipairs(timedEvents) do
			if cursor < timedEvent.QueueDelay then
				return {
					Status = "Waiting",
					SecondsRemaining = math.ceil(timedEvent.QueueDelay - cursor),
					ActiveEventId = nil,
					ActiveEventName = "",
					NextEventId = timedEvent.Id,
					NextEventName = timedEvent.DisplayName,
					Description = timedEvent.Description,
					ServerAgeSeconds = serverAge,
					IsForced = false,
				}
			end

			cursor -= timedEvent.QueueDelay
			if cursor < timedEvent.Duration then
				local activeTimedEvent = getEventCycleVariantTimedEvent(timedEvent, cycleIndex)
				local nextTimedEvent = timedEvents[(index % #timedEvents) + 1]
				return {
					Status = "Active",
					SecondsRemaining = math.ceil(activeTimedEvent.Duration - cursor),
					ActiveEventId = activeTimedEvent.Id,
					ActiveEventName = activeTimedEvent.DisplayName,
					NextEventId = nextTimedEvent and nextTimedEvent.Id or nil,
					NextEventName = nextTimedEvent and nextTimedEvent.DisplayName or "",
					Description = activeTimedEvent.Description,
					ServerAgeSeconds = serverAge,
					IsForced = false,
				}
			end

			cursor -= timedEvent.Duration
		end

		return getDefaultTimedEventState()
	end

	local function getLuckRarityMultiplier(rarity, luckPercent)
		if luckPercent <= 0 then
			return 1
		end

		local rarityFactors = {
			Common = 0,
			Uncommon = 0.12,
			Rare = 0.28,
			Epic = 0.5,
			Legend = 0.72,
			Mythic = 0.95,
			SP = 1.05,
		}

		return 1 + ((luckPercent / 100) * (rarityFactors[rarity] or 0))
	end

	buildRollPool = function(profileData, options)
		options = options or {}
		local timedEventState = getCurrentTimedEventState()
		local pool = {}
		local totalWeight = 0
		local luckPercent = (options.IgnoreLuck and 0) or (profileData and getTotalLuckPercent(profileData) or 0)
		local allowSpecialOnly = options.AllowSpecialOnly == true

		for _, entry in ipairs(characterCatalog.Entries) do
			local chance = tonumber(entry.Chance) or 0
			local isRollable = entry.IsRollable ~= false
			if allowSpecialOnly then
				isRollable = entry.SpecialRollOnly == true
			elseif entry.SpecialRollOnly then
				isRollable = false
			end
			local matchesEvent = (not entry.SourceEventId)
				or (timedEventState.ActiveEventId and entry.SourceEventId == timedEventState.ActiveEventId)

			if isRollable and matchesEvent and chance > 0 then
				local clone = deepCopy(entry)
				local effectiveChance = chance * getLuckRarityMultiplier(clone.Rarity, luckPercent)
				totalWeight += effectiveChance
				clone.Chance = effectiveChance
				clone.BaseChance = chance
				pool[#pool + 1] = clone
			end
		end

		if allowSpecialOnly then
			local sukunaEntry = getCharacterInfo("Sukuna")
			if sukunaEntry then
				local clone = deepCopy(sukunaEntry)
				clone.Chance = 4 + (luckPercent * 0.03)
				clone.BaseChance = clone.Chance
				totalWeight += clone.Chance
				pool[#pool + 1] = clone
			end
		end

		for _, entry in ipairs(pool) do
			entry.ChancePercent = totalWeight > 0 and ((entry.Chance / totalWeight) * 100) or 0
		end

		return pool, totalWeight, timedEventState
	end
end

markProfileDirty = function(profileContainer)
	if profileContainer then
		profileContainer.Dirty = true
	end
end

local function saveProfileByUserId(userId)
	local profileContainer = getProfileContainerByUserId(userId)
	if not profileContainer or not profileContainer.Data or profileContainer.SaveInProgress then
		return false
	end

	profileContainer.SaveInProgress = true

	local success, errorMessage = pcall(function()
		profileStore:UpdateAsync(getDataStoreKey(userId), function()
			return deepCopy(profileContainer.Data)
		end)
	end)

	profileContainer.SaveInProgress = false

	if success then
		profileContainer.Dirty = false
		updateLeaderboardStores(profileContainer)
	else
		warn(("Failed to save profile for %d: %s"):format(userId, tostring(errorMessage)))
	end

	return success
end

updateLeaderboardStores = function(profileContainer)
	if not profileContainer or not profileContainer.Data then
		return
	end

	local key = tostring(profileContainer.UserId)
	pcall(function()
		rollLeaderboardStore:SetAsync(key, tonumber(profileContainer.Data.TotalRolls) or 0)
	end)
	pcall(function()
		spLeaderboardStore:SetAsync(key, getTotalSPCount(profileContainer.Data))
	end)
end

local function readLeaderboardPage(store, topCount)
	local result = {}
	local success, pages = pcall(function()
		return store:GetSortedAsync(false, topCount)
	end)

	if not success or not pages then
		return result
	end

	for rank, entry in ipairs(pages:GetCurrentPage()) do
		local numericUserId = tonumber(entry.key) or 0
		result[#result + 1] = {
			Rank = rank,
			UserId = numericUserId,
			UserName = getPartnerName(numericUserId),
			Value = tonumber(entry.value) or 0,
		}
	end

	return result
end

local function ensureLeaderboardReward(profileContainer, leaderboards)
	local rewardInfo = titleConfig.LeaderboardReward
	if not rewardInfo or profileContainer.Data.RewardFlags.KiraraLeaderboard then
		return false
	end

	local playerUserId = profileContainer.UserId
	local function isQualified(entries)
		for _, entry in ipairs(entries) do
			if entry.Rank <= rewardInfo.TopRankRequired and entry.UserId == playerUserId then
				return true
			end
		end
		return false
	end

	if not isQualified(leaderboards.TotalRolls) and not isQualified(leaderboards.TotalSPOwned) then
		return false
	end

	local rewardModelName = rewardInfo.RewardModelName
	profileContainer.Data.RewardFlags.KiraraLeaderboard = true
	addOwnedCharacter(profileContainer, rewardModelName)
	markProfileDirty(profileContainer)
	return true
end

local function getProfileSummaryFromData(userId, userName, data)
	cleanupExpiredEffects(data)
	local equippedCharacter = getCharacterInfo(data.EquippedModelName)
	local equippedTitle = getEquippedTitle(data)

	return {
		UserId = userId,
		UserName = userName,
		Language = data.Language or "ja",
		LanguageMode = data.LanguageMode or "Auto",
		TotalRolls = data.TotalRolls,
		Shards = data.Shards,
		EventCurrencies = deepCopy(data.EventCurrencies),
		Items = deepCopy(data.Items),
		RaidClearCounts = deepCopy(data.RaidClearCounts),
		EquippedModelName = data.EquippedModelName,
		EquippedDisplayName = equippedCharacter and equippedCharacter.DisplayName or "None",
		EquippedRarity = equippedCharacter and equippedCharacter.Rarity or "Common",
		EquippedATK = equippedCharacter and equippedCharacter.ATK or 0,
		EquippedHP = equippedCharacter and equippedCharacter.HP or 0,
		EquippedSPD = equippedCharacter and equippedCharacter.SPD or 0,
		EquippedSkillName = equippedCharacter and equippedCharacter.Skill and equippedCharacter.Skill.Name or "",
		EquippedTitleId = equippedTitle and equippedTitle.Id or "",
		EquippedTitleName = equippedTitle and equippedTitle.DisplayName or "None",
		EquippedTitleDescription = equippedTitle and equippedTitle.Description or "",
		TotalLuckPercent = getTotalLuckPercent(data),
		SukunaCharge = tonumber(data.SukunaCharge) or 0,
		SukunaChargeRequired = config.SukunaChargeRequired,
		SukunaRollReady = canUseSukunaRoll(data),
		LelouchRollCharges = tonumber(data.LelouchRollCharges) or 0,
		LelouchRollReady = canUseLelouchRoll(data),
		DungeonClearCounts = deepCopy(data.DungeonClearCounts),
		ActiveEffects = deepCopy(data.ActiveEffects),
		HasAutoRoll = hasPremiumOwnership(data, "AutoRoll"),
		HasDoubleCurrency = hasPremiumOwnership(data, "DoubleCurrency"),
		HasQuickRoll = hasPremiumOwnership(data, "QuickRoll"),
		GiftInboxCount = #(data.GiftInbox or {}),
		Tutorial = buildTutorialPayload(data),
	}
end

getPartnerName = function(userId)
	local onlineProfile = getProfileContainerByUserId(userId)
	if onlineProfile then
		return onlineProfile.UserName
	end

	local name = ("User %d"):format(userId)
	pcall(function()
		name = Players:GetNameFromUserIdAsync(userId)
	end)
	return name
end

do
tradeApi.BuildEmptyOffer = function()
	return {
		Characters = {},
		Items = {},
		Shards = 0,
		JJK = 0,
	}
end

tradeApi.NormalizeTradeList = function(rawList, keyName)
	local normalized = {}
	local aggregate = {}

	if type(rawList) == "table" then
		for _, entry in ipairs(rawList) do
			if type(entry) == "table" then
				local entryKey = type(entry[keyName]) == "string" and entry[keyName] or ""
				local amount = math.max(math.floor(tonumber(entry.Amount) or 0), 0)
				if entryKey ~= "" and amount > 0 then
					aggregate[entryKey] = (aggregate[entryKey] or 0) + amount
				end
			end
		end
	end

	for entryKey, amount in pairs(aggregate) do
		normalized[#normalized + 1] = {
			[keyName] = entryKey,
			Amount = amount,
		}
	end

	table.sort(normalized, function(left, right)
		return tostring(left[keyName]) < tostring(right[keyName])
	end)

	return normalized
end

tradeApi.NormalizeOffer = function(rawOffer)
	rawOffer = type(rawOffer) == "table" and rawOffer or {}
	return {
		Characters = tradeApi.NormalizeTradeList(rawOffer.Characters, "ModelName"),
		Items = tradeApi.NormalizeTradeList(rawOffer.Items, "ItemId"),
		Shards = math.max(math.floor(tonumber(rawOffer.Shards) or 0), 0),
		JJK = math.max(math.floor(tonumber(rawOffer.JJK) or 0), 0),
	}
end

buildTradeStateForUser = function(userId)
	local pendingRequest = pendingTradeRequestsByTargetUserId[userId]
	local activeTradeId = playerTradeIdByUserId[userId]

	local tradeState = {
		PendingRequest = nil,
		ActiveTrade = nil,
	}

	if pendingRequest then
		tradeState.PendingRequest = {
			FromUserId = pendingRequest.FromUserId,
			FromUserName = pendingRequest.FromUserName,
		}
	end

	if activeTradeId then
		local trade = activeTradesById[activeTradeId]
		if trade then
			local partnerUserId = trade.PlayerAUserId == userId and trade.PlayerBUserId or trade.PlayerAUserId
			tradeState.ActiveTrade = {
				TradeId = trade.Id,
				PartnerUserId = partnerUserId,
				PartnerUserName = getPartnerName(partnerUserId),
				YourOffer = deepCopy(trade.OffersByUserId[userId] or tradeApi.BuildEmptyOffer()),
				PartnerOffer = deepCopy(trade.OffersByUserId[partnerUserId] or tradeApi.BuildEmptyOffer()),
				AcceptedByYou = trade.AcceptedByUserId[userId] == true,
				AcceptedByPartner = trade.AcceptedByUserId[partnerUserId] == true,
			}
		end
	end

	return tradeState
end

local function buildInventoryPayload(profileContainer)
	cleanupExpiredEffects(profileContainer.Data)
	local _, totalWeight = buildRollPool(profileContainer.Data, {
		IgnoreLuck = true,
	})
	local entries = {}
	local uniqueOwned = 0

	for _, entry in ipairs(characterCatalog.Entries) do
		local count = profileContainer.Data.CountsByModelName[entry.ModelName] or 0
		local owned = count > 0
		local chancePercent = 0

		if entry.IsRollable ~= false and not entry.SourceEventId and totalWeight > 0 then
			chancePercent = ((tonumber(entry.Chance) or 0) / totalWeight) * 100
		end

		if owned then
			uniqueOwned += 1
		end

		entries[#entries + 1] = {
			DisplayName = entry.DisplayName,
			ModelName = entry.ModelName,
			Rarity = entry.Rarity or "Common",
			ATK = tonumber(entry.ATK) or 0,
			HP = tonumber(entry.HP) or 0,
			SPD = tonumber(entry.SPD) or 0,
			SkillName = entry.Skill and entry.Skill.Name or "",
			SkillDescription = entry.Skill and entry.Skill.Description or "",
			ChancePercent = chancePercent,
			Count = count,
			Owned = owned,
			IsRollable = entry.IsRollable ~= false,
			SourceEventId = entry.SourceEventId,
			SourceEventName = entry.SourceEventName,
		}
	end

	table.sort(entries, function(left, right)
		if left.Owned ~= right.Owned then
			return left.Owned
		end

		local leftOrder = config.GetRarityOrder(left.Rarity)
		local rightOrder = config.GetRarityOrder(right.Rarity)
		if leftOrder ~= rightOrder then
			return leftOrder > rightOrder
		end

		return left.DisplayName < right.DisplayName
	end)

	return {
		Entries = entries,
		Items = buildItemPayload(profileContainer.Data),
		Gifts = buildGiftInboxPayload(profileContainer.Data),
		Titles = buildTitlePayload(profileContainer.Data),
		Summary = {
			UniqueOwned = uniqueOwned,
			TotalCharacters = #characterCatalog.Entries,
		},
	}
end

ensureIndexCompletionClaimState = function(profileData)
	profileData.RewardFlags = type(profileData.RewardFlags) == "table" and profileData.RewardFlags or {}
	profileData.RewardFlags.IndexCompletionClaimedThresholds = type(profileData.RewardFlags.IndexCompletionClaimedThresholds) == "table"
		and profileData.RewardFlags.IndexCompletionClaimedThresholds
		or {}
	return profileData.RewardFlags.IndexCompletionClaimedThresholds
end

getIndexCompletionRewards = function()
	return {
		{
			ThresholdPercent = 1,
			Rewards = {
				{ Type = "Currency", Currency = "Shards", Amount = 50 },
			},
		},
		{
			ThresholdPercent = 10,
			Rewards = {
				{ Type = "Item", ItemId = "LuckPotion30m", Amount = 1 },
			},
		},
		{
			ThresholdPercent = 20,
			Rewards = {
				{ Type = "Currency", Currency = "Shards", Amount = 100 },
			},
		},
		{
			ThresholdPercent = 30,
			Rewards = {
				{ Type = "Item", ItemId = "Quick10Roll", Amount = 1 },
			},
		},
		{
			ThresholdPercent = 40,
			Rewards = {
				{ Type = "Currency", Currency = "Shards", Amount = 300 },
			},
		},
		{
			ThresholdPercent = 50,
			Rewards = {
				{ Type = "Item", ItemId = "Quick30Roll", Amount = 1 },
			},
		},
		{
			ThresholdPercent = 60,
			Rewards = {
				{ Type = "Item", ItemId = "LuckPotion30m", Amount = 3 },
			},
		},
		{
			ThresholdPercent = 70,
			Rewards = {
				{ Type = "Currency", Currency = "Shards", Amount = 1000 },
			},
		},
		{
			ThresholdPercent = 80,
			Rewards = {
				{ Type = "Item", ItemId = "LuckPotion1h", Amount = 3 },
			},
		},
		{
			ThresholdPercent = 90,
			Rewards = {
				{ Type = "Item", ItemId = "Quick50Roll", Amount = 1 },
			},
		},
		{
			ThresholdPercent = 95,
			Rewards = {
				{ Type = "Character", ModelName = "Reze" },
			},
		},
	}
end

local function getCharacterAcquisitionHint(entry)
	if not entry then
		return "?", "?"
	end

	local modelName = entry.ModelName or ""
	if entry.SourceEventId == "ShinigamiEvent" then
		local messageJa = "\u{6B7B}\u{795E}\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{671F}\u{9593}\u{4E2D}\u{306E}\u{30ED}\u{30FC}\u{30EB}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from rolls during the Shinigami event."
		return messageJa, messageEn
	end
	if entry.SourceEventId == "TimeStopEvent" then
		local messageJa = "\u{6642}\u{9593}\u{505C}\u{6B62}\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{671F}\u{9593}\u{4E2D}\u{306E}\u{30ED}\u{30FC}\u{30EB}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from rolls during the Time Stop event."
		return messageJa, messageEn
	end
	if modelName == "UraharaKisuke" then
		local messageJa = "\u{6D66}\u{539F}\u{5546}\u{5E97}\u{3084}\u{30B9}\u{30BF}\u{30FC}\u{30BF}\u{30FC}\u{30D1}\u{30C3}\u{30AF}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from Urahara Shop or the Starter Pack."
		return messageJa, messageEn
	end
	if modelName == "YujiItadori" then
		local messageJa = "JJK\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from the JJK Event Shop."
		return messageJa, messageEn
	end
	if modelName == "Sukuna" then
		local messageJa = "\u{5BBF}\u{513A}\u{30ED}\u{30FC}\u{30EB}\u{5C02}\u{7528}\u{3067}\u{4F4E}\u{78BA}\u{7387}\u{5165}\u{624B}"
		local messageEn = "Obtainable only from Sukuna Rolls."
		return messageJa, messageEn
	end
	if modelName == "Kirara" then
		local messageJa = "\u{30E9}\u{30F3}\u{30AD}\u{30F3}\u{30B0}\u{5831}\u{916C}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from leaderboard rewards."
		return messageJa, messageEn
	end
	if modelName == "Gojo" then
		local messageJa = "\u{4E94}\u{6761}\u{30EC}\u{30A4}\u{30C9}\u{30AF}\u{30EA}\u{30A2}\u{6642}\u{306E}\u{30C9}\u{30ED}\u{30C3}\u{30D7}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable as a drop from the Gojo raid."
		return messageJa, messageEn
	end
	if modelName == "Aizen" then
		local messageJa = "\u{5D29}\u{7389}\u{3092}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{3057}\u{3001}\u{5C02}\u{7528}\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{3092}\u{5B8C}\u{4E86}\u{3059}\u{308B}\u{3068}\u{5165}\u{624B}"
		local messageEn = "Craft the Hogyoku and clear its exclusive quest to obtain this character."
		return messageJa, messageEn
	end
	if modelName == "Nobara" then
		local messageJa = "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{3001}\u{30B3}\u{30FC}\u{30C9}\u{3001}\u{30B9}\u{30BF}\u{30FC}\u{30BF}\u{30FC}\u{30D1}\u{30C3}\u{30AF}\u{306A}\u{3069}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from tutorial rewards, codes, or the Starter Pack."
		return messageJa, messageEn
	end
	if modelName == "Rimuru" then
		local messageJa = "PVP\u{30B3}\u{30A4}\u{30F3}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from the PVP Coin Shop."
		return messageJa, messageEn
	end
	if modelName == "Shinra" or modelName == "Benimaru" then
		local messageJa = "\u{30B7}\u{30FC}\u{30BA}\u{30F3}\u{30D1}\u{30B9}\u{5831}\u{916C}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from Season Pass rewards."
		return messageJa, messageEn
	end
	if modelName == "Lelouch" then
		local messageJa = "\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{3067}\u{89E3}\u{653E}\u{3055}\u{308C}\u{308B}\u{5C02}\u{7528}\u{30ED}\u{30FC}\u{30EB}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from the special roll unlocked by Lelouch Potions."
		return messageJa, messageEn
	end
	if modelName == "Kaneki" then
		local messageJa = "\u{30AB}\u{30CD}\u{30AD}\u{30EC}\u{30A4}\u{30C9}\u{306E}\u{5831}\u{916C}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from the Kaneki raid rewards."
		return messageJa, messageEn
	end
	if modelName == "Megumin" then
		local messageJa = "\u{30B0}\u{30EB}\u{30FC}\u{30D7}\u{53C2}\u{52A0}\u{5831}\u{916C}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable as a group join reward."
		return messageJa, messageEn
	end
	if modelName == "saber" then
		local messageJa = "\u{521D}\u{5FC3}\u{8005}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from Beginner Missions."
		return messageJa, messageEn
	end
	if modelName == "Reze" then
		local messageJa = "\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}\u{30B3}\u{30F3}\u{30D7}\u{7387}95%%\u{5831}\u{916C}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from the 95% Index completion reward."
		return messageJa, messageEn
	end
	if modelName == "Rudo" then
		local messageJa = "\u{30AC}\u{30E9}\u{30AF}\u{30BF}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{306E}\u{7D20}\u{6750}\u{3092}\u{96C6}\u{3081}\u{3001}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable by crafting with materials from the Scrap Dungeon."
		return messageJa, messageEn
	end
	if entry.IsRollable ~= false then
		local messageJa = "\u{901A}\u{5E38}\u{30ED}\u{30FC}\u{30EB}\u{3067}\u{5165}\u{624B}"
		local messageEn = "Obtainable from normal rolls."
		return messageJa, messageEn
	end

	local fallbackJa = "\u{7279}\u{6B8A}\u{306A}\u{624B}\u{6BB5}\u{3067}\u{5165}\u{624B}"
	local fallbackEn = "Obtainable through a special method."
	return fallbackJa, fallbackEn
end

buildIndexStatePayload = function(profileData)
	local claimedThresholds = ensureIndexCompletionClaimState(profileData)
	local entries = {}
	local uniqueOwned = 0

	for _, entry in ipairs(characterCatalog.Entries) do
		local ownedCount = tonumber(profileData.CountsByModelName[entry.ModelName]) or 0
		local owned = ownedCount > 0
		local known = owned or ((((profileData.Admin or {}).KnownModelNames) or {})[entry.ModelName] == true)
		if owned then
			uniqueOwned += 1
		end
		local acquisitionMethod, acquisitionMethodEn = getCharacterAcquisitionHint(entry)
		entries[#entries + 1] = {
			DisplayName = entry.DisplayName,
			DisplayNameEn = entry.DisplayNameEn,
			ModelName = entry.ModelName,
			Rarity = entry.Rarity or "Common",
			ATK = tonumber(entry.ATK) or 0,
			HP = tonumber(entry.HP) or 0,
			SPD = tonumber(entry.SPD) or 0,
			Attribute = entry.Attribute or config.GetCharacterAttribute(entry.ModelName),
			SkillName = entry.Skill and entry.Skill.Name or "",
			SkillNameEn = entry.Skill and entry.Skill.NameEn or "",
			SkillDescription = entry.Skill and entry.Skill.Description or "",
			SkillDescriptionEn = entry.Skill and entry.Skill.DescriptionEn or "",
			Owned = owned,
			Known = known,
			Count = ownedCount,
			AcquisitionMethod = acquisitionMethod,
			AcquisitionMethodEn = acquisitionMethodEn,
			CanRevealAcquisition = ownedCount <= 0,
		}
	end

	table.sort(entries, function(left, right)
		if left.Owned ~= right.Owned then
			return left.Owned
		end
		local leftOrder = config.GetRarityOrder(left.Rarity)
		local rightOrder = config.GetRarityOrder(right.Rarity)
		if leftOrder ~= rightOrder then
			return leftOrder > rightOrder
		end
		if left.SPD ~= right.SPD then
			return left.SPD > right.SPD
		end
		return tostring(left.DisplayName) < tostring(right.DisplayName)
	end)

	local totalCharacters = math.max(#characterCatalog.Entries, 1)
	local completionPercent = (uniqueOwned / totalCharacters) * 100
	local rewards = {}
	for _, rewardEntry in ipairs(getIndexCompletionRewards()) do
		local thresholdKey = tostring(rewardEntry.ThresholdPercent)
		rewards[#rewards + 1] = {
			ThresholdPercent = rewardEntry.ThresholdPercent,
			Claimed = claimedThresholds[thresholdKey] == true,
			CanClaim = claimedThresholds[thresholdKey] ~= true and completionPercent >= rewardEntry.ThresholdPercent,
			Rewards = deepCopy(rewardEntry.Rewards),
		}
	end

	return {
		Entries = entries,
		CompletionPercent = completionPercent,
		UniqueOwned = uniqueOwned,
		TotalCharacters = #characterCatalog.Entries,
		Rewards = rewards,
	}
end

buildStateSnapshot = function(player)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3093}\u{3067}\u{3044}\u{307E}\u{3059}\u{3002}",
		}
	end

	local expiredEffectsRemoved = cleanupExpiredEffects(profileContainer.Data)
	syncPremiumOwnershipForProfile(player.UserId, profileContainer)
	local rewardFlags = profileContainer.Data.RewardFlags or {}
	profileContainer.Data.RewardFlags = rewardFlags
	local autoGrantedMegumin = false
	if rewardFlags.MeguminGroupReward ~= true and game.CreatorType == Enum.CreatorType.Group then
		local success, isInOwnerGroup = pcall(function()
			return player:IsInGroup(game.CreatorId)
		end)
		if success and isInOwnerGroup then
			rewardFlags.MeguminGroupReward = true
			if (profileContainer.Data.CountsByModelName.Megumin or 0) <= 0 then
				addOwnedCharacter(profileContainer, "Megumin")
			end
			autoGrantedMegumin = true
		end
	end
	local newlyUnlockedTitles = evaluateTitleUnlocks(profileContainer.Data)
	local seasonPassChanged = select(1, seasonPassApi.Refresh(profileContainer))
	if expiredEffectsRemoved or #newlyUnlockedTitles > 0 or seasonPassChanged or autoGrantedMegumin then
		markProfileDirty(profileContainer)
		if autoGrantedMegumin then
			updateLeaderboardStores(profileContainer)
		end
	end

	local dungeonState = buildDungeonStatePayload(profileContainer.Data, getDungeonBattleForUserId(player.UserId))
	if dungeonState.HasActiveBattle then
		dungeonState = populateDungeonTeamSnapshots(dungeonState, getDungeonBattleForUserId(player.UserId))
	end

	return {
		Success = true,
		Profile = getProfileSummaryFromData(player.UserId, profileContainer.UserName, profileContainer.Data),
		Inventory = buildInventoryPayload(profileContainer),
		CraftState = buildCraftStatePayload(profileContainer.Data),
		EventState = getCurrentTimedEventState(),
		TradeState = buildTradeStateForUser(player.UserId),
		DungeonState = dungeonState,
		RaidState = buildRaidStatePayload(player),
		PvpState = pvpApi.BuildStatePayload(player),
		SeasonPassState = seasonPassApi.BuildStatePayload(profileContainer.Data),
		BeginnerMissionState = seasonPassApi.BuildBeginnerStatePayload(profileContainer.Data),
		IndexState = buildIndexStatePayload(profileContainer.Data),
		TutorialState = buildTutorialPayload(profileContainer.Data),
		NewlyUnlockedTitleIds = newlyUnlockedTitles,
	}
end

fireStateUpdate = function(player)
	if player and player.Parent then
		stateUpdatedRemote:FireClient(player, buildStateSnapshot(player))
	end
end

fireStateUpdateByUserId = function(userId)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		fireStateUpdate(player)
	end
end

fireStateUpdateForPlayers = function(userIds)
	local seen = {}
	for _, userId in ipairs(userIds) do
		if not seen[userId] then
			seen[userId] = true
			fireStateUpdateByUserId(userId)
		end
	end
end

fireStateUpdateForAllPlayers = function()
	for _, player in ipairs(Players:GetPlayers()) do
		fireStateUpdate(player)
	end
end

sendSystemMessageToPlayers = function(playersList, title, body, color)
	for _, player in ipairs(playersList) do
		systemMessageRemote:FireClient(player, {
			Title = title,
			Body = body,
			Color = color,
		})
	end
end

publishGlobalSystemMessage = function(title, body, color)
	sendSystemMessageToPlayers(Players:GetPlayers(), title, body, color)

	if messagingService then
		local serializedColor = nil
		if typeof(color) == "Color3" then
			serializedColor = {
				R = color.R,
				G = color.G,
				B = color.B,
			}
		end
		pcall(function()
			messagingService:PublishAsync(config.GameMessageTopic, {
				Title = title,
				Body = body,
				Color = serializedColor,
			})
		end)
	end
end

if messagingService then
	pcall(function()
		messagingService:SubscribeAsync(config.GameMessageTopic, function(message)
			local data = message.Data
			if type(data) == "table" then
				local deserializedColor = nil
				if type(data.Color) == "table" then
					deserializedColor = Color3.new(data.Color.R or 1, data.Color.G or 1, data.Color.B or 1)
				end
				sendSystemMessageToPlayers(
					Players:GetPlayers(),
					data.Title or "Notice",
					data.Body or "",
					deserializedColor
				)
			end
		end)
	end)

	pcall(function()
		messagingService:SubscribeAsync(config.AdminActionTopic, function(message)
			local data = message.Data
			if type(data) ~= "table" or data.SourceJobId == game.JobId then
				return
			end

			local actionId = tostring(data.ActionId or "")
			local payload = type(data.Payload) == "table" and data.Payload or {}

			if actionId == "PreviewCinematic" then
				local previewPayload = buildRareCinematicPreviewPayload(payload.CinematicId)
				if not previewPayload then
					return
				end
				if payload.Scope == "Global" then
					for _, player in ipairs(Players:GetPlayers()) do
						systemMessageRemote:FireClient(player, previewPayload)
					end
					return
				end
				local targetUserId = tonumber(payload.TargetUserId)
				if targetUserId then
					local targetPlayer = Players:GetPlayerByUserId(targetUserId)
					if targetPlayer then
						systemMessageRemote:FireClient(targetPlayer, previewPayload)
					end
				end
				return
			end

			if actionId == "StartEvent" then
				local targetUserId = tonumber(payload.TargetUserId)
				if payload.Scope == "Global" or (targetUserId and Players:GetPlayerByUserId(targetUserId)) then
					local timedEvent = getTimedEventDefinitionById(payload.EventId)
					if timedEvent then
						local duration = math.max(math.floor(tonumber(payload.DurationSeconds) or timedEvent.Duration or 0), 1)
						timedEventRuntime.ForcedState = {
							Id = timedEvent.Id,
							DisplayName = timedEvent.DisplayName,
							Description = timedEvent.Description,
							EndsAt = os.clock() + duration,
						}
						fireStateUpdateForAllPlayers()
					end
				end
				return
			end

			if actionId == "SendMessage" then
				local targetUserId = tonumber(payload.TargetUserId)
				local color = Color3.fromRGB(250, 204, 21)
				if payload.Scope == "Global" then
					sendSystemMessageToPlayers(Players:GetPlayers(), tostring(payload.Title or "Admin"), tostring(payload.Body or ""), color)
				elseif targetUserId then
					local targetPlayer = Players:GetPlayerByUserId(targetUserId)
					if targetPlayer then
						sendSystemMessageToPlayers({ targetPlayer }, tostring(payload.Title or "Admin"), tostring(payload.Body or ""), color)
					end
				end
				return
			end

			if actionId == "KickPlayer" then
				local targetUserId = tonumber(payload.TargetUserId)
				local targetPlayer = targetUserId and Players:GetPlayerByUserId(targetUserId) or nil
				if targetPlayer then
					targetPlayer:Kick(tostring(payload.Reason or "Removed by admin."))
				end
				return
			end

			if actionId == "BotControl" then
				local commandName = tostring(payload.Command or "")
				if payload.Scope == "Global" then
					for _, player in ipairs(Players:GetPlayers()) do
						if commandName == "Stop" then
							adminRuntime.StopBotForUserId(player.UserId, tostring(payload.Reason or "Stopped by admin."))
						else
							adminRuntime.StartBotJobForPlayer(player, payload)
						end
					end
					return
				end
				local targetUserId = tonumber(payload.TargetUserId)
				local targetPlayer = targetUserId and Players:GetPlayerByUserId(targetUserId) or nil
				if targetPlayer then
					if commandName == "Stop" then
						adminRuntime.StopBotForUserId(targetPlayer.UserId, tostring(payload.Reason or "Stopped by admin."))
					else
						adminRuntime.StartBotJobForPlayer(targetPlayer, payload)
					end
				end
				return
			end

			if actionId == "TargetProfileAction" then
				local targetUserId = tonumber(payload.TargetUserId)
				if targetUserId then
					local profileContainer = getProfileContainerByUserId(targetUserId)
					if profileContainer and adminRuntime.ApplyProfileActionData(profileContainer.Data, tostring(payload.ActionId or ""), payload.ActionPayload or {}) then
						markProfileDirty(profileContainer)
						updateLeaderboardStores(profileContainer)
						fireStateUpdateByUserId(targetUserId)
					end
				end
				return
			end

			if actionId == "GlobalProfileAction" then
				for _, player in ipairs(Players:GetPlayers()) do
					local profileContainer = getProfileContainer(player)
					if profileContainer and adminRuntime.ApplyProfileActionData(profileContainer.Data, tostring(payload.ActionId or ""), payload.ActionPayload or {}) then
						markProfileDirty(profileContainer)
						updateLeaderboardStores(profileContainer)
						fireStateUpdate(player)
					end
				end
				return
			end

			if actionId == "RefreshStateForUser" then
				local targetUserId = tonumber(payload.TargetUserId)
				if targetUserId then
					fireStateUpdateByUserId(targetUserId)
				end
			end
		end)
	end)
end

validateOffer = function(profileContainer, offer)
	offer = tradeApi.NormalizeOffer(offer)
	local shards = offer.Shards
	local jjk = offer.JJK

	for _, characterEntry in ipairs(offer.Characters or {}) do
		local ownedCount = profileContainer.Data.CountsByModelName[characterEntry.ModelName] or 0
		if ownedCount < characterEntry.Amount then
			return false, "You do not own enough of one offered character."
		end
	end

	for _, itemEntry in ipairs(offer.Items or {}) do
		local ownedCount = profileContainer.Data.Items[itemEntry.ItemId] or 0
		if ownedCount < itemEntry.Amount then
			return false, "You do not own enough of one offered item."
		end
	end

	if shards > profileContainer.Data.Shards then
		return false, "Not enough shards."
	end

	if jjk > (profileContainer.Data.EventCurrencies.JJK or 0) then
		return false, "Not enough JJK coins."
	end

	return true, nil
end

clearPendingTradeRequestForUser = function(userId)
	pendingTradeRequestsByTargetUserId[userId] = nil
end

removeActiveTrade = function(tradeId)
	local trade = activeTradesById[tradeId]
	if not trade then
		return
	end

	playerTradeIdByUserId[trade.PlayerAUserId] = nil
	playerTradeIdByUserId[trade.PlayerBUserId] = nil
	activeTradesById[tradeId] = nil
end

finalizeTrade = function(trade)
	local playerAProfile = getProfileContainerByUserId(trade.PlayerAUserId)
	local playerBProfile = getProfileContainerByUserId(trade.PlayerBUserId)
	if not playerAProfile or not playerBProfile then
		return false, "Both players must stay online."
	end

	local offerA = tradeApi.NormalizeOffer(trade.OffersByUserId[trade.PlayerAUserId])
	local offerB = tradeApi.NormalizeOffer(trade.OffersByUserId[trade.PlayerBUserId])

	local validA, messageA = validateOffer(playerAProfile, offerA)
	if not validA then
		return false, messageA
	end

	local validB, messageB = validateOffer(playerBProfile, offerB)
	if not validB then
		return false, messageB
	end

	for _, characterEntry in ipairs(offerA.Characters or {}) do
		playerAProfile.Data.CountsByModelName[characterEntry.ModelName] -= characterEntry.Amount
		playerBProfile.Data.CountsByModelName[characterEntry.ModelName] = (playerBProfile.Data.CountsByModelName[characterEntry.ModelName] or 0) + characterEntry.Amount
		if playerAProfile.Data.CountsByModelName[characterEntry.ModelName] <= 0 then
			playerAProfile.Data.CountsByModelName[characterEntry.ModelName] = nil
			if playerAProfile.Data.EquippedModelName == characterEntry.ModelName then
				playerAProfile.Data.EquippedModelName = ""
			end
		end
	end

	for _, characterEntry in ipairs(offerB.Characters or {}) do
		playerBProfile.Data.CountsByModelName[characterEntry.ModelName] -= characterEntry.Amount
		playerAProfile.Data.CountsByModelName[characterEntry.ModelName] = (playerAProfile.Data.CountsByModelName[characterEntry.ModelName] or 0) + characterEntry.Amount
		if playerBProfile.Data.CountsByModelName[characterEntry.ModelName] <= 0 then
			playerBProfile.Data.CountsByModelName[characterEntry.ModelName] = nil
			if playerBProfile.Data.EquippedModelName == characterEntry.ModelName then
				playerBProfile.Data.EquippedModelName = ""
			end
		end
	end

	for _, itemEntry in ipairs(offerA.Items or {}) do
		playerAProfile.Data.Items[itemEntry.ItemId] = math.max((playerAProfile.Data.Items[itemEntry.ItemId] or 0) - itemEntry.Amount, 0)
		playerBProfile.Data.Items[itemEntry.ItemId] = (playerBProfile.Data.Items[itemEntry.ItemId] or 0) + itemEntry.Amount
	end

	for _, itemEntry in ipairs(offerB.Items or {}) do
		playerBProfile.Data.Items[itemEntry.ItemId] = math.max((playerBProfile.Data.Items[itemEntry.ItemId] or 0) - itemEntry.Amount, 0)
		playerAProfile.Data.Items[itemEntry.ItemId] = (playerAProfile.Data.Items[itemEntry.ItemId] or 0) + itemEntry.Amount
	end

	playerAProfile.Data.Shards -= offerA.Shards
	playerBProfile.Data.Shards += offerA.Shards
	playerBProfile.Data.Shards -= offerB.Shards
	playerAProfile.Data.Shards += offerB.Shards

	playerAProfile.Data.EventCurrencies.JJK = (playerAProfile.Data.EventCurrencies.JJK or 0) - offerA.JJK
	playerBProfile.Data.EventCurrencies.JJK = (playerBProfile.Data.EventCurrencies.JJK or 0) + offerA.JJK
	playerBProfile.Data.EventCurrencies.JJK = (playerBProfile.Data.EventCurrencies.JJK or 0) - offerB.JJK
	playerAProfile.Data.EventCurrencies.JJK = (playerAProfile.Data.EventCurrencies.JJK or 0) + offerB.JJK

	evaluateTitleUnlocks(playerAProfile.Data)
	evaluateTitleUnlocks(playerBProfile.Data)
	markProfileDirty(playerAProfile)
	markProfileDirty(playerBProfile)
	updateLeaderboardStores(playerAProfile)
	updateLeaderboardStores(playerBProfile)
	return true, nil
end
end

local function canRoll(player)
	local now = os.clock()
	local lastRollAt = playerRuntime.LastRollAtByUserId[player.UserId]

	if lastRollAt and now - lastRollAt < config.RollCooldown then
		local waitTime = math.max(config.RollCooldown - (now - lastRollAt), 0)
		return false, waitTime
	end

	playerRuntime.LastRollAtByUserId[player.UserId] = now
	return true, 0
end

local function rollCharacterFromPool(pool, totalWeight)
	local marker = math.random() * totalWeight
	local cursor = 0

	for _, entry in ipairs(pool) do
		cursor += entry.Chance
		if marker <= cursor then
			local hasQuote = entry.Quote and entry.Quote ~= ""
			local isRare = entry.ChancePercent <= config.RareChanceThreshold
			local showQuote = entry.ShowQuoteOnRoll
			if showQuote == nil then
				showQuote = isRare and hasQuote
			end

			return {
				DisplayName = entry.DisplayName,
				ModelName = entry.ModelName,
				Rarity = entry.Rarity,
				Chance = entry.Chance,
				ChancePercent = entry.ChancePercent,
				Quote = entry.Quote or "",
				ShowQuote = showQuote and hasQuote,
				IsRare = isRare,
				SourceEventId = entry.SourceEventId,
				SourceEventName = entry.SourceEventName,
			}
		end
	end

	return nil
end

addOwnedCharacter = function(profileContainer, modelName)
	local previousCount = profileContainer.Data.CountsByModelName[modelName] or 0
	profileContainer.Data.CountsByModelName[modelName] = previousCount + 1
	bumpAdminAnalyticsCharacter(modelName, 1)
	local characterInfo = getCharacterInfo(modelName)
	local counters = profileContainer.Data.QuestCounters or {}
	profileContainer.Data.QuestCounters = counters
	if characterInfo then
		if characterInfo.Rarity == "Legend" then
			counters.LegendaryObtained = (tonumber(counters.LegendaryObtained) or 0) + 1
		elseif characterInfo.Rarity == "Mythic" then
			counters.MythicObtained = (tonumber(counters.MythicObtained) or 0) + 1
		elseif characterInfo.Rarity == "SP" then
			counters.SPObtained = (tonumber(counters.SPObtained) or 0) + 1
		end
	end
	return previousCount
end

do
grantConfiguredReward = function(profileContainer, reward)
	if not reward or not profileContainer then
		return nil
	end

	if reward.Type == "Currency" then
		local grantedAmount = grantCurrencyAmount(profileContainer.Data, reward.Currency, reward.Amount or 0, false)
		if reward.Currency == "Shards" then
			return ("%s %d"):format("\u{304B}\u{3051}\u{3089}", grantedAmount)
		end
		return ("%s %d"):format((reward.Currency or "Currency"), grantedAmount)
	end

	if reward.Type == "Item" then
		local amount = math.max(math.floor(tonumber(reward.Amount) or 1), 1)
		profileContainer.Data.Items[reward.ItemId] = (profileContainer.Data.Items[reward.ItemId] or 0) + amount
		local itemDefinition = titleConfig.GetItemDefinition(reward.ItemId)
		local displayName = itemDefinition and itemDefinition.DisplayName or reward.ItemId
		return ("%s x%d"):format(displayName, amount)
	end

	if reward.Type == "Character" then
		local characterInfo = getCharacterInfo(reward.ModelName)
		local previousCount = addOwnedCharacter(profileContainer, reward.ModelName)
		local displayName = characterInfo and characterInfo.DisplayName or reward.ModelName
		if previousCount > 0 and characterInfo then
			local shardReward = config.GetDuplicateShardReward(characterInfo.Rarity)
			if shardReward > 0 then
				grantCurrencyAmount(profileContainer.Data, "Shards", shardReward, true)
				return ("%s + \u{91CD}\u{8907}\u{304B}\u{3051}\u{3089}%d"):format(displayName, shardReward)
			end
		end
		return displayName
	end

	if reward.Type == "PremiumOwnership" and reward.EntitlementKey then
		profileContainer.Data.PremiumOwnership = profileContainer.Data.PremiumOwnership or {}
		profileContainer.Data.GiftedPremiumOwnership = profileContainer.Data.GiftedPremiumOwnership or {}
		profileContainer.Data.GiftedPremiumOwnership[reward.EntitlementKey] = true
		profileContainer.Data.PremiumOwnership[reward.EntitlementKey] = true
		if reward.EntitlementKey == "AutoRoll" then
			return "\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}"
		end
		if reward.EntitlementKey == "QuickRoll" then
			return "\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}"
		end
		if reward.EntitlementKey == "DoubleCurrency" then
			return "\u{4E8C}\u{500D}\u{901A}\u{8CA8}"
		end
		return reward.EntitlementKey
	end

	return nil
end

createPremiumGiftEntry = function(fromUserId, fromUserName, premiumItem)
	local rewards = {}
	if premiumItem then
		if type(premiumItem.Rewards) == "table" and #premiumItem.Rewards > 0 then
			rewards = deepCopy(premiumItem.Rewards)
		elseif premiumItem.EntitlementKey then
			rewards = {
				{
					Type = "PremiumOwnership",
					EntitlementKey = premiumItem.EntitlementKey,
				},
			}
		end
	end
	local rewardNames = {}
	for _, reward in ipairs(rewards) do
		local rewardName = nil
		if reward.Type == "Currency" then
			local amount = math.max(math.floor(tonumber(reward.Amount) or 0), 0)
			if reward.Currency == "Shards" then
				rewardName = ("\u{304B}\u{3051}\u{3089} %d"):format(amount)
			else
				rewardName = ("%s %d"):format(reward.Currency or "Currency", amount)
			end
		elseif reward.Type == "Item" then
			local amount = math.max(math.floor(tonumber(reward.Amount) or 1), 1)
			local itemDefinition = titleConfig.GetItemDefinition(reward.ItemId)
			local displayName = itemDefinition and itemDefinition.DisplayName or reward.ItemId
			rewardName = ("%s x%d"):format(displayName, amount)
		elseif reward.Type == "Character" then
			local characterInfo = getCharacterInfo(reward.ModelName)
			rewardName = characterInfo and characterInfo.DisplayName or reward.ModelName
		elseif reward.Type == "PremiumOwnership" then
			if reward.EntitlementKey == "AutoRoll" then
				rewardName = "\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}"
			elseif reward.EntitlementKey == "QuickRoll" then
				rewardName = "\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}"
			elseif reward.EntitlementKey == "DoubleCurrency" then
				rewardName = "\u{4E8C}\u{500D}\u{901A}\u{8CA8}"
			else
				rewardName = reward.EntitlementKey
			end
		end
		if rewardName and rewardName ~= "" then
			rewardNames[#rewardNames + 1] = rewardName
		end
	end

	return {
		Id = ("%d_%d_%s"):format(fromUserId, os.time(), premiumItem.Id or "Gift"),
		FromUserId = fromUserId,
		FromUserName = fromUserName,
		SentAt = os.time(),
		ItemId = premiumItem.Id,
		ItemDisplayName = premiumItem.DisplayName or premiumItem.Id,
		StoredItemId = getPremiumGiftInventoryItemId(premiumItem.Id),
		RewardNames = rewardNames,
		Rewards = rewards,
	}
end

buildGiftInboxPayload = function(profileData)
	local entries = {}
	for _, giftEntry in ipairs(profileData.GiftInbox or {}) do
		entries[#entries + 1] = {
			Id = giftEntry.Id,
			FromUserId = giftEntry.FromUserId,
			FromUserName = giftEntry.FromUserName or getPartnerName(giftEntry.FromUserId or 0),
			SentAt = tonumber(giftEntry.SentAt) or 0,
			ItemDisplayName = giftEntry.ItemDisplayName or giftEntry.ItemId or "\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}",
			RewardNames = deepCopy(giftEntry.RewardNames or {}),
		}
	end

	table.sort(entries, function(left, right)
		return (left.SentAt or 0) > (right.SentAt or 0)
	end)

	return {
		Count = #entries,
		Entries = entries,
	}
end

findShopById = function(shopId)
	if shopConfig.GetMainShop().Id == shopId then
		return shopConfig.GetMainShop()
	end

	for _, shop in ipairs(shopConfig.GetEventShops()) do
		if shop.Id == shopId then
			return shop
		end
	end

	if shopConfig.GetPremiumShop and shopConfig.GetPremiumShop().Id == shopId then
		return shopConfig.GetPremiumShop()
	end

	return nil
end

resolveUserIdFromQuery = function(query)
	if type(query) ~= "string" then
		return nil, nil, "\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}\u{540D}\u{307E}\u{305F}\u{306F}UserId\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}"
	end

	local trimmed = string.gsub(query, "^%s+", "")
	trimmed = string.gsub(trimmed, "%s+$", "")
	if trimmed == "" then
		return nil, nil, "\u{9001}\u{4FE1}\u{5148}\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}"
	end

	local numericUserId = tonumber(trimmed)
	if numericUserId then
		local success, userName = pcall(function()
			return Players:GetNameFromUserIdAsync(numericUserId)
		end)
		if not success then
			return nil, nil, "\u{6307}\u{5B9A}\u{3055}\u{308C}\u{305F}UserId\u{304C}\u{898B}\u{3064}\u{304B}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}"
		end
		return numericUserId, userName, nil
	end

	local success, userIdOrError = pcall(function()
		return Players:GetUserIdFromNameAsync(trimmed)
	end)
	if not success then
		return nil, nil, "\u{6307}\u{5B9A}\u{3055}\u{308C}\u{305F}\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}\u{304C}\u{898B}\u{3064}\u{304B}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}"
	end

	return userIdOrError, trimmed, nil
end

deliverGiftEntryToUserId = function(targetUserId, giftEntry)
	local onlineProfile = getProfileContainerByUserId(targetUserId)
	if onlineProfile then
		onlineProfile.Data.GiftInbox = type(onlineProfile.Data.GiftInbox) == "table" and onlineProfile.Data.GiftInbox or {}
		onlineProfile.Data.GiftInbox[#onlineProfile.Data.GiftInbox + 1] = deepCopy(giftEntry)
		markProfileDirty(onlineProfile)
		fireStateUpdateByUserId(targetUserId)
		local targetPlayer = Players:GetPlayerByUserId(targetUserId)
		if targetPlayer then
			sendSystemMessageToPlayers(
				{ targetPlayer },
				"\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{5C4A}\u{3044}\u{305F}",
				("%s \u{304B}\u{3089} %s"):format(giftEntry.FromUserName or ("User " .. tostring(giftEntry.FromUserId or 0)), giftEntry.ItemDisplayName or "\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}"),
				Color3.fromRGB(168, 85, 247)
			)
		end
		return true, nil
	end

	local success, err = pcall(function()
		profileStore:UpdateAsync(getDataStoreKey(targetUserId), function(loadedData)
			local data = reconcileProfileData(loadedData)
			data.GiftInbox = type(data.GiftInbox) == "table" and data.GiftInbox or {}
			data.GiftInbox[#data.GiftInbox + 1] = deepCopy(giftEntry)
			return data
		end)
	end)
	if not success then
		return false, err
	end
	return true, nil
end

claimGiftEntries = function(profileContainer, targetGiftId)
	local claimedNames = {}
	local remainingGifts = {}
	local claimedCount = 0

	for _, giftEntry in ipairs(profileContainer.Data.GiftInbox or {}) do
		local shouldClaim = targetGiftId == nil or giftEntry.Id == targetGiftId
		if shouldClaim then
			local storedItemId = type(giftEntry.StoredItemId) == "string" and giftEntry.StoredItemId or getPremiumGiftInventoryItemId(giftEntry.ItemId)
			if storedItemId and storedItemId ~= "" then
				profileContainer.Data.Items[storedItemId] = (profileContainer.Data.Items[storedItemId] or 0) + 1
				local itemDefinition = titleConfig.GetItemDefinition(storedItemId)
				claimedNames[#claimedNames + 1] = itemDefinition and itemDefinition.DisplayName or storedItemId
			else
				for _, reward in ipairs(giftEntry.Rewards or {}) do
					local rewardName = grantConfiguredReward(profileContainer, reward)
					if rewardName and rewardName ~= "" then
						claimedNames[#claimedNames + 1] = rewardName
					end
				end
			end
			claimedCount += 1
		else
			remainingGifts[#remainingGifts + 1] = giftEntry
		end
	end

	profileContainer.Data.GiftInbox = remainingGifts
	return claimedCount, claimedNames
end

getCurrencyAmount = function(profileContainer, currencyName)
	if currencyName == "Shards" then
		return profileContainer.Data.Shards
	end
	return profileContainer.Data.EventCurrencies[currencyName] or 0
end

spendCurrency = function(profileContainer, currencyName, amount)
	if currencyName == "Shards" then
		profileContainer.Data.Shards -= amount
	else
		profileContainer.Data.EventCurrencies[currencyName] = (profileContainer.Data.EventCurrencies[currencyName] or 0) - amount
	end
end

grantShopReward = function(profileContainer, itemDefinition)
	if itemDefinition.ProductType == "Item" then
		profileContainer.Data.Items[itemDefinition.RewardItemId] = (profileContainer.Data.Items[itemDefinition.RewardItemId] or 0) + (itemDefinition.RewardAmount or 1)
		if string.find(itemDefinition.RewardItemId or "", "LuckPotion", 1, true) then
			profileContainer.Data.QuestCounters.LuckPotionPurchases = (profileContainer.Data.QuestCounters.LuckPotionPurchases or 0) + 1
		end
		profileContainer.Data.QuestCounters.ShopPurchases = (profileContainer.Data.QuestCounters.ShopPurchases or 0) + 1
		return true, nil
	end

	if itemDefinition.ProductType == "Character" then
		if (profileContainer.Data.CountsByModelName[itemDefinition.RewardModelName] or 0) > 0 then
			return false, "You already own this character."
		end

		addOwnedCharacter(profileContainer, itemDefinition.RewardModelName)
		profileContainer.Data.QuestCounters.ShopPurchases = (profileContainer.Data.QuestCounters.ShopPurchases or 0) + 1
		return true, nil
	end

	if itemDefinition.ProductType == "Title" then
		if profileContainer.Data.OwnedTitleIds[itemDefinition.RewardTitleId] then
			return false, "You already own this title."
		end
		profileContainer.Data.OwnedTitleIds[itemDefinition.RewardTitleId] = true
		profileContainer.Data.QuestCounters.ShopPurchases = (profileContainer.Data.QuestCounters.ShopPurchases or 0) + 1
		return true, nil
	end

	return false, "Unsupported reward."
end
end

adminRuntime.GetPlayerByToken = function(token, caller)
	if not token or token == "" then
		return nil
	end

	if token == "me" and caller then
		return caller
	end

	local numericUserId = tonumber(token)
	if numericUserId then
		return Players:GetPlayerByUserId(numericUserId)
	end

	local loweredToken = string.lower(token)
	for _, player in ipairs(Players:GetPlayers()) do
		if string.find(string.lower(player.Name), loweredToken, 1, true) then
			return player
		end
	end

	return nil
end

do
	adminRuntime.EnsureAnalyticsLoaded = function()
		if adminRuntime.Analytics.Loaded then
			return
		end
		adminRuntime.Analytics.Loaded = true
		local success, storedValue = pcall(function()
			return adminRuntime.AnalyticsStore:GetAsync("Global")
		end)
		if success and type(storedValue) == "table" then
			adminRuntime.Analytics.DateKey = storedValue.DateKey or adminRuntime.Analytics.DateKey
			adminRuntime.Analytics.TotalRolls = tonumber(storedValue.TotalRolls) or 0
			adminRuntime.Analytics.TodayRolls = tonumber(storedValue.TodayRolls) or 0
			adminRuntime.Analytics.CharacterTotals = type(storedValue.CharacterTotals) == "table" and storedValue.CharacterTotals or {}
			adminRuntime.Analytics.CharacterToday = type(storedValue.CharacterToday) == "table" and storedValue.CharacterToday or {}
		end
	end

	adminRuntime.SaveAnalytics = function()
		adminRuntime.EnsureAnalyticsLoaded()
		if not adminRuntime.Analytics.Dirty then
			return
		end
		local payload = {
			DateKey = adminRuntime.Analytics.DateKey,
			TotalRolls = adminRuntime.Analytics.TotalRolls,
			TodayRolls = adminRuntime.Analytics.TodayRolls,
			CharacterTotals = adminRuntime.Analytics.CharacterTotals,
			CharacterToday = adminRuntime.Analytics.CharacterToday,
		}
		local success = pcall(function()
			adminRuntime.AnalyticsStore:UpdateAsync("Global", function()
				return deepCopy(payload)
			end)
		end)
		if success then
			adminRuntime.Analytics.Dirty = false
		end
	end

	adminRuntime.BuildTargetPlayers = function(adminPlayer, payload)
		local scope = tostring(payload.Scope or "Player")
		if scope == "Server" then
			return Players:GetPlayers(), scope
		end
		local query = payload.TargetQuery or payload.TargetUserName or payload.TargetName or tostring(payload.TargetUserId or "")
		local targetPlayer = adminRuntime.GetPlayerByToken(query, adminPlayer)
		if targetPlayer then
			return { targetPlayer }, scope
		end
		return {}, scope
	end

	adminRuntime.PublishAction = function(actionId, payload)
		if not messagingService or type(actionId) ~= "string" or actionId == "" then
			return
		end
		local envelope = {
			ActionId = actionId,
			Payload = deepCopy(type(payload) == "table" and payload or {}),
			SourceJobId = game.JobId,
		}
		pcall(function()
			messagingService:PublishAsync(config.AdminActionTopic, envelope)
		end)
	end

	adminRuntime.ApplyProfileActionData = function(profileData, actionId, payload)
		if type(profileData) ~= "table" then
			return false
		end
		local fakeContainer = { Data = profileData }
		local amountValue = math.max(math.floor(tonumber(payload.Amount) or 0), 0)
		if actionId == "GiveCharacter" then
			local modelName = tostring(payload.ModelName or "")
			if modelName == "" then
				return false
			end
			for _ = 1, math.max(amountValue, 1) do
				addOwnedCharacter(fakeContainer, modelName)
			end
		elseif actionId == "GiveItem" then
			local itemId = tostring(payload.ItemId or "")
			if itemId == "" then
				return false
			end
			profileData.Items[itemId] = (profileData.Items[itemId] or 0) + math.max(amountValue, 1)
		elseif actionId == "GiveCurrency" then
			local currencyName = tostring(payload.Currency or "")
			if currencyName == "" then
				return false
			end
			grantCurrencyAmount(profileData, currencyName, math.max(amountValue, 1), false)
		elseif actionId == "SetForcedRoll" then
			profileData.Admin.ForcedNextRollModelName = tostring(payload.ModelName or "")
		elseif actionId == "SetLuckPercent" then
			profileData.Admin.BonusLuckPercent = math.floor(tonumber(payload.LuckPercent) or 0)
		elseif actionId == "SetSeasonPassLevel" then
			local level = math.clamp(math.floor(tonumber(payload.Level) or 1), 1, seasonPassConfig.MaxLevel)
			profileData.SeasonPass.Exp = seasonPassConfig.GetLevelStartExp(level)
		elseif actionId == "ResetRanking" then
			profileData.TotalRolls = 0
		elseif actionId == "RevealIndexEntry" then
			local modelName = tostring(payload.ModelName or "")
			if modelName ~= "" then
				profileData.Admin.KnownModelNames[modelName] = true
			end
		else
			return false
		end
		evaluateTitleUnlocks(profileData)
		return true
	end

	adminRuntime.ApplyProfileActionForUserId = function(userId, actionId, payload, notifyOtherServers)
		local applied = false
		local onlineProfile = getProfileContainerByUserId(userId)
		if onlineProfile then
			if adminRuntime.ApplyProfileActionData(onlineProfile.Data, actionId, payload) then
				markProfileDirty(onlineProfile)
				updateLeaderboardStores(onlineProfile)
				fireStateUpdateByUserId(userId)
				applied = true
			end
		end
		local success = pcall(function()
			profileStore:UpdateAsync(getDataStoreKey(userId), function(loadedData)
				local reconciled = reconcileProfileData(loadedData)
				adminRuntime.ApplyProfileActionData(reconciled, actionId, payload)
				return reconciled
			end)
		end)
		if notifyOtherServers then
			adminRuntime.PublishAction("TargetProfileAction", {
				TargetUserId = userId,
				ActionId = actionId,
				ActionPayload = deepCopy(type(payload) == "table" and payload or {}),
			})
			adminRuntime.PublishAction("RefreshStateForUser", {
				TargetUserId = userId,
			})
		end
		return success or applied
	end

	adminRuntime.GetCharacterCatalog = function()
		local entries = {}
		for _, entry in ipairs(characterCatalog.Entries) do
			entries[#entries + 1] = {
				ModelName = entry.ModelName,
				DisplayName = entry.DisplayName,
				DisplayNameEn = entry.DisplayNameEn,
				Rarity = entry.Rarity or "Common",
				Attribute = entry.Attribute or config.GetCharacterAttribute(entry.ModelName),
			}
		end
		table.sort(entries, function(left, right)
			local leftOrder = config.GetRarityOrder(left.Rarity)
			local rightOrder = config.GetRarityOrder(right.Rarity)
			if leftOrder ~= rightOrder then
				return leftOrder > rightOrder
			end
			return tostring(left.DisplayName) < tostring(right.DisplayName)
		end)
		return entries
	end

	adminRuntime.RecordBotResult = function(userId, message)
		adminRuntime.Bot.LastResultsByUserId[userId] = {
			Text = tostring(message or ""),
			UpdatedAt = os.time(),
		}
	end

	adminRuntime.StopBotForUserId = function(userId, reason)
		local job = adminRuntime.Bot.JobsByUserId[userId]
		if not job then
			return false
		end
		job.Active = false
		job.Status = "Stopped"
		job.StatusMessage = tostring(reason or "Stopped.")
		adminRuntime.RecordBotResult(userId, job.StatusMessage)
		adminRuntime.Bot.JobsByUserId[userId] = nil
		clearDungeonBattleForUserId(userId)
		local livePlayer = Players:GetPlayerByUserId(userId)
		if livePlayer then
			local activeRaid = getRaidForUserId(userId)
			if activeRaid and activeRaid.LeaderUserId == userId then
				raidRemote.OnServerInvoke(livePlayer, "CancelRaid", {})
			elseif activeRaid then
				raidRemote.OnServerInvoke(livePlayer, "LeaveRaid", {})
			end
		end
		fireStateUpdateByUserId(userId)
		return true
	end

	adminRuntime.CompleteBotRun = function(targetPlayer, job, succeeded, message)
		if succeeded then
			job.SuccessCount = (job.SuccessCount or 0) + 1
		else
			job.FailCount = (job.FailCount or 0) + 1
		end
		job.Remaining = math.max((job.Remaining or 1) - 1, 0)
		job.StatusMessage = tostring(message or "")
		if job.Remaining <= 0 then
			job.Active = false
			job.Status = "Completed"
			job.StatusMessage = ("%s | success %d / failed %d"):format(
				tostring(message or job.Kind or "Bot finished."),
				job.SuccessCount or 0,
				job.FailCount or 0
			)
			adminRuntime.RecordBotResult(targetPlayer.UserId, job.StatusMessage)
			adminRuntime.Bot.JobsByUserId[targetPlayer.UserId] = nil
		end
		fireStateUpdate(targetPlayer)
	end

	adminRuntime.RunBotStep = function(targetPlayer, job)
		if not targetPlayer or targetPlayer.Parent ~= Players then
			return false, true, "Target player is offline."
		end

		if job.Kind == "Roll" then
			playerRuntime.LastRollAtByUserId[targetPlayer.UserId] = -1000000
			local requestedMode = job.RollMode
			if requestedMode == "Normal" then
				requestedMode = nil
			end
			local response = rollRemote.OnServerInvoke(targetPlayer, requestedMode)
			local success = type(response) == "table" and response.Success == true
			local resultName = success and tostring(response.Result and response.Result.DisplayName or response.Result and response.Result.ModelName or "Roll complete") or tostring(response and response.Message or "Roll failed.")
			adminRuntime.CompleteBotRun(targetPlayer, job, success, resultName)
			return success, true, resultName
		end

		if job.Kind == "Dungeon" then
			local battle = getDungeonBattleForUserId(targetPlayer.UserId)
			if battle and battle.Status ~= "InProgress" then
				local message = tostring(battle.Message or battle.Status or "Dungeon finished.")
				adminRuntime.CompleteBotRun(targetPlayer, job, battle.Status == "Victory", message)
				clearDungeonBattleForUserId(targetPlayer.UserId)
				fireStateUpdate(targetPlayer)
				return battle.Status == "Victory", true, message
			end
			if not battle then
				local response = dungeonRemote.OnServerInvoke(targetPlayer, "StartBattle", {
					StageId = job.StageId,
				})
				if type(response) ~= "table" or response.Success ~= true then
					local message = tostring(response and response.Message or "Failed to start dungeon.")
					adminRuntime.CompleteBotRun(targetPlayer, job, false, message)
					return false, true, message
				end
				return true, false, "Dungeon started."
			end

			local actor = findDungeonUnitById(battle, battle.CurrentActorId)
			if actor and actor.Side == "Player" then
				local target = nil
				for _, enemyUnit in ipairs(battle.EnemyTeam or {}) do
					if isDungeonUnitAlive(enemyUnit) then
						target = enemyUnit
						break
					end
				end
				local actionName = (actor.Skill and (actor.SkillCooldownRemaining or 0) <= 0 and math.random() <= 0.45) and "UseSkill" or "NormalAttack"
				dungeonRemote.OnServerInvoke(targetPlayer, actionName, {
					TargetUnitId = target and target.UnitId or nil,
				})
			end
			return true, false, "Dungeon running."
		end

		if job.Kind == "Raid" then
			local raid = getRaidForUserId(targetPlayer.UserId)
			if raid and raid.Battle and raid.Battle.Status ~= "InProgress" then
				local message = tostring(raid.Battle.Message or raid.Battle.Status or "Raid finished.")
				adminRuntime.CompleteBotRun(targetPlayer, job, raid.Battle.Status == "Victory", message)
				raidRemote.OnServerInvoke(targetPlayer, "CancelRaid", {})
				return raid.Battle.Status == "Victory", true, message
			end
			if not raid then
				local createResponse = raidRemote.OnServerInvoke(targetPlayer, "CreateRaid", {
					ModeName = job.RaidModeName,
					RaidDefinitionId = job.RaidDefinitionId,
				})
				if type(createResponse) ~= "table" or createResponse.Success ~= true then
					local message = tostring(createResponse and createResponse.Message or "Failed to create raid.")
					adminRuntime.CompleteBotRun(targetPlayer, job, false, message)
					return false, true, message
				end
				return true, false, "Raid lobby created."
			end
			if not raid.Battle then
				local startResponse = raidRemote.OnServerInvoke(targetPlayer, "StartRaid", {})
				if type(startResponse) ~= "table" or startResponse.Success ~= true then
					local message = tostring(startResponse and startResponse.Message or "Failed to start raid.")
					adminRuntime.CompleteBotRun(targetPlayer, job, false, message)
					return false, true, message
				end
				return true, false, "Raid started."
			end

			local battle = raid.Battle
			local actor = findDungeonUnitById(battle, battle.CurrentActorId)
			if actor and actor.Side == "Player" and tonumber(actor.OwnerUserId) == tonumber(targetPlayer.UserId) then
				local target = nil
				for _, enemyUnit in ipairs(battle.EnemyTeam or {}) do
					if isDungeonUnitAlive(enemyUnit) then
						target = enemyUnit
						break
					end
				end
				local actionName = (actor.Skill and (actor.SkillCooldownRemaining or 0) <= 0 and math.random() <= 0.45) and "UseSkill" or "NormalAttack"
				raidRemote.OnServerInvoke(targetPlayer, actionName, {
					TargetUnitId = target and target.UnitId or nil,
				})
			end
			return true, false, "Raid running."
		end

		return false, true, "Unknown bot kind."
	end

	adminRuntime.StartBotJobForPlayer = function(targetPlayer, payload)
		if not targetPlayer or targetPlayer.Parent ~= Players then
			return false, "Target player is not online."
		end

		adminRuntime.StopBotForUserId(targetPlayer.UserId, "Replaced by a new bot job.")

		local kind = tostring(payload.BotKind or "")
		if kind ~= "Roll" and kind ~= "Dungeon" and kind ~= "Raid" then
			return false, "Unknown bot kind."
		end

		local job = {
			Kind = kind,
			Remaining = math.clamp(math.floor(tonumber(payload.Count) or 1), 1, 10000),
			IntervalSeconds = math.clamp(tonumber(payload.IntervalSeconds) or adminRuntime.Bot.DefaultIntervalSeconds, 0.05, 5),
			RollMode = tostring(payload.RollMode or "Normal"),
			StageId = tostring(payload.StageId or dungeonConfig.GetDefaultStage().Id),
			RaidDefinitionId = tostring(payload.RaidDefinitionId or raidConfig.DefaultRaidId),
			RaidModeName = tostring(payload.RaidModeName or raidConfig.DefaultMode),
			SuccessCount = 0,
			FailCount = 0,
			Status = "Running",
			StatusMessage = "Running...",
			StartedAt = os.time(),
			Active = true,
		}
		adminRuntime.Bot.JobsByUserId[targetPlayer.UserId] = job
		fireStateUpdate(targetPlayer)

		task.spawn(function()
			while adminRuntime.Bot.JobsByUserId[targetPlayer.UserId] == job and job.Active do
				local livePlayer = Players:GetPlayerByUserId(targetPlayer.UserId)
				local _, finished, message = adminRuntime.RunBotStep(livePlayer, job)
				if message and message ~= "" then
					job.StatusMessage = message
				end
				if adminRuntime.Bot.JobsByUserId[targetPlayer.UserId] ~= job or not job.Active then
					break
				end
				if finished and job.Remaining <= 0 then
					break
				end
				task.wait(job.IntervalSeconds)
			end
		end)

		return true, ("%s bot started for %s (%d runs)."):format(kind, targetPlayer.Name, job.Remaining)
	end

	adminRuntime.BuildBotStatusEntries = function()
		local entries = {}
		for _, player in ipairs(Players:GetPlayers()) do
			local job = adminRuntime.Bot.JobsByUserId[player.UserId]
			local lastResult = adminRuntime.Bot.LastResultsByUserId[player.UserId]
			entries[#entries + 1] = {
				UserId = player.UserId,
				UserName = player.Name,
				Status = job and job.Status or "Idle",
				Kind = job and job.Kind or "",
				Remaining = job and job.Remaining or 0,
				SuccessCount = job and job.SuccessCount or 0,
				FailCount = job and job.FailCount or 0,
				Message = job and job.StatusMessage or (lastResult and lastResult.Text or ""),
			}
		end
		return entries
	end

	adminRuntime.BuildPanelState = function()
		adminRuntime.EnsureAnalyticsLoaded()
		local playerEntries = {}
		for _, player in ipairs(Players:GetPlayers()) do
			playerEntries[#playerEntries + 1] = {
				UserId = player.UserId,
				UserName = player.Name,
				DisplayName = player.DisplayName,
			}
		end
		table.sort(playerEntries, function(left, right)
			return tostring(left.UserName) < tostring(right.UserName)
		end)

		local eventEntries = {}
		for _, timedEvent in ipairs(eventConfig.GetTimedEvents()) do
			eventEntries[#eventEntries + 1] = {
				Id = timedEvent.Id,
				DisplayName = timedEvent.DisplayName,
				DisplayNameEn = timedEvent.DisplayNameEn or timedEvent.DisplayName,
			}
		end

		local dungeonStageEntries = {}
		for _, stage in ipairs(dungeonConfig.Stages or {}) do
			dungeonStageEntries[#dungeonStageEntries + 1] = {
				Id = stage.Id,
				DisplayName = stage.DisplayName,
				DisplayNameEn = stage.DisplayNameEn or stage.DisplayName,
			}
		end

		local raidDefinitionEntries = {}
		for _, raidDefinition in ipairs(raidConfig.GetRaidDefinitions()) do
			raidDefinitionEntries[#raidDefinitionEntries + 1] = {
				Id = raidDefinition.Id,
				DisplayName = raidDefinition.DisplayName,
				DisplayNameEn = raidDefinition.DisplayNameEn or raidDefinition.DisplayName,
			}
		end

		local raidModeEntries = {}
		for modeName, modeDefinition in pairs(raidConfig.Modes or {}) do
			raidModeEntries[#raidModeEntries + 1] = {
				Id = modeName,
				DisplayName = modeDefinition.DisplayName or modeName,
				DisplayNameEn = modeDefinition.DisplayNameEn or modeDefinition.DisplayName or modeName,
			}
		end
		table.sort(raidModeEntries, function(left, right)
			return tostring(left.Id) < tostring(right.Id)
		end)

		local analyticsCharacters = {}
		for modelName, totalCount in pairs(adminRuntime.Analytics.CharacterTotals or {}) do
			local info = getCharacterInfo(modelName)
			analyticsCharacters[#analyticsCharacters + 1] = {
				ModelName = modelName,
				DisplayName = info and info.DisplayName or modelName,
				DisplayNameEn = info and info.DisplayNameEn or modelName,
				TodayCount = tonumber((adminRuntime.Analytics.CharacterToday or {})[modelName]) or 0,
				TotalCount = tonumber(totalCount) or 0,
				Rarity = info and info.Rarity or "Common",
			}
		end
		table.sort(analyticsCharacters, function(left, right)
			if left.TotalCount ~= right.TotalCount then
				return left.TotalCount > right.TotalCount
			end
			return tostring(left.DisplayName) < tostring(right.DisplayName)
		end)

		local itemEntries = {}
		for itemId, definition in pairs(titleConfig.ItemDefinitions or {}) do
			itemEntries[#itemEntries + 1] = {
				ItemId = itemId,
				DisplayName = definition.DisplayName or itemId,
				DisplayNameEn = definition.DisplayNameEn or definition.DisplayName or itemId,
				IconImage = definition.IconImage or "",
			}
		end
		table.sort(itemEntries, function(left, right)
			return tostring(left.DisplayName) < tostring(right.DisplayName)
		end)

		local currencyEntries = {
			{
				Currency = "Shards",
				DisplayName = "かけら",
				DisplayNameEn = "Shards",
			},
			{
				Currency = "JJK",
				DisplayName = "JJKコイン",
				DisplayNameEn = "JJK Coins",
			},
			{
				Currency = "PVP",
				DisplayName = "PVPコイン",
				DisplayNameEn = "PVP Coins",
			},
		}

		local cinematicEntries = {
			{
				Id = "DIO",
				DisplayName = "DIO",
				DisplayNameEn = "DIO",
			},
			{
				Id = "Gin",
				DisplayName = "市丸ギン",
				DisplayNameEn = "Gin",
			},
			{
				Id = "IchigoWhite",
				DisplayName = "白一護",
				DisplayNameEn = "White Ichiya",
			},
			{
				Id = "Lelouch",
				DisplayName = "ルルーシュ",
				DisplayNameEn = "Lelouch",
			},
		}

		return {
			Players = playerEntries,
			Characters = adminRuntime.GetCharacterCatalog(),
			Items = itemEntries,
			Currencies = currencyEntries,
			Events = eventEntries,
			DungeonStages = dungeonStageEntries,
			RaidDefinitions = raidDefinitionEntries,
			RaidModes = raidModeEntries,
			Cinematics = cinematicEntries,
			BotJobs = adminRuntime.BuildBotStatusEntries(),
			Analytics = {
				TotalRolls = tonumber(adminRuntime.Analytics.TotalRolls) or 0,
				TodayRolls = tonumber(adminRuntime.Analytics.TodayRolls) or 0,
				CharacterEntries = analyticsCharacters,
			},
			Actions = {
				"GiveCharacter",
				"GiveItem",
				"GiveCurrency",
				"SetForcedRoll",
				"SetLuckPercent",
				"StartBotRoll",
				"StartBotDungeon",
				"StartBotRaid",
				"StopBotJob",
				"PreviewCinematic",
				"StartEvent",
				"SendMessage",
				"SetSeasonPassLevel",
				"ResetRanking",
				"RevealIndexEntry",
				"KickPlayer",
				"BanPlayer",
			},
		}
	end

	adminRuntime.Execute = function(adminPlayer, payload)
		local actionId = tostring(payload.ActionId or "")
		local targets, scope = adminRuntime.BuildTargetPlayers(adminPlayer, payload)
		local amount = math.max(math.floor(tonumber(payload.Amount) or 0), 0)
		local query = payload.TargetQuery or payload.TargetUserName or payload.TargetName or tostring(payload.TargetUserId or "")
		local resolvedUserId = nil
		if scope == "Player" and #targets == 0 then
			resolvedUserId = select(1, resolveUserIdFromQuery(tostring(query)))
		end

		if actionId == "PreviewCinematic" then
			local previewPayload = buildRareCinematicPreviewPayload(payload.CinematicId)
			if not previewPayload then
				return { Success = false, Message = "Unknown cinematic id." }
			end
			if scope == "Global" then
				for _, player in ipairs(Players:GetPlayers()) do
					systemMessageRemote:FireClient(player, previewPayload)
				end
				adminRuntime.PublishAction("PreviewCinematic", {
					Scope = "Global",
					CinematicId = payload.CinematicId,
				})
				return { Success = true, Message = "Previewed cinematic globally." }
			elseif scope == "Server" then
				for _, player in ipairs(Players:GetPlayers()) do
					systemMessageRemote:FireClient(player, previewPayload)
				end
				return { Success = true, Message = "Previewed cinematic for the server." }
			end
			for _, player in ipairs(targets) do
				systemMessageRemote:FireClient(player, previewPayload)
			end
			if #targets > 0 then
				return { Success = true, Message = "Previewed cinematic." }
			end
			if resolvedUserId then
				adminRuntime.PublishAction("PreviewCinematic", {
					Scope = "Player",
					TargetUserId = resolvedUserId,
					CinematicId = payload.CinematicId,
				})
				return { Success = true, Message = "Previewed cinematic for the target player if they are online." }
			end
			return { Success = false, Message = "Target not found." }
		end

		if actionId == "StartEvent" then
			local timedEvent = getTimedEventDefinitionById(payload.EventId)
			if not timedEvent then
				return { Success = false, Message = "Unknown event id." }
			end
			local duration = math.max(math.floor(tonumber(payload.DurationSeconds) or timedEvent.Duration or 0), 1)
			local function applyForcedEvent()
				timedEventRuntime.ForcedState = {
					Id = timedEvent.Id,
					DisplayName = timedEvent.DisplayName,
					Description = timedEvent.Description,
					EndsAt = os.clock() + duration,
				}
				fireStateUpdateForAllPlayers()
			end
			if scope == "Global" then
				applyForcedEvent()
				adminRuntime.PublishAction("StartEvent", {
					Scope = "Global",
					EventId = timedEvent.Id,
					DurationSeconds = duration,
				})
				return { Success = true, Message = ("Started %s globally for %d seconds."):format(timedEvent.DisplayName, duration) }
			elseif scope == "Server" then
				applyForcedEvent()
				return { Success = true, Message = ("Started %s for this server for %d seconds."):format(timedEvent.DisplayName, duration) }
			elseif #targets > 0 then
				applyForcedEvent()
				return { Success = true, Message = ("Started %s on the target player's server."):format(timedEvent.DisplayName) }
			elseif resolvedUserId then
				adminRuntime.PublishAction("StartEvent", {
					TargetUserId = resolvedUserId,
					EventId = timedEvent.Id,
					DurationSeconds = duration,
				})
				return { Success = true, Message = ("Started %s on the target player's server if they are online."):format(timedEvent.DisplayName) }
			end
			return { Success = false, Message = "Target not found." }
		end

		if actionId == "SendMessage" then
			local title = tostring(payload.Title or "Admin")
			local body = tostring(payload.Body or "")
			if body == "" then
				return { Success = false, Message = "Message body is empty." }
			end
			if scope == "Global" then
				publishGlobalSystemMessage(title, body, Color3.fromRGB(250, 204, 21))
				return { Success = true, Message = "Global announcement sent." }
			elseif scope == "Server" then
				sendSystemMessageToPlayers(Players:GetPlayers(), title, body, Color3.fromRGB(103, 232, 249))
				return { Success = true, Message = "Server announcement sent." }
			end
			if #targets > 0 then
				sendSystemMessageToPlayers(targets, title, body, Color3.fromRGB(250, 204, 21))
				return { Success = true, Message = "Player message sent." }
			end
			if resolvedUserId then
				adminRuntime.PublishAction("SendMessage", {
					Scope = "Player",
					TargetUserId = resolvedUserId,
					Title = title,
					Body = body,
				})
				return { Success = true, Message = "Player message sent if the target is online." }
			end
			return { Success = false, Message = "Target not found." }
		end

		if actionId == "KickPlayer" then
			if #targets > 0 then
				for _, targetPlayer in ipairs(targets) do
					targetPlayer:Kick(tostring(payload.Reason or "Removed by admin."))
				end
				return { Success = true, Message = "Player kicked." }
			end
			if resolvedUserId then
				adminRuntime.PublishAction("KickPlayer", {
					TargetUserId = resolvedUserId,
					Reason = tostring(payload.Reason or "Removed by admin."),
				})
				return { Success = true, Message = "Kick sent to the target player if they are online." }
			end
			return { Success = false, Message = "Target player not found." }
		end

		if actionId == "BanPlayer" then
			local reason = tostring(payload.Reason or "Banned by admin.")
			local banTargets = {}
			for _, targetPlayer in ipairs(targets) do
				banTargets[#banTargets + 1] = targetPlayer.UserId
			end
			if resolvedUserId then
				banTargets[#banTargets + 1] = resolvedUserId
			end
			if #banTargets == 0 then
				return { Success = false, Message = "Target player not found." }
			end
			for _, targetUserId in ipairs(banTargets) do
				pcall(function()
					adminRuntime.BanStore:SetAsync(tostring(targetUserId), {
						Reason = reason,
						BannedAt = os.time(),
						By = adminPlayer.Name,
					})
				end)
				local onlinePlayer = Players:GetPlayerByUserId(targetUserId)
				if onlinePlayer then
					onlinePlayer:Kick(reason)
				else
					adminRuntime.PublishAction("KickPlayer", {
						TargetUserId = targetUserId,
						Reason = reason,
					})
				end
			end
			return { Success = true, Message = "Player banned." }
		end

		if actionId == "StartBotRoll" or actionId == "StartBotDungeon" or actionId == "StartBotRaid" or actionId == "StopBotJob" then
			local botKind = actionId == "StartBotRoll" and "Roll" or (actionId == "StartBotDungeon" and "Dungeon" or "Raid")
			local commandName = actionId == "StopBotJob" and "Stop" or "Start"
			local botPayload = {
				Command = commandName,
				Scope = scope,
				TargetUserId = resolvedUserId,
				Count = math.clamp(math.floor(tonumber(payload.Count) or 1), 1, 10000),
				IntervalSeconds = tonumber(payload.IntervalSeconds) or adminRuntime.Bot.DefaultIntervalSeconds,
				BotKind = botKind,
				RollMode = tostring(payload.RollMode or "Normal"),
				StageId = tostring(payload.StageId or dungeonConfig.GetDefaultStage().Id),
				RaidDefinitionId = tostring(payload.RaidDefinitionId or raidConfig.DefaultRaidId),
				RaidModeName = tostring(payload.RaidModeName or raidConfig.DefaultMode),
				Reason = tostring(payload.Reason or "Stopped by admin."),
			}

			if scope == "Global" then
				for _, targetPlayer in ipairs(Players:GetPlayers()) do
					if commandName == "Stop" then
						adminRuntime.StopBotForUserId(targetPlayer.UserId, botPayload.Reason)
					else
						adminRuntime.StartBotJobForPlayer(targetPlayer, botPayload)
					end
				end
				adminRuntime.PublishAction("BotControl", botPayload)
				return {
					Success = true,
					Message = commandName == "Stop" and "Stopped bot jobs globally." or ("%s bot started globally."):format(botKind),
				}
			end

			if scope == "Server" then
				for _, targetPlayer in ipairs(Players:GetPlayers()) do
					if commandName == "Stop" then
						adminRuntime.StopBotForUserId(targetPlayer.UserId, botPayload.Reason)
					else
						adminRuntime.StartBotJobForPlayer(targetPlayer, botPayload)
					end
				end
				return {
					Success = true,
					Message = commandName == "Stop" and "Stopped bot jobs for this server." or ("%s bot started for this server."):format(botKind),
				}
			end

			if #targets > 0 then
				local startedCount = 0
				for _, targetPlayer in ipairs(targets) do
					if commandName == "Stop" then
						if adminRuntime.StopBotForUserId(targetPlayer.UserId, botPayload.Reason) then
							startedCount += 1
						end
					else
						local started = select(1, adminRuntime.StartBotJobForPlayer(targetPlayer, botPayload))
						if started then
							startedCount += 1
						end
					end
				end
				return {
					Success = startedCount > 0,
					Message = startedCount > 0 and (commandName == "Stop" and "Stopped bot job." or ("%s bot started."):format(botKind)) or "Target player not found.",
				}
			end

			if resolvedUserId then
				botPayload.TargetUserId = resolvedUserId
				adminRuntime.PublishAction("BotControl", botPayload)
				return {
					Success = true,
					Message = commandName == "Stop" and "Stop request sent to the target player if they are online." or ("%s bot request sent to the target player if they are online."):format(botKind),
				}
			end

			return { Success = false, Message = "Target player not found." }
		end

		if actionId == "GiveCharacter"
			or actionId == "GiveItem"
			or actionId == "GiveCurrency"
			or actionId == "SetForcedRoll"
			or actionId == "SetLuckPercent"
			or actionId == "SetSeasonPassLevel"
			or actionId == "ResetRanking"
			or actionId == "RevealIndexEntry" then
			if scope == "Global" then
				for _, player in ipairs(Players:GetPlayers()) do
					local profileContainer = getProfileContainer(player)
					if profileContainer and adminRuntime.ApplyProfileActionData(profileContainer.Data, actionId, payload) then
						markProfileDirty(profileContainer)
						updateLeaderboardStores(profileContainer)
						fireStateUpdate(player)
					end
				end
				adminRuntime.PublishAction("GlobalProfileAction", {
					ActionId = actionId,
					ActionPayload = deepCopy(type(payload) == "table" and payload or {}),
				})
				return { Success = true, Message = "Admin action completed globally for online players." }
			end
			if scope == "Server" then
				for _, player in ipairs(Players:GetPlayers()) do
					local profileContainer = getProfileContainer(player)
					if profileContainer and adminRuntime.ApplyProfileActionData(profileContainer.Data, actionId, payload) then
						markProfileDirty(profileContainer)
						updateLeaderboardStores(profileContainer)
						fireStateUpdate(player)
					end
				end
				return { Success = true, Message = "Admin action completed for this server." }
			end
			if #targets > 0 then
				for _, targetPlayer in ipairs(targets) do
					adminRuntime.ApplyProfileActionForUserId(targetPlayer.UserId, actionId, payload, false)
				end
				return { Success = true, Message = "Admin action completed." }
			end
			if resolvedUserId then
				local applied = adminRuntime.ApplyProfileActionForUserId(resolvedUserId, actionId, payload, true)
				return { Success = applied, Message = applied and "Admin action queued/applied for the target player." or "Failed to apply admin action." }
			end
			return { Success = false, Message = "Target player not found." }
		end

		if #targets == 0 then
			return { Success = false, Message = "Target player not found." }
		end
		return { Success = true, Message = "Admin action completed." }
	end

	adminRuntime.Remote.OnServerInvoke = function(player, actionName, payload)
		if not config.IsAdminUserId(player.UserId) then
			return {
				Success = false,
				Message = "You are not an admin.",
			}
		end
		if actionName == "GetState" then
			return {
				Success = true,
				PanelState = adminRuntime.BuildPanelState(),
			}
		end
		if actionName == "Execute" then
			local result = adminRuntime.Execute(player, type(payload) == "table" and payload or {})
			result.PanelState = adminRuntime.BuildPanelState()
			return result
		end
		return {
			Success = false,
			Message = "Unknown admin action.",
		}
	end
end

adminRuntime.HandleCommand = function(adminPlayer, message)
	if not config.IsAdminUserId(adminPlayer.UserId) then
		return
	end

	if string.sub(message, 1, 6) ~= "!anime" then
		return
	end

	local args = string.split(message, " ")
	local subCommand = string.lower(args[2] or "")

	local function reply(text)
		sendSystemMessageToPlayers({ adminPlayer }, "Admin", text, Color3.fromRGB(250, 204, 21))
	end

	if subCommand == "givechar" then
		local targetPlayer = adminRuntime.GetPlayerByToken(args[3], adminPlayer)
		local modelName = args[4]
		local amount = math.max(math.floor(tonumber(args[5]) or 1), 1)

		if not targetPlayer or not modelName then
			reply("Usage: !anime givechar <player> <ModelName> [amount]")
			return
		end

		local profileContainer = getProfileContainer(targetPlayer)
		if not profileContainer then
			reply("Target profile not loaded.")
			return
		end

		profileContainer.Data.CountsByModelName[modelName] = (profileContainer.Data.CountsByModelName[modelName] or 0) + amount
		markProfileDirty(profileContainer)
		fireStateUpdate(targetPlayer)
		reply(("Gave %s x%d to %s"):format(modelName, amount, targetPlayer.Name))
		return
	end

	if subCommand == "givecurrency" then
		local targetPlayer = adminRuntime.GetPlayerByToken(args[3], adminPlayer)
		local currencyName = string.lower(args[4] or "")
		local amount = math.floor(tonumber(args[5]) or 0)

		if not targetPlayer or amount == 0 or (currencyName ~= "shards" and currencyName ~= "jjk") then
			reply("Usage: !anime givecurrency <player> <shards|jjk> <amount>")
			return
		end

		local profileContainer = getProfileContainer(targetPlayer)
		if not profileContainer then
			reply("Target profile not loaded.")
			return
		end

		if currencyName == "shards" then
			profileContainer.Data.Shards += amount
		else
			profileContainer.Data.EventCurrencies.JJK = (profileContainer.Data.EventCurrencies.JJK or 0) + amount
		end

		markProfileDirty(profileContainer)
		fireStateUpdate(targetPlayer)
		reply(("Gave %d %s to %s"):format(amount, currencyName, targetPlayer.Name))
		return
	end

	if subCommand == "giveitem" then
		local targetPlayer = adminRuntime.GetPlayerByToken(args[3], adminPlayer)
		local itemId = args[4]
		local amount = math.max(math.floor(tonumber(args[5]) or 1), 1)

		if not targetPlayer or not itemId then
			reply("Usage: !anime giveitem <player> <LuckPotion30m|LuckPotion1h> [amount]")
			return
		end

		local profileContainer = getProfileContainer(targetPlayer)
		if not profileContainer then
			reply("Target profile not loaded.")
			return
		end

		profileContainer.Data.Items[itemId] = (profileContainer.Data.Items[itemId] or 0) + amount
		markProfileDirty(profileContainer)
		fireStateUpdate(targetPlayer)
		reply(("Gave %s x%d to %s"):format(itemId, amount, targetPlayer.Name))
		return
	end

	if subCommand == "startevent" then
		local eventId = args[3]
		local durationOverride = math.floor(tonumber(args[4]) or 0)
		local timedEvent = getTimedEventDefinitionById(eventId)

		if not timedEvent then
			reply("Usage: !anime startevent <EventId> [durationSeconds]")
			return
		end

		local duration = durationOverride > 0 and durationOverride or timedEvent.Duration
		timedEventRuntime.ForcedState = {
			Id = timedEvent.Id,
			DisplayName = timedEvent.DisplayName,
			Description = timedEvent.Description,
			EndsAt = os.clock() + duration,
		}

		for _, player in ipairs(Players:GetPlayers()) do
			fireStateUpdate(player)
		end

		reply(("Forced %s for %d seconds"):format(timedEvent.DisplayName, duration))
		return
	end

	if subCommand == "stopevent" then
		timedEventRuntime.ForcedState = nil
		for _, player in ipairs(Players:GetPlayers()) do
			fireStateUpdate(player)
		end
		reply("Forced event cleared.")
		return
	end

	if subCommand == "message" then
		local scope = string.lower(args[3] or "")

		if scope == "player" then
			local targetPlayer = adminRuntime.GetPlayerByToken(args[4], adminPlayer)
			local text = table.concat(args, " ", 5)
			if not targetPlayer or text == "" then
				reply("Usage: !anime message player <player> <text>")
				return
			end

			sendSystemMessageToPlayers({ targetPlayer }, "Admin Message", text, Color3.fromRGB(250, 204, 21))
			reply(("Sent message to %s"):format(targetPlayer.Name))
			return
		end

		if scope == "server" then
			local text = table.concat(args, " ", 4)
			if text == "" then
				reply("Usage: !anime message server <text>")
				return
			end

			sendSystemMessageToPlayers(Players:GetPlayers(), "Server Message", text, Color3.fromRGB(103, 232, 249))
			reply("Server message sent.")
			return
		end

		if scope == "game" then
			local text = table.concat(args, " ", 4)
			if text == "" then
				reply("Usage: !anime message game <text>")
				return
			end

			publishGlobalSystemMessage("Global Message", text, Color3.fromRGB(239, 68, 68))
			reply("Global message sent.")
			return
		end

		reply("Usage: !anime message <player|server|game> ...")
		return
	end

	if subCommand == "previewcinematic" or subCommand == "previewroll" then
		local previewPayload = buildRareCinematicPreviewPayload(args[3])
		local targetPlayer = adminRuntime.GetPlayerByToken(args[4], adminPlayer) or adminPlayer
		if not previewPayload then
			reply("Usage: !anime previewcinematic <dio|gin|white|lelouch> [player]")
			return
		end

		systemMessageRemote:FireClient(targetPlayer, previewPayload)
		reply(("Played %s cinematic for %s"):format(previewPayload.ModelName, targetPlayer.Name))
		return
	end

	reply("Commands: givechar, givecurrency, giveitem, startevent, stopevent, message, previewcinematic")
end

rollRemote.OnServerInvoke = function(player, rollMode)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	cleanupExpiredEffects(profileContainer.Data)

	local tutorialState = getTutorialState(profileContainer.Data)
	local forcedTutorialRoll = tutorialState.Active and tutorialState.Step == "ForceRoll"
	local blockedByEquipStep = tutorialState.Active and tutorialState.Step == "EquipProfile"
	if blockedByEquipStep and rollMode ~= "Sukuna" then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{307E}\u{305A}\u{306F}\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3067}\u{300C}\u{30AD}\u{30E3}\u{30D7}\u{30C6}\u{30F3}\u{30FB}\u{30EB}\u{30D5}\u{30A3}\u{300D}\u{3092}\u{88C5}\u{5099}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Equip Captain Lufi in Profile first."),
		}
	end

	local allowed, waitTime = canRoll(player)
	if not allowed then
		return {
			Success = false,
			Message = ("Please wait %.1f seconds before rolling again."):format(waitTime),
		}
	end

	local isTutorialRoll = rollMode == "Tutorial" or forcedTutorialRoll
	local isSukunaRoll = rollMode == "Sukuna"
	local isLelouchRoll = rollMode == "Lelouch"
	if isTutorialRoll and (not tutorialState.Active or tutorialState.Step ~= "ForceRoll") then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{3044}\u{307E}\u{306F}\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{5F15}\u{3051}\u{307E}\u{305B}\u{3093}\u{3002}", "Tutorial roll is not available right now."),
		}
	end
	if isSukunaRoll and not canUseSukunaRoll(profileContainer.Data) then
		return {
			Success = false,
			Message = "Sukuna roll is not ready yet.",
		}
	end
	if isLelouchRoll and not canUseLelouchRoll(profileContainer.Data) then
		return {
			Success = false,
			Message = "Lelouch roll is not ready yet.",
		}
	end

	local timedEventState = getCurrentTimedEventState()
	local result = nil
	if isTutorialRoll then
		local luffyEntry = getCharacterInfo("Luffy")
		if not luffyEntry then
			return {
				Success = false,
				Message = getLocalizedText(profileContainer.Data, "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{5BFE}\u{8C61}\u{30AD}\u{30E3}\u{30E9}\u{304C}\u{8A2D}\u{5B9A}\u{3055}\u{308C}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}", "Tutorial character is not configured."),
			}
		end
		result = {
			DisplayName = luffyEntry.DisplayName,
			ModelName = luffyEntry.ModelName,
			Rarity = luffyEntry.Rarity,
			Chance = 100,
			ChancePercent = 100,
			Quote = luffyEntry.Quote or "",
			ShowQuote = false,
			IsRare = false,
			SourceEventId = nil,
			SourceEventName = "",
		}
	elseif isLelouchRoll then
		local rollEntries = {
			{ ModelName = "IchigoWhite", Weight = 50 },
			{ ModelName = "Nobara", Weight = 25 },
			{ ModelName = "Sukuna", Weight = 15 },
			{ ModelName = "UraharaKisuke", Weight = 10 },
			{ ModelName = "Lelouch", Weight = 5 },
		}
		local pool = {}
		local totalWeight = 0
		for _, entry in ipairs(rollEntries) do
			local characterInfo = getCharacterInfo(entry.ModelName)
			if characterInfo then
				local clone = deepCopy(characterInfo)
				clone.Chance = entry.Weight
				clone.BaseChance = entry.Weight
				totalWeight += entry.Weight
				pool[#pool + 1] = clone
			end
		end
		if #pool == 0 or totalWeight <= 0 then
			return {
				Success = false,
				Message = "Lelouch roll pool is empty.",
			}
		end
		for _, entry in ipairs(pool) do
			entry.ChancePercent = (entry.Chance / totalWeight) * 100
		end
		result = rollCharacterFromPool(pool, totalWeight)
	else
		local forcedModelName = (((profileContainer.Data or {}).Admin or {}).ForcedNextRollModelName) or ""
		if forcedModelName ~= "" then
			local forcedEntry = getCharacterInfo(forcedModelName)
			if forcedEntry then
				result = deepCopy(forcedEntry)
				result.Chance = 100
				result.BaseChance = 100
				result.ChancePercent = 100
			end
			profileContainer.Data.Admin.ForcedNextRollModelName = ""
		end
		if not result then
			local pool, totalWeight = buildRollPool(profileContainer.Data, {
				AllowSpecialOnly = isSukunaRoll,
			})
			if #pool == 0 or totalWeight <= 0 then
				return {
					Success = false,
					Message = getLocalizedText(profileContainer.Data, "\u{6392}\u{51FA}\u{30D7}\u{30FC}\u{30EB}\u{304C}\u{7A7A}\u{3067}\u{3059}\u{3002}", "Character pool is empty."),
				}
			end
			result = rollCharacterFromPool(pool, totalWeight)
		end
	end
	if not result then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{30ED}\u{30FC}\u{30EB}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Roll failed because no valid character could be selected."),
		}
	end

	local previousCount = addOwnedCharacter(profileContainer, result.ModelName)
	local newCount = previousCount + 1

	profileContainer.Data.TotalRolls += 1
	bumpAdminAnalyticsRoll()
	seasonPassApi.GrantExp(profileContainer, seasonPassConfig.BaseXPRewards.Roll)
	local eventCoinReward = grantCurrencyAmount(profileContainer.Data, "JJK", config.JJKRollCoinReward, true)
	if isSukunaRoll then
		profileContainer.Data.SukunaCharge = math.max((profileContainer.Data.SukunaCharge or 0) - config.SukunaChargeRequired, 0)
	elseif isLelouchRoll then
		profileContainer.Data.LelouchRollCharges = math.max((tonumber(profileContainer.Data.LelouchRollCharges) or 0) - 1, 0)
	elseif getEquippedTitle(profileContainer.Data) and getEquippedTitle(profileContainer.Data).EnablesSukunaRoll then
		profileContainer.Data.SukunaCharge = math.min((profileContainer.Data.SukunaCharge or 0) + 1, config.SukunaChargeRequired)
	end

	if tutorialState.Active then
		if tutorialState.Step == "ForceRoll" and result.ModelName == "Luffy" then
			tutorialState.ForcedRollDone = true
			tutorialState.Step = "EquipProfile"
		elseif tutorialState.Step == "RollThree" and not isTutorialRoll then
			tutorialState.NormalRollCount = math.min((tutorialState.NormalRollCount or 0) + 1, 3)
			if tutorialState.NormalRollCount >= 3 then
				completeTutorial(profileContainer.Data)
			end
		end
	end

	local shardReward = 0
	if previousCount > 0 then
		shardReward = config.GetDuplicateShardReward(result.Rarity)
		grantCurrencyAmount(profileContainer.Data, "Shards", shardReward, true)
	end

	local bonusItemReward = nil
	local equippedTitle = getEquippedTitle(profileContainer.Data)
	if equippedTitle and equippedTitle.ProcItemId and math.random() <= (equippedTitle.ProcChance or 0) then
		profileContainer.Data.Items[equippedTitle.ProcItemId] = (profileContainer.Data.Items[equippedTitle.ProcItemId] or 0) + 1
		local itemDef = titleConfig.GetItemDefinition(equippedTitle.ProcItemId)
		bonusItemReward = itemDef and itemDef.DisplayName or equippedTitle.ProcItemId
	end

	if result.ModelName ~= "" and not modelFolder:FindFirstChild(result.ModelName) then
		warn(("Model '%s' was rolled but is missing in ReplicatedStorage/%s."):format(
			result.ModelName,
			config.ModelFolderName
		))
	end

	seasonPassApi.Refresh(profileContainer)
	evaluateTitleUnlocks(profileContainer.Data)
	markProfileDirty(profileContainer)
	updateLeaderboardStores(profileContainer)

	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)

	return {
		Success = true,
		DisplayName = result.DisplayName,
		ModelName = result.ModelName,
		Rarity = result.Rarity,
		Chance = result.Chance,
		ChancePercent = result.ChancePercent,
		Quote = result.Quote,
		ShowQuote = result.ShowQuote,
		IsRare = result.IsRare,
		OwnedCount = newCount,
		WasNew = previousCount == 0,
		ShardReward = shardReward,
		EventCoinReward = eventCoinReward,
		BonusItemReward = bonusItemReward,
		CinematicId = getRareRollCinematicId(result.ModelName),
		SourceEventId = result.SourceEventId,
		SourceEventName = result.SourceEventName,
		RollMode = isTutorialRoll and "Tutorial" or (isSukunaRoll and "Sukuna" or (isLelouchRoll and "Lelouch" or "Normal")),
		EventState = timedEventState,
		State = snapshot,
		Inventory = snapshot.Inventory,
	}
end

inventoryRemote.OnServerInvoke = function(player)
	local snapshot = buildStateSnapshot(player)
	if not snapshot.Success then
		return snapshot
	end

	return {
		Success = true,
		Inventory = snapshot.Inventory,
		Profile = snapshot.Profile,
		EventState = snapshot.EventState,
		TradeState = snapshot.TradeState,
		DungeonState = snapshot.DungeonState,
		RaidState = snapshot.RaidState,
	}
end

stateRemote.OnServerInvoke = function(player)
	return buildStateSnapshot(player)
end

equipRemote.OnServerInvoke = function(player, modelName)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	if type(modelName) ~= "string" or modelName == "" then
		return {
			Success = false,
			Message = "Invalid model name.",
		}
	end

	if (profileContainer.Data.CountsByModelName[modelName] or 0) <= 0 then
		return {
			Success = false,
			Message = "You do not own that character.",
		}
	end

	profileContainer.Data.EquippedModelName = modelName
	profileContainer.Data.QuestCounters.ProfileCharacterSet = 1
	local tutorialState = getTutorialState(profileContainer.Data)
	if tutorialState.Active and tutorialState.Step == "EquipProfile" and modelName == "Luffy" then
		tutorialState.Step = "RollThree"
		tutorialState.NormalRollCount = 0
	end
	markProfileDirty(profileContainer)

	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)

	return {
		Success = true,
		State = snapshot,
	}
end

equipTitleRemote.OnServerInvoke = function(player, titleId)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	if type(titleId) ~= "string" or titleId == "" then
		profileContainer.Data.EquippedTitleId = ""
	else
		if not profileContainer.Data.OwnedTitleIds[titleId] then
			return {
				Success = false,
				Message = "You do not own that title.",
			}
		end
		profileContainer.Data.EquippedTitleId = titleId
	end

	markProfileDirty(profileContainer)
	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)
	return {
		Success = true,
		State = snapshot,
	}
end

useItemRemote.OnServerInvoke = function(player, itemId)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	local itemDefinition = titleConfig.GetItemDefinition(itemId)
	if not itemDefinition then
		return {
			Success = false,
			Message = "Unknown item.",
		}
	end

	local hasDurationUse = tonumber(itemDefinition.DurationSeconds) ~= nil and (tonumber(itemDefinition.DurationSeconds) or 0) > 0
	local hasCustomUse = type(itemDefinition.UseAction) == "string" and itemDefinition.UseAction ~= ""
	if not hasDurationUse and not hasCustomUse then
		return {
			Success = false,
			Message = "This item cannot be used directly.",
		}
	end

	if (profileContainer.Data.Items[itemId] or 0) <= 0 then
		return {
			Success = false,
			Message = "You do not own that item.",
		}
	end

	local quickRollResults = nil
	profileContainer.Data.Items[itemId] -= 1
	if hasDurationUse then
		profileContainer.Data.ActiveEffects.LuckPotionItemId = itemId
		profileContainer.Data.ActiveEffects.LuckExpiresAt = os.time() + itemDefinition.DurationSeconds
		profileContainer.Data.ActiveEffects.LuckPercent = itemDefinition.LuckPercent or 0
	elseif itemDefinition.UseAction == "GrantSpecialRoll" and itemDefinition.RollMode == "Lelouch" then
		profileContainer.Data.LelouchRollCharges = (tonumber(profileContainer.Data.LelouchRollCharges) or 0) + math.max(math.floor(tonumber(itemDefinition.RollCharges) or 1), 1)
	elseif itemDefinition.UseAction == "GrantPremiumOwnership" and itemDefinition.EntitlementKey then
		profileContainer.Data.PremiumOwnership[itemDefinition.EntitlementKey] = true
		profileContainer.Data.GiftedPremiumOwnership[itemDefinition.EntitlementKey] = true
	elseif itemDefinition.UseAction == "QuickMultiRoll" then
		local tutorialState = getTutorialState(profileContainer.Data)
		if tutorialState.Active then
			profileContainer.Data.Items[itemId] += 1
			return {
				Success = false,
				Message = getLocalizedText(profileContainer.Data, "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{4E2D}\u{306F}\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{9023}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{4F7F}\u{3048}\u{307E}\u{305B}\u{3093}\u{3002}", "Quick multi-rolls cannot be used during the tutorial."),
			}
		end

		local pullCount = math.clamp(math.floor(tonumber(itemDefinition.RollCount) or 0), 1, 50)
		quickRollResults = {}
		for _ = 1, pullCount do
			playerRuntime.LastRollAtByUserId[player.UserId] = nil
			local rollResponse = rollRemote.OnServerInvoke(player, nil)
			if not rollResponse or not rollResponse.Success then
				if #quickRollResults == 0 then
					profileContainer.Data.Items[itemId] += 1
					return {
						Success = false,
						Message = rollResponse and rollResponse.Message or getLocalizedText(profileContainer.Data, "\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{9023}\u{30ED}\u{30FC}\u{30EB}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Quick multi-roll failed."),
					}
				end
				break
			end
			quickRollResults[#quickRollResults + 1] = {
				DisplayName = rollResponse.DisplayName,
				ModelName = rollResponse.ModelName,
				Rarity = rollResponse.Rarity,
				WasNew = rollResponse.WasNew == true,
				OwnedCount = tonumber(rollResponse.OwnedCount) or 0,
				ShardReward = tonumber(rollResponse.ShardReward) or 0,
				EventCoinReward = tonumber(rollResponse.EventCoinReward) or 0,
				SourceEventId = rollResponse.SourceEventId,
				SourceEventName = rollResponse.SourceEventName,
			}
		end
		playerRuntime.LastRollAtByUserId[player.UserId] = os.clock()
	elseif itemDefinition.UseAction == "GrantConfiguredRewards" and itemDefinition.RewardBundleId then
		local premiumItem = findPremiumShopItemById(itemDefinition.RewardBundleId)
		if not premiumItem then
			profileContainer.Data.Items[itemId] += 1
			return {
				Success = false,
				Message = "This gift ticket is not configured yet.",
			}
		end
		for _, reward in ipairs(premiumItem.Rewards or {}) do
			grantConfiguredReward(profileContainer, reward)
		end
	else
		profileContainer.Data.Items[itemId] += 1
		return {
			Success = false,
			Message = "This item's effect is not configured yet.",
		}
	end
	markProfileDirty(profileContainer)

	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)
	return {
		Success = true,
		Message = itemDefinition.UseAction == "GrantSpecialRoll"
			and ("%s used. Lelouch Roll is ready."):format(itemDefinition.DisplayName)
			or (itemDefinition.UseAction == "QuickMultiRoll"
				and ("%s used. %d results were generated instantly."):format(itemDefinition.DisplayName, quickRollResults and #quickRollResults or 0)
				or ("%s used."):format(itemDefinition.DisplayName)),
		QuickRollResults = quickRollResults,
		State = snapshot,
	}
end

tutorialRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	payload = type(payload) == "table" and payload or {}
	if actionName == "GetState" then
		local snapshot = buildStateSnapshot(player)
		return {
			Success = true,
			State = snapshot,
			TutorialState = snapshot.TutorialState,
		}
	end

	if actionName == "StartTutorial" then
		resetTutorial(profileContainer.Data, profileContainer.Data.Tutorial.RewardsClaimed)
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = getLocalizedText(profileContainer.Data, "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{3092}\u{958B}\u{59CB}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Tutorial started."),
			State = snapshot,
		}
	end

	if actionName == "SkipTutorial" then
		local grantedRewards = completeTutorial(profileContainer.Data)
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = grantedRewards
				and getLocalizedText(profileContainer.Data, "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{3092}\u{30B9}\u{30AD}\u{30C3}\u{30D7}\u{3057}\u{3001}\u{521D}\u{56DE}\u{5831}\u{916C}\u{3092}\u{53D7}\u{3051}\u{53D6}\u{308A}\u{307E}\u{3057}\u{305F}\u{3002}", "Tutorial skipped and first-clear rewards granted.")
				or getLocalizedText(profileContainer.Data, "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{3092}\u{30B9}\u{30AD}\u{30C3}\u{30D7}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Tutorial skipped."),
			State = snapshot,
		}
	end

	if actionName == "SetLanguage" then
		local requestedLanguage = string.lower(tostring(payload.Language or ""))
		local language = requestedLanguage == "auto"
			and resolveLanguageForPlayer(player, {
				LanguageMode = "Auto",
				Language = profileContainer.Data.Language,
			})
			or localizationConfig.NormalizeLanguage(requestedLanguage)
		profileContainer.Data.LanguageMode = requestedLanguage == "auto" and "Auto" or "Manual"
		profileContainer.Data.Language = language
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = requestedLanguage == "auto"
				and (language == "en" and "Language set to automatic (English)." or "\u{8A00}\u{8A9E}\u{3092}\u{81EA}\u{52D5}\u{8A2D}\u{5B9A}\u{FF08}\u{65E5}\u{672C}\u{8A9E}\u{FF09}\u{306B}\u{5909}\u{66F4}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}")
				or (language == "en" and "Language set to English." or "\u{8A00}\u{8A9E}\u{3092}\u{65E5}\u{672C}\u{8A9E}\u{306B}\u{5909}\u{66F4}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}"),
			State = snapshot,
		}
	end

	return {
		Success = false,
		Message = "\u{4E0D}\u{660E}\u{306A}\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{64CD}\u{4F5C}\u{3067}\u{3059}\u{3002}",
		State = buildStateSnapshot(player),
	}
end

codeRemote.OnServerInvoke = function(player, codeText)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	local normalizedCode = string.upper(tostring(codeText or ""))
	if normalizedCode == "" then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{30B3}\u{30FC}\u{30C9}\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Enter a code."),
		}
	end

	if profileContainer.Data.RedeemedCodes[normalizedCode] then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{305D}\u{306E}\u{30B3}\u{30FC}\u{30C9}\u{306F}\u{65E2}\u{306B}\u{4F7F}\u{7528}\u{6E08}\u{307F}\u{3067}\u{3059}\u{3002}", "That code was already redeemed."),
		}
	end

	local codeDefinition = codeConfig.GetCode(normalizedCode)
	if not codeDefinition then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{7121}\u{52B9}\u{306A}\u{30B3}\u{30FC}\u{30C9}\u{3067}\u{3059}\u{3002}", "Invalid code."),
		}
	end

	local rewardNames = {}
	for _, reward in ipairs(codeDefinition.Rewards or {}) do
		if reward.Type == "Item" then
			profileContainer.Data.Items[reward.ItemId] = (profileContainer.Data.Items[reward.ItemId] or 0) + (reward.Amount or 1)
			local itemDefinition = titleConfig.GetItemDefinition(reward.ItemId)
			rewardNames[#rewardNames + 1] = itemDefinition and itemDefinition.DisplayName or reward.ItemId
		elseif reward.Type == "Character" then
			addOwnedCharacter(profileContainer, reward.ModelName)
			local characterInfo = getCharacterInfo(reward.ModelName)
			rewardNames[#rewardNames + 1] = characterInfo and characterInfo.DisplayName or reward.ModelName
		end
	end

	profileContainer.Data.RedeemedCodes[normalizedCode] = true
	evaluateTitleUnlocks(profileContainer.Data)
	markProfileDirty(profileContainer)
	updateLeaderboardStores(profileContainer)
	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)
	return {
		Success = true,
		Message = getLocalizedText(
			profileContainer.Data,
			"\u{30B3}\u{30FC}\u{30C9}\u{5F15}\u{63DB}\u{6210}\u{529F}: " .. table.concat(rewardNames, ", "),
			"Code redeemed: " .. table.concat(rewardNames, ", ")
		),
		State = snapshot,
	}
end

profileRemote.OnServerInvoke = function(player, query)
	local numericUserId = tonumber(query)
	if (not numericUserId or numericUserId <= 0) and type(query) == "string" and query ~= "" then
		local loweredQuery = string.lower(query)
		for _, onlinePlayer in ipairs(Players:GetPlayers()) do
			if string.lower(onlinePlayer.Name) == loweredQuery or string.lower(onlinePlayer.DisplayName) == loweredQuery then
				numericUserId = onlinePlayer.UserId
				break
			end
		end

		if not numericUserId then
			pcall(function()
				numericUserId = Players:GetUserIdFromNameAsync(query)
			end)
		end
	end

	if not numericUserId or numericUserId <= 0 then
		return {
			Success = false,
			Message = getLocalizedText(getProfileContainer(player) and getProfileContainer(player).Data or { Language = "ja" }, "\u{6709}\u{52B9}\u{306A}UserId\u{307E}\u{305F}\u{306F}\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}\u{540D}\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Enter a valid user ID or name."),
		}
	end

	local onlineProfile = getProfileContainerByUserId(numericUserId)
	if onlineProfile then
		return {
			Success = true,
			Profile = getProfileSummaryFromData(numericUserId, onlineProfile.UserName, onlineProfile.Data),
		}
	end

	local success, loadedData = pcall(function()
		return profileStore:GetAsync(getDataStoreKey(numericUserId))
	end)

	if not success then
		return {
			Success = false,
			Message = getLocalizedText(getProfileContainer(player) and getProfileContainer(player).Data or { Language = "ja" }, "\u{305D}\u{306E}\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{306E}\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Failed to load that profile."),
		}
	end

	local userName = getPartnerName(numericUserId)
	local data = reconcileProfileData(loadedData)
	return {
		Success = true,
		Profile = getProfileSummaryFromData(numericUserId, userName, data),
	}
end

purchaseRemote.OnServerInvoke = function(player, shopId, itemId)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	if shopId == "__SYNC_PREMIUM__" then
		syncPremiumOwnershipForProfile(player.UserId, profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			State = snapshot,
			Message = getLocalizedText(profileContainer.Data, "\u{8AB2}\u{91D1}\u{7279}\u{5178}\u{3092}\u{540C}\u{671F}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Premium ownership synced."),
		}
	end

	local shop = findShopById(shopId)
	if not shop then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{4E0D}\u{660E}\u{306A}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3067}\u{3059}\u{3002}", "Unknown shop."),
		}
	end

	if shop.Id == (shopConfig.GetPremiumShop and shopConfig.GetPremiumShop().Id) then
		return {
			Success = false,
			Message = getLocalizedText(profileContainer.Data, "\u{3053}\u{306E}\u{5546}\u{54C1}\u{306F}Robux\u{8CFC}\u{5165}\u{304B}\u{3089}\u{5225}\u{9014}\u{51E6}\u{7406}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "This item is handled through a Robux purchase prompt."),
			State = buildStateSnapshot(player),
		}
	end

	local chosenItem
	for _, shopItem in ipairs(shop.Items) do
		if shopItem.Id == itemId then
			chosenItem = shopItem
			break
		end
	end

	if not chosenItem then
		return {
			Success = false,
			Message = "Unknown shop item.",
		}
	end

	if getCurrencyAmount(profileContainer, shop.Currency) < chosenItem.Price then
		return {
			Success = false,
			Message = "Not enough currency.",
		}
	end

	local granted, grantMessage = grantShopReward(profileContainer, chosenItem)
	if not granted then
		return {
			Success = false,
			Message = grantMessage,
		}
	end

	spendCurrency(profileContainer, shop.Currency, chosenItem.Price)
	seasonPassApi.Refresh(profileContainer)
	evaluateTitleUnlocks(profileContainer.Data)
	markProfileDirty(profileContainer)
	updateLeaderboardStores(profileContainer)

	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)

	return {
		Success = true,
		State = snapshot,
		Message = ("Purchased %s"):format(chosenItem.DisplayName),
	}
end

giftRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	if actionName == "PreparePremiumGift" then
		local premiumShop = shopConfig.GetPremiumShop and shopConfig.GetPremiumShop() or nil
		if not premiumShop then
			return {
				Success = false,
				Message = "\u{30B2}\u{30FC}\u{30E0}\u{30D1}\u{30B9}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{304C}\u{898B}\u{3064}\u{304B}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}",
			}
		end

		local itemId = type(payload) == "table" and payload.ItemId or nil
		local recipientQuery = type(payload) == "table" and payload.RecipientQuery or nil
		local premiumItem
		for _, shopItem in ipairs(premiumShop.Items) do
			if shopItem.Id == itemId then
				premiumItem = shopItem
				break
			end
		end
		if not premiumItem then
			return {
				Success = false,
				Message = "\u{30AE}\u{30D5}\u{30C8}\u{5BFE}\u{8C61}\u{306E}\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{304C}\u{898B}\u{3064}\u{304B}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}",
			}
		end

		local recipientUserId, recipientName, resolveError = resolveUserIdFromQuery(recipientQuery)
		if not recipientUserId then
			return {
				Success = false,
				Message = resolveError,
			}
		end
		if recipientUserId == player.UserId then
			return {
				Success = false,
				Message = "\u{81EA}\u{5206}\u{81EA}\u{8EAB}\u{306B}\u{30AE}\u{30D5}\u{30C8}\u{306F}\u{9001}\u{308C}\u{307E}\u{305B}\u{3093}\u{3002}",
			}
		end

		local giftProductId = tonumber(premiumItem.GiftProductId) or 0
		if giftProductId <= 0 then
			giftProductId = tonumber(premiumItem.ProductId) or 0
		end
		if giftProductId <= 0 then
			return {
				Success = false,
				Message = "\u{3053}\u{306E}\u{30AE}\u{30D5}\u{30C8}\u{5546}\u{54C1}\u{306E}GiftProductId\u{304C}\u{307E}\u{3060}\u{8A2D}\u{5B9A}\u{3055}\u{308C}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}",
			}
		end

		pendingPremiumGiftByPurchaserUserId[player.UserId] = {
			ItemId = premiumItem.Id,
			RecipientUserId = recipientUserId,
			RecipientName = recipientName or getPartnerName(recipientUserId),
			ReceiptProductId = giftProductId,
			PreparedAt = os.time(),
		}

		return {
			Success = true,
			ProductId = giftProductId,
			RecipientUserId = recipientUserId,
			RecipientName = recipientName or getPartnerName(recipientUserId),
			Message = "\u{30AE}\u{30D5}\u{30C8}\u{8CFC}\u{5165}\u{3092}\u{958B}\u{304D}\u{307E}\u{3059}\u{3002}",
		}
	end

	if actionName == "ClaimGift" or actionName == "ClaimAllGifts" then
		local targetGiftId = actionName == "ClaimGift" and type(payload) == "table" and payload.GiftId or nil
		local claimedCount, claimedNames = claimGiftEntries(profileContainer, targetGiftId)
		if claimedCount <= 0 then
			return {
				Success = false,
				Message = actionName == "ClaimGift"
					and "\u{6307}\u{5B9A}\u{3055}\u{308C}\u{305F}\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{304C}\u{898B}\u{3064}\u{304B}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}"
					or "\u{53D7}\u{3051}\u{53D6}\u{308C}\u{308B}\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{304C}\u{3042}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end

		evaluateTitleUnlocks(profileContainer.Data)
		markProfileDirty(profileContainer)
		updateLeaderboardStores(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)

		return {
			Success = true,
			State = snapshot,
			Message = ("\u{53D7}\u{3051}\u{53D6}\u{308A}\u{5B8C}\u{4E86}\u{FF08}\u{30A4}\u{30F3}\u{30D9}\u{30F3}\u{30C8}\u{30EA}\u{3078}\u{4FDD}\u{7BA1}/\u{4ED8}\u{4E0E}\u{FF09}: %s"):format(table.concat(claimedNames, ", ")),
		}
	end

	return {
		Success = false,
		Message = "\u{672A}\u{5BFE}\u{5FDC}\u{306E}\u{30AE}\u{30D5}\u{30C8}\u{64CD}\u{4F5C}\u{3067}\u{3059}\u{3002}",
	}
end

craftRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	local recipeId = type(payload) == "table" and payload.RecipeId or nil
	local recipe = craftConfig.GetRecipeById(recipeId or "")
	if not recipe then
		return {
			Success = false,
			Message = "\u{4E0D}\u{660E}\u{306A}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{30EC}\u{30B7}\u{30D4}\u{3067}\u{3059}\u{3002}",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "CraftRecipe" then
		if recipe.Quest and getProfileModelCount(profileContainer.Data, recipe.Quest and recipe.Quest.RewardModelName or "") > 0 then
			return {
				Success = false,
				Message = "\u{3059}\u{3067}\u{306B}\u{5831}\u{916C}\u{30AD}\u{30E3}\u{30E9}\u{3092}\u{6240}\u{6301}\u{3057}\u{3066}\u{3044}\u{307E}\u{3059}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end
		if recipe.ResultItemId and recipe.ResultItemId ~= "" and (profileContainer.Data.Items[recipe.ResultItemId] or 0) > 0 then
			return {
				Success = false,
				Message = "\u{3059}\u{3067}\u{306B}\u{5D29}\u{7389}\u{3092}\u{6240}\u{6301}\u{3057}\u{3066}\u{3044}\u{307E}\u{3059}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end

		for _, requirement in ipairs(recipe.RequiredCharacters or {}) do
			if getProfileModelCount(profileContainer.Data, requirement.ModelName) < (requirement.Count or 0) then
				return {
					Success = false,
					Message = "\u{7D20}\u{6750}\u{304C}\u{8DB3}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}",
					State = buildStateSnapshot(player),
				}
			end
		end
		for _, requirement in ipairs(recipe.RequiredItems or {}) do
			if (profileContainer.Data.Items[requirement.ItemId] or 0) < (requirement.Count or 0) then
				return {
					Success = false,
					Message = "\u{7D20}\u{6750}\u{304C}\u{8DB3}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}",
					State = buildStateSnapshot(player),
				}
			end
		end

		for _, requirement in ipairs(recipe.RequiredCharacters or {}) do
			profileContainer.Data.CountsByModelName[requirement.ModelName] -= requirement.Count or 0
		end
		for _, requirement in ipairs(recipe.RequiredItems or {}) do
			profileContainer.Data.Items[requirement.ItemId] = math.max((profileContainer.Data.Items[requirement.ItemId] or 0) - (requirement.Count or 0), 0)
		end
		if recipe.ResultItemId and recipe.ResultItemId ~= "" then
			profileContainer.Data.Items[recipe.ResultItemId] = (profileContainer.Data.Items[recipe.ResultItemId] or 0) + (recipe.ResultAmount or 1)
		elseif recipe.ResultModelName and recipe.ResultModelName ~= "" then
			addOwnedCharacter(profileContainer, recipe.ResultModelName)
		end
		evaluateTitleUnlocks(profileContainer.Data)
		markProfileDirty(profileContainer)
		updateLeaderboardStores(profileContainer)

		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		local craftResultName = recipe.DisplayName
		if recipe.ResultModelName and recipe.ResultModelName ~= "" then
			local rewardCharacter = getCharacterInfo(recipe.ResultModelName)
			craftResultName = rewardCharacter and rewardCharacter.DisplayName or recipe.ResultModelName
		end
		return {
			Success = true,
			Message = ("\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{6210}\u{529F}: %s"):format(craftResultName),
			State = snapshot,
		}
	end

	if actionName == "ClaimQuestReward" then
		local catalystCount = profileContainer.Data.Items[recipe.ResultItemId] or 0
		if catalystCount <= 0 then
			return {
				Success = false,
				Message = "\u{307E}\u{305A}\u{306F}\u{5D29}\u{7389}\u{3092}\u{624B}\u{306B}\u{5165}\u{308C}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end
		if getProfileModelCount(profileContainer.Data, recipe.Quest and recipe.Quest.RewardModelName or "") > 0 then
			return {
				Success = false,
				Message = "\u{3059}\u{3067}\u{306B}\u{85CD}\u{67D3}\u{3092}\u{7372}\u{5F97}\u{6E08}\u{307F}\u{3067}\u{3059}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end

		for _, objective in ipairs((recipe.Quest and recipe.Quest.Objectives) or {}) do
			if getCraftQuestProgressValue(profileContainer.Data, objective.ProgressType) < (objective.Target or 0) then
				return {
					Success = false,
					Message = "\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{6761}\u{4EF6}\u{304C}\u{307E}\u{3060}\u{9054}\u{6210}\u{3057}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}",
					State = buildStateSnapshot(player),
				}
			end
		end

		profileContainer.Data.Items[recipe.ResultItemId] = math.max(catalystCount - 1, 0)
		addOwnedCharacter(profileContainer, recipe.Quest.RewardModelName)
		evaluateTitleUnlocks(profileContainer.Data)
		markProfileDirty(profileContainer)
		updateLeaderboardStores(profileContainer)

		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		local rewardCharacter = getCharacterInfo(recipe.Quest.RewardModelName)
		return {
			Success = true,
			Message = ("\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{9054}\u{6210}: %s"):format(rewardCharacter and rewardCharacter.DisplayName or recipe.Quest.RewardModelName),
			State = snapshot,
		}
	end

	return {
		Success = false,
		Message = "\u{672A}\u{5BFE}\u{5FDC}\u{306E}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{64CD}\u{4F5C}\u{3067}\u{3059}\u{3002}",
		State = buildStateSnapshot(player),
	}
end

MarketplaceService.ProcessReceipt = function(receiptInfo)
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local premiumItem = shopConfig.FindPremiumReceiptItem and select(1, shopConfig.FindPremiumReceiptItem(receiptInfo.ProductId))
	if not premiumItem then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local pendingGift = pendingPremiumGiftByPurchaserUserId[receiptInfo.PlayerId]
	if pendingGift and pendingGift.ItemId == premiumItem.Id and tonumber(pendingGift.ReceiptProductId) == tonumber(receiptInfo.ProductId) then
		local giftEntry = createPremiumGiftEntry(player.UserId, profileContainer.UserName, premiumItem)
		local delivered, deliveryError = deliverGiftEntryToUserId(pendingGift.RecipientUserId, giftEntry)
		if not delivered then
			warn("Failed to deliver premium gift: " .. tostring(deliveryError))
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end

		pendingPremiumGiftByPurchaserUserId[receiptInfo.PlayerId] = nil
		sendSystemMessageToPlayers(
			{ player },
			"\u{30AE}\u{30D5}\u{30C8}\u{9001}\u{4FE1}\u{5B8C}\u{4E86}",
			("%s \u{3078} %s"):format(pendingGift.RecipientName or getPartnerName(pendingGift.RecipientUserId), premiumItem.DisplayName or premiumItem.Id),
			Color3.fromRGB(103, 232, 249)
		)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local rewardNames = {}
	for _, reward in ipairs(premiumItem.Rewards or {}) do
		local rewardName = grantConfiguredReward(profileContainer, reward)
		if rewardName and rewardName ~= "" then
			rewardNames[#rewardNames + 1] = rewardName
		end
	end

	evaluateTitleUnlocks(profileContainer.Data)
	markProfileDirty(profileContainer)
	updateLeaderboardStores(profileContainer)
	fireStateUpdate(player)

	if #rewardNames > 0 then
		sendSystemMessageToPlayers({ player }, "\u{8CFC}\u{5165}\u{5B8C}\u{4E86}", table.concat(rewardNames, ", "), Color3.fromRGB(74, 222, 128))
	end

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

leaderboardRemote.OnServerInvoke = function(player)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	updateLeaderboardStores(profileContainer)

	local leaderboards = {
		TotalRolls = readLeaderboardPage(rollLeaderboardStore, 10),
		TotalSPOwned = readLeaderboardPage(spLeaderboardStore, 10),
	}

	local grantedReward = ensureLeaderboardReward(profileContainer, leaderboards)
	local snapshot = buildStateSnapshot(player)
	if grantedReward then
		fireStateUpdate(player)
	end

	return {
		Success = true,
		Leaderboards = leaderboards,
		GrantedReward = grantedReward,
		RewardModelName = titleConfig.LeaderboardReward and titleConfig.LeaderboardReward.RewardModelName or "",
		State = snapshot,
	}
end

tradeRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	payload = type(payload) == "table" and payload or {}

	if actionName == "RequestTrade" then
		local targetUserId = tonumber(payload.TargetUserId)
		local targetPlayer = targetUserId and Players:GetPlayerByUserId(targetUserId) or nil

		if not targetPlayer or targetPlayer == player then
			return {
				Success = false,
				Message = "Target player must be online.",
			}
		end

		if playerTradeIdByUserId[player.UserId] or playerTradeIdByUserId[targetPlayer.UserId] then
			return {
				Success = false,
				Message = "One of the players is already trading.",
			}
		end

		pendingTradeRequestsByTargetUserId[targetPlayer.UserId] = {
			FromUserId = player.UserId,
			FromUserName = player.Name,
		}

		fireStateUpdate(targetPlayer)
		return {
			Success = true,
			Message = ("Trade request sent to %s"):format(targetPlayer.Name),
		}
	end

	if actionName == "RespondTradeRequest" then
		local accepted = payload.Accepted == true
		local pendingRequest = pendingTradeRequestsByTargetUserId[player.UserId]
		if not pendingRequest then
			return {
				Success = false,
				Message = "No pending trade request.",
			}
		end

		clearPendingTradeRequestForUser(player.UserId)

		local requester = Players:GetPlayerByUserId(pendingRequest.FromUserId)
		if not requester then
			fireStateUpdate(player)
			return {
				Success = false,
				Message = "Requesting player left the server.",
			}
		end

		if accepted then
			local tradeId = nextTradeId
			nextTradeId += 1

			activeTradesById[tradeId] = {
				Id = tradeId,
				PlayerAUserId = pendingRequest.FromUserId,
				PlayerBUserId = player.UserId,
				OffersByUserId = {
					[pendingRequest.FromUserId] = tradeApi.BuildEmptyOffer(),
					[player.UserId] = tradeApi.BuildEmptyOffer(),
				},
				AcceptedByUserId = {},
			}

			playerTradeIdByUserId[pendingRequest.FromUserId] = tradeId
			playerTradeIdByUserId[player.UserId] = tradeId
			fireStateUpdate(requester)
			fireStateUpdate(player)

			return {
				Success = true,
				Message = "Trade opened.",
			}
		end

		fireStateUpdate(requester)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Trade request declined.",
		}
	end

	local tradeId = playerTradeIdByUserId[player.UserId]
	local trade = tradeId and activeTradesById[tradeId] or nil
	if not trade then
		return {
			Success = false,
			Message = "You are not in an active trade.",
		}
	end

	local partnerUserId = trade.PlayerAUserId == player.UserId and trade.PlayerBUserId or trade.PlayerAUserId

	if actionName == "UpdateOffer" then
		local offer = tradeApi.NormalizeOffer(payload)

		local valid, message = validateOffer(profileContainer, offer)
		if not valid then
			return {
				Success = false,
				Message = message,
			}
		end

		trade.OffersByUserId[player.UserId] = offer
		trade.AcceptedByUserId[player.UserId] = nil
		trade.AcceptedByUserId[partnerUserId] = nil

		fireStateUpdateByUserId(player.UserId)
		fireStateUpdateByUserId(partnerUserId)
		return {
			Success = true,
			Message = "Trade offer updated.",
		}
	end

	if actionName == "CancelTrade" then
		removeActiveTrade(trade.Id)
		fireStateUpdateByUserId(player.UserId)
		fireStateUpdateByUserId(partnerUserId)
		return {
			Success = true,
			Message = "Trade canceled.",
		}
	end

	if actionName == "AcceptTrade" then
		local offer = trade.OffersByUserId[player.UserId]
		local valid, message = validateOffer(profileContainer, offer)
		if not valid then
			return {
				Success = false,
				Message = message,
			}
		end

		trade.AcceptedByUserId[player.UserId] = true

		if trade.AcceptedByUserId[player.UserId] and trade.AcceptedByUserId[partnerUserId] then
			local success, finalizeMessage = finalizeTrade(trade)
			removeActiveTrade(trade.Id)
			fireStateUpdateByUserId(player.UserId)
			fireStateUpdateByUserId(partnerUserId)

			if success then
				return {
					Success = true,
					Message = "Trade completed.",
				}
			end

			return {
				Success = false,
				Message = finalizeMessage,
			}
		end

		fireStateUpdateByUserId(player.UserId)
		fireStateUpdateByUserId(partnerUserId)
		return {
			Success = true,
			Message = "Trade accepted. Waiting for partner.",
		}
	end

	return {
		Success = false,
		Message = "Unknown trade action.",
	}
end

dungeonRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	payload = type(payload) == "table" and payload or {}
	local battle = getDungeonBattleForUserId(player.UserId)

	if actionName == "GetState" then
		local snapshot = buildStateSnapshot(player)
		return {
			Success = true,
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	if actionName == "SetTeamSlot" then
		if battle and battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Cannot edit team during battle.",
				State = buildStateSnapshot(player),
			}
		end

		local success, message = setDungeonTeamSlot(profileContainer.Data, tonumber(payload.SlotIndex), payload.ModelName)
		if not success then
			return {
				Success = false,
				Message = message,
				State = buildStateSnapshot(player),
			}
		end

		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Dungeon team updated.",
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	if actionName == "AutoTeam" then
		if battle and battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Cannot edit team during battle.",
				State = buildStateSnapshot(player),
			}
		end

		storeBestDungeonTeam(profileContainer.Data)
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Best dungeon team equipped.",
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	if actionName == "StartBattle" then
		if battle and battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Dungeon is already running.",
				State = buildStateSnapshot(player),
			}
		end

		local newBattle, errorMessage = createDungeonBattle(profileContainer, payload.StageId)
		if not newBattle then
			return {
				Success = false,
				Message = errorMessage,
				State = buildStateSnapshot(player),
			}
		end

		setDungeonBattleForUserId(player.UserId, newBattle)
		profileContainer.Data.QuestCounters.DungeonPlays = (profileContainer.Data.QuestCounters.DungeonPlays or 0) + 1
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Dungeon started.",
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	if actionName == "CancelBattle" then
		clearDungeonBattleForUserId(player.UserId)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Dungeon ended.",
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	if not battle or battle.Status ~= "InProgress" then
		return {
			Success = false,
			Message = "No active dungeon battle.",
			State = buildStateSnapshot(player),
		}
	end

	local actor = findDungeonUnitById(battle, battle.CurrentActorId)
	if not actor or actor.Side ~= "Player" then
		processDungeonEnemyTurns(profileContainer, battle)
		local snapshot = buildStateSnapshot(player)
		return {
			Success = false,
			Message = "Wait for your turn.",
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	local target = nil
	if payload.TargetUnitId then
		target = findDungeonUnitById(battle, payload.TargetUnitId)
	end

	if target and (not isDungeonUnitAlive(target) or target.Side == actor.Side) then
		target = nil
	end

	local success, message
	if actionName == "NormalAttack" then
		success, message = performDungeonNormalAttack(battle, actor, target)
	elseif actionName == "UseSkill" then
		success, message = useDungeonSkill(battle, actor, target)
	else
		return {
			Success = false,
			Message = "Unknown dungeon action.",
			State = buildStateSnapshot(player),
		}
	end

	if not success then
		local snapshot = buildStateSnapshot(player)
		return {
			Success = false,
			Message = message,
			State = snapshot,
			DungeonState = snapshot.DungeonState,
		}
	end

	updateDungeonBattleStatus(profileContainer, battle)
	battle.CurrentActorId = nil

	if battle.Status == "InProgress" then
		processDungeonEnemyTurns(profileContainer, battle)
	end

	if battle.Status ~= "InProgress" then
		setDungeonBattleForUserId(player.UserId, battle)
	end

	evaluateTitleUnlocks(profileContainer.Data)
	updateLeaderboardStores(profileContainer)
	local snapshot = buildStateSnapshot(player)
	fireStateUpdate(player)
	return {
		Success = true,
		Message = battle.Message ~= "" and battle.Message or "Dungeon action complete.",
		State = snapshot,
		DungeonState = snapshot.DungeonState,
	}
end

raidRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	payload = type(payload) == "table" and payload or {}
	local raid = getRaidForUserId(player.UserId)

	if actionName == "GetState" then
		local snapshot = buildStateSnapshot(player)
		return {
			Success = true,
			State = snapshot,
			RaidState = snapshot.RaidState,
		}
	end

	if actionName == "CreateRaid" then
		if raid then
			return {
				Success = false,
				Message = "You are already in a raid.",
				State = buildStateSnapshot(player),
			}
		end

		raid = raidLobbyOps.Create(player, payload.ModeName, payload.RaidDefinitionId)
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = "Raid lobby created.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "JoinRaid" then
		local success, message = raidLobbyOps.Join(player, tonumber(payload.RaidId))
		fireStateUpdateForAllPlayers()
		return {
			Success = success,
			Message = success and "Joined raid lobby." or message,
			State = buildStateSnapshot(player),
		}
	end

	if not raid then
		return {
			Success = false,
			Message = "You are not in a raid.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "LeaveRaid" then
		local success, message = leaveRaidInternal(player.UserId, false)
		fireStateUpdateForAllPlayers()
		return {
			Success = success,
			Message = success and "Left raid." or message,
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "SetRaidDefinition" then
		if raid.LeaderUserId ~= player.UserId then
			return {
				Success = false,
				Message = "Only the leader can change the raid target.",
				State = buildStateSnapshot(player),
			}
		end

		if raid.Battle and raid.Battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Cannot change the raid target during battle.",
				State = buildStateSnapshot(player),
			}
		end

		local normalizedRaidDefinitionId, raidDefinition = raidConfig.GetRaidDefinition(payload.RaidDefinitionId)
		raid.RaidDefinitionId = normalizedRaidDefinitionId
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = ("Raid target set to %s."):format(raidDefinition.DisplayNameEn or raidDefinition.DisplayName or normalizedRaidDefinitionId),
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "SetMode" then
		if raid.LeaderUserId ~= player.UserId then
			return {
				Success = false,
				Message = "Only the leader can change raid mode.",
				State = buildStateSnapshot(player),
			}
		end

		if raid.Battle and raid.Battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Cannot change mode during battle.",
				State = buildStateSnapshot(player),
			}
		end

		raid.ModeName = getRaidModeName(payload.ModeName)
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = ("Raid mode set to %s."):format(raid.ModeName),
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "SelectCharacter" then
		if raid.Battle and raid.Battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Cannot change character during battle.",
				State = buildStateSnapshot(player),
			}
		end

		local modelName = type(payload.ModelName) == "string" and payload.ModelName or ""
		local entry = modelName ~= "" and getCharacterInfo(modelName) or nil
		if not entry or (profileContainer.Data.CountsByModelName[modelName] or 0) <= 0 then
			return {
				Success = false,
				Message = "You do not own that character.",
				State = buildStateSnapshot(player),
			}
		end

		raid.MembersByUserId[player.UserId].SelectedModelName = modelName
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = "Raid character updated.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "StartRaid" then
		if raid.LeaderUserId ~= player.UserId then
			return {
				Success = false,
				Message = "Only the leader can start the raid.",
				State = buildStateSnapshot(player),
			}
		end

		if raid.Battle and raid.Battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "Raid is already running.",
				State = buildStateSnapshot(player),
			}
		end

		local newBattle, errorMessage = createRaidBattle(raid)
		if not newBattle then
			return {
				Success = false,
				Message = errorMessage,
				State = buildStateSnapshot(player),
			}
		end

		raid.Battle = newBattle
		raid.Status = newBattle.Status
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = "Raid started.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "CancelRaid" then
		if raid.LeaderUserId ~= player.UserId then
			return {
				Success = false,
				Message = "Only the leader can disband the raid.",
				State = buildStateSnapshot(player),
			}
		end

		for _, memberUserId in ipairs(raid.MemberOrder) do
			playerRaidIdByUserId[memberUserId] = nil
		end
		activeRaidsById[raid.Id] = nil
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = "Raid disbanded.",
			State = buildStateSnapshot(player),
		}
	end

	local battle = raid.Battle
	if not battle or battle.Status ~= "InProgress" then
		return {
			Success = false,
			Message = "No active raid battle.",
			State = buildStateSnapshot(player),
		}
	end

	local actor = findDungeonUnitById(battle, battle.CurrentActorId)
	if not actor or actor.Side ~= "Player" or actor.OwnerUserId ~= player.UserId then
		return {
			Success = false,
			Message = "Wait for your turn.",
			State = buildStateSnapshot(player),
		}
	end

	if battle.ActionLocked then
		return {
			Success = false,
			Message = "\u{30BF}\u{30FC}\u{30F3}\u{51E6}\u{7406}\u{4E2D}\u{3067}\u{3059}\u{3002}",
			State = buildStateSnapshot(player),
		}
	end

	local target = battle.EnemyTeam[1]
	if target and not isDungeonUnitAlive(target) then
		target = nil
	end

	battle.ActionLocked = true
	local success, message
	if actionName == "NormalAttack" then
		success, message = performDungeonNormalAttack(battle, actor, target)
	elseif actionName == "UseSkill" then
		success, message = useDungeonSkill(battle, actor, target)
	else
		battle.ActionLocked = false
		return {
			Success = false,
			Message = "Unknown raid action.",
			State = buildStateSnapshot(player),
		}
	end

	if not success then
		battle.ActionLocked = false
		return {
			Success = false,
			Message = message,
			State = buildStateSnapshot(player),
		}
	end

	updateRaidBattleStatus(raid, battle)
	battle.CurrentActorId = nil

	if battle.Status == "InProgress" then
		processRaidEnemyTurns(raid, battle)
	end

	raid.Status = battle.Status
	battle.ActionLocked = false
	fireStateUpdateForPlayers(raid.MemberOrder)
	return {
		Success = true,
		Message = battle.Message ~= "" and battle.Message or "Raid action complete.",
		State = buildStateSnapshot(player),
	}
end

pvpRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "Profile is still loading.",
		}
	end

	payload = type(payload) == "table" and payload or {}
	if actionName == "GetState" then
		local snapshot = buildStateSnapshot(player)
		return {
			Success = true,
			State = snapshot,
			PvpState = snapshot.PvpState,
		}
	end

	if actionName == "SetLoadoutSlot" then
		local success, message = pvpApi.SetLoadoutSlot(profileContainer.Data, tonumber(payload.SlotIndex), payload.ModelName)
		if not success then
			return {
				Success = false,
				Message = message,
				State = buildStateSnapshot(player),
			}
		end
		local lobby = pvpApi.GetLobbyForUserId(player.UserId)
		if lobby and lobby.MembersByUserId[player.UserId] then
			lobby.MembersByUserId[player.UserId].SelectedModelNames = deepCopy(profileContainer.Data.PvpLoadoutModelNames)
		end
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		if lobby then
			pvpApi.FireStateUpdateForLobby(lobby)
		end
		return {
			Success = true,
			Message = "PVP loadout updated.",
			State = snapshot,
		}
	end

	if actionName == "AutoLoadout" then
		pvpApi.StoreBestLoadout(profileContainer.Data)
		local lobby = pvpApi.GetLobbyForUserId(player.UserId)
		if lobby and lobby.MembersByUserId[player.UserId] then
			lobby.MembersByUserId[player.UserId].SelectedModelNames = deepCopy(profileContainer.Data.PvpLoadoutModelNames)
		end
		markProfileDirty(profileContainer)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		if lobby then
			pvpApi.FireStateUpdateForLobby(lobby)
		end
		return {
			Success = true,
			Message = "Best PVP loadout equipped.",
			State = snapshot,
		}
	end

	if actionName == "QueueBattle" then
		if pvpApi.GetLobbyForUserId(player.UserId) then
			return {
				Success = false,
				Message = "You are already in a PVP lobby.",
				State = buildStateSnapshot(player),
			}
		end
		pvpApi.ClearPlayerFromPublicQueues(player.UserId)
		local formatName = payload.Format == "2v2" and "2v2" or "1v1"
		publicPvpQueueByFormat[formatName][#publicPvpQueueByFormat[formatName] + 1] = player.UserId
		local matchedLobby = select(1, pvpApi.TryResolvePublicQueue(formatName))
		if matchedLobby then
			pvpApi.FireStateUpdateForLobby(matchedLobby)
			return {
				Success = true,
				Message = "Battle match found.",
				State = buildStateSnapshot(player),
			}
		end
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Queued for battle.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "LeaveQueue" then
		pvpApi.ClearPlayerFromPublicQueues(player.UserId)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			Message = "Left the battle queue.",
			State = snapshot,
		}
	end

	if actionName == "CreatePrivate" then
		if pvpApi.GetLobbyForUserId(player.UserId) or pvpApi.GetQueueFormatForUser(player.UserId) ~= "" then
			return {
				Success = false,
				Message = "You are already queued or in a PVP lobby.",
				State = buildStateSnapshot(player),
			}
		end
		local lobby = pvpApi.CreatePrivateLobby(player, payload.Format, payload.Password)
		markProfileDirty(profileContainer)
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = "Private PVP lobby created.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "JoinPrivate" then
		local success, message = pvpApi.JoinPrivateLobby(player, tonumber(payload.PvpLobbyId), payload.Password)
		fireStateUpdateForAllPlayers()
		return {
			Success = success,
			Message = success and "Joined private PVP lobby." or message,
			State = buildStateSnapshot(player),
		}
	end

	local lobby = pvpApi.GetLobbyForUserId(player.UserId)
	if actionName == "CancelPrivate" then
		if not lobby then
			return {
				Success = false,
				Message = "You are not in a PVP lobby.",
				State = buildStateSnapshot(player),
			}
		end
		if lobby.LobbyType ~= "Private" then
			return {
				Success = false,
				Message = "Only private lobbies can be disbanded.",
				State = buildStateSnapshot(player),
			}
		end
		if lobby.LeaderUserId ~= player.UserId then
			return {
				Success = false,
				Message = "Only the lobby leader can disband the lobby.",
				State = buildStateSnapshot(player),
			}
		end
		if lobby.Battle and lobby.Battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "You cannot disband an active PVP battle.",
				State = buildStateSnapshot(player),
			}
		end

		local affectedUserIds = deepCopy(lobby.MemberOrder)
		pvpApi.RemoveLobbyCompletely(lobby)
		fireStateUpdateForPlayers(affectedUserIds)
		fireStateUpdateForAllPlayers()
		return {
			Success = true,
			Message = "Private PVP lobby disbanded.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "LeaveLobby" then
		local success, message = pvpApi.LeaveLobbyInternal(player.UserId, false)
		fireStateUpdateForAllPlayers()
		return {
			Success = success,
			Message = success and "Left the PVP lobby." or message,
			State = buildStateSnapshot(player),
		}
	end

	if not lobby then
		return {
			Success = false,
			Message = "You are not in a PVP lobby.",
			State = buildStateSnapshot(player),
		}
	end

	if actionName == "StartPrivate" then
		if lobby.LobbyType ~= "Private" then
			return {
				Success = false,
				Message = "Only private lobbies can be started manually.",
				State = buildStateSnapshot(player),
			}
		end
		if lobby.LeaderUserId ~= player.UserId then
			return {
				Success = false,
				Message = "Only the lobby leader can start the match.",
				State = buildStateSnapshot(player),
			}
		end
		if #lobby.MemberOrder < pvpConfig.GetPrivateLobbyCapacity(lobby.Format) then
			return {
				Success = false,
				Message = "Not enough players joined yet.",
				State = buildStateSnapshot(player),
			}
		end
		if lobby.Battle and lobby.Battle.Status == "InProgress" then
			return {
				Success = false,
				Message = "PVP battle is already running.",
				State = buildStateSnapshot(player),
			}
		end
		local battle, errorMessage = pvpApi.CreateBattleFromLobby(lobby)
		if not battle then
			return {
				Success = false,
				Message = errorMessage,
				State = buildStateSnapshot(player),
			}
		end
		lobby.Battle = battle
		lobby.Status = "InProgress"
		pvpApi.AdvanceBattleTurn(lobby, battle)
		pvpApi.FireStateUpdateForLobby(lobby)
		return {
			Success = true,
			Message = "Private PVP battle started.",
			State = buildStateSnapshot(player),
		}
	end

	local battle = lobby.Battle
	if not battle then
		return {
			Success = false,
			Message = "No active PVP battle.",
			State = buildStateSnapshot(player),
		}
	end
	if battle.Status ~= "InProgress" then
		return {
			Success = false,
			Message = "The PVP battle has already ended.",
			State = buildStateSnapshot(player),
		}
	end

	local actor = findDungeonUnitById(battle, battle.CurrentActorId)
	if not actor or actor.OwnerUserId ~= player.UserId then
		return {
			Success = false,
			Message = "Wait for your turn.",
			State = buildStateSnapshot(player),
		}
	end

	local target = nil
	if payload.TargetUnitId then
		target = findDungeonUnitById(battle, payload.TargetUnitId)
		if target and target.Side == actor.Side then
			target = nil
		end
	end

	local success, message
	if actionName == "NormalAttack" then
		success, message = performDungeonNormalAttack(battle, actor, target)
	elseif actionName == "UseSkill" then
		success, message = useDungeonSkill(battle, actor, target)
	else
		return {
			Success = false,
			Message = "Unknown PVP action.",
			State = buildStateSnapshot(player),
		}
	end
	if not success then
		return {
			Success = false,
			Message = message,
			State = buildStateSnapshot(player),
		}
	end

	pvpApi.UpdateBattleStatus(lobby, battle)
	if battle.Status == "InProgress" then
		battle.CurrentActorId = nil
		pvpApi.AdvanceBattleTurn(lobby, battle)
	end
	pvpApi.FireStateUpdateForLobby(lobby)
	return {
		Success = true,
		Message = battle.Message ~= "" and battle.Message or "PVP action complete.",
		State = buildStateSnapshot(player),
	}
end

seasonPassRemote.OnServerInvoke = function(player, actionName, payload)
	local profileContainer = getProfileContainer(player)
	if not profileContainer then
		return {
			Success = false,
			Message = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{3073}\u{4E2D}\u{3067}\u{3059}\u{3002}",
		}
	end

	if actionName == "GetState" then
		local snapshot = buildStateSnapshot(player)
		return {
			Success = true,
			State = snapshot,
			SeasonPassState = snapshot.SeasonPassState,
			BeginnerMissionState = snapshot.BeginnerMissionState,
		}
	end

	if actionName == "ClaimLevel" then
		local success, rewardName = seasonPassApi.ClaimReward(profileContainer, payload and payload.Level)
		if not success then
			return {
				Success = false,
				Message = rewardName,
			}
		end
		markProfileDirty(profileContainer)
		evaluateTitleUnlocks(profileContainer.Data)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			State = snapshot,
			SeasonPassState = snapshot.SeasonPassState,
			Message = ("\u{30B7}\u{30FC}\u{30BA}\u{30F3}\u{30D1}\u{30B9}\u{5831}\u{916C}\u{7372}\u{5F97}: %s"):format(tostring(rewardName)),
		}
	end

	if actionName == "ClaimAll" then
		local seasonState = profileContainer.Data.SeasonPass or {}
		local currentLevel = seasonPassConfig.GetCurrentLevel(seasonState.Exp or 0)
		local rewardNames = {}
		for level = 1, currentLevel do
			local success, rewardName = seasonPassApi.ClaimReward(profileContainer, level)
			if success and rewardName then
				rewardNames[#rewardNames + 1] = rewardName
			end
		end
		if #rewardNames == 0 then
			return {
				Success = false,
				Message = "\u{53D7}\u{3051}\u{53D6}\u{308C}\u{308B}\u{5831}\u{916C}\u{304C}\u{3042}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}",
			}
		end
		markProfileDirty(profileContainer)
		evaluateTitleUnlocks(profileContainer.Data)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			State = snapshot,
			SeasonPassState = snapshot.SeasonPassState,
			Message = ("\u{4E00}\u{62EC}\u{53D7}\u{3051}\u{53D6}\u{308A}: %s"):format(table.concat(rewardNames, ", ")),
		}
	end

	if actionName == "ClaimBeginnerMission" then
		local success, rewardNames = seasonPassApi.ClaimBeginnerMission(profileContainer, payload and payload.MissionId)
		if not success then
			return {
				Success = false,
				Message = rewardNames,
			}
		end
		markProfileDirty(profileContainer)
		evaluateTitleUnlocks(profileContainer.Data)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			State = snapshot,
			BeginnerMissionState = snapshot.BeginnerMissionState,
			Message = ("\u{521D}\u{5FC3}\u{8005}\u{5831}\u{916C}\u{7372}\u{5F97}: %s"):format(table.concat(rewardNames, ", ")),
		}
	end

	if actionName == "ClaimBeginnerCompletion" then
		local success, rewardNames = seasonPassApi.ClaimBeginnerCompletion(profileContainer)
		if not success then
			return {
				Success = false,
				Message = rewardNames,
			}
		end
		markProfileDirty(profileContainer)
		evaluateTitleUnlocks(profileContainer.Data)
		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			State = snapshot,
			BeginnerMissionState = snapshot.BeginnerMissionState,
			Message = ("\u{521D}\u{5FC3}\u{8005}\u{30B3}\u{30F3}\u{30D7}\u{30EA}\u{30FC}\u{30C8}\u{5831}\u{916C}: %s"):format(table.concat(rewardNames, ", ")),
		}
	end

	if actionName == "ClaimIndexReward" then
		local thresholdPercent = math.max(math.floor(tonumber(payload and payload.ThresholdPercent) or 0), 0)
		local claimedThresholds = ensureIndexCompletionClaimState(profileContainer.Data)
		local thresholdKey = tostring(thresholdPercent)
		local matchedRewardEntry = nil
		for _, rewardEntry in ipairs(getIndexCompletionRewards()) do
			if rewardEntry.ThresholdPercent == thresholdPercent then
				matchedRewardEntry = rewardEntry
				break
			end
		end
		if not matchedRewardEntry then
			return {
				Success = false,
				Message = "\u{7121}\u{52B9}\u{306A}\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}\u{5831}\u{916C}\u{3067}\u{3059}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end
		if claimedThresholds[thresholdKey] == true then
			return {
				Success = false,
				Message = "\u{305D}\u{306E}\u{30B3}\u{30F3}\u{30D7}\u{5831}\u{916C}\u{306F}\u{65E2}\u{306B}\u{53D7}\u{3051}\u{53D6}\u{3063}\u{3066}\u{3044}\u{307E}\u{3059}\u{3002}",
				State = buildStateSnapshot(player),
			}
		end

		local currentIndexState = buildIndexStatePayload(profileContainer.Data)
		if currentIndexState.CompletionPercent < thresholdPercent then
			return {
				Success = false,
				Message = ("\u{30B3}\u{30F3}\u{30D7}\u{7387}%d%%\u{306B}\u{9054}\u{3057}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}"):format(thresholdPercent),
				State = buildStateSnapshot(player),
			}
		end

		local rewardNames = {}
		for _, reward in ipairs(matchedRewardEntry.Rewards or {}) do
			local rewardName = grantConfiguredReward(profileContainer, reward)
			if rewardName and rewardName ~= "" then
				rewardNames[#rewardNames + 1] = rewardName
			end
		end
		claimedThresholds[thresholdKey] = true
		evaluateTitleUnlocks(profileContainer.Data)
		markProfileDirty(profileContainer)
		updateLeaderboardStores(profileContainer)

		local snapshot = buildStateSnapshot(player)
		fireStateUpdate(player)
		return {
			Success = true,
			State = snapshot,
			IndexState = snapshot.IndexState,
			Message = ("\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}%d%%\u{5831}\u{916C}: %s"):format(
				thresholdPercent,
				#rewardNames > 0 and table.concat(rewardNames, ", ") or "\u{53D7}\u{3051}\u{53D6}\u{308A}\u{5B8C}\u{4E86}"
			),
		}
	end

	return {
		Success = false,
		Message = "Unknown season pass action.",
	}
end

adminRuntime.LoadProfileForPlayer = function(player)
	local bannedPayload = nil
	pcall(function()
		bannedPayload = adminRuntime.BanStore:GetAsync(tostring(player.UserId))
	end)
	if type(bannedPayload) == "table" then
		player:Kick(tostring(bannedPayload.Reason or "Banned by admin."))
		return
	end
	if playerRuntime.InitializedByUserId[player.UserId] then
		return
	end

	local success, loadedData = pcall(function()
		return profileStore:GetAsync(getDataStoreKey(player.UserId))
	end)

	local reconciled = reconcileProfileData(success and loadedData or nil)
	if not success then
		warn(("Failed to load profile for %s: %s"):format(player.Name, tostring(loadedData)))
	end
	reconciled.Language = resolveLanguageForPlayer(player, reconciled)

	playerProfiles[player.UserId] = {
		UserId = player.UserId,
		UserName = player.Name,
		Data = reconciled,
		Dirty = false,
		SaveInProgress = false,
		PlaytimeAccumulator = 0,
	}

	syncPremiumOwnershipForProfile(player.UserId, playerProfiles[player.UserId])
	evaluateTitleUnlocks(reconciled)
	updateLeaderboardStores(playerProfiles[player.UserId])

	playerRuntime.InitializedByUserId[player.UserId] = true
	if #(reconciled.GiftInbox or {}) > 0 then
		sendSystemMessageToPlayers(
			{ player },
			getLocalizedText(reconciled, "\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{30DC}\u{30C3}\u{30AF}\u{30B9}", "Gift Box"),
			getLocalizedText(
				reconciled,
				("\u{672A}\u{53D7}\u{53D6}\u{306E}\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{304C} %d \u{4EF6}\u{3042}\u{308A}\u{307E}\u{3059}\u{3002}INVENTORY \u{306E} GIFTS \u{304B}\u{3089}\u{53D7}\u{3051}\u{53D6}\u{3063}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}"):format(#(reconciled.GiftInbox or {})),
				("You have %d unclaimed gifts. Open INVENTORY > GIFTS to claim them."):format(#(reconciled.GiftInbox or {}))
			),
			Color3.fromRGB(168, 85, 247)
		)
	end
end

do
	adminRuntime.StartPlaytimeRewardLoop = function(player)
		task.spawn(function()
			local lastTick = os.clock()
			while player.Parent do
				task.wait(1)

				local profileContainer = getProfileContainer(player)
				if not profileContainer then
					continue
				end

				local now = os.clock()
				profileContainer.PlaytimeAccumulator += now - lastTick
				lastTick = now

				while profileContainer.PlaytimeAccumulator >= config.PlaytimeRewardInterval do
					profileContainer.PlaytimeAccumulator -= config.PlaytimeRewardInterval
					grantCurrencyAmount(profileContainer.Data, "JJK", config.JJKPlaytimeCoinReward, true)
					markProfileDirty(profileContainer)
					fireStateUpdate(player)
				end
			end
		end)
	end

	adminRuntime.OnPlayerAdded = function(player)
		adminRuntime.LoadProfileForPlayer(player)
		adminRuntime.StartPlaytimeRewardLoop(player)
		player.Chatted:Connect(function(message)
			adminRuntime.HandleCommand(player, message)
		end)
		task.defer(function()
			fireStateUpdate(player)
		end)
	end

	Players.PlayerAdded:Connect(adminRuntime.OnPlayerAdded)

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(adminRuntime.OnPlayerAdded, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		adminRuntime.StopBotForUserId(player.UserId, "Player left the server.")

		local tradeId = playerTradeIdByUserId[player.UserId]
		if tradeId then
			local trade = activeTradesById[tradeId]
			local partnerUserId = trade and (trade.PlayerAUserId == player.UserId and trade.PlayerBUserId or trade.PlayerAUserId) or nil
			removeActiveTrade(tradeId)
			if partnerUserId then
				fireStateUpdateByUserId(partnerUserId)
			end
		end

		for targetUserId, request in pairs(pendingTradeRequestsByTargetUserId) do
			if request.FromUserId == player.UserId or targetUserId == player.UserId then
				pendingTradeRequestsByTargetUserId[targetUserId] = nil
				if targetUserId ~= player.UserId then
					fireStateUpdateByUserId(targetUserId)
				end
			end
		end

		local wasInRaid = playerRaidIdByUserId[player.UserId] ~= nil
		if wasInRaid then
			leaveRaidInternal(player.UserId, true)
			fireStateUpdateForAllPlayers()
		end

		local wasInPvp = playerPvpLobbyIdByUserId[player.UserId] ~= nil or pvpApi.GetQueueFormatForUser(player.UserId) ~= ""
		if wasInPvp then
			pvpApi.LeaveLobbyInternal(player.UserId, true)
			fireStateUpdateForAllPlayers()
		end

		saveProfileByUserId(player.UserId)
		playerProfiles[player.UserId] = nil
		playerRuntime.LastRollAtByUserId[player.UserId] = nil
		playerRuntime.InitializedByUserId[player.UserId] = nil
		clearDungeonBattleForUserId(player.UserId)
	end)
end

task.spawn(function()
	while true do
		task.wait(config.AutoSaveInterval)
		for userId, profileContainer in pairs(playerProfiles) do
			if profileContainer.Dirty then
				saveProfileByUserId(userId)
			end
		end
		adminRuntime.SaveAnalytics()
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		local timedEventState = getCurrentTimedEventState()
		local signature = table.concat({
			timedEventState.Status,
			tostring(timedEventState.ActiveEventId or ""),
			tostring(timedEventState.NextEventId or ""),
			tostring(timedEventState.IsForced or false),
		}, ":")

		if signature ~= timedEventRuntime.LastSignature then
			timedEventRuntime.LastSignature = signature
			for _, player in ipairs(Players:GetPlayers()) do
				fireStateUpdate(player)
			end
		end
	end
end)

game:BindToClose(function()
	if RunService:IsStudio() then
		task.wait(2)
	end

	for userId in pairs(playerProfiles) do
		saveProfileByUserId(userId)
	end
	adminRuntime.SaveAnalytics()
end)

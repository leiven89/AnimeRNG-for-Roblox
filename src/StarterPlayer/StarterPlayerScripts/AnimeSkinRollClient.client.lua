local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local setupProfileClientModule = require(script.Parent:WaitForChild("AnimeProfileClientModule"))
local setupShopClientModule = require(script.Parent:WaitForChild("AnimeShopClientModule"))
local setupRollFlowModule = require(script.Parent:WaitForChild("AnimeRollFlowModule"))

local function waitForChildOrError(parent, childName, timeout)
	local child = parent:WaitForChild(childName, timeout or 15)
	if not child then
		error(("Missing required object '%s' under %s"):format(childName, parent:GetFullName()))
	end
	return child
end

local config = require(waitForChildOrError(ReplicatedStorage, "AnimeSkinConfig"))
local bgmConfig = require(waitForChildOrError(ReplicatedStorage, "BgmConfig"))
local shopConfig = require(waitForChildOrError(ReplicatedStorage, "ShopConfig"))
local titleConfig = require(waitForChildOrError(ReplicatedStorage, "TitleConfig"))
local eventConfig = require(waitForChildOrError(ReplicatedStorage, "EventConfig"))
local craftConfig = require(waitForChildOrError(ReplicatedStorage, "CraftConfig"))
local dungeonConfig = require(waitForChildOrError(ReplicatedStorage, "DungeonConfig"))
local pvpConfig = require(waitForChildOrError(ReplicatedStorage, "PvpConfig"))
local seasonPassConfig = require(waitForChildOrError(ReplicatedStorage, "SeasonPassConfig"))
local updateLogConfig = require(waitForChildOrError(ReplicatedStorage, "UpdateLogConfig"))
local uiText = {
	Config = require(waitForChildOrError(ReplicatedStorage, "LocalizationConfig")),
}

local remotesFolder = waitForChildOrError(ReplicatedStorage, "Remotes")
local rollRemote = waitForChildOrError(remotesFolder, config.RemoteFunctionName)
local stateRemote = waitForChildOrError(remotesFolder, config.StateRemoteFunctionName)
local equipRemote = waitForChildOrError(remotesFolder, config.EquipRemoteFunctionName)
local profileRemote = waitForChildOrError(remotesFolder, config.ProfileRemoteFunctionName)
local purchaseRemote = waitForChildOrError(remotesFolder, config.PurchaseRemoteFunctionName)
local giftRemote = waitForChildOrError(remotesFolder, config.GiftRemoteFunctionName)
local tradeRemote = waitForChildOrError(remotesFolder, config.TradeRemoteFunctionName)
local craftRemote = waitForChildOrError(remotesFolder, config.CraftRemoteFunctionName)
local dungeonRemote = waitForChildOrError(remotesFolder, config.DungeonRemoteFunctionName)
local raidRemote = waitForChildOrError(remotesFolder, config.RaidRemoteFunctionName)
local pvpRemote = waitForChildOrError(remotesFolder, config.PvpRemoteFunctionName)
local seasonPassRemote = waitForChildOrError(remotesFolder, config.SeasonPassRemoteFunctionName)
local useItemRemote = waitForChildOrError(remotesFolder, config.UseItemRemoteFunctionName)
local equipTitleRemote = waitForChildOrError(remotesFolder, config.EquipTitleRemoteFunctionName)
local leaderboardRemote = waitForChildOrError(remotesFolder, config.LeaderboardRemoteFunctionName)
local adminRemote = waitForChildOrError(remotesFolder, config.AdminRemoteFunctionName)
local stateUpdatedRemote = waitForChildOrError(remotesFolder, config.StateUpdatedRemoteEventName)
local systemMessageRemote = waitForChildOrError(remotesFolder, config.SystemMessageRemoteEventName)
local modelFolder = waitForChildOrError(ReplicatedStorage, config.ModelFolderName)

local reelConfig = {
	CardWidth = 150,
	CardHeight = 132,
	CardGap = 18,
	CardCount = 26,
	StopIndex = 21,
}

local randomSource = Random.new()
local displayedModel
local rotationAngle = 0
local isRolling = false
local inventoryOpen = false
local currentTab = "Roll"
local activeShopTab = "UraharaShop"
local reelCards = {}
local activeCardFrame
local inventoryEntryFrames = {}
local equipEntryFrames = {}
local shopEntryFrames = {}
local updateEntryFrames = {}
local tradeCharacterEntryFrames = {}
local tradePlayerEntryFrames = {}
local selfState = nil
local viewedProfile = nil
local eventStateUpdatedAt = os.clock()
local currentBgmTrackIndex = 1
local currentBgmTrackId = nil
local currentSystemMessageToken = 0
local selectedTradeModelName = ""
local selectedTradeTargetUserId = nil
local isFetchingState = false
local selectedUpdateIndex = 1
local thumbnailCacheByUserId = {}
local autoRollEnabled = false
local quickRollEnabled = false
local uiVisible = true
local clearStandaloneViewport
local clearReelContainer
local worldDialogTypeToken = 0
local worldDialogTypingComplete = true
local suppressTradeAutoSync = false
local tradeAutoSyncToken = 0
local lastSyncedTradeOffer = nil
local tradeOfferDirty = false
local selectedDungeonTargetUnitId = nil
local selectedDungeonTeamSlotIndex = 1
local dungeonActionBusy = false
local selectedRaidLobbyId = nil
local selectedRaidCharacterModelName = ""
local selectedRaidMode = "Normal"
local raidActionBusy = false
local selectedPvpLobbyId = nil
local selectedPvpFormat = "1v1"
local selectedPvpLoadoutSlotIndex = 1
local selectedPvpTargetUnitId = nil
local pvpActionBusy = false
local inventoryViewMode = "Characters"
local leaderboardState = nil
local updateViewedProfileText
local dungeonUi = {
	PlayerCardRefs = {},
	EnemyCardRefs = {},
	TeamEntryFrames = {},
}
local inventoryUi = {
	IndexSortMode = "Rarity",
	IndexOwnedFilter = "All",
	IndexRarityFilter = "All",
	IndexSelectedModelName = "",
	IndexEntryFrames = {},
	IndexRewardFrames = {},
}
local systemMessageUi = {}
local shopUi = {
	Tabs = {},
}
local updatesUi = {}
local profileUi = {
	OnlinePlayerFrames = {},
	TitleButtons = {},
}
local tradeUi = {}
local tradeFns = {}
local shopFns = {}
local updatesFns = {}
local rollFns = {}
local rollUi = {}
local craftUi = {}
local seasonPassUi = {
	RewardFrames = {},
	BeginnerMissionFrames = {},
	Mode = "Season",
}
local raidUi = {
	ModeButtons = {},
	DefinitionButtons = {},
	LobbyEntryFrames = {},
	CharacterEntryFrames = {},
	MemberCardRefs = {},
	SelectedDefinitionId = "GojoRaid",
}
local pvpUi = {
	FormatButtons = {},
	LobbyEntryFrames = {},
	LoadoutEntryFrames = {},
	SelectedCardRefs = {},
	MyBattleCardRefs = {},
	OpponentBattleCardRefs = {},
}
local updateStateDrivenViews
local create
local showSystemMessage
local rootSizeConstraint
local headerTabScroll
local headerTabLayout
local currencyChipFrame
local updateProfileView
local updateRollHeader
local updateEventView
local rollFlowModule

dungeonUi.StatusIconDefinitions = {
	SkipTurn = {
		Id = "SkipTurn",
		Image = "rbxassetid://86726495703127",
		LabelJa = "\u{30BF}\u{30A4}\u{30E0}\u{30B9}\u{30C8}\u{30C3}\u{30D7}",
		LabelEn = "Time Stop",
		DescriptionJa = "\u{0031}\u{30BF}\u{30FC}\u{30F3}\u{306E}\u{9593}\u{3001}\u{884C}\u{52D5}\u{3067}\u{304D}\u{306A}\u{3044}\u{3002}",
		DescriptionEn = "Cannot act for 1 turn.",
	},
	AttackUp10 = {
		Id = "AttackUp10",
		Image = "rbxassetid://99583902994637",
		LabelJa = "ATK10%UP",
		LabelEn = "ATK +10%",
		DescriptionJa = "\u{653B}\u{6483}\u{529B}\u{304C}10%\u{4E0A}\u{6607}\u{3002}",
		DescriptionEn = "Attack power is increased by 10%.",
	},
	NextAttackUp10 = {
		Id = "NextAttackUp10",
		Image = "rbxassetid://77683750892372",
		LabelJa = "NEXTATK10%UP",
		LabelEn = "Next ATK +10%",
		DescriptionJa = "\u{6B21}\u{306E}\u{653B}\u{6483}\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{304C}10%\u{4E0A}\u{6607}\u{3002}",
		DescriptionEn = "The next attack deals 10% more damage.",
	},
	SpeedDown20 = {
		Id = "SpeedDown20",
		Image = "rbxassetid://100405451916555",
		LabelJa = "SPD20%DOWN",
		LabelEn = "SPD -20%",
		DescriptionJa = "\u{7D20}\u{65E9}\u{3055}\u{304C}20%\u{4F4E}\u{4E0B}\u{3002}",
		DescriptionEn = "Speed is reduced by 20%.",
	},
	NextAttackUp30Guard50 = {
		Id = "NextAttackUp30Guard50",
		Image = "rbxassetid://136388798073464",
		LabelJa = "NEXTATK30%UP DMGCUT50%",
		LabelEn = "Next ATK +30% / Guard 50%",
		DescriptionJa = "\u{6B21}\u{306E}\u{653B}\u{6483}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{304C}30%\u{4E0A}\u{6607}\u{3057}\u{3001}\u{6B21}\u{306B}\u{53D7}\u{3051}\u{308B}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3092}50%\u{8EFD}\u{6E1B}\u{3002}",
		DescriptionEn = "The next attack deals 30% more damage, and the next incoming hit is reduced by 50%.",
	},
	AttackDown10 = {
		Id = "AttackDown10",
		Image = "rbxassetid://139149430344852",
		LabelJa = "ATK10%DOWN",
		LabelEn = "ATK -10%",
		DescriptionJa = "\u{653B}\u{6483}\u{529B}\u{304C}10%\u{4F4E}\u{4E0B}\u{3002}",
		DescriptionEn = "Attack power is reduced by 10%.",
	},
	Heal10Guard10 = {
		Id = "Heal10Guard10",
		Image = "rbxassetid://107465422081366",
		LabelJa = "HEAL10%DMGCUT10%",
		LabelEn = "Heal 10% / Guard 10%",
		DescriptionJa = "\u{4F53}\u{529B}\u{3092}10%\u{56DE}\u{5FA9}\u{3057}\u{3001}\u{6B21}\u{306B}\u{53D7}\u{3051}\u{308B}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{3092}10%\u{8EFD}\u{6E1B}\u{3002}",
		DescriptionEn = "Recovers 10% HP and reduces the next incoming hit by 10%.",
	},
	NormalAttack125 = {
		Id = "NormalAttack125",
		Image = "rbxassetid://106092654713132",
		LabelJa = "NORMALATK125%",
		LabelEn = "Normal ATK 125%",
		DescriptionJa = "\u{6B21}\u{306E}\u{901A}\u{5E38}\u{653B}\u{6483}\u{306E}\u{30C0}\u{30E1}\u{30FC}\u{30B8}\u{304C}125%\u{306B}\u{5F37}\u{5316}\u{3055}\u{308C}\u{308B}\u{3002}",
		DescriptionEn = "The next normal attack is boosted to 125% damage.",
	},
	Frozen = {
		Id = "Frozen",
		Image = "rbxassetid://124440562154881",
		LabelJa = "\u{51CD}\u{7D50}",
		LabelEn = "Frozen",
		DescriptionJa = "\u{5F8C}\u{3067}\u{30EB}\u{30AD}\u{30A2}\u{306E}\u{6280}\u{3067}\u{4F7F}\u{3046}\u{4E88}\u{5B9A}\u{306E}\u{72B6}\u{614B}\u{7570}\u{5E38}\u{3002}",
		DescriptionEn = "Reserved for Rukia's future skill effect.",
	},
}

function dungeonUi.ClearStatusIcons(frame)
	if not frame then
		return
	end
	for _, child in ipairs(frame:GetChildren()) do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
end

function dungeonUi.AddStatusIcon(frame, iconDefinition)
	if not frame or not iconDefinition then
		return
	end

	local iconHolder = create("ImageButton", {
		Name = iconDefinition.Id,
		BackgroundColor3 = Color3.fromRGB(15, 23, 42),
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(30, 30),
		AutoButtonColor = false,
		Image = "",
		Parent = frame,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 6),
		Parent = iconHolder,
	})

	create("UIStroke", {
		Color = Color3.fromRGB(71, 85, 105),
		Transparency = 0.2,
		Thickness = 1,
		Parent = iconHolder,
	})

	local iconImage = create("ImageLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(24, 24),
		Image = iconDefinition.Image,
		ScaleType = Enum.ScaleType.Fit,
		Parent = iconHolder,
	})

	pcall(function()
		iconImage:SetAttribute("StatusLabelJa", iconDefinition.LabelJa)
		iconImage:SetAttribute("StatusLabelEn", iconDefinition.LabelEn)
	end)

	if iconDefinition.DescriptionJa or iconDefinition.DescriptionEn then
		local function showIconTooltip()
			if not showSystemMessage then
				return
			end
			local title = uiText.GetLanguage() == "en" and (iconDefinition.LabelEn or iconDefinition.LabelJa or "") or (iconDefinition.LabelJa or iconDefinition.LabelEn or "")
			local body = uiText.GetLanguage() == "en" and (iconDefinition.DescriptionEn or iconDefinition.DescriptionJa or "") or (iconDefinition.DescriptionJa or iconDefinition.DescriptionEn or "")
			if title ~= "" and body ~= "" then
				showSystemMessage(title, body, Color3.fromRGB(56, 189, 248))
			end
		end

		iconHolder.MouseEnter:Connect(showIconTooltip)
		iconHolder.TouchLongPress:Connect(function(_, state)
			if state == Enum.UserInputState.Begin then
				showIconTooltip()
			end
		end)
	end
end

function dungeonUi.UpdateStatusIcons(cardRef, unitData)
	local statusIconsFrame = cardRef and cardRef.StatusIconsFrame
	dungeonUi.ClearStatusIcons(statusIconsFrame)
	if not statusIconsFrame or not unitData then
		return
	end

	local attackBuffPercent = unitData.AttackBuffPercent or 0
	local speedBuffPercent = unitData.SpeedBuffPercent or 0
	local nextDamageBonusPercent = unitData.NextDamageBonusPercent or 0
	local nextDamageReductionPercent = unitData.NextDamageReductionPercent or 0
	local normalAttackMultiplierPercent = unitData.NormalAttackMultiplierPercent or 0
	local skipTurnCount = unitData.SkipTurnCount or 0
	local frozenTurnCount = unitData.FrozenTurnCount or 0

	if skipTurnCount > 0 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.SkipTurn)
	end
	if frozenTurnCount > 0 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.Frozen)
	end
	if attackBuffPercent >= 10 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.AttackUp10)
	end
	if speedBuffPercent <= -20 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.SpeedDown20)
	end
	if attackBuffPercent <= -10 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.AttackDown10)
	end
	if nextDamageBonusPercent >= 30 and nextDamageReductionPercent >= 50 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.NextAttackUp30Guard50)
	elseif nextDamageBonusPercent >= 10 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.NextAttackUp10)
	elseif nextDamageReductionPercent >= 10 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.Heal10Guard10)
	end
	if normalAttackMultiplierPercent >= 25 then
		dungeonUi.AddStatusIcon(statusIconsFrame, dungeonUi.StatusIconDefinitions.NormalAttack125)
	end
end

local function normalizeAssetUri(value)
	if type(value) ~= "string" then
		return value
	end
	local stringValue = value :: string
	if stringValue == "" then
		return stringValue
	end
	if string.match(stringValue, "^rbxassetid://%d+$") then
		return stringValue
	end
	local directId = string.match(stringValue, "^(%d+)$")
	if directId then
		return "rbxassetid://" .. directId
	end
	local assetId = string.match(stringValue, "[%?&]id=(%d+)")
	if assetId then
		return "rbxassetid://" .. assetId
	end
	return stringValue
end

create = function(instanceType, properties)
	local instance = Instance.new(instanceType)
	for key, value in pairs(properties) do
		if key == "Image" or key == "SoundId" then
			value = normalizeAssetUri(value)
		end
		instance[key] = value
	end
	return instance
end

function uiText.Text(jaText, enText)
	if uiText.GetLanguage() == "en" then
		return enText
	end
	return jaText
end

function uiText.Translate(text)
	local mapping = uiText.Config.GetStaticMap()[text]
	if mapping then
		return mapping[uiText.GetLanguage()] or text
	end

	for _, variant in pairs(uiText.Config.GetStaticMap()) do
		if text == variant.ja or text == variant.en then
			return variant[uiText.GetLanguage()] or text
		end
	end

	return text
end

uiText.CharacterByModelName = {}
uiText.EventById = {}
uiText.ItemById = titleConfig.ItemDefinitions
uiText.CurrencyById = titleConfig.CurrencyDefinitions or {}
uiText.TitleById = {}
uiText.CraftRecipeById = {}
uiText.CraftObjectiveById = {}
uiText.DungeonStageById = {}
uiText.SeasonMissionById = {}
uiText.BeginnerMissionById = {}

local function registerCharacterEntries(entries)
	for _, entry in ipairs(entries or {}) do
		uiText.CharacterByModelName[entry.ModelName] = entry
	end
end

registerCharacterEntries(config.GetCharacters())
registerCharacterEntries(require(waitForChildOrError(ReplicatedStorage, "ShinigamiEventCharacters")))
registerCharacterEntries(require(waitForChildOrError(ReplicatedStorage, "TimeStopEventCharacters")))

for _, titleEntry in ipairs(titleConfig.GetTitles()) do
	uiText.TitleById[titleEntry.Id] = titleEntry
end

for _, timedEvent in ipairs(eventConfig.GetTimedEvents()) do
	uiText.EventById[timedEvent.Id] = timedEvent
	if timedEvent.RareVariantId then
		uiText.EventById[timedEvent.RareVariantId] = {
			Id = timedEvent.RareVariantId,
			DisplayName = timedEvent.RareVariantDisplayName or timedEvent.DisplayName,
			DisplayNameEn = timedEvent.RareVariantDisplayNameEn or timedEvent.RareVariantDisplayName or timedEvent.DisplayNameEn,
			Description = timedEvent.RareVariantDescription or timedEvent.Description,
			DescriptionEn = timedEvent.RareVariantDescriptionEn or timedEvent.RareVariantDescription or timedEvent.DescriptionEn,
		}
	end
end

for _, permanentEvent in ipairs(eventConfig.GetPermanentEvents()) do
	uiText.EventById[permanentEvent.Id] = permanentEvent
end

for _, recipe in ipairs(craftConfig.GetRecipes()) do
	uiText.CraftRecipeById[recipe.Id] = recipe
	for _, objective in ipairs((recipe.Quest and recipe.Quest.Objectives) or {}) do
		uiText.CraftObjectiveById[objective.Id] = objective
	end
end

for _, stage in ipairs(dungeonConfig.Stages or {}) do
	uiText.DungeonStageById[stage.Id] = stage
end

function dungeonUi.GetStageList()
	return dungeonConfig.Stages or {}
end

function dungeonUi.GetSelectedStage()
	local stages = dungeonUi.GetStageList()
	if #stages == 0 then
		return nil, 0, 0
	end
	local selectedId = dungeonUi.SelectedStageId or ""
	for index, stage in ipairs(stages) do
		if stage.Id == selectedId then
			return stage, index, #stages
		end
	end
	dungeonUi.SelectedStageId = stages[1].Id
	return stages[1], 1, #stages
end

function dungeonUi.StepStage(delta)
	local stages = dungeonUi.GetStageList()
	if #stages == 0 then
		return
	end
	local _, currentIndex = dungeonUi.GetSelectedStage()
	local nextIndex = ((currentIndex - 1 + delta) % #stages) + 1
	dungeonUi.SelectedStageId = stages[nextIndex].Id
end

for _, mission in ipairs(seasonPassConfig.GetDailyMissionPool()) do
	uiText.SeasonMissionById[mission.Id] = mission
end

for _, mission in ipairs(require(waitForChildOrError(ReplicatedStorage, "BeginnerMissionConfig")).GetMissions()) do
	uiText.BeginnerMissionById[mission.Id] = mission
end

function uiText.GetDefaultLanguage()
	local localeId = ""

	pcall(function()
		localeId = LocalizationService.RobloxLocaleId or ""
	end)
	pcall(function()
		if localeId == "" then
			localeId = LocalizationService.SystemLocaleId or ""
		end
	end)
	return uiText.Config.GetLanguageFromLocale(localeId, nil)
end

uiText.DefaultLanguage = uiText.GetDefaultLanguage()

function uiText.GetLanguage()
	if selfState and selfState.Profile and (selfState.Profile.Language == "en" or selfState.Profile.Language == "ja") then
		return selfState.Profile.Language
	end
	return uiText.DefaultLanguage or "en"
end

function uiText.Pick(entry, fieldName, fallback)
	return uiText.Config.Pick(entry, fieldName, uiText.GetLanguage(), fallback)
end

function uiText.PickArray(entry, fieldName)
	return uiText.Config.PickArray(entry, fieldName, uiText.GetLanguage())
end

function uiText.GetCharacterDisplayName(modelName, fallback)
	return uiText.Pick(uiText.CharacterByModelName[modelName or ""], "DisplayName", fallback or modelName or "")
end

function uiText.NormalizeLegacyCharacterNames(text)
	if type(text) ~= "string" or text == "" then
		return text
	end

	local normalized = text
	local replacements = {
		["金木研"] = "白喰カネト",
		["Kaneki Ken"] = "Kaneto Whitefang",
		["めぐみん"] = "紅魔メグラ",
		["Megumin"] = "Megra Crimsonhex",
		["市丸ギン"] = "銀裂シロウ",
		["Gin Ichimaru"] = "Shiro Ginretsu",
		["森羅日下部"] = "焔脚シンラ",
		["Shinra Kusakabe"] = "Shinra Flameheel",
		["新門紅丸"] = "紅門アカツキ",
		["Benimaru Shinmon"] = "Akatsuki Kurenomon",
		["釘崎野薔薇"] = "釘咲バラカ",
		["釘崎ノバラ"] = "釘咲バラカ",
		["Nobara Kugi"] = "Baraka Kugisaki",
		["虎杖悠仁"] = "虎堂ユウマ",
		["Yuji Itadori"] = "Yuma Torado",
		["五条悟"] = "白目ソラト",
		["Gojo So"] = "Sorato Whitegaze",
		["浦原喜助"] = "浦見キスケ",
		["Kisuke Urahara"] = "Kisuke Urami",
		["ヒンメル"] = "蒼剣ヒカル",
		["Himmel Sky"] = "Hikaru Blueblade",
		["フェルン"] = "紫杖フェリア",
		["Archive Fern"] = "Feria Violetwand",
		["フリーレン"] = "古杖フリナ",
		["Ancient Mage F"] = "Frina Oldwand",
		["朽木白哉"] = "白楼レンヤ",
		["Byakuya Kuchiki"] = "Renya Hakuro",
		["リムル"] = "蒼粘リムラ",
		["Rimuru"] = "Rimra Slimeborne",
	}

	for legacyName, safeName in pairs(replacements) do
		normalized = normalized:gsub(legacyName, safeName)
	end

	return normalized
end

function uiText.GetCharacterQuote(modelName, fallback)
	return uiText.Pick(uiText.CharacterByModelName[modelName or ""], "Quote", fallback or "")
end

function uiText.GetCharacterSkillDescription(modelName, fallback)
	local characterEntry = uiText.CharacterByModelName[modelName or ""]
	return uiText.Pick(characterEntry and characterEntry.Skill, "Description", fallback or "")
end

function uiText.GetCharacterSkillName(modelName, fallback)
	local characterEntry = uiText.CharacterByModelName[modelName or ""]
	return uiText.Pick(characterEntry and characterEntry.Skill, "Name", fallback or "")
end

function uiText.GetItemDisplayName(itemId, fallback)
	return uiText.Pick(uiText.ItemById[itemId or ""], "DisplayName", fallback or itemId or "")
end

function uiText.GetItemDescription(itemId, fallback)
	return uiText.Pick(uiText.ItemById[itemId or ""], "Description", fallback or "")
end

function uiText.GetCurrencyDisplayName(currencyName, fallback)
	return uiText.Pick(uiText.CurrencyById[currencyName or ""], "DisplayName", fallback or currencyName or "")
end

function uiText.GetCurrencyIcon(currencyName)
	local definition = uiText.CurrencyById[currencyName or ""]
	return definition and definition.IconImage or ""
end

function uiText.GetTitleDisplayName(titleId, fallback)
	return uiText.Pick(uiText.TitleById[titleId or ""], "DisplayName", fallback or titleId or "")
end

function uiText.GetTitleDescription(titleId, fallback)
	return uiText.Pick(uiText.TitleById[titleId or ""], "Description", fallback or "")
end

function uiText.GetTitleUnlockDescription(titleId, fallback)
	return uiText.Pick(uiText.TitleById[titleId or ""], "UnlockDescription", fallback or "")
end

function uiText.GetEventDisplayName(eventId, fallback)
	return uiText.Pick(uiText.EventById[eventId or ""], "DisplayName", fallback or eventId or "")
end

function uiText.GetEventDescription(eventId, fallback)
	return uiText.Pick(uiText.EventById[eventId or ""], "Description", fallback or "")
end

function uiText.GetRecipeDisplayName(recipeId, fallback)
	return uiText.Pick(uiText.CraftRecipeById[recipeId or ""], "DisplayName", fallback or recipeId or "")
end

function uiText.GetRecipeDescription(recipeId, fallback)
	return uiText.Pick(uiText.CraftRecipeById[recipeId or ""], "Description", fallback or "")
end

function uiText.GetCraftObjectiveDisplayName(objectiveId, fallback)
	return uiText.Pick(uiText.CraftObjectiveById[objectiveId or ""], "DisplayName", fallback or objectiveId or "")
end

function uiText.GetDungeonStageDisplayName(stageId, fallback)
	return uiText.Pick(uiText.DungeonStageById[stageId or ""], "DisplayName", fallback or stageId or "")
end

function uiText.GetDungeonStageDescription(stageId, fallback)
	return uiText.Pick(uiText.DungeonStageById[stageId or ""], "Description", fallback or "")
end

function uiText.LocalizeCharacterPayload(entry)
	if type(entry) ~= "table" then
		return entry
	end

	if entry.ModelName and entry.ModelName ~= "" then
		entry.DisplayName = uiText.GetCharacterDisplayName(entry.ModelName, entry.DisplayName)
		entry.Quote = uiText.GetCharacterQuote(entry.ModelName, entry.Quote)
		if entry.SkillName ~= nil then
			entry.SkillName = uiText.GetCharacterSkillName(entry.ModelName, entry.SkillName)
		end
		if entry.SkillDescription ~= nil then
			entry.SkillDescription = uiText.GetCharacterSkillDescription(entry.ModelName, entry.SkillDescription)
		end
	end

	if entry.SourceEventId and entry.SourceEventId ~= "" then
		entry.SourceEventName = uiText.GetEventDisplayName(entry.SourceEventId, entry.SourceEventName)
	end

	return entry
end

function uiText.LocalizeProfileSummary(profile)
	if type(profile) ~= "table" then
		return profile
	end

	profile.EquippedDisplayName = uiText.GetCharacterDisplayName(profile.EquippedModelName, profile.EquippedDisplayName)
	profile.EquippedSkillName = uiText.GetCharacterSkillName(profile.EquippedModelName, profile.EquippedSkillName)
	profile.EquippedTitleName = uiText.GetTitleDisplayName(profile.EquippedTitleId, profile.EquippedTitleName)
	profile.EquippedTitleDescription = uiText.GetTitleDescription(profile.EquippedTitleId, profile.EquippedTitleDescription)
	return profile
end

function uiText.LocalizeInventoryPayload(inventory)
	if type(inventory) ~= "table" then
		return inventory
	end

	for _, entry in ipairs(inventory.Entries or {}) do
		uiText.LocalizeCharacterPayload(entry)
	end

	local itemPayload = inventory.Items
	if itemPayload and type(itemPayload) == "table" then
		for _, itemEntry in ipairs(itemPayload.Entries or {}) do
			itemEntry.DisplayName = uiText.GetItemDisplayName(itemEntry.ItemId, itemEntry.DisplayName)
			itemEntry.Description = uiText.GetItemDescription(itemEntry.ItemId, itemEntry.Description)
		end
	end

	for _, titleEntry in ipairs(inventory.Titles or {}) do
		titleEntry.DisplayName = uiText.GetTitleDisplayName(titleEntry.Id, titleEntry.DisplayName)
		titleEntry.Description = uiText.GetTitleDescription(titleEntry.Id, titleEntry.Description)
		titleEntry.UnlockDescription = uiText.GetTitleUnlockDescription(titleEntry.Id, titleEntry.UnlockDescription)
	end

	for _, giftEntry in ipairs(inventory.Gifts or {}) do
		if giftEntry.ItemId and giftEntry.ItemId ~= "" then
			giftEntry.ItemDisplayName = uiText.GetItemDisplayName(giftEntry.ItemId, giftEntry.ItemDisplayName)
		end
	end

	return inventory
end

function uiText.LocalizeCraftState(craftState)
	if type(craftState) ~= "table" then
		return craftState
	end

	for _, recipe in ipairs(craftState.Recipes or {}) do
		recipe.DisplayName = uiText.GetRecipeDisplayName(recipe.Id, recipe.DisplayName)
		recipe.Description = uiText.GetRecipeDescription(recipe.Id, recipe.Description)
		if recipe.ResultModelName and recipe.ResultModelName ~= "" then
			recipe.ResultDisplayName = uiText.GetCharacterDisplayName(recipe.ResultModelName, recipe.ResultDisplayName or recipe.ResultItemDisplayName or recipe.DisplayName)
		else
			recipe.ResultItemDisplayName = uiText.GetItemDisplayName(recipe.ResultItemId, recipe.ResultItemDisplayName)
			recipe.ResultDisplayName = recipe.ResultItemDisplayName
		end
		for _, requirement in ipairs(recipe.RequiredCharacters or {}) do
			uiText.LocalizeCharacterPayload(requirement)
		end
		for _, requirement in ipairs(recipe.RequiredItems or {}) do
			requirement.DisplayName = uiText.GetItemDisplayName(requirement.ItemId, requirement.DisplayName)
		end
		if recipe.Quest then
			recipe.Quest.DisplayName = uiText.Pick(recipe.Quest, "DisplayName", recipe.Quest.DisplayName)
			recipe.Quest.RewardDisplayName = uiText.GetCharacterDisplayName(recipe.Quest.RewardModelName, recipe.Quest.RewardDisplayName)
			for _, objective in ipairs(recipe.Quest.Objectives or {}) do
				objective.DisplayName = uiText.GetCraftObjectiveDisplayName(objective.Id, objective.DisplayName)
			end
		end
	end

	return craftState
end

function uiText.LocalizeEventState(eventState)
	if type(eventState) ~= "table" then
		return eventState
	end

	if eventState.ActiveEventId and eventState.ActiveEventId ~= "" then
		eventState.ActiveEventName = uiText.GetEventDisplayName(eventState.ActiveEventId, eventState.ActiveEventName)
		eventState.Description = uiText.GetEventDescription(eventState.ActiveEventId, eventState.Description)
	end
	if eventState.NextEventId and eventState.NextEventId ~= "" then
		eventState.NextEventName = uiText.GetEventDisplayName(eventState.NextEventId, eventState.NextEventName)
	end
	return eventState
end

function uiText.LocalizeDungeonState(dungeonState)
	if type(dungeonState) ~= "table" then
		return dungeonState
	end

	dungeonState.StageDisplayName = uiText.GetDungeonStageDisplayName(dungeonState.StageId, dungeonState.StageDisplayName)
	dungeonState.Description = uiText.GetDungeonStageDescription(dungeonState.StageId, dungeonState.Description)
	dungeonState.RewardDisplayName = uiText.GetCharacterDisplayName(dungeonState.RewardModelName, dungeonState.RewardDisplayName)
	for _, reward in ipairs(dungeonState.ExtraRewardPreview or {}) do
		if reward.ItemId and reward.ItemId ~= "" then
			reward.DisplayName = uiText.GetItemDisplayName(reward.ItemId, reward.DisplayName)
		elseif reward.Currency and reward.Currency ~= "" then
			reward.DisplayName = uiText.GetCurrencyDisplayName(reward.Currency, reward.DisplayName)
		end
	end
	for _, entry in ipairs(dungeonState.SuggestedTeam or {}) do
		uiText.LocalizeCharacterPayload(entry)
	end
	for _, entry in ipairs(dungeonState.AvailableTeam or {}) do
		uiText.LocalizeCharacterPayload(entry)
	end
	for _, entry in ipairs(dungeonState.EnemyPreview or {}) do
		uiText.LocalizeCharacterPayload(entry)
	end
	if dungeonState.RewardResult then
		dungeonState.RewardResult.RewardDisplayName = uiText.GetCharacterDisplayName(
			dungeonState.RewardResult.RewardModelName,
			dungeonState.RewardResult.RewardDisplayName
		)
		for _, reward in ipairs(dungeonState.RewardResult.ExtraRewards or {}) do
			if reward.ItemId and reward.ItemId ~= "" then
				reward.DisplayName = uiText.GetItemDisplayName(reward.ItemId, reward.DisplayName)
			elseif reward.Currency and reward.Currency ~= "" then
				reward.DisplayName = uiText.GetCurrencyDisplayName(reward.Currency, reward.DisplayName)
			end
		end
	end
	for _, unit in ipairs((dungeonState.Battle and dungeonState.Battle.PlayerTeam) or {}) do
		uiText.LocalizeCharacterPayload(unit)
	end
	for _, unit in ipairs((dungeonState.Battle and dungeonState.Battle.EnemyTeam) or {}) do
		uiText.LocalizeCharacterPayload(unit)
	end
	return dungeonState
end

function uiText.LocalizeRaidState(raidState)
	if type(raidState) ~= "table" then
		return raidState
	end

	local currentRaidState = raidState.CurrentRaid
	if type(currentRaidState) ~= "table" then
		return raidState
	end

	currentRaidState.BossDisplayName = uiText.GetCharacterDisplayName(currentRaidState.BossModelName, currentRaidState.BossDisplayName)
	for _, member in ipairs(currentRaidState.Members or {}) do
		member.SelectedDisplayName = uiText.GetCharacterDisplayName(member.SelectedModelName, member.SelectedDisplayName)
	end
	if currentRaidState.Battle then
		currentRaidState.Battle.BossDisplayName = uiText.GetCharacterDisplayName(currentRaidState.BossModelName, currentRaidState.Battle.BossDisplayName)
		currentRaidState.Battle.CurrentActorName = uiText.GetCharacterDisplayName("", currentRaidState.Battle.CurrentActorName)
		for _, unit in ipairs(currentRaidState.Battle.PlayerTeam or {}) do
			uiText.LocalizeCharacterPayload(unit)
		end
		for _, unit in ipairs(currentRaidState.Battle.EnemyTeam or {}) do
			uiText.LocalizeCharacterPayload(unit)
		end
		if currentRaidState.Battle.RewardResult then
			currentRaidState.Battle.RewardResult.RewardDisplayName = uiText.GetCharacterDisplayName(
				currentRaidState.Battle.RewardResult.RewardModelName,
				currentRaidState.Battle.RewardResult.RewardDisplayName
			)
		end
	end

	return raidState
end

function uiText.LocalizePvpState(pvpState)
	if type(pvpState) ~= "table" then
		return pvpState
	end

	for _, entry in ipairs(pvpState.SelectedLoadout or {}) do
		uiText.LocalizeCharacterPayload(entry)
	end
	for _, entry in ipairs(pvpState.AvailableLoadout or {}) do
		uiText.LocalizeCharacterPayload(entry)
	end
	for _, lobbyEntry in ipairs(pvpState.Lobbies or {}) do
		lobbyEntry.FormatDisplayName = lobbyEntry.Format == "2v2" and "2v2" or "1v1"
	end

	local currentLobby = pvpState.CurrentLobby
	if type(currentLobby) == "table" then
		for _, member in ipairs(currentLobby.Members or {}) do
			for _, entry in ipairs(member.SelectedLoadout or {}) do
				uiText.LocalizeCharacterPayload(entry)
			end
		end
		local battle = currentLobby.Battle
		if type(battle) == "table" then
			for _, entry in ipairs(battle.MyTeam or {}) do
				uiText.LocalizeCharacterPayload(entry)
			end
			for _, entry in ipairs(battle.OpponentTeam or {}) do
				uiText.LocalizeCharacterPayload(entry)
			end
		end
	end

	return pvpState
end

function uiText.LocalizeSeasonPassState(seasonPassState)
	if type(seasonPassState) ~= "table" then
		return seasonPassState
	end

	for _, mission in ipairs(seasonPassState.DailyMissions or {}) do
		mission.DisplayName = uiText.Pick(uiText.SeasonMissionById[mission.Id or ""], "DisplayName", mission.DisplayName or mission.Id or "")
	end

	for _, rewardEntry in ipairs(seasonPassState.Rewards or {}) do
		local reward = rewardEntry.Reward
		if type(reward) == "table" then
			if reward.Type == "Character" then
				reward.DisplayName = uiText.GetCharacterDisplayName(reward.ModelName, reward.DisplayName)
			elseif reward.Type == "Item" then
				reward.DisplayName = uiText.GetItemDisplayName(reward.ItemId, reward.DisplayName)
			elseif reward.Type == "Title" then
				reward.DisplayName = uiText.GetTitleDisplayName(reward.TitleId or reward.RewardTitleId, reward.DisplayName)
			elseif reward.Type == "Currency" then
				reward.DisplayName = uiText.GetCurrencyDisplayName(reward.Currency, reward.Currency or "Currency")
			end
		end
	end

	return seasonPassState
end

function uiText.LocalizeBeginnerMissionState(beginnerState)
	if type(beginnerState) ~= "table" then
		return beginnerState
	end

	for _, mission in ipairs(beginnerState.Missions or {}) do
		mission.DisplayName = uiText.Pick(uiText.BeginnerMissionById[mission.Id or ""], "DisplayName", mission.DisplayName or mission.Id or "")
		for _, reward in ipairs(mission.Rewards or {}) do
			if reward.Type == "Character" then
				reward.DisplayName = uiText.GetCharacterDisplayName(reward.ModelName, reward.DisplayName)
			elseif reward.Type == "Item" then
				reward.DisplayName = uiText.GetItemDisplayName(reward.ItemId, reward.DisplayName)
			elseif reward.Type == "Currency" then
				reward.DisplayName = uiText.GetCurrencyDisplayName(reward.Currency, reward.Currency or "Currency")
			end
		end
	end

	for _, reward in ipairs(beginnerState.CompletionRewards or {}) do
		if reward.Type == "Character" then
			reward.DisplayName = uiText.GetCharacterDisplayName(reward.ModelName, reward.DisplayName)
		elseif reward.Type == "Item" then
			reward.DisplayName = uiText.GetItemDisplayName(reward.ItemId, reward.DisplayName)
		elseif reward.Type == "Currency" then
			reward.DisplayName = uiText.GetCurrencyDisplayName(reward.Currency, reward.Currency or "Currency")
		end
	end

	return beginnerState
end

function uiText.LocalizeIndexState(indexState)
	if type(indexState) ~= "table" then
		return indexState
	end

	for _, entry in ipairs(indexState.Entries or {}) do
		uiText.LocalizeCharacterPayload(entry)
		entry.AcquisitionMethod = uiText.GetLanguage() == "ja"
			and (entry.AcquisitionMethod or "")
			or (entry.AcquisitionMethodEn or entry.AcquisitionMethod or "")
	end

	for _, rewardEntry in ipairs(indexState.Rewards or {}) do
		for _, reward in ipairs(rewardEntry.Rewards or {}) do
			if reward.Type == "Character" then
				reward.DisplayName = uiText.GetCharacterDisplayName(reward.ModelName, reward.DisplayName)
			elseif reward.Type == "Item" then
				reward.DisplayName = uiText.GetItemDisplayName(reward.ItemId, reward.DisplayName)
			elseif reward.Type == "Currency" then
				reward.DisplayName = uiText.GetCurrencyDisplayName(reward.Currency, reward.Currency or "Currency")
			elseif reward.Type == "Title" then
				reward.DisplayName = uiText.GetTitleDisplayName(reward.TitleId or reward.RewardTitleId, reward.DisplayName)
			end
		end
	end

	return indexState
end

function uiText.LocalizeViewedProfile(profile)
	return uiText.LocalizeProfileSummary(profile)
end

function uiText.LocalizeState(state)
	if type(state) ~= "table" then
		return state
	end

	uiText.LocalizeProfileSummary(state.Profile)
	uiText.LocalizeInventoryPayload(state.Inventory)
	uiText.LocalizeCraftState(state.CraftState)
	uiText.LocalizeEventState(state.EventState)
	uiText.LocalizeDungeonState(state.DungeonState)
	uiText.LocalizeRaidState(state.RaidState)
	uiText.LocalizePvpState(state.PvpState)
	uiText.LocalizeSeasonPassState(state.SeasonPassState)
	uiText.LocalizeBeginnerMissionState(state.BeginnerMissionState)
	uiText.LocalizeIndexState(state.IndexState)
	return state
end

function uiText.LocalizeRollResponse(response)
	if type(response) ~= "table" then
		return response
	end

	uiText.LocalizeCharacterPayload(response)
	if response.State then
		uiText.LocalizeState(response.State)
	end
	return response
end

local function setSelfState(newState)
	selfState = newState
	if selfState then
		uiText.LocalizeState(selfState)
	end
end

local screenGui = create("ScreenGui", {
	Name = "AnimeSkinRollGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	Parent = playerGui,
})

rollUi.WorldDialogEvent = create("BindableEvent", {
	Name = "AnimeWorldPromptEvent",
	Parent = screenGui,
})

rollUi.Cinematic = {}

rollUi.Cinematic.Overlay = create("Frame", {
	Name = "RareCinematicOverlay",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(2, 6, 16),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 180,
	Parent = screenGui,
})

rollUi.Cinematic.Wash = create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 181,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.CenterRing = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.44),
	Size = UDim2.fromOffset(240, 240),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 182,
	Parent = rollUi.Cinematic.Overlay,
})

create("UICorner", {
	CornerRadius = UDim.new(1, 0),
	Parent = rollUi.Cinematic.CenterRing,
})

create("UIStroke", {
	Color = Color3.fromRGB(250, 204, 21),
	Thickness = 5,
	Transparency = 0.08,
	Parent = rollUi.Cinematic.CenterRing,
})

rollUi.Cinematic.HourHand = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(8, 64),
	BackgroundColor3 = Color3.fromRGB(250, 204, 21),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 183,
	Parent = rollUi.Cinematic.CenterRing,
})

rollUi.Cinematic.MinuteHand = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(4, 98),
	BackgroundColor3 = Color3.fromRGB(255, 241, 180),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 183,
	Parent = rollUi.Cinematic.CenterRing,
})

rollUi.Cinematic.ClockLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.8),
	Size = UDim2.fromOffset(280, 28),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 230, 138),
	TextSize = 24,
	TextStrokeTransparency = 0.35,
	Visible = false,
	ZIndex = 184,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.CrackContainer = create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 185,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.CrackImage = create("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "",
	ImageTransparency = 1,
	ScaleType = Enum.ScaleType.Stretch,
	Visible = false,
	ZIndex = 186,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.BoomImage = create("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.37),
	Size = UDim2.fromOffset(420, 180),
	BackgroundTransparency = 1,
	Image = "",
	ImageTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
	ZIndex = 189,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.Mask = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(120, 120),
	BackgroundColor3 = Color3.fromRGB(245, 245, 245),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 186,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.MaskImage = create("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "",
	ImageTransparency = 0,
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
	ZIndex = 187,
	Parent = rollUi.Cinematic.Mask,
})

create("UICorner", {
	CornerRadius = UDim.new(1, 0),
	Parent = rollUi.Cinematic.Mask,
})

create("UIStroke", {
	Color = Color3.fromRGB(255, 255, 255),
	Thickness = 2,
	Transparency = 0.1,
	Parent = rollUi.Cinematic.Mask,
})

rollUi.Cinematic.MaskLeftEye = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.35, 0, 0.43, 0),
	Size = UDim2.fromOffset(26, 10),
	Rotation = -18,
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	Visible = true,
	ZIndex = 187,
	Parent = rollUi.Cinematic.Mask,
})

rollUi.Cinematic.MaskRightEye = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.65, 0, 0.43, 0),
	Size = UDim2.fromOffset(26, 10),
	Rotation = 18,
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	Visible = true,
	ZIndex = 187,
	Parent = rollUi.Cinematic.Mask,
})

rollUi.Cinematic.Birds = {}
for birdIndex = 1, 4 do
	rollUi.Cinematic.Birds[birdIndex] = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.2 + (birdIndex * 0.12), 0.5),
		Size = UDim2.fromOffset(28, 28),
		Rotation = 45,
		BackgroundColor3 = Color3.fromRGB(220, 38, 38),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 186,
		Parent = rollUi.Cinematic.Overlay,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 8),
		Parent = rollUi.Cinematic.Birds[birdIndex],
	})
end

rollUi.Cinematic.Viewport = create("ViewportFrame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.54),
	Size = UDim2.fromOffset(340, 340),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(255, 255, 255),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-0.5, -1, -0.7),
	Visible = false,
	ZIndex = 188,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.MorphClip = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0.54, 170),
	Size = UDim2.fromOffset(340, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 188,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.MorphViewport = create("ViewportFrame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 1),
	Size = UDim2.fromOffset(340, 340),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(255, 255, 255),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-0.5, -1, -0.7),
	Visible = false,
	ZIndex = 189,
	Parent = rollUi.Cinematic.MorphClip,
})

rollUi.Cinematic.NameLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.9),
	Size = UDim2.fromOffset(620, 46),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 34,
	TextStrokeTransparency = 0.2,
	Visible = false,
	ZIndex = 189,
	Parent = rollUi.Cinematic.Overlay,
})

rollUi.Cinematic.SubtitleLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.96),
	Size = UDim2.fromOffset(620, 24),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(191, 219, 254),
	TextSize = 18,
	TextStrokeTransparency = 0.35,
	Visible = false,
	ZIndex = 189,
	Parent = rollUi.Cinematic.Overlay,
})

local rootFrame = create("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.92, 0, 0.88, 0),
	BackgroundColor3 = Color3.fromRGB(12, 17, 31),
	BorderSizePixel = 0,
	Parent = screenGui,
})

rollUi.MenuToggleButton = create("TextButton", {
	Name = "MenuToggleButton",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 12),
	Size = UDim2.fromOffset(114, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "CLOSE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	ZIndex = 60,
	Parent = screenGui,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = rollUi.MenuToggleButton,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.18,
	Parent = rollUi.MenuToggleButton,
})

rootSizeConstraint = create("UISizeConstraint", {
	MinSize = Vector2.new(320, 420),
	MaxSize = Vector2.new(1160, 760),
	Parent = rootFrame,
})

local rootScale = create("UIScale", {
	Parent = rootFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 24),
	Parent = rootFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 2,
	Transparency = 0.15,
	Parent = rootFrame,
})

create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 35, 59)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(13, 18, 33)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 10, 19)),
	}),
	Rotation = 115,
	Parent = rootFrame,
})

local titleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(28, 16),
	Size = UDim2.new(0, 260, 0, 34),
	Font = Enum.Font.GothamBlack,
	Text = "ANIME SKIN RNG",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rootFrame,
})

local subTitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(28, 48),
	Size = UDim2.new(0, 420, 0, 20),
	Font = Enum.Font.GothamMedium,
	Text = "Roll, equip, save, shop, and watch server events rotate.",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rootFrame,
})

headerTabScroll = create("ScrollingFrame", {
	Name = "HeaderTabsScroll",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(300, 16),
	Size = UDim2.new(1, -320, 0, 44),
	AutomaticCanvasSize = Enum.AutomaticSize.None,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarImageTransparency = 0.4,
	ScrollBarThickness = 4,
	ScrollingDirection = Enum.ScrollingDirection.X,
	VerticalScrollBarInset = Enum.ScrollBarInset.Always,
	HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
	Parent = rootFrame,
})

headerTabLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	Padding = UDim.new(0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = headerTabScroll,
})

local tabButtons = {}
local headerButtonOrder = 0

local function createHeaderButton(text, positionX)
	headerButtonOrder += 1
	local button = create("TextButton", {
		Size = UDim2.fromOffset(110, 40),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(30, 41, 59),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = text,
		TextColor3 = Color3.fromRGB(226, 232, 240),
		TextSize = 14,
		LayoutOrder = headerButtonOrder,
		Parent = headerTabScroll,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = button,
	})

	create("UIStroke", {
		Color = Color3.fromRGB(99, 102, 241),
		Thickness = 1.2,
		Transparency = 0.25,
		Parent = button,
	})

	return button
end

local function updateHeaderTabCanvas()
	if not headerTabScroll or not headerTabLayout then
		return
	end
	headerTabScroll.CanvasSize = UDim2.fromOffset(headerTabLayout.AbsoluteContentSize.X + 12, 0)
end

headerTabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateHeaderTabCanvas)

tabButtons.Updates = createHeaderButton("\u{66F4}\u{65B0}\u{5C65}\u{6B74}", -980)
tabButtons.Updates.Size = UDim2.fromOffset(124, 40)
tabButtons.Roll = createHeaderButton("ROLL", -860)
tabButtons.Dungeon = createHeaderButton("DUNGEON", -740)
tabButtons.Raid = createHeaderButton("RAID", -620)
tabButtons.PVP = createHeaderButton("PVP", -500)
tabButtons.Trade = createHeaderButton("TRADE", -260)
tabButtons.Craft = createHeaderButton("CRAFT", -20)
tabButtons.Pass = createHeaderButton("PASS", 100)
tabButtons.Pass.Size = UDim2.fromOffset(96, 40)

local inventoryButton = create("ImageButton", {
	Name = "InventoryToggleButton",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(58, 58),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Image = "rbxassetid://115571294472960",
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 8,
	Parent = screenGui,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = inventoryButton,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.22,
	Parent = inventoryButton,
})

create("TextLabel", {
	Name = "ButtonLabel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	ZIndex = 9,
	Parent = inventoryButton,
})

create("TextLabel", {
	Name = "GiftBadge",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -4, 0, 4),
	Size = UDim2.fromOffset(18, 18),
	BackgroundColor3 = Color3.fromRGB(239, 68, 68),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 11,
	Visible = false,
	ZIndex = 9,
	Parent = inventoryButton,
})

create("UICorner", {
	CornerRadius = UDim.new(1, 0),
	Parent = inventoryButton.GiftBadge,
})

currencyChipFrame = create("Frame", {
	Name = "CurrencyChipFrame",
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -286, 0, 62),
	Size = UDim2.fromOffset(258, 30),
	Parent = rootFrame,
})

create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = currencyChipFrame,
})

local shardChip = create("TextLabel", {
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(140, 30),
	Font = Enum.Font.GothamBold,
	Text = "Shards: 0",
	TextColor3 = Color3.fromRGB(250, 204, 21),
	TextSize = 14,
	LayoutOrder = 1,
	Parent = currencyChipFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = shardChip,
})

local jjkChip = create("TextLabel", {
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(110, 30),
	Font = Enum.Font.GothamBold,
	Text = "JJK: 0",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 14,
	LayoutOrder = 2,
	Parent = currencyChipFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = jjkChip,
})

local contentFrame = create("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(20, 98),
	Size = UDim2.new(1, -40, 1, -118),
	Parent = rootFrame,
})

local rollPanel = create("Frame", {
	Name = "RollPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = true,
	Parent = contentFrame,
})

dungeonUi.Panel = create("Frame", {
	Name = "DungeonPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
dungeonUi.RootPanel = dungeonUi.Panel
dungeonUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Visible = false,
	Parent = dungeonUi.Panel,
})

raidUi.Panel = create("Frame", {
	Name = "RaidPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
raidUi.RootPanel = raidUi.Panel
raidUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Visible = false,
	Parent = raidUi.Panel,
})

local pvpPanel = create("Frame", {
	Name = "PvpPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
pvpUi.RootPanel = pvpPanel
pvpUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(34, 197, 94),
	Visible = false,
	Parent = pvpPanel,
})

local profilePanel = create("Frame", {
	Name = "ProfilePanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
profileUi.RootPanel = profilePanel

profileUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Visible = false,
	Parent = profilePanel,
})

local tradePanel = create("Frame", {
	Name = "TradePanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
tradeUi.RootPanel = tradePanel
tradeUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Visible = false,
	Parent = tradePanel,
})

local shopPanel = create("Frame", {
	Name = "ShopPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})

local craftPanel = create("Frame", {
	Name = "CraftPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
craftUi.RootPanel = craftPanel
craftUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Visible = false,
	Parent = craftPanel,
})

local seasonPassPanel = create("Frame", {
	Name = "SeasonPassPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
seasonPassUi.RootPanel = seasonPassPanel
seasonPassUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(59, 130, 246),
	Visible = false,
	Parent = seasonPassPanel,
})

local updatesPanel = create("Frame", {
	Name = "UpdatesPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})
updatesUi.RootPanel = updatesPanel

updatesUi.MobileScroll = create("ScrollingFrame", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Visible = false,
	Parent = updatesPanel,
})

inventoryUi.IndexPanel = create("Frame", {
	Name = "IndexPanel",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	Parent = contentFrame,
})

inventoryUi.IndexHeaderFrame = create("Frame", {
	Size = UDim2.new(1, 0, 0, 232),
	BackgroundTransparency = 1,
	Parent = inventoryUi.IndexPanel,
})

inventoryUi.IndexSummaryCard = create("Frame", {
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 82),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = inventoryUi.IndexHeaderFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = inventoryUi.IndexSummaryCard,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = inventoryUi.IndexSummaryCard,
})

inventoryUi.IndexSummaryLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 12),
	Size = UDim2.new(1, -36, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "INDEX",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.IndexSummaryCard,
})

inventoryUi.IndexCompletionLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 40),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.IndexSummaryCard,
})

inventoryUi.IndexSortButton = create("TextButton", {
	Position = UDim2.fromOffset(0, 94),
	Size = UDim2.fromOffset(168, 38),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = inventoryUi.IndexHeaderFrame,
})

inventoryUi.IndexOwnedFilterButton = create("TextButton", {
	Position = UDim2.fromOffset(178, 94),
	Size = UDim2.fromOffset(168, 38),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = inventoryUi.IndexHeaderFrame,
})

inventoryUi.IndexRarityFilterButton = create("TextButton", {
	Position = UDim2.fromOffset(356, 94),
	Size = UDim2.fromOffset(186, 38),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = inventoryUi.IndexHeaderFrame,
})

for _, button in ipairs({
	inventoryUi.IndexSortButton,
	inventoryUi.IndexOwnedFilterButton,
	inventoryUi.IndexRarityFilterButton,
}) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = button,
	})
	create("UIStroke", {
		Color = Color3.fromRGB(99, 102, 241),
		Thickness = 1,
		Transparency = 0.24,
		Parent = button,
	})
end

inventoryUi.IndexDetailFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 144),
	Size = UDim2.new(1, 0, 0, 88),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = inventoryUi.IndexHeaderFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = inventoryUi.IndexDetailFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = inventoryUi.IndexDetailFrame,
})

inventoryUi.IndexDetailViewport = create("ViewportFrame", {
	Position = UDim2.fromOffset(12, 12),
	Size = UDim2.fromOffset(62, 62),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = inventoryUi.IndexDetailFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = inventoryUi.IndexDetailViewport,
})

inventoryUi.IndexDetailName = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(86, 10),
	Size = UDim2.new(1, -98, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.IndexDetailFrame,
})

inventoryUi.IndexDetailStats = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(86, 34),
	Size = UDim2.new(1, -98, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.IndexDetailFrame,
})

inventoryUi.IndexDetailSource = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(86, 54),
	Size = UDim2.new(1, -98, 0, 22),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = inventoryUi.IndexDetailFrame,
})

inventoryUi.IndexScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 242),
	Size = UDim2.new(1, 0, 1, -242),
	BackgroundTransparency = 1,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = inventoryUi.IndexPanel,
})

rollUi.QuickResultOverlay = create("Frame", {
	Name = "QuickResultOverlay",
	BackgroundColor3 = Color3.fromRGB(2, 6, 12),
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	ZIndex = 60,
	Parent = screenGui,
})

rollUi.QuickResultPanel = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0, 560, 0, 520),
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	ZIndex = 61,
	Parent = rollUi.QuickResultOverlay,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = rollUi.QuickResultPanel,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.18,
	Parent = rollUi.QuickResultPanel,
})

rollUi.QuickResultTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(20, 16),
	Size = UDim2.new(1, -120, 0, 28),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 62,
	Parent = rollUi.QuickResultPanel,
})

rollUi.QuickResultCloseButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 16),
	Size = UDim2.fromOffset(78, 32),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "OK",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	ZIndex = 62,
	Parent = rollUi.QuickResultPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.QuickResultCloseButton,
})

rollUi.QuickResultScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 58),
	Size = UDim2.new(1, -36, 1, -76),
	BackgroundTransparency = 1,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	ZIndex = 62,
	Parent = rollUi.QuickResultPanel,
})

rollUi.WorldDialogOverlay = create("Frame", {
	Name = "WorldDialogOverlay",
	BackgroundColor3 = Color3.fromRGB(2, 6, 12),
	BackgroundTransparency = 0.28,
	BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1),
	Visible = false,
	ZIndex = 50,
	Parent = screenGui,
})

rollUi.WorldDialogPanel = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0, 540, 0, 248),
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	ZIndex = 51,
	Parent = rollUi.WorldDialogOverlay,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = rollUi.WorldDialogPanel,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.5,
	Transparency = 0.18,
	Parent = rollUi.WorldDialogPanel,
})

rollUi.WorldDialogSpeaker = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(156, 18),
	Size = UDim2.new(1, -176, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 52,
	Parent = rollUi.WorldDialogPanel,
})

rollUi.WorldDialogPortrait = create("ViewportFrame", {
	Position = UDim2.fromOffset(20, 22),
	Size = UDim2.fromOffset(112, 112),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	ZIndex = 52,
	Parent = rollUi.WorldDialogPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = rollUi.WorldDialogPortrait,
})

create("UIStroke", {
	Color = Color3.fromRGB(103, 232, 249),
	Thickness = 1.2,
	Transparency = 0.18,
	Parent = rollUi.WorldDialogPortrait,
})

rollUi.WorldDialogMessageFrame = create("Frame", {
	Position = UDim2.fromOffset(152, 50),
	Size = UDim2.new(1, -172, 0, 112),
	BackgroundColor3 = Color3.fromRGB(17, 24, 39),
	BorderSizePixel = 0,
	ZIndex = 52,
	Parent = rollUi.WorldDialogPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = rollUi.WorldDialogMessageFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.1,
	Transparency = 0.22,
	Parent = rollUi.WorldDialogMessageFrame,
})

rollUi.WorldDialogAdvanceButton = create("TextButton", {
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Text = "",
	ZIndex = 53,
	Parent = rollUi.WorldDialogMessageFrame,
})

rollUi.WorldDialogMessage = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(14, 12),
	Size = UDim2.new(1, -28, 0, 74),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 15,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 54,
	Parent = rollUi.WorldDialogMessageFrame,
})

rollUi.WorldDialogContinueLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -12, 1, -8),
	Size = UDim2.fromOffset(156, 16),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right,
	Visible = false,
	ZIndex = 54,
	Parent = rollUi.WorldDialogMessageFrame,
})

rollUi.WorldDialogQuestion = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(20, 176),
	Size = UDim2.new(1, -40, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 16,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 52,
	Parent = rollUi.WorldDialogPanel,
})

rollUi.WorldDialogYesButton = create("TextButton", {
	Position = UDim2.fromOffset(20, 206),
	Size = UDim2.new(0.5, -28, 0, 36),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "\u{306F}\u{3044}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	ZIndex = 52,
	Visible = false,
	Parent = rollUi.WorldDialogPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.WorldDialogYesButton,
})

rollUi.WorldDialogNoButton = create("TextButton", {
	Position = UDim2.new(0.5, 8, 0, 206),
	Size = UDim2.new(0.5, -28, 0, 36),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(51, 65, 85),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "\u{4ECA}\u{306F}\u{3084}\u{3081}\u{3068}\u{304F}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	ZIndex = 52,
	Visible = false,
	Parent = rollUi.WorldDialogPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.WorldDialogNoButton,
})

local function createDungeonCard(parent, position, size, isEnemy)
	local button = create("TextButton", {
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.fromRGB(17, 24, 39),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = button,
	})

	local stroke = create("UIStroke", {
		Color = Color3.fromRGB(71, 85, 105),
		Thickness = 1.2,
		Transparency = 0.2,
		Parent = button,
	})

	local viewport = create("ViewportFrame", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(82, 82),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -0.7, -1),
		Parent = button,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = viewport,
	})

	local nameLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(102, 10),
		Size = UDim2.new(1, -112, 0, 22),
		Font = Enum.Font.GothamBold,
		Text = isEnemy and "ENEMY" or "ALLY",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	local hpLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(102, 34),
		Size = UDim2.new(1, -112, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = "HP - / -",
		TextColor3 = Color3.fromRGB(74, 222, 128),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	local statsLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(102, 54),
		Size = UDim2.new(1, -112, 0, 16),
		Font = Enum.Font.GothamMedium,
		Text = "ATK 0 | SPD 0",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	local statusIconsFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(102, 72),
		Size = UDim2.new(1, -112, 0, 30),
		Parent = button,
	})

	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = statusIconsFrame,
	})

	local skillLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(102, 100),
		Size = UDim2.new(1, -112, 0, 16),
		Font = Enum.Font.Gotham,
		Text = "-",
		TextColor3 = Color3.fromRGB(103, 232, 249),
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	return {
		Root = button,
		Stroke = stroke,
		Viewport = viewport,
		NameLabel = nameLabel,
		HPLabel = hpLabel,
		StatsLabel = statsLabel,
		StatusIconsFrame = statusIconsFrame,
		SkillLabel = skillLabel,
	}
end

dungeonUi.InfoFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 176),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = dungeonUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = dungeonUi.InfoFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.TitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(0.48, -18, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "FRIEREN DUNGEON",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.PrevStageButton = create("TextButton", {
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Position = UDim2.new(0.49, 0, 0, 12),
	Size = UDim2.fromOffset(34, 30),
	Font = Enum.Font.GothamBlack,
	Text = "<",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = dungeonUi.PrevStageButton,
})

dungeonUi.StagePageLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.49, 42, 0, 14),
	Size = UDim2.fromOffset(106, 24),
	Font = Enum.Font.GothamBold,
	Text = "1/1",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.NextStageButton = create("TextButton", {
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Position = UDim2.new(0.49, 154, 0, 12),
	Size = UDim2.fromOffset(34, 30),
	Font = Enum.Font.GothamBlack,
	Text = ">",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = dungeonUi.NextStageButton,
})

dungeonUi.DescriptionLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 46),
	Size = UDim2.new(0.52, -18, 0, 66),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.RewardLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.58, 0, 0, 16),
	Size = UDim2.new(0.2, -10, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.TurnLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.58, 0, 0, 42),
	Size = UDim2.new(0.2, -10, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(250, 204, 21),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.TargetLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.58, 0, 0, 68),
	Size = UDim2.new(0.2, -10, 0, 22),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.InfoFrame,
})

dungeonUi.StartButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 14),
	Size = UDim2.fromOffset(168, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBlack,
	Text = "START RUN",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = dungeonUi.StartButton,
})

dungeonUi.BestButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 60),
	Size = UDim2.fromOffset(168, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(8, 145, 178),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "BEST TEAM",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = dungeonUi.BestButton,
})

dungeonUi.AttackButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 98),
	Size = UDim2.fromOffset(168, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(37, 99, 235),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "NORMAL ATTACK",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = dungeonUi.AttackButton,
})

dungeonUi.SkillButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 136),
	Size = UDim2.fromOffset(168, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(168, 85, 247),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "SKILL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = dungeonUi.SkillButton,
})

dungeonUi.CancelButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -18, 1, -14),
	Size = UDim2.fromOffset(130, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(220, 38, 38),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "END RUN",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = dungeonUi.InfoFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = dungeonUi.CancelButton,
})

dungeonUi.AlliesFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 190),
	Size = UDim2.new(0.5, -8, 0, 314),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = dungeonUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = dungeonUi.AlliesFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(59, 130, 246),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = dungeonUi.AlliesFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "ALLY TEAM",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.AlliesFrame,
})

dungeonUi.EnemiesFrame = create("Frame", {
	Position = UDim2.new(0.5, 8, 0, 190),
	Size = UDim2.new(0.5, -8, 0, 314),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = dungeonUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = dungeonUi.EnemiesFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(239, 68, 68),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = dungeonUi.EnemiesFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "ENEMY TEAM",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.EnemiesFrame,
})

for index = 1, 3 do
	dungeonUi.PlayerCardRefs[index] = createDungeonCard(
		dungeonUi.AlliesFrame,
		UDim2.fromOffset(16, 42 + ((index - 1) * 112)),
		UDim2.new(1, -32, 0, 104),
		false
	)

	dungeonUi.EnemyCardRefs[index] = createDungeonCard(
		dungeonUi.EnemiesFrame,
		UDim2.fromOffset(16, 42 + ((index - 1) * 112)),
		UDim2.new(1, -32, 0, 104),
		true
	)
end

dungeonUi.LogFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 518),
	Size = UDim2.new(1, 0, 1, -518),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = dungeonUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = dungeonUi.LogFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = dungeonUi.LogFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "BATTLE LOG",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.LogFrame,
})

dungeonUi.LogLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 44),
	Size = UDim2.new(1, -36, 1, -58),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = dungeonUi.LogFrame,
})

dungeonUi.TeamEditFrame = create("Frame", {
	Position = UDim2.fromOffset(18, 44),
	Size = UDim2.new(1, -36, 1, -58),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = dungeonUi.LogFrame,
})

dungeonUi.TeamEditHint = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.Gotham,
	Text = "Click an ally slot, then choose a character below.",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.TeamEditFrame,
})

dungeonUi.TeamSelectedSlotLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 18),
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "Selected Slot: 1",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dungeonUi.TeamEditFrame,
})

dungeonUi.TeamScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 42),
	Size = UDim2.new(1, 0, 1, -42),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = dungeonUi.TeamEditFrame,
})

local function createRaidCompactCard(parent, position)
	local button = create("TextButton", {
		Position = position,
		Size = UDim2.new(1, -24, 0, 52),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(17, 24, 39),
		BorderSizePixel = 0,
		Text = "",
		Parent = parent,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = button,
	})

	local stroke = create("UIStroke", {
		Color = Color3.fromRGB(71, 85, 105),
		Thickness = 1,
		Transparency = 0.2,
		Parent = button,
	})

	local viewport = create("ViewportFrame", {
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -0.7, -1),
		Parent = button,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 9),
		Parent = viewport,
	})

	local ownerLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(56, 6),
		Size = UDim2.new(1, -64, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = "Member",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	local characterLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(56, 22),
		Size = UDim2.new(1, -64, 0, 14),
		Font = Enum.Font.GothamMedium,
		Text = "No character",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	local statsLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(56, 35),
		Size = UDim2.new(1, -64, 0, 12),
		Font = Enum.Font.Gotham,
		Text = "-",
		TextColor3 = Color3.fromRGB(103, 232, 249),
		TextSize = 10,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = button,
	})

	return {
		Root = button,
		Stroke = stroke,
		Viewport = viewport,
		OwnerLabel = ownerLabel,
		CharacterLabel = characterLabel,
		StatsLabel = statsLabel,
	}
end

raidUi.HeaderFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 206),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = raidUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = raidUi.HeaderFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(239, 68, 68),
	Thickness = 1.4,
	Transparency = 0.24,
	Parent = raidUi.HeaderFrame,
})

raidUi.TitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(0.5, 0, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "GOJO RAID",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.HeaderFrame,
})

raidUi.InfoLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 44),
	Size = UDim2.new(0.56, -18, 0, 62),
	Font = Enum.Font.Gotham,
	Text = "Create a party or join one. Each player brings one character into the raid.",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = raidUi.HeaderFrame,
})

raidUi.ModeLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 146),
	Size = UDim2.new(0.24, 0, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "MODE SELECT",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.HeaderFrame,
})

raidUi.RaidLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 114),
	Size = UDim2.new(0.24, 0, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "RAID SELECT",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.HeaderFrame,
})

raidUi.DefinitionButtons.GojoRaid = create("TextButton", {
	Position = UDim2.fromOffset(18, 168),
	Size = UDim2.fromOffset(82, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Text = "GOJO",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = raidUi.HeaderFrame,
})

raidUi.DefinitionButtons.KanekiRaid = create("TextButton", {
	Position = UDim2.fromOffset(108, 168),
	Size = UDim2.fromOffset(92, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Text = "KANEKI",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = raidUi.HeaderFrame,
})

raidUi.ModeButtons.Easy = create("TextButton", {
	Position = UDim2.fromOffset(208, 168),
	Size = UDim2.fromOffset(82, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Text = "EASY",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = raidUi.HeaderFrame,
})

raidUi.ModeButtons.Normal = create("TextButton", {
	Position = UDim2.fromOffset(298, 168),
	Size = UDim2.fromOffset(92, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Text = "NORMAL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = raidUi.HeaderFrame,
})

raidUi.ModeButtons.Hard = create("TextButton", {
	Position = UDim2.fromOffset(398, 168),
	Size = UDim2.fromOffset(82, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Text = "HARD",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = raidUi.HeaderFrame,
})

for _, button in pairs(raidUi.ModeButtons) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
		Parent = button,
	})
end

for _, button in pairs(raidUi.DefinitionButtons) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
		Parent = button,
	})
end

raidUi.CreateButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 18),
	Size = UDim2.fromOffset(152, 38),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Text = "CREATE RAID",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBlack,
	TextSize = 13,
	Parent = raidUi.HeaderFrame,
})

raidUi.JoinButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 62),
	Size = UDim2.fromOffset(152, 32),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Text = "JOIN SELECTED",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	Parent = raidUi.HeaderFrame,
})

raidUi.StartButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 100),
	Size = UDim2.fromOffset(152, 32),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(22, 163, 74),
	BorderSizePixel = 0,
	Text = "START RAID",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	Parent = raidUi.HeaderFrame,
})

raidUi.LeaveButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 138),
	Size = UDim2.fromOffset(152, 26),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(220, 38, 38),
	BorderSizePixel = 0,
	Text = "LEAVE / DISBAND",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = raidUi.HeaderFrame,
})

for _, button in ipairs({ raidUi.CreateButton, raidUi.JoinButton, raidUi.StartButton, raidUi.LeaveButton }) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = button,
	})
end

raidUi.LobbiesFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 218),
	Size = UDim2.new(0.32, -8, 0, 316),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = raidUi.Panel,
})

raidUi.PartyFrame = create("Frame", {
	Position = UDim2.new(0.32, 8, 0, 218),
	Size = UDim2.new(0.32, -8, 0, 316),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = raidUi.Panel,
})

raidUi.BossFrame = create("Frame", {
	Position = UDim2.new(0.64, 8, 0, 218),
	Size = UDim2.new(0.36, -8, 0, 316),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = raidUi.Panel,
})

for _, frame in ipairs({ raidUi.LobbiesFrame, raidUi.PartyFrame, raidUi.BossFrame }) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 18),
		Parent = frame,
	})
	create("UIStroke", {
		Color = Color3.fromRGB(99, 102, 241),
		Thickness = 1.2,
		Transparency = 0.24,
		Parent = frame,
	})
end

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "OPEN LOBBIES",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.LobbiesFrame,
})

raidUi.LobbyScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(14, 42),
	Size = UDim2.new(1, -28, 1, -56),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = raidUi.LobbiesFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "PARTY MEMBERS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.PartyFrame,
})

for index = 1, 6 do
	raidUi.MemberCardRefs[index] = createRaidCompactCard(raidUi.PartyFrame, UDim2.fromOffset(12, 42 + ((index - 1) * 46)))
end

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "GOJO BOSS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.BossFrame,
})

raidUi.BossViewport = create("ViewportFrame", {
	Position = UDim2.fromOffset(18, 42),
	Size = UDim2.new(1, -36, 0, 124),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = raidUi.BossFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = raidUi.BossViewport,
})

raidUi.BossNameLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 174),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.GothamBlack,
	Text = "Gojo",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.BossFrame,
})

raidUi.BossStatsLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 198),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "HP - / -",
	TextColor3 = Color3.fromRGB(248, 113, 113),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.BossFrame,
})

raidUi.BossTurnLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 220),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.Gotham,
	Text = "Waiting for a raid to begin.",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.BossFrame,
})

raidUi.AttackButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 248),
	Size = UDim2.new(0.5, -24, 0, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(37, 99, 235),
	BorderSizePixel = 0,
	Text = "ATTACK",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = raidUi.BossFrame,
})

raidUi.SkillButton = create("TextButton", {
	Position = UDim2.new(0.5, 6, 0, 248),
	Size = UDim2.new(0.5, -24, 0, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(168, 85, 247),
	BorderSizePixel = 0,
	Text = "SKILL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = raidUi.BossFrame,
})

for _, button in ipairs({ raidUi.AttackButton, raidUi.SkillButton }) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = button,
	})
end

raidUi.BottomFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 512),
	Size = UDim2.new(1, 0, 1, -512),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = raidUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = raidUi.BottomFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.24,
	Parent = raidUi.BottomFrame,
})

raidUi.CharacterListTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 14),
	Size = UDim2.new(0.54, -18, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "YOUR RAID CHARACTERS",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.BottomFrame,
})

raidUi.LogTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.56, 0, 0, 14),
	Size = UDim2.new(0.44, -18, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "RAID LOG",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = raidUi.BottomFrame,
})

raidUi.CharacterScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(14, 38),
	Size = UDim2.new(0.56, -22, 1, -52),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = raidUi.BottomFrame,
})

raidUi.LogLabel = create("TextLabel", {
	Position = UDim2.new(0.56, 0, 0, 38),
	Size = UDim2.new(0.44, -18, 1, -52),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Raid log will appear here.",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = raidUi.BottomFrame,
})

do
	pvpUi.HeaderFrame = create("Frame", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 174),
		BackgroundColor3 = Color3.fromRGB(12, 21, 39),
		BorderSizePixel = 0,
		Parent = pvpPanel,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 18),
		Parent = pvpUi.HeaderFrame,
	})

	create("UIStroke", {
		Color = Color3.fromRGB(34, 197, 94),
		Thickness = 1.2,
		Transparency = 0.24,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.TitleLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 14),
		Size = UDim2.new(0.34, 0, 0, 26),
		Font = Enum.Font.GothamBlack,
		Text = "PVP",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.InfoLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 44),
		Size = UDim2.new(0.52, -18, 0, 60),
		Font = Enum.Font.Gotham,
		Text = "Queue for battle or create a private match. Select 3 characters for your loadout first.",
		TextColor3 = Color3.fromRGB(226, 232, 240),
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.FormatLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 112),
		Size = UDim2.new(0.24, 0, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = "FORMAT",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.FormatButtons["1v1"] = create("TextButton", {
		Position = UDim2.fromOffset(18, 136),
		Size = UDim2.fromOffset(82, 28),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(22, 163, 74),
		BorderSizePixel = 0,
		Text = "1v1",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.FormatButtons["2v2"] = create("TextButton", {
		Position = UDim2.fromOffset(108, 136),
		Size = UDim2.fromOffset(82, 28),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(30, 41, 59),
		BorderSizePixel = 0,
		Text = "2v2",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = pvpUi.HeaderFrame,
	})

	for _, button in pairs(pvpUi.FormatButtons) do
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = button,
		})
	end

	pvpUi.PasswordBox = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 18),
		Size = UDim2.fromOffset(178, 32),
		BackgroundColor3 = Color3.fromRGB(17, 24, 39),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Private Password",
		Text = "",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 12,
		Parent = pvpUi.HeaderFrame,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
		Parent = pvpUi.PasswordBox,
	})

	pvpUi.QueueButton = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 56),
		Size = UDim2.fromOffset(178, 30),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(37, 99, 235),
		BorderSizePixel = 0,
		Text = "QUEUE BATTLE",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.CreatePrivateButton = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 92),
		Size = UDim2.fromOffset(178, 30),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(168, 85, 247),
		BorderSizePixel = 0,
		Text = "CREATE PRIVATE",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = pvpUi.HeaderFrame,
	})

	pvpUi.StartButton = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 128),
		Size = UDim2.fromOffset(178, 30),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(22, 163, 74),
		BorderSizePixel = 0,
		Text = "START / LEAVE",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = pvpUi.HeaderFrame,
	})

	for _, button in ipairs({ pvpUi.QueueButton, pvpUi.CreatePrivateButton, pvpUi.StartButton }) do
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = button,
		})
	end

	pvpUi.LobbyFrame = create("Frame", {
		Position = UDim2.fromOffset(0, 188),
		Size = UDim2.new(0.34, -10, 1, -188),
		BackgroundColor3 = Color3.fromRGB(12, 21, 39),
		BorderSizePixel = 0,
		Parent = pvpPanel,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 18),
		Parent = pvpUi.LobbyFrame,
	})

	create("UIStroke", {
		Color = Color3.fromRGB(71, 85, 105),
		Thickness = 1.1,
		Transparency = 0.24,
		Parent = pvpUi.LobbyFrame,
	})

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 14),
		Size = UDim2.new(1, -36, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = "PRIVATE LOBBIES",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pvpUi.LobbyFrame,
	})

	pvpUi.LobbyScroll = create("ScrollingFrame", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0.48, -50),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(34, 197, 94),
		Parent = pvpUi.LobbyFrame,
	})

	pvpUi.JoinButton = create("TextButton", {
		Position = UDim2.fromOffset(14, 0.48 * 0), -- overwritten below
		Size = UDim2.new(1, -28, 0, 30),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(37, 99, 235),
		BorderSizePixel = 0,
		Text = "JOIN SELECTED",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Parent = pvpUi.LobbyFrame,
	})
	pvpUi.JoinButton.Position = UDim2.new(0, 14, 0.48, -2)
	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
		Parent = pvpUi.JoinButton,
	})

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0.48, 38),
		Size = UDim2.new(1, -36, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = "LOADOUT",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pvpUi.LobbyFrame,
	})

	for index = 1, 3 do
		pvpUi.SelectedCardRefs[index] = createRaidCompactCard(
			pvpUi.LobbyFrame,
			UDim2.new(0, 12, 0.48, 58 + ((index - 1) * 58))
		)
	end

	pvpUi.LoadoutScroll = create("ScrollingFrame", {
		Position = UDim2.new(0, 14, 0.48, 238),
		Size = UDim2.new(1, -28, 1, -252),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(34, 197, 94),
		Parent = pvpUi.LobbyFrame,
	})

	pvpUi.BattleFrame = create("Frame", {
		Position = UDim2.new(0.34, 10, 0, 188),
		Size = UDim2.new(0.66, -10, 1, -188),
		BackgroundColor3 = Color3.fromRGB(12, 21, 39),
		BorderSizePixel = 0,
		Parent = pvpPanel,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 18),
		Parent = pvpUi.BattleFrame,
	})

	create("UIStroke", {
		Color = Color3.fromRGB(34, 197, 94),
		Thickness = 1.1,
		Transparency = 0.24,
		Parent = pvpUi.BattleFrame,
	})

	pvpUi.BattleInfoLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 14),
		Size = UDim2.new(1, -36, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = "PVP BATTLE",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pvpUi.BattleFrame,
	})

	pvpUi.StatusLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 36),
		Size = UDim2.new(1, -36, 0, 18),
		Font = Enum.Font.Gotham,
		Text = "No PVP battle yet.",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = pvpUi.BattleFrame,
	})

	pvpUi.AlliesFrame = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 64),
		Size = UDim2.new(0.5, 0, 0, 360),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(34, 197, 94),
		Parent = pvpUi.BattleFrame,
	})

	pvpUi.EnemiesFrame = create("ScrollingFrame", {
		Position = UDim2.new(0.5, 0, 0, 64),
		Size = UDim2.new(0.5, 0, 0, 360),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(34, 197, 94),
		Parent = pvpUi.BattleFrame,
	})

	for index = 1, 6 do
		pvpUi.MyBattleCardRefs[index] = createDungeonCard(
			pvpUi.AlliesFrame,
			UDim2.fromOffset(12, 8 + ((index - 1) * 112)),
			UDim2.new(1, -24, 0, 104),
			false
		)
		pvpUi.OpponentBattleCardRefs[index] = createDungeonCard(
			pvpUi.EnemiesFrame,
			UDim2.fromOffset(12, 8 + ((index - 1) * 112)),
			UDim2.new(1, -24, 0, 104),
			true
		)
	end

	pvpUi.AttackButton = create("TextButton", {
		Position = UDim2.fromOffset(18, 432),
		Size = UDim2.new(0.5, -24, 0, 34),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(37, 99, 235),
		BorderSizePixel = 0,
		Text = "ATTACK",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Parent = pvpUi.BattleFrame,
	})

	pvpUi.SkillButton = create("TextButton", {
		Position = UDim2.new(0.5, 6, 0, 432),
		Size = UDim2.new(0.5, -24, 0, 34),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(168, 85, 247),
		BorderSizePixel = 0,
		Text = "SKILL",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Parent = pvpUi.BattleFrame,
	})

	for _, button in ipairs({ pvpUi.AttackButton, pvpUi.SkillButton }) do
		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = button,
		})
	end

	pvpUi.LogLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 478),
		Size = UDim2.new(1, -36, 1, -492),
		Font = Enum.Font.Gotham,
		Text = "PVP log will appear here.",
		TextColor3 = Color3.fromRGB(226, 232, 240),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = pvpUi.BattleFrame,
	})
end

inventoryUi.Panel = create("Frame", {
	Name = "InventoryPanel",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, 360, 0.5, 0),
	Size = UDim2.fromOffset(340, 560),
	BackgroundColor3 = Color3.fromRGB(10, 14, 27),
	BorderSizePixel = 0,
	Parent = screenGui,
})

systemMessageUi.Frame = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, -0.2),
	Size = UDim2.fromOffset(520, 72),
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	Visible = true,
	Parent = screenGui,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = systemMessageUi.Frame,
})

systemMessageUi.Stroke = create("UIStroke", {
	Color = Color3.fromRGB(103, 232, 249),
	Thickness = 1.4,
	Transparency = 0.1,
	Parent = systemMessageUi.Frame,
})

systemMessageUi.Title = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 10),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = systemMessageUi.Frame,
})

systemMessageUi.Body = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 32),
	Size = UDim2.new(1, -36, 0, 28),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = systemMessageUi.Frame,
})

inventoryUi.Scale = create("UIScale", {
	Parent = inventoryUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 22),
	Parent = inventoryUi.Panel,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.6,
	Transparency = 0.18,
	Parent = inventoryUi.Panel,
})

create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 32, 52)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 11, 21)),
	}),
	Rotation = 90,
	Parent = inventoryUi.Panel,
})

local function getSafeInsetTop()
	local topInset = 0
	pcall(function()
		local topLeftInset = GuiService:GetGuiInset()
		topInset = topLeftInset.Y
	end)
	return topInset
end

local function isCompactViewport(viewportSize)
	if UserInputService.TouchEnabled then
		return math.min(viewportSize.X, viewportSize.Y) <= 1100
	end
	return viewportSize.X <= 760
end

local function getInventoryTargetPosition(open, compact)
	if compact then
		return open and UDim2.fromScale(0.5, 0.5) or UDim2.new(0.5, 0, 1.55, 0)
	end
	return open and UDim2.new(1, -20, 0.5, 0) or UDim2.new(1, 360, 0.5, 0)
end

local function applyResponsiveLayout(viewportSize)
	local safeTop = getSafeInsetTop()
	local compact = isCompactViewport(viewportSize)
	local autoRollPreview = autoRollEnabled and currentTab == "Roll"
	local previewOnly = (not uiVisible) and currentTab == "Roll" and isRolling

	rollUi.MenuToggleButton.Position = compact and UDim2.new(1, -8, 0, safeTop + 12) or UDim2.new(1, -12, 0, safeTop + 12)
	rollUi.MenuToggleButton.Size = compact and UDim2.fromOffset(88, 34) or UDim2.fromOffset(114, 42)
	rollUi.MenuToggleButton.TextSize = compact and 12 or 14
	inventoryButton.Position = compact and UDim2.new(0, 10, 0, safeTop + 90) or UDim2.new(0, 14, 0.5, 0)
	inventoryButton.Size = compact and UDim2.fromOffset(52, 52) or UDim2.fromOffset(58, 58)
	local inventoryButtonLabel = inventoryButton:FindFirstChild("ButtonLabel")
	if inventoryButtonLabel and inventoryButtonLabel:IsA("TextLabel") then
		inventoryButtonLabel.TextSize = compact and 12 or 14
	end
	local inventoryBadge = inventoryButton:FindFirstChild("GiftBadge")
	if inventoryBadge and inventoryBadge:IsA("TextLabel") then
		inventoryBadge.Size = compact and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18)
		inventoryBadge.TextSize = compact and 10 or 11
	end

	rootFrame.Size = compact and UDim2.new(1, -6, 1, -6) or UDim2.new(0.92, 0, 0.88, 0)
	rootFrame.Position = UDim2.new(0.5, 0, 0.5, math.floor(safeTop * 0.15))

	titleLabel.Position = compact and UDim2.fromOffset(16, 12) or UDim2.fromOffset(28, 16)
	titleLabel.Size = compact and UDim2.new(1, -32, 0, 24) or UDim2.new(0, 260, 0, 34)
	titleLabel.TextSize = compact and 20 or 28

	subTitleLabel.Position = compact and UDim2.fromOffset(16, 34) or UDim2.fromOffset(28, 48)
	subTitleLabel.Size = compact and UDim2.new(1, -32, 0, 24) or UDim2.new(0, 420, 0, 20)
	subTitleLabel.TextSize = compact and 11 or 14
	subTitleLabel.TextWrapped = compact

	headerTabScroll.Position = compact and UDim2.fromOffset(12, 68) or UDim2.fromOffset(300, 16)
	headerTabScroll.Size = compact and UDim2.new(1, -118, 0, 38) or UDim2.new(1, -320, 0, 44)
	headerTabScroll.ScrollBarThickness = compact and 3 or 4

	for _, button in pairs(tabButtons) do
		button.Size = UDim2.fromOffset(compact and 72 or 110, compact and 34 or 40)
		button.TextSize = compact and 10 or 14
	end
	tabButtons.Updates.Size = UDim2.fromOffset(compact and 82 or 124, compact and 34 or 40)
	tabButtons.Pass.Size = UDim2.fromOffset(compact and 60 or 96, compact and 34 or 40)

	currencyChipFrame.Position = compact and UDim2.fromOffset(12, 110) or UDim2.new(1, -286, 0, 62)
	currencyChipFrame.Size = compact and UDim2.new(1, -24, 0, 30) or UDim2.fromOffset(258, 30)
	shardChip.Size = UDim2.fromOffset(compact and 132 or 140, 30)
	jjkChip.Size = UDim2.fromOffset(compact and 104 or 110, 30)
	shardChip.TextSize = compact and 13 or 14
	jjkChip.TextSize = compact and 13 or 14

	contentFrame.Position = compact and UDim2.fromOffset(12, 148) or UDim2.fromOffset(20, 98)
	contentFrame.Size = compact and UDim2.new(1, -24, 1, -236) or UDim2.new(1, -40, 1, -118)

	if profileUi.MobileScroll and profileUi.MyProfileFrame and profileUi.EquipListTitle and profileUi.EquipListScroll and profileUi.OtherProfileFrame and profileUi.RootPanel then
		profileUi.MobileScroll.Visible = compact
		if compact then
			profileUi.MyProfileFrame.Parent = profileUi.MobileScroll
			profileUi.EquipListTitle.Parent = profileUi.MobileScroll
			profileUi.EquipListScroll.Parent = profileUi.MobileScroll
			profileUi.OtherProfileFrame.Parent = profileUi.MobileScroll
			profileUi.MyProfileFrame.Position = UDim2.fromOffset(0, 0)
			profileUi.MyProfileFrame.Size = UDim2.new(1, 0, 0, 486)
			profileUi.EquipListTitle.Position = UDim2.fromOffset(0, 500)
			profileUi.EquipListTitle.Size = UDim2.new(1, 0, 0, 24)
			profileUi.EquipListTitle.TextSize = 17
			profileUi.EquipListScroll.Position = UDim2.fromOffset(0, 532)
			profileUi.EquipListScroll.Size = UDim2.new(1, 0, 0, 300)
			profileUi.OtherProfileFrame.Position = UDim2.fromOffset(0, 844)
			profileUi.OtherProfileFrame.Size = UDim2.new(1, 0, 0, 620)
			profileUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 1476)
		else
			profileUi.MyProfileFrame.Parent = profileUi.RootPanel
			profileUi.EquipListTitle.Parent = profileUi.RootPanel
			profileUi.EquipListScroll.Parent = profileUi.RootPanel
			profileUi.OtherProfileFrame.Parent = profileUi.RootPanel
			profileUi.MyProfileFrame.Position = UDim2.new(0, 0, 0, 0)
			profileUi.MyProfileFrame.Size = UDim2.new(0.36, -8, 1, 0)
			profileUi.EquipListTitle.Position = UDim2.new(0.36, 12, 0, 0)
			profileUi.EquipListTitle.Size = UDim2.new(0.32, -6, 0, 24)
			profileUi.EquipListTitle.TextSize = 20
			profileUi.EquipListScroll.Position = UDim2.new(0.36, 12, 0, 34)
			profileUi.EquipListScroll.Size = UDim2.new(0.32, -6, 1, -34)
			profileUi.OtherProfileFrame.Position = UDim2.new(0.68, 12, 0, 0)
			profileUi.OtherProfileFrame.Size = UDim2.new(0.32, -12, 1, 0)
		end
	end

	if updatesUi.MobileScroll and updatesUi.HeroFrame and updatesUi.Scroll and updatesUi.DetailFrame and updatesUi.RootPanel then
		updatesUi.MobileScroll.Visible = compact
		if compact then
			updatesUi.HeroFrame.Parent = updatesUi.MobileScroll
			updatesUi.Scroll.Parent = updatesUi.MobileScroll
			updatesUi.DetailFrame.Parent = updatesUi.MobileScroll
			updatesUi.HeroFrame.Position = UDim2.fromOffset(0, 0)
			updatesUi.HeroFrame.Size = UDim2.new(1, 0, 0, 102)
			updatesUi.Scroll.Position = UDim2.fromOffset(0, 114)
			updatesUi.Scroll.Size = UDim2.new(1, 0, 0, 156)
			updatesUi.DetailFrame.Position = UDim2.fromOffset(0, 282)
			updatesUi.DetailFrame.Size = UDim2.new(1, 0, 0, 600)
			updatesUi.CharacterViewport.Position = UDim2.fromOffset(18, 124)
			updatesUi.CharacterViewport.Size = UDim2.new(1, -36, 0, 170)
			updatesUi.DetailHighlightsLabel.Position = UDim2.fromOffset(18, 308)
			updatesUi.DetailHighlightsLabel.Size = UDim2.new(1, -36, 0, 270)
			updatesUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 894)
		else
			updatesUi.HeroFrame.Parent = updatesUi.RootPanel
			updatesUi.Scroll.Parent = updatesUi.RootPanel
			updatesUi.DetailFrame.Parent = updatesUi.RootPanel
			updatesUi.HeroFrame.Position = UDim2.new(0, 0, 0, 0)
			updatesUi.HeroFrame.Size = UDim2.new(1, 0, 0, 118)
			updatesUi.Scroll.Position = UDim2.fromOffset(0, 138)
			updatesUi.Scroll.Size = UDim2.new(0.34, -8, 1, -138)
			updatesUi.DetailFrame.Position = UDim2.new(0.34, 12, 0, 138)
			updatesUi.DetailFrame.Size = UDim2.new(0.66, -12, 1, -138)
			updatesUi.CharacterViewport.Position = UDim2.fromOffset(18, 128)
			updatesUi.CharacterViewport.Size = UDim2.new(1, -36, 0, 208)
			updatesUi.DetailHighlightsLabel.Position = UDim2.fromOffset(18, 350)
			updatesUi.DetailHighlightsLabel.Size = UDim2.new(1, -36, 1, -368)
		end
	end

	if tradeUi.MobileScroll and tradeUi.RequestFrame and tradeUi.ActiveFrame and tradeUi.RootPanel then
		tradeUi.MobileScroll.Visible = compact
		if compact then
			tradeUi.RequestFrame.Parent = tradeUi.MobileScroll
			tradeUi.ActiveFrame.Parent = tradeUi.MobileScroll
			tradeUi.RequestFrame.Position = UDim2.fromOffset(0, 0)
			tradeUi.RequestFrame.Size = UDim2.new(1, 0, 0, 434)
			tradeUi.ActiveFrame.Position = UDim2.fromOffset(0, 446)
			tradeUi.ActiveFrame.Size = UDim2.new(1, 0, 0, 844)
			tradeUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 1302)
			if tradeUi.YourOfferFrame and tradeUi.PartnerOfferFrame and tradeUi.YourOfferTitle and tradeUi.PartnerOfferTitle then
				tradeUi.YourOfferFrame.Position = UDim2.fromOffset(18, 114)
				tradeUi.YourOfferFrame.Size = UDim2.new(1, -36, 0, 96)
				tradeUi.YourOfferTitle.TextSize = 12
				tradeUi.YourOfferViewport.Position = UDim2.fromOffset(12, 34)
				tradeUi.YourOfferViewport.Size = UDim2.new(1, -24, 0, 44)
				tradeUi.YourOfferLabel.Position = UDim2.fromOffset(12, 80)
				tradeUi.YourOfferLabel.Size = UDim2.new(1, -24, 0, 16)
				tradeUi.YourOfferLabel.TextSize = 10
				tradeUi.PartnerOfferFrame.AnchorPoint = Vector2.new(0, 0)
				tradeUi.PartnerOfferFrame.Position = UDim2.fromOffset(18, 220)
				tradeUi.PartnerOfferFrame.Size = UDim2.new(1, -36, 0, 96)
				tradeUi.PartnerOfferTitle.TextSize = 12
				tradeUi.PartnerOfferViewport.Position = UDim2.fromOffset(12, 34)
				tradeUi.PartnerOfferViewport.Size = UDim2.new(1, -24, 0, 44)
				tradeUi.PartnerOfferLabel.Position = UDim2.fromOffset(12, 80)
				tradeUi.PartnerOfferLabel.Size = UDim2.new(1, -24, 0, 16)
				tradeUi.PartnerOfferLabel.TextSize = 10
			end
			tradeUi.SelectedModelLabel.Position = UDim2.fromOffset(18, 326)
			tradeUi.SelectedModelLabel.Size = UDim2.new(1, -36, 0, 32)
			tradeUi.SelectedModelLabel.TextSize = 13
			tradeUi.CharacterScroll.Position = UDim2.fromOffset(18, 364)
			tradeUi.CharacterScroll.Size = UDim2.new(1, -36, 0, 118)
			tradeUi.OfferShardsBox.Position = UDim2.fromOffset(18, 494)
			tradeUi.OfferShardsBox.Size = UDim2.new(1, -36, 0, 38)
			tradeUi.OfferShardsBox.TextSize = 13
			tradeUi.OfferJJKBox.AnchorPoint = Vector2.new(0, 0)
			tradeUi.OfferJJKBox.Position = UDim2.fromOffset(18, 540)
			tradeUi.OfferJJKBox.Size = UDim2.new(1, -36, 0, 38)
			tradeUi.OfferJJKBox.TextSize = 13
			tradeUi.UpdateOfferButton.Position = UDim2.fromOffset(18, 590)
			tradeUi.UpdateOfferButton.Size = UDim2.new(1, -36, 0, 40)
			tradeUi.UpdateOfferButton.TextSize = 13
			tradeUi.AcceptFinalButton.Position = UDim2.fromOffset(18, 640)
			tradeUi.AcceptFinalButton.Size = UDim2.new(1, -36, 0, 40)
			tradeUi.AcceptFinalButton.TextSize = 13
			tradeUi.CancelButton.AnchorPoint = Vector2.new(0, 0)
			tradeUi.CancelButton.Position = UDim2.fromOffset(18, 688)
			tradeUi.CancelButton.Size = UDim2.new(1, -36, 0, 40)
			tradeUi.CancelButton.TextSize = 13
			tradeUi.OfferSummary.Position = UDim2.fromOffset(18, 740)
			tradeUi.OfferSummary.Size = UDim2.new(1, -36, 0, 88)
			tradeUi.OfferSummary.TextSize = 12
		else
			tradeUi.RequestFrame.Parent = tradeUi.RootPanel
			tradeUi.ActiveFrame.Parent = tradeUi.RootPanel
			tradeUi.RequestFrame.Position = UDim2.new(0, 0, 0, 0)
			tradeUi.RequestFrame.Size = UDim2.new(0.38, -8, 1, 0)
			tradeUi.ActiveFrame.Position = UDim2.new(0.38, 12, 0, 0)
			tradeUi.ActiveFrame.Size = UDim2.new(0.62, -12, 1, 0)
			if tradeUi.YourOfferFrame and tradeUi.PartnerOfferFrame and tradeUi.YourOfferTitle and tradeUi.PartnerOfferTitle then
				tradeUi.YourOfferFrame.Position = UDim2.fromOffset(18, 114)
				tradeUi.YourOfferFrame.Size = UDim2.new(0.5, -24, 0, 82)
				tradeUi.YourOfferTitle.TextSize = 13
				tradeUi.YourOfferViewport.Position = UDim2.fromOffset(12, 34)
				tradeUi.YourOfferViewport.Size = UDim2.new(1, -24, 0, 38)
				tradeUi.YourOfferLabel.Position = UDim2.fromOffset(12, 76)
				tradeUi.YourOfferLabel.Size = UDim2.new(1, -24, 0, 14)
				tradeUi.YourOfferLabel.TextSize = 11
				tradeUi.PartnerOfferFrame.AnchorPoint = Vector2.new(1, 0)
				tradeUi.PartnerOfferFrame.Position = UDim2.new(1, -18, 0, 114)
				tradeUi.PartnerOfferFrame.Size = UDim2.new(0.5, -24, 0, 82)
				tradeUi.PartnerOfferTitle.TextSize = 13
				tradeUi.PartnerOfferViewport.Position = UDim2.fromOffset(12, 34)
				tradeUi.PartnerOfferViewport.Size = UDim2.new(1, -24, 0, 38)
				tradeUi.PartnerOfferLabel.Position = UDim2.fromOffset(12, 76)
				tradeUi.PartnerOfferLabel.Size = UDim2.new(1, -24, 0, 14)
				tradeUi.PartnerOfferLabel.TextSize = 11
			end
			tradeUi.SelectedModelLabel.Position = UDim2.fromOffset(18, 202)
			tradeUi.SelectedModelLabel.Size = UDim2.new(1, -36, 0, 20)
			tradeUi.SelectedModelLabel.TextSize = 15
			tradeUi.CharacterScroll.Position = UDim2.fromOffset(18, 228)
			tradeUi.CharacterScroll.Size = UDim2.new(1, -36, 0, 90)
			tradeUi.OfferShardsBox.Position = UDim2.fromOffset(18, 326)
			tradeUi.OfferShardsBox.Size = UDim2.new(0.5, -24, 0, 40)
			tradeUi.OfferShardsBox.TextSize = 15
			tradeUi.OfferJJKBox.AnchorPoint = Vector2.new(1, 0)
			tradeUi.OfferJJKBox.Position = UDim2.new(1, -18, 0, 326)
			tradeUi.OfferJJKBox.Size = UDim2.new(0.5, -24, 0, 40)
			tradeUi.OfferJJKBox.TextSize = 15
			tradeUi.UpdateOfferButton.Position = UDim2.fromOffset(18, 380)
			tradeUi.UpdateOfferButton.Size = UDim2.new(1, -36, 0, 42)
			tradeUi.UpdateOfferButton.TextSize = 15
			tradeUi.AcceptFinalButton.Position = UDim2.fromOffset(18, 434)
			tradeUi.AcceptFinalButton.Size = UDim2.new(0.5, -24, 0, 42)
			tradeUi.AcceptFinalButton.TextSize = 14
			tradeUi.CancelButton.AnchorPoint = Vector2.new(1, 0)
			tradeUi.CancelButton.Position = UDim2.new(1, -18, 0, 434)
			tradeUi.CancelButton.Size = UDim2.new(0.5, -24, 0, 42)
			tradeUi.CancelButton.TextSize = 14
			tradeUi.OfferSummary.Position = UDim2.fromOffset(18, 486)
			tradeUi.OfferSummary.Size = UDim2.new(1, -36, 1, -504)
			tradeUi.OfferSummary.TextSize = 15
		end
	end

	if dungeonUi.MobileScroll and dungeonUi.InfoFrame and dungeonUi.AlliesFrame and dungeonUi.EnemiesFrame and dungeonUi.LogFrame and dungeonUi.RootPanel then
		dungeonUi.MobileScroll.Visible = compact
		if compact then
			dungeonUi.InfoFrame.Parent = dungeonUi.MobileScroll
			dungeonUi.AlliesFrame.Parent = dungeonUi.MobileScroll
			dungeonUi.EnemiesFrame.Parent = dungeonUi.MobileScroll
			dungeonUi.LogFrame.Parent = dungeonUi.MobileScroll
			dungeonUi.InfoFrame.Position = UDim2.fromOffset(0, 0)
			dungeonUi.InfoFrame.Size = UDim2.new(1, 0, 0, 242)
			dungeonUi.AlliesFrame.Position = UDim2.fromOffset(0, 254)
			dungeonUi.AlliesFrame.Size = UDim2.new(1, 0, 0, 314)
			dungeonUi.EnemiesFrame.Position = UDim2.fromOffset(0, 580)
			dungeonUi.EnemiesFrame.Size = UDim2.new(1, 0, 0, 314)
			dungeonUi.LogFrame.Position = UDim2.fromOffset(0, 906)
			dungeonUi.LogFrame.Size = UDim2.new(1, 0, 0, 340)
			dungeonUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 1258)
			dungeonUi.TitleLabel.Size = UDim2.new(1, -170, 0, 24)
			dungeonUi.TitleLabel.TextSize = 19
			dungeonUi.PrevStageButton.Position = UDim2.new(1, -144, 0, 14)
			dungeonUi.PrevStageButton.Size = UDim2.fromOffset(28, 24)
			dungeonUi.PrevStageButton.TextSize = 14
			dungeonUi.StagePageLabel.Position = UDim2.new(1, -112, 0, 14)
			dungeonUi.StagePageLabel.Size = UDim2.fromOffset(72, 24)
			dungeonUi.StagePageLabel.TextSize = 11
			dungeonUi.NextStageButton.Position = UDim2.new(1, -36, 0, 14)
			dungeonUi.NextStageButton.Size = UDim2.fromOffset(28, 24)
			dungeonUi.NextStageButton.TextSize = 14
			dungeonUi.DescriptionLabel.Size = UDim2.new(1, -36, 0, 52)
			dungeonUi.DescriptionLabel.TextSize = 12
			dungeonUi.RewardLabel.Position = UDim2.fromOffset(18, 104)
			dungeonUi.RewardLabel.Size = UDim2.new(1, -36, 0, 18)
			dungeonUi.RewardLabel.TextSize = 12
			dungeonUi.TurnLabel.Position = UDim2.fromOffset(18, 124)
			dungeonUi.TurnLabel.Size = UDim2.new(1, -36, 0, 18)
			dungeonUi.TurnLabel.TextSize = 12
			dungeonUi.TargetLabel.Position = UDim2.fromOffset(18, 144)
			dungeonUi.TargetLabel.Size = UDim2.new(1, -36, 0, 18)
			dungeonUi.TargetLabel.TextSize = 11
			dungeonUi.StartButton.AnchorPoint = Vector2.new(0, 0)
			dungeonUi.StartButton.Position = UDim2.fromOffset(18, 172)
			dungeonUi.StartButton.Size = UDim2.new(0.5, -24, 0, 30)
			dungeonUi.StartButton.TextSize = 11
			dungeonUi.BestButton.AnchorPoint = Vector2.new(1, 0)
			dungeonUi.BestButton.Position = UDim2.new(1, -18, 0, 172)
			dungeonUi.BestButton.Size = UDim2.new(0.5, -24, 0, 30)
			dungeonUi.BestButton.TextSize = 11
			dungeonUi.AttackButton.AnchorPoint = Vector2.new(0, 0)
			dungeonUi.AttackButton.Position = UDim2.fromOffset(18, 208)
			dungeonUi.AttackButton.Size = UDim2.new(0.5, -24, 0, 30)
			dungeonUi.AttackButton.TextSize = 11
			dungeonUi.SkillButton.AnchorPoint = Vector2.new(1, 0)
			dungeonUi.SkillButton.Position = UDim2.new(1, -18, 0, 208)
			dungeonUi.SkillButton.Size = UDim2.new(0.5, -24, 0, 30)
			dungeonUi.SkillButton.TextSize = 11
			dungeonUi.CancelButton.AnchorPoint = Vector2.new(0.5, 1)
			dungeonUi.CancelButton.Position = UDim2.new(0.5, 0, 1, -10)
			dungeonUi.CancelButton.Size = UDim2.new(1, -36, 0, 30)
			dungeonUi.CancelButton.TextSize = 11
		else
			dungeonUi.InfoFrame.Parent = dungeonUi.RootPanel
			dungeonUi.AlliesFrame.Parent = dungeonUi.RootPanel
			dungeonUi.EnemiesFrame.Parent = dungeonUi.RootPanel
			dungeonUi.LogFrame.Parent = dungeonUi.RootPanel
			dungeonUi.InfoFrame.Position = UDim2.fromOffset(0, 0)
			dungeonUi.InfoFrame.Size = UDim2.new(1, 0, 0, 176)
			dungeonUi.AlliesFrame.Position = UDim2.fromOffset(0, 190)
			dungeonUi.AlliesFrame.Size = UDim2.new(0.5, -8, 0, 314)
			dungeonUi.EnemiesFrame.Position = UDim2.new(0.5, 8, 0, 190)
			dungeonUi.EnemiesFrame.Size = UDim2.new(0.5, -8, 0, 314)
			dungeonUi.LogFrame.Position = UDim2.fromOffset(0, 518)
			dungeonUi.LogFrame.Size = UDim2.new(1, 0, 1, -518)
			dungeonUi.TitleLabel.Size = UDim2.new(0.48, -18, 0, 26)
			dungeonUi.TitleLabel.TextSize = 22
			dungeonUi.PrevStageButton.Position = UDim2.new(0.49, 0, 0, 12)
			dungeonUi.PrevStageButton.Size = UDim2.fromOffset(34, 30)
			dungeonUi.PrevStageButton.TextSize = 16
			dungeonUi.StagePageLabel.Position = UDim2.new(0.49, 42, 0, 14)
			dungeonUi.StagePageLabel.Size = UDim2.fromOffset(106, 24)
			dungeonUi.StagePageLabel.TextSize = 13
			dungeonUi.NextStageButton.Position = UDim2.new(0.49, 154, 0, 12)
			dungeonUi.NextStageButton.Size = UDim2.fromOffset(34, 30)
			dungeonUi.NextStageButton.TextSize = 16
			dungeonUi.DescriptionLabel.Size = UDim2.new(0.52, -18, 0, 66)
			dungeonUi.DescriptionLabel.TextSize = 14
		end
	end

	if raidUi.MobileScroll and raidUi.HeaderFrame and raidUi.LobbiesFrame and raidUi.PartyFrame and raidUi.BossFrame and raidUi.BottomFrame and raidUi.RootPanel then
		raidUi.MobileScroll.Visible = compact
		if compact then
			raidUi.HeaderFrame.Parent = raidUi.MobileScroll
			raidUi.LobbiesFrame.Parent = raidUi.MobileScroll
			raidUi.PartyFrame.Parent = raidUi.MobileScroll
			raidUi.BossFrame.Parent = raidUi.MobileScroll
			raidUi.BottomFrame.Parent = raidUi.MobileScroll
			raidUi.HeaderFrame.Position = UDim2.fromOffset(0, 0)
			raidUi.HeaderFrame.Size = UDim2.new(1, 0, 0, 286)
			raidUi.LobbiesFrame.Position = UDim2.fromOffset(0, 298)
			raidUi.LobbiesFrame.Size = UDim2.new(1, 0, 0, 220)
			raidUi.PartyFrame.Position = UDim2.fromOffset(0, 530)
			raidUi.PartyFrame.Size = UDim2.new(1, 0, 0, 316)
			raidUi.BossFrame.Position = UDim2.fromOffset(0, 858)
			raidUi.BossFrame.Size = UDim2.new(1, 0, 0, 316)
			raidUi.BottomFrame.Position = UDim2.fromOffset(0, 1186)
			raidUi.BottomFrame.Size = UDim2.new(1, 0, 0, 360)
			raidUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 1558)
			raidUi.CreateButton.Size = UDim2.new(0.5, -24, 0, 34)
			raidUi.JoinButton.Size = UDim2.new(0.5, -24, 0, 30)
			raidUi.StartButton.Size = UDim2.new(0.5, -24, 0, 30)
			raidUi.LeaveButton.Size = UDim2.new(0.5, -24, 0, 30)
			raidUi.CreateButton.AnchorPoint = Vector2.new(0, 0)
			raidUi.CreateButton.Position = UDim2.fromOffset(18, 200)
			raidUi.JoinButton.AnchorPoint = Vector2.new(1, 0)
			raidUi.JoinButton.Position = UDim2.new(1, -18, 0, 200)
			raidUi.StartButton.AnchorPoint = Vector2.new(0, 0)
			raidUi.StartButton.Position = UDim2.fromOffset(18, 238)
			raidUi.LeaveButton.AnchorPoint = Vector2.new(1, 0)
			raidUi.LeaveButton.Position = UDim2.new(1, -18, 0, 238)
			raidUi.TitleLabel.Size = UDim2.new(1, -36, 0, 24)
			raidUi.TitleLabel.TextSize = 18
			raidUi.InfoLabel.Size = UDim2.new(1, -36, 0, 54)
			raidUi.InfoLabel.TextSize = 12
			raidUi.DefinitionButtons.GojoRaid.Position = UDim2.fromOffset(18, 138)
			raidUi.DefinitionButtons.GojoRaid.Size = UDim2.fromOffset(72, 26)
			raidUi.DefinitionButtons.KanekiRaid.Position = UDim2.fromOffset(98, 138)
			raidUi.DefinitionButtons.KanekiRaid.Size = UDim2.fromOffset(78, 26)
			raidUi.ModeButtons.Easy.Position = UDim2.fromOffset(184, 138)
			raidUi.ModeButtons.Easy.Size = UDim2.fromOffset(52, 26)
			raidUi.ModeButtons.Normal.Position = UDim2.fromOffset(242, 138)
			raidUi.ModeButtons.Normal.Size = UDim2.fromOffset(66, 26)
			raidUi.ModeButtons.Hard.Position = UDim2.new(1, -70, 0, 138)
			raidUi.ModeButtons.Hard.Size = UDim2.fromOffset(52, 26)
			if raidUi.CharacterListTitle and raidUi.LogTitle then
				raidUi.CharacterListTitle.Position = UDim2.fromOffset(18, 14)
				raidUi.CharacterListTitle.Size = UDim2.new(1, -36, 0, 18)
				raidUi.CharacterListTitle.TextSize = 12
				raidUi.LogTitle.Position = UDim2.fromOffset(18, 174)
				raidUi.LogTitle.Size = UDim2.new(1, -36, 0, 18)
				raidUi.LogTitle.TextSize = 12
			end
			raidUi.CharacterScroll.Position = UDim2.fromOffset(14, 38)
			raidUi.CharacterScroll.Size = UDim2.new(1, -28, 0, 124)
			raidUi.LogLabel.Position = UDim2.fromOffset(18, 198)
			raidUi.LogLabel.Size = UDim2.new(1, -36, 0, 146)
		else
			raidUi.HeaderFrame.Parent = raidUi.RootPanel
			raidUi.LobbiesFrame.Parent = raidUi.RootPanel
			raidUi.PartyFrame.Parent = raidUi.RootPanel
			raidUi.BossFrame.Parent = raidUi.RootPanel
			raidUi.BottomFrame.Parent = raidUi.RootPanel
			raidUi.HeaderFrame.Position = UDim2.fromOffset(0, 0)
			raidUi.HeaderFrame.Size = UDim2.new(1, 0, 0, 174)
			raidUi.LobbiesFrame.Position = UDim2.fromOffset(0, 218)
			raidUi.LobbiesFrame.Size = UDim2.new(0.32, -8, 0, 316)
			raidUi.PartyFrame.Position = UDim2.new(0.32, 8, 0, 218)
			raidUi.PartyFrame.Size = UDim2.new(0.32, -8, 0, 316)
			raidUi.BossFrame.Position = UDim2.new(0.64, 8, 0, 218)
			raidUi.BossFrame.Size = UDim2.new(0.36, -8, 0, 316)
			raidUi.BottomFrame.Position = UDim2.fromOffset(0, 512)
			raidUi.BottomFrame.Size = UDim2.new(1, 0, 1, -512)
			raidUi.CreateButton.Size = UDim2.fromOffset(152, 38)
			raidUi.JoinButton.Size = UDim2.fromOffset(152, 32)
			raidUi.StartButton.Size = UDim2.fromOffset(152, 32)
			raidUi.LeaveButton.Size = UDim2.fromOffset(152, 26)
			raidUi.CreateButton.AnchorPoint = Vector2.new(1, 0)
			raidUi.CreateButton.Position = UDim2.new(1, -18, 0, 18)
			raidUi.JoinButton.AnchorPoint = Vector2.new(1, 0)
			raidUi.JoinButton.Position = UDim2.new(1, -18, 0, 62)
			raidUi.StartButton.AnchorPoint = Vector2.new(1, 0)
			raidUi.StartButton.Position = UDim2.new(1, -18, 0, 100)
			raidUi.LeaveButton.AnchorPoint = Vector2.new(1, 0)
			raidUi.LeaveButton.Position = UDim2.new(1, -18, 0, 138)
			raidUi.TitleLabel.Size = UDim2.new(1, -36, 0, 26)
			raidUi.TitleLabel.TextSize = 22
			raidUi.InfoLabel.Size = UDim2.new(0.56, -18, 0, 60)
			raidUi.InfoLabel.TextSize = 14
			raidUi.DefinitionButtons.GojoRaid.Position = UDim2.fromOffset(18, 168)
			raidUi.DefinitionButtons.GojoRaid.Size = UDim2.fromOffset(82, 28)
			raidUi.DefinitionButtons.KanekiRaid.Position = UDim2.fromOffset(108, 168)
			raidUi.DefinitionButtons.KanekiRaid.Size = UDim2.fromOffset(92, 28)
			raidUi.ModeButtons.Easy.Position = UDim2.fromOffset(208, 168)
			raidUi.ModeButtons.Easy.Size = UDim2.fromOffset(82, 28)
			raidUi.ModeButtons.Normal.Position = UDim2.fromOffset(298, 168)
			raidUi.ModeButtons.Normal.Size = UDim2.fromOffset(92, 28)
			raidUi.ModeButtons.Hard.Position = UDim2.fromOffset(398, 168)
			raidUi.ModeButtons.Hard.Size = UDim2.fromOffset(82, 28)
			if raidUi.CharacterListTitle and raidUi.LogTitle then
				raidUi.CharacterListTitle.Position = UDim2.fromOffset(18, 14)
				raidUi.CharacterListTitle.Size = UDim2.new(0.54, -18, 0, 18)
				raidUi.CharacterListTitle.TextSize = 13
				raidUi.LogTitle.Position = UDim2.new(0.56, 0, 0, 14)
				raidUi.LogTitle.Size = UDim2.new(0.44, -18, 0, 18)
				raidUi.LogTitle.TextSize = 13
			end
			raidUi.CharacterScroll.Position = UDim2.fromOffset(14, 38)
			raidUi.CharacterScroll.Size = UDim2.new(0.56, -22, 1, -52)
			raidUi.LogLabel.Position = UDim2.new(0.56, 0, 0, 38)
			raidUi.LogLabel.Size = UDim2.new(0.44, -18, 1, -52)
		end
	end

	if pvpUi.MobileScroll and pvpUi.HeaderFrame and pvpUi.LobbyFrame and pvpUi.BattleFrame and pvpUi.RootPanel then
		pvpUi.MobileScroll.Visible = compact
		if compact then
			pvpUi.HeaderFrame.Parent = pvpUi.MobileScroll
			pvpUi.LobbyFrame.Parent = pvpUi.MobileScroll
			pvpUi.BattleFrame.Parent = pvpUi.MobileScroll
			pvpUi.HeaderFrame.Position = UDim2.fromOffset(0, 0)
			pvpUi.HeaderFrame.Size = UDim2.new(1, 0, 0, 344)
			pvpUi.LobbyFrame.Position = UDim2.fromOffset(0, 356)
			pvpUi.LobbyFrame.Size = UDim2.new(1, 0, 0, 596)
			pvpUi.BattleFrame.Position = UDim2.fromOffset(0, 964)
			pvpUi.BattleFrame.Size = UDim2.new(1, 0, 0, 734)
			pvpUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 1710)
			pvpUi.TitleLabel.Size = UDim2.new(1, -36, 0, 24)
			pvpUi.TitleLabel.TextSize = 18
			pvpUi.InfoLabel.Size = UDim2.new(1, -36, 0, 54)
			pvpUi.InfoLabel.TextSize = 12
			pvpUi.PasswordBox.AnchorPoint = Vector2.new(0, 0)
			pvpUi.PasswordBox.Position = UDim2.fromOffset(18, 110)
			pvpUi.PasswordBox.Size = UDim2.new(1, -36, 0, 34)
			pvpUi.FormatLabel.Position = UDim2.fromOffset(18, 154)
			pvpUi.FormatButtons["1v1"].Position = UDim2.fromOffset(18, 178)
			pvpUi.FormatButtons["1v1"].Size = UDim2.new(0.5, -24, 0, 30)
			pvpUi.FormatButtons["2v2"].Position = UDim2.new(0.5, 6, 0, 178)
			pvpUi.FormatButtons["2v2"].Size = UDim2.new(0.5, -24, 0, 30)
			pvpUi.QueueButton.AnchorPoint = Vector2.new(0, 0)
			pvpUi.QueueButton.Position = UDim2.fromOffset(18, 220)
			pvpUi.QueueButton.Size = UDim2.new(1, -36, 0, 32)
			pvpUi.CreatePrivateButton.AnchorPoint = Vector2.new(0, 0)
			pvpUi.CreatePrivateButton.Position = UDim2.fromOffset(18, 260)
			pvpUi.CreatePrivateButton.Size = UDim2.new(1, -36, 0, 32)
			pvpUi.StartButton.AnchorPoint = Vector2.new(0, 0)
			pvpUi.StartButton.Position = UDim2.fromOffset(18, 300)
			pvpUi.StartButton.Size = UDim2.new(1, -36, 0, 32)
			pvpUi.LobbyScroll.Position = UDim2.fromOffset(14, 40)
			pvpUi.LobbyScroll.Size = UDim2.new(1, -28, 0, 138)
			pvpUi.JoinButton.Position = UDim2.fromOffset(14, 188)
			pvpUi.JoinButton.Size = UDim2.new(1, -28, 0, 32)
			for index, cardRef in ipairs(pvpUi.SelectedCardRefs) do
				cardRef.Root.Position = UDim2.fromOffset(12, 232 + ((index - 1) * 58))
			end
			pvpUi.LoadoutScroll.Position = UDim2.fromOffset(14, 412)
			pvpUi.LoadoutScroll.Size = UDim2.new(1, -28, 0, 170)
			pvpUi.BattleInfoLabel.Size = UDim2.new(1, -36, 0, 18)
			pvpUi.StatusLabel.Position = UDim2.fromOffset(18, 38)
			pvpUi.StatusLabel.Size = UDim2.new(1, -36, 0, 34)
			pvpUi.StatusLabel.TextWrapped = true
			pvpUi.AlliesFrame.Position = UDim2.fromOffset(0, 84)
			pvpUi.AlliesFrame.Size = UDim2.new(1, 0, 0, 170)
			pvpUi.EnemiesFrame.Position = UDim2.fromOffset(0, 262)
			pvpUi.EnemiesFrame.Size = UDim2.new(1, 0, 0, 170)
			pvpUi.AttackButton.Position = UDim2.fromOffset(18, 444)
			pvpUi.AttackButton.Size = UDim2.new(0.5, -24, 0, 32)
			pvpUi.SkillButton.Position = UDim2.new(0.5, 6, 0, 444)
			pvpUi.SkillButton.Size = UDim2.new(0.5, -24, 0, 32)
			pvpUi.LogLabel.Position = UDim2.fromOffset(18, 490)
			pvpUi.LogLabel.Size = UDim2.new(1, -36, 0, 226)
		else
			pvpUi.HeaderFrame.Parent = pvpUi.RootPanel
			pvpUi.LobbyFrame.Parent = pvpUi.RootPanel
			pvpUi.BattleFrame.Parent = pvpUi.RootPanel
			pvpUi.HeaderFrame.Position = UDim2.fromOffset(0, 0)
			pvpUi.HeaderFrame.Size = UDim2.new(1, 0, 0, 174)
			pvpUi.LobbyFrame.Position = UDim2.fromOffset(0, 188)
			pvpUi.LobbyFrame.Size = UDim2.new(0.34, -10, 1, -188)
			pvpUi.BattleFrame.Position = UDim2.new(0.34, 10, 0, 188)
			pvpUi.BattleFrame.Size = UDim2.new(0.66, -10, 1, -188)
			pvpUi.TitleLabel.Size = UDim2.new(0.34, 0, 0, 26)
			pvpUi.TitleLabel.TextSize = 22
			pvpUi.InfoLabel.Size = UDim2.new(0.52, -18, 0, 60)
			pvpUi.InfoLabel.TextSize = 14
			pvpUi.PasswordBox.AnchorPoint = Vector2.new(1, 0)
			pvpUi.PasswordBox.Position = UDim2.new(1, -18, 0, 18)
			pvpUi.PasswordBox.Size = UDim2.fromOffset(178, 32)
			pvpUi.FormatLabel.Position = UDim2.fromOffset(18, 112)
			pvpUi.FormatButtons["1v1"].Position = UDim2.fromOffset(18, 136)
			pvpUi.FormatButtons["1v1"].Size = UDim2.fromOffset(82, 28)
			pvpUi.FormatButtons["2v2"].Position = UDim2.fromOffset(108, 136)
			pvpUi.FormatButtons["2v2"].Size = UDim2.fromOffset(82, 28)
			pvpUi.QueueButton.AnchorPoint = Vector2.new(1, 0)
			pvpUi.QueueButton.Position = UDim2.new(1, -18, 0, 56)
			pvpUi.QueueButton.Size = UDim2.fromOffset(178, 30)
			pvpUi.CreatePrivateButton.AnchorPoint = Vector2.new(1, 0)
			pvpUi.CreatePrivateButton.Position = UDim2.new(1, -18, 0, 92)
			pvpUi.CreatePrivateButton.Size = UDim2.fromOffset(178, 30)
			pvpUi.StartButton.AnchorPoint = Vector2.new(1, 0)
			pvpUi.StartButton.Position = UDim2.new(1, -18, 0, 128)
			pvpUi.StartButton.Size = UDim2.fromOffset(178, 30)
			pvpUi.LobbyScroll.Position = UDim2.fromOffset(14, 40)
			pvpUi.LobbyScroll.Size = UDim2.new(1, -28, 0.48, -50)
			pvpUi.JoinButton.Position = UDim2.new(0, 14, 0.48, -2)
			pvpUi.JoinButton.Size = UDim2.new(1, -28, 0, 30)
			for index, cardRef in ipairs(pvpUi.SelectedCardRefs) do
				cardRef.Root.Position = UDim2.new(0, 12, 0.48, 58 + ((index - 1) * 58))
			end
			pvpUi.LoadoutScroll.Position = UDim2.new(0, 14, 0.48, 238)
			pvpUi.LoadoutScroll.Size = UDim2.new(1, -28, 1, -252)
			pvpUi.BattleInfoLabel.Size = UDim2.new(1, -36, 0, 18)
			pvpUi.StatusLabel.Position = UDim2.fromOffset(18, 36)
			pvpUi.StatusLabel.Size = UDim2.new(1, -36, 0, 18)
			pvpUi.StatusLabel.TextWrapped = false
			pvpUi.AlliesFrame.Position = UDim2.fromOffset(0, 64)
			pvpUi.AlliesFrame.Size = UDim2.new(0.5, 0, 0, 360)
			pvpUi.EnemiesFrame.Position = UDim2.new(0.5, 0, 0, 64)
			pvpUi.EnemiesFrame.Size = UDim2.new(0.5, 0, 0, 360)
			pvpUi.AttackButton.Position = UDim2.fromOffset(18, 432)
			pvpUi.AttackButton.Size = UDim2.new(0.5, -24, 0, 34)
			pvpUi.SkillButton.Position = UDim2.new(0.5, 6, 0, 432)
			pvpUi.SkillButton.Size = UDim2.new(0.5, -24, 0, 34)
			pvpUi.LogLabel.Position = UDim2.fromOffset(18, 478)
			pvpUi.LogLabel.Size = UDim2.new(1, -36, 1, -492)
		end
	end

	if craftUi.MobileScroll and craftUi.RootPanel and craftUi.MainFrame then
		craftUi.MobileScroll.Visible = compact
		if compact then
			craftUi.Title.Parent = craftUi.MobileScroll
			craftUi.PrevRecipeButton.Parent = craftUi.MobileScroll
			craftUi.NextRecipeButton.Parent = craftUi.MobileScroll
			craftUi.PageLabel.Parent = craftUi.MobileScroll
			craftUi.InfoLabel.Parent = craftUi.MobileScroll
			craftUi.MainFrame.Parent = craftUi.MobileScroll
			craftUi.Title.Position = UDim2.fromOffset(0, 0)
			craftUi.Title.Size = UDim2.new(1, -140, 0, 24)
			craftUi.Title.TextSize = 18
			craftUi.PrevRecipeButton.Position = UDim2.new(1, -82, 0, 0)
			craftUi.PrevRecipeButton.Size = UDim2.fromOffset(34, 24)
			craftUi.NextRecipeButton.Position = UDim2.new(1, 0, 0, 0)
			craftUi.NextRecipeButton.Size = UDim2.fromOffset(34, 24)
			craftUi.PageLabel.Position = UDim2.new(1, -40, 0, 0)
			craftUi.PageLabel.Size = UDim2.fromOffset(34, 24)
			craftUi.PageLabel.TextSize = 10
			craftUi.InfoLabel.Position = UDim2.fromOffset(0, 30)
			craftUi.InfoLabel.Size = UDim2.new(1, 0, 0, 34)
			craftUi.InfoLabel.TextSize = 12
			craftUi.MainFrame.Position = UDim2.fromOffset(0, 74)
			craftUi.MainFrame.Size = UDim2.new(1, 0, 0, 734)
			craftUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, 820)
			craftUi.ResultViewport.Position = UDim2.new(0.5, -70, 0, 18)
			craftUi.ResultViewport.Size = UDim2.fromOffset(140, 140)
			craftUi.ResultName.Position = UDim2.fromOffset(18, 168)
			craftUi.ResultName.Size = UDim2.new(1, -36, 0, 26)
			craftUi.ResultName.TextSize = 18
			craftUi.ResultDescription.Position = UDim2.fromOffset(18, 198)
			craftUi.ResultDescription.Size = UDim2.new(1, -36, 0, 56)
			craftUi.ResultDescription.TextSize = 12
			craftUi.RequirementsLabel.Position = UDim2.fromOffset(18, 266)
			craftUi.RequirementsLabel.Size = UDim2.new(1, -36, 0, 140)
			craftUi.RequirementsLabel.TextSize = 12
			craftUi.QuestLabel.Position = UDim2.fromOffset(18, 418)
			craftUi.QuestLabel.Size = UDim2.new(1, -36, 0, 168)
			craftUi.QuestLabel.TextSize = 12
			craftUi.StatusLabel.Position = UDim2.fromOffset(18, 598)
			craftUi.StatusLabel.Size = UDim2.new(1, -36, 0, 28)
			craftUi.StatusLabel.TextSize = 12
			craftUi.CraftButton.Position = UDim2.fromOffset(18, 638)
			craftUi.CraftButton.Size = UDim2.new(1, -36, 0, 38)
			craftUi.CraftButton.TextSize = 13
			craftUi.ClaimButton.Position = UDim2.fromOffset(18, 684)
			craftUi.ClaimButton.Size = UDim2.new(1, -36, 0, 38)
			craftUi.ClaimButton.TextSize = 13
		else
			craftUi.Title.Parent = craftUi.RootPanel
			craftUi.PrevRecipeButton.Parent = craftUi.RootPanel
			craftUi.NextRecipeButton.Parent = craftUi.RootPanel
			craftUi.PageLabel.Parent = craftUi.RootPanel
			craftUi.InfoLabel.Parent = craftUi.RootPanel
			craftUi.MainFrame.Parent = craftUi.RootPanel
			craftUi.Title.Position = UDim2.fromOffset(0, 0)
			craftUi.Title.Size = UDim2.new(1, -140, 0, 24)
			craftUi.Title.TextSize = 20
			craftUi.PrevRecipeButton.Position = UDim2.new(1, -82, 0, 0)
			craftUi.PrevRecipeButton.Size = UDim2.fromOffset(34, 24)
			craftUi.NextRecipeButton.Position = UDim2.new(1, 0, 0, 0)
			craftUi.NextRecipeButton.Size = UDim2.fromOffset(34, 24)
			craftUi.PageLabel.Position = UDim2.new(1, -40, 0, 0)
			craftUi.PageLabel.Size = UDim2.fromOffset(34, 24)
			craftUi.PageLabel.TextSize = 11
			craftUi.InfoLabel.Position = UDim2.fromOffset(0, 28)
			craftUi.InfoLabel.Size = UDim2.new(1, 0, 0, 18)
			craftUi.InfoLabel.TextSize = 14
			craftUi.MainFrame.Position = UDim2.fromOffset(0, 64)
			craftUi.MainFrame.Size = UDim2.new(1, 0, 1, -64)
			craftUi.ResultViewport.Position = UDim2.fromOffset(18, 18)
			craftUi.ResultViewport.Size = UDim2.fromOffset(160, 160)
			craftUi.ResultName.Position = UDim2.fromOffset(196, 18)
			craftUi.ResultName.Size = UDim2.new(1, -214, 0, 28)
			craftUi.ResultName.TextSize = 22
			craftUi.ResultDescription.Position = UDim2.fromOffset(196, 52)
			craftUi.ResultDescription.Size = UDim2.new(1, -214, 0, 64)
			craftUi.ResultDescription.TextSize = 14
			craftUi.RequirementsLabel.Position = UDim2.fromOffset(18, 194)
			craftUi.RequirementsLabel.Size = UDim2.new(0.48, -24, 0, 182)
			craftUi.RequirementsLabel.TextSize = 14
			craftUi.QuestLabel.Position = UDim2.new(0.52, 6, 0, 194)
			craftUi.QuestLabel.Size = UDim2.new(0.48, -24, 0, 182)
			craftUi.QuestLabel.TextSize = 14
			craftUi.StatusLabel.Position = UDim2.fromOffset(18, 386)
			craftUi.StatusLabel.Size = UDim2.new(1, -36, 0, 18)
			craftUi.StatusLabel.TextSize = 13
			craftUi.CraftButton.Position = UDim2.fromOffset(18, 420)
			craftUi.CraftButton.Size = UDim2.fromOffset(170, 40)
			craftUi.CraftButton.TextSize = 14
			craftUi.ClaimButton.Position = UDim2.fromOffset(204, 420)
			craftUi.ClaimButton.Size = UDim2.fromOffset(210, 40)
			craftUi.ClaimButton.TextSize = 14
		end
	end

	if seasonPassUi.MobileScroll and seasonPassUi.RootPanel then
		seasonPassUi.MobileScroll.Visible = compact
		if compact then
			for _, guiObject in ipairs({
				seasonPassUi.Title,
				seasonPassUi.InfoLabel,
				seasonPassUi.ModeSeasonButton,
				seasonPassUi.ModeBeginnerButton,
				seasonPassUi.ProgressFrame,
				seasonPassUi.ClaimAllButton,
				seasonPassUi.DailyLabel,
				seasonPassUi.DailyMissionsLabel,
				seasonPassUi.RewardLabel,
				seasonPassUi.Scroll,
				seasonPassUi.BeginnerSummaryLabel,
				seasonPassUi.BeginnerScroll,
				seasonPassUi.BeginnerCompletionFrame,
			}) do
				guiObject.Parent = seasonPassUi.MobileScroll
			end
			seasonPassUi.BeginnerCompletionFrame.AnchorPoint = Vector2.new(0, 0)
			seasonPassUi.MobileScroll.CanvasSize = UDim2.fromOffset(0, seasonPassUi.Mode == "Beginner" and 734 or 622)
		else
			for _, guiObject in ipairs({
				seasonPassUi.Title,
				seasonPassUi.InfoLabel,
				seasonPassUi.ModeSeasonButton,
				seasonPassUi.ModeBeginnerButton,
				seasonPassUi.ProgressFrame,
				seasonPassUi.ClaimAllButton,
				seasonPassUi.DailyLabel,
				seasonPassUi.DailyMissionsLabel,
				seasonPassUi.RewardLabel,
				seasonPassUi.Scroll,
				seasonPassUi.BeginnerSummaryLabel,
				seasonPassUi.BeginnerScroll,
				seasonPassUi.BeginnerCompletionFrame,
			}) do
				guiObject.Parent = seasonPassUi.RootPanel
			end
			seasonPassUi.BeginnerCompletionFrame.AnchorPoint = Vector2.new(0, 1)
		end
	end

	if rollUi.DisplayFrame then
		rollUi.DisplayFrame.Position = compact and UDim2.fromOffset(0, 0) or UDim2.new(0, 0, 0, 0)
		rollUi.DisplayFrame.Size = compact and UDim2.new(1, 0, 0, 162) or UDim2.new(0.58, -10, 0, 238)

		rollUi.ResultFrame.Position = compact and UDim2.fromOffset(0, 168) or UDim2.new(0, 0, 1, -82)
		rollUi.ResultFrame.Size = compact and UDim2.new(1, 0, 0, 56) or UDim2.new(1, -210, 0, 82)
		rollUi.NameLabel.TextSize = compact and 18 or 28
		rollUi.ChanceLabel.TextSize = compact and 12 or 14
		rollUi.QuoteLabel.TextSize = compact and 12 or 15

		rollUi.EventFrame.Position = compact and UDim2.fromOffset(0, 232) or UDim2.new(0.58, 10, 0, 0)
		rollUi.EventFrame.Size = compact and UDim2.new(1, 0, 0, 120) or UDim2.new(0.42, -10, 0, 238)
		rollUi.EventTitleLabel.TextSize = compact and 14 or 20
		rollUi.EventNameLabel.Position = compact and UDim2.fromOffset(16, 42) or UDim2.fromOffset(18, 52)
		rollUi.EventNameLabel.Size = compact and UDim2.new(1, -32, 0, 22) or UDim2.new(1, -36, 0, 26)
		rollUi.EventNameLabel.TextSize = compact and 16 or 22
		rollUi.EventTimerLabel.Position = compact and UDim2.fromOffset(16, 70) or UDim2.fromOffset(18, 90)
		rollUi.EventTimerLabel.TextSize = compact and 13 or 16
		rollUi.EventDescriptionLabel.Position = compact and UDim2.fromOffset(16, 92) or UDim2.fromOffset(18, 122)
		rollUi.EventDescriptionLabel.Size = compact and UDim2.new(1, -32, 0, 18) or UDim2.new(1, -36, 0, 74)
		rollUi.EventDescriptionLabel.TextSize = compact and 10 or 14
		rollUi.RollRewardLabel.Position = compact and UDim2.fromOffset(16, 108) or UDim2.fromOffset(18, 200)
		rollUi.RollRewardLabel.TextSize = compact and 10 or 14

		rollUi.ReelTitleLabel.Position = previewOnly
			and UDim2.fromOffset(0, 0)
			or (autoRollPreview
				and (compact and UDim2.fromOffset(0, 172) or UDim2.new(0, 0, 0, 224))
				or (compact and UDim2.fromOffset(0, 206) or UDim2.new(0, 0, 0, 252)))
		rollUi.ReelTitleLabel.TextSize = compact and 15 or 18
		rollUi.ReelHintLabel.Position = previewOnly
			and UDim2.fromOffset(0, 22)
			or (autoRollPreview
				and (compact and UDim2.fromOffset(0, 192) or UDim2.new(0, 0, 0, 248))
				or (compact and UDim2.fromOffset(0, 226) or UDim2.new(0, 0, 0, 276)))
		rollUi.ReelHintLabel.Size = compact and UDim2.new(1, 0, 0, 14) or UDim2.new(1, 0, 0, 18)
		rollUi.ReelHintLabel.TextSize = compact and 10 or 13
		rollUi.ReelHintLabel.Text = compact and uiText.Text("\u{4E2D}\u{592E}\u{3067}\u{6B62}\u{307E}\u{3063}\u{305F}\u{30AB}\u{30FC}\u{30C9}\u{304C}\u{7D50}\u{679C}\u{3067}\u{3059}\u{3002}", "The center card is your result.") or "The card that stops in the center is your pull."
		rollUi.ReelClipFrame.AnchorPoint = previewOnly and Vector2.new(0.5, 0)
			or (autoRollPreview and Vector2.new(0.5, 0) or Vector2.new(0.5, 0.5))
		rollUi.ReelClipFrame.Position = previewOnly
			and UDim2.new(0.5, 0, 0, 46)
			or (autoRollPreview
				and (compact and UDim2.new(0.5, 0, 0, 214) or UDim2.new(0.5, 0, 0, 272))
				or (compact and UDim2.new(0.5, 0, 0.5, -8) or UDim2.new(0.5, 0, 0.56, 0)))
		rollUi.ReelClipFrame.Size = previewOnly
			and (compact and UDim2.new(1, 0, 0, 94) or UDim2.new(1, 0, 0, 124))
			or (autoRollPreview
				and (compact and UDim2.new(0.92, 0, 0, 88) or UDim2.new(0.54, 0, 0, 94))
				or (compact and UDim2.new(1, 0, 0, 112) or UDim2.new(0.9, 0, 0, 150)))

		rollUi.AutoRollButton.AnchorPoint = compact and Vector2.new(0, 1) or Vector2.new(1, 1)
		rollUi.AutoRollButton.Position = compact and UDim2.new(0, 0, 1, -114) or UDim2.new(1, 0, 1, -220)
		rollUi.AutoRollButton.Size = compact and UDim2.new(0.48, -4, 0, 40) or UDim2.fromOffset(190, 40)
		rollUi.AutoRollButton.TextSize = compact and 13 or 14

		rollUi.LelouchButton.AnchorPoint = compact and Vector2.new(1, 1) or Vector2.new(1, 1)
		rollUi.LelouchButton.Position = compact and UDim2.new(1, 0, 1, -114) or UDim2.new(1, 0, 1, -170)
		rollUi.LelouchButton.Size = compact and UDim2.new(0.48, -4, 0, 40) or UDim2.fromOffset(190, 40)
		rollUi.LelouchButton.TextSize = compact and 13 or 14

		rollUi.SukunaButton.AnchorPoint = compact and Vector2.new(0.5, 1) or Vector2.new(1, 1)
		rollUi.SukunaButton.Position = compact and UDim2.new(0.5, 0, 1, -66) or UDim2.new(1, 0, 1, -70)
		rollUi.SukunaButton.Size = compact and UDim2.new(0.62, 0, 0, 40) or UDim2.fromOffset(190, 44)
		rollUi.SukunaButton.TextSize = compact and 14 or 16

		rollUi.RollButton.AnchorPoint = compact and Vector2.new(0.5, 1) or Vector2.new(1, 1)
		rollUi.RollButton.Position = compact and UDim2.new(0.5, 0, 1, -8) or UDim2.new(1, 0, 1, 0)
		rollUi.RollButton.Size = compact and UDim2.new(0.72, 0, 0, 54) or UDim2.fromOffset(190, 60)
		rollUi.RollButton.TextSize = compact and 22 or 24

		rollUi.AutoRollInfoLabel.Visible = false
		rollUi.LelouchInfoLabel.Visible = not compact
		rollUi.SukunaInfoLabel.Visible = not compact
	end

	rollUi.RollDockFrame.Position = compact and UDim2.new(0.5, 0, 1, -6) or UDim2.new(0.5, 0, 1, -18)
	rollUi.RollDockFrame.Size = compact and UDim2.new(1, -18, 0, 46) or UDim2.fromOffset(520, 68)
	rollUi.RollDockAutoButton.Position = UDim2.fromOffset(0, 0)
	rollUi.RollDockAutoButton.Size = compact and UDim2.new(0.26, -4, 0, 40) or UDim2.fromOffset(150, 54)
	rollUi.RollDockAutoButton.TextSize = compact and 10 or 16
	rollUi.RollDockQuickButton.Position = compact and UDim2.new(0.28, 4, 0, 0) or UDim2.fromOffset(162, 0)
	rollUi.RollDockQuickButton.Size = compact and UDim2.new(0.24, -4, 0, 40) or UDim2.fromOffset(126, 54)
	rollUi.RollDockQuickButton.TextSize = compact and 10 or 16
	rollUi.RollDockRollButton.Size = compact and UDim2.new(0.46, 0, 0, 40) or UDim2.fromOffset(220, 54)
	rollUi.RollDockRollButton.TextSize = compact and 18 or 24
	rollUi.RollDockSubLabel.TextSize = compact and 9 or 11
	rollUi.RollPreviewFrame.Position = previewOnly
		and (autoRollEnabled and UDim2.new(0.5, 0, compact and 0.16 or 0.16) or UDim2.new(0.5, 0, compact and 0.38 or 0.4))
		or UDim2.fromScale(0.5, 0.46)
	rollUi.RollPreviewFrame.Size = previewOnly
		and (compact and UDim2.new(1, -28, 0, 138) or UDim2.fromOffset(760, 174))
		or UDim2.fromOffset(720, 212)

	rollUi.StatusLabel.AnchorPoint = compact and Vector2.new(0, 1) or Vector2.new(1, 1)
	rollUi.StatusLabel.Position = compact and UDim2.new(0, 12, 1, -138) or UDim2.new(1, -26, 1, -88)
	rollUi.StatusLabel.Size = compact and UDim2.new(1, -24, 0, 46) or UDim2.fromOffset(420, 24)
	rollUi.StatusLabel.TextSize = compact and 12 or 14
	rollUi.StatusLabel.TextWrapped = compact
	rollUi.StatusLabel.TextXAlignment = compact and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right

	inventoryUi.Panel.AnchorPoint = compact and Vector2.new(0.5, 0.5) or Vector2.new(1, 0.5)
	inventoryUi.Panel.Size = compact and UDim2.new(1, -16, 1, -28) or UDim2.fromOffset(340, 560)
	inventoryUi.Panel.Position = getInventoryTargetPosition(inventoryOpen, compact)

	systemMessageUi.Frame.Size = UDim2.fromOffset(math.max(280, math.min(520, viewportSize.X - 24)), compact and 84 or 72)
	systemMessageUi.Title.TextSize = compact and 16 or 17
	systemMessageUi.Body.TextSize = compact and 13 or 14

	rollUi.WorldDialogPanel.Size = compact and UDim2.new(1, -24, 0, 260) or UDim2.new(0, 540, 0, 248)
	rollUi.WorldDialogPortrait.Size = compact and UDim2.fromOffset(88, 88) or UDim2.fromOffset(112, 112)
	rollUi.WorldDialogSpeaker.Position = compact and UDim2.fromOffset(124, 16) or UDim2.fromOffset(156, 18)
	rollUi.WorldDialogSpeaker.Size = compact and UDim2.new(1, -144, 0, 24) or UDim2.new(1, -176, 0, 26)
	rollUi.WorldDialogSpeaker.TextSize = compact and 18 or 22
	rollUi.WorldDialogMessageFrame.Position = compact and UDim2.fromOffset(124, 44) or UDim2.fromOffset(152, 50)
	rollUi.WorldDialogMessageFrame.Size = compact and UDim2.new(1, -144, 0, 108) or UDim2.new(1, -172, 0, 112)
	rollUi.WorldDialogMessage.TextSize = compact and 14 or 15
	rollUi.WorldDialogQuestion.Position = compact and UDim2.fromOffset(20, 166) or UDim2.fromOffset(20, 176)
	rollUi.WorldDialogQuestion.TextSize = compact and 14 or 16
	rollUi.WorldDialogYesButton.Position = compact and UDim2.fromOffset(20, 208) or UDim2.fromOffset(20, 206)
	rollUi.WorldDialogNoButton.Position = compact and UDim2.new(0.5, 8, 0, 208) or UDim2.new(0.5, 8, 0, 206)
	rollUi.WorldDialogYesButton.Size = compact and UDim2.new(0.5, -26, 0, 34) or UDim2.new(0.5, -28, 0, 36)
	rollUi.WorldDialogNoButton.Size = compact and UDim2.new(0.5, -26, 0, 34) or UDim2.new(0.5, -28, 0, 36)

	seasonPassUi.Title.Position = compact and UDim2.fromOffset(18, 12) or UDim2.fromOffset(18, 12)
	seasonPassUi.Title.Size = compact and UDim2.new(1, -36, 0, 24) or UDim2.new(0.4, 0, 0, 28)
	seasonPassUi.Title.TextSize = compact and 19 or 24
	seasonPassUi.InfoLabel.Position = compact and UDim2.fromOffset(18, 40) or UDim2.fromOffset(18, 42)
	seasonPassUi.InfoLabel.Size = compact and UDim2.new(1, -36, 0, 34) or UDim2.new(0.6, 0, 0, 36)
	seasonPassUi.InfoLabel.TextSize = compact and 11 or 13
	seasonPassUi.ModeSeasonButton.Position = compact and UDim2.fromOffset(18, 82) or UDim2.new(1, -120, 0, 18)
	seasonPassUi.ModeBeginnerButton.Position = compact and UDim2.new(1, -18, 0, 82) or UDim2.new(1, -18, 0, 18)
	seasonPassUi.ModeSeasonButton.Size = compact and UDim2.new(0.5, -24, 0, 30) or UDim2.fromOffset(96, 30)
	seasonPassUi.ModeBeginnerButton.Size = compact and UDim2.new(0.5, -24, 0, 30) or UDim2.fromOffset(96, 30)
	seasonPassUi.ModeSeasonButton.TextSize = compact and 11 or 12
	seasonPassUi.ModeBeginnerButton.TextSize = compact and 11 or 12
	seasonPassUi.ProgressFrame.Position = compact and UDim2.fromOffset(18, 122) or UDim2.fromOffset(18, 84)
	seasonPassUi.ProgressFrame.Size = compact and UDim2.new(1, -36, 0, 68) or UDim2.new(1, -36, 0, 74)
	seasonPassUi.ClaimAllButton.Position = compact and UDim2.new(1, -18, 0, 198) or UDim2.new(1, -18, 0, 170)
	seasonPassUi.ClaimAllButton.Size = compact and UDim2.fromOffset(138, 30) or UDim2.fromOffset(154, 32)
	seasonPassUi.DailyLabel.Position = compact and UDim2.fromOffset(18, 242) or UDim2.fromOffset(18, 170)
	seasonPassUi.DailyMissionsLabel.Position = compact and UDim2.fromOffset(18, 266) or UDim2.fromOffset(18, 194)
	seasonPassUi.DailyMissionsLabel.Size = compact and UDim2.new(1, -36, 0, 108) or UDim2.new(1, -36, 0, 114)
	seasonPassUi.DailyMissionsLabel.TextSize = compact and 12 or 13
	seasonPassUi.RewardLabel.Position = compact and UDim2.fromOffset(18, 388) or UDim2.fromOffset(18, 320)
	seasonPassUi.Scroll.Position = compact and UDim2.fromOffset(18, 412) or UDim2.fromOffset(18, 344)
	seasonPassUi.Scroll.Size = compact and UDim2.new(1, -36, 0, 180) or UDim2.new(1, -36, 1, -362)
	seasonPassUi.BeginnerSummaryLabel.Position = compact and UDim2.fromOffset(18, 122) or UDim2.fromOffset(18, 96)
	seasonPassUi.BeginnerSummaryLabel.TextSize = compact and 13 or 14
	seasonPassUi.BeginnerScroll.Position = compact and UDim2.fromOffset(18, 150) or UDim2.fromOffset(18, 124)
	seasonPassUi.BeginnerScroll.Size = compact and UDim2.new(1, -36, 0, 370) or UDim2.new(1, -36, 1, -218)
	seasonPassUi.BeginnerCompletionFrame.Position = compact and UDim2.fromOffset(18, 532) or UDim2.new(0, 18, 1, -18)
	seasonPassUi.BeginnerCompletionFrame.Size = compact and UDim2.new(1, -36, 0, 88) or UDim2.new(1, -36, 0, 76)
	seasonPassUi.BeginnerCompletionLabel.Size = compact and UDim2.new(1, -140, 0, 46) or UDim2.new(1, -160, 0, 52)
	seasonPassUi.BeginnerCompletionLabel.TextSize = compact and 11 or 12
	seasonPassUi.BeginnerClaimButton.Size = compact and UDim2.fromOffset(110, 32) or UDim2.fromOffset(126, 34)
	seasonPassUi.BeginnerClaimButton.TextSize = compact and 11 or 12

	if rollUi.AdminClientModule and type(rollUi.AdminClientModule.ApplyResponsiveLayout) == "function" then
		rollUi.AdminClientModule.ApplyResponsiveLayout(compact, safeTop, viewportSize)
	end
end

inventoryUi.TitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 18),
	Size = UDim2.new(1, -44, 0, 30),
	Font = Enum.Font.GothamBlack,
	Text = "INVENTORY",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.Panel,
})

inventoryUi.SummaryLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 48),
	Size = UDim2.new(1, -44, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "0 / 0 collected",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.Panel,
})

inventoryUi.ItemLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 68),
	Size = UDim2.new(1, -44, 0, 18),
	Font = Enum.Font.Gotham,
	Text = "Potions: 0 / 0",
	TextColor3 = Color3.fromRGB(100, 116, 139),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.Panel,
})

inventoryUi.ActiveEffectLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 86),
	Size = UDim2.new(1, -44, 0, 18),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = inventoryUi.Panel,
})

inventoryUi.CharactersTabButton = create("TextButton", {
	Position = UDim2.fromOffset(22, 110),
	Size = UDim2.fromOffset(136, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "CHARACTERS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = inventoryUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = inventoryUi.CharactersTabButton,
})

inventoryUi.ItemsTabButton = create("TextButton", {
	Position = UDim2.fromOffset(164, 110),
	Size = UDim2.fromOffset(120, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "ITEMS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = inventoryUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = inventoryUi.ItemsTabButton,
})

inventoryUi.GiftsTabButton = create("TextButton", {
	Position = UDim2.fromOffset(290, 110),
	Size = UDim2.fromOffset(108, 28),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "GIFTS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = inventoryUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = inventoryUi.GiftsTabButton,
})

inventoryUi.Scroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 148),
	Size = UDim2.new(1, -36, 1, -168),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 5,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = inventoryUi.Panel,
})

inventoryUi.CloseButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 18),
	Size = UDim2.fromOffset(34, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "X",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 16,
	Parent = inventoryUi.Panel,
})

create("UICorner", {
	CornerRadius = UDim.new(1, 0),
	Parent = inventoryUi.CloseButton,
})

do
rollUi.DisplayFrame = create("Frame", {
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0.58, -10, 0, 238),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = rollUi.DisplayFrame,
})

rollUi.DisplayStroke = create("UIStroke", {
	Color = Color3.fromRGB(59, 130, 246),
	Thickness = 1.5,
	Transparency = 0.28,
	Parent = rollUi.DisplayFrame,
})

rollUi.ViewportFrame = create("ViewportFrame", {
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = rollUi.DisplayFrame,
})

rollUi.WorldModel = create("WorldModel", {
	Parent = rollUi.ViewportFrame,
})

rollUi.ViewportCamera = create("Camera", {
	FieldOfView = 35,
	Parent = rollUi.ViewportFrame,
})
rollUi.ViewportFrame.CurrentCamera = rollUi.ViewportCamera

rollUi.FlashFrame = create("Frame", {
	BackgroundColor3 = Color3.fromRGB(250, 204, 21),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1),
	Parent = rollUi.DisplayFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = rollUi.FlashFrame,
})

rollUi.EventFrame = create("Frame", {
	Position = UDim2.new(0.58, 10, 0, 0),
	Size = UDim2.new(0.42, -10, 0, 238),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = rollUi.EventFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = rollUi.EventFrame,
})

rollUi.EventTitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "EVENT STATUS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.EventFrame,
})

rollUi.EventNameLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 52),
	Size = UDim2.new(1, -36, 0, 26),
	Font = Enum.Font.GothamBold,
	Text = "Waiting",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 22,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.EventFrame,
})

rollUi.EventTimerLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 90),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.GothamMedium,
	Text = "00:00",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.EventFrame,
})

rollUi.EventDescriptionLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 122),
	Size = UDim2.new(1, -36, 0, 74),
	Font = Enum.Font.Gotham,
	Text = "Timed events rotate on the server. Permanent event shops stay open.",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = rollUi.EventFrame,
})

rollUi.RollRewardLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 200),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "Every roll gives 1 JJK coin",
	TextColor3 = Color3.fromRGB(132, 204, 22),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.EventFrame,
})

rollUi.ReelTitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 0, 252),
	Size = UDim2.new(1, 0, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = "ROLL REEL",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Visible = false,
	Parent = rollPanel,
})

rollUi.ReelHintLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 0, 276),
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.Gotham,
	Text = "The card that stops in the center is your pull.",
	TextColor3 = Color3.fromRGB(100, 116, 139),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Visible = false,
	Parent = rollPanel,
})

rollUi.ReelClipFrame = create("Frame", {
	Position = UDim2.new(0, 0, 0, 304),
	Size = UDim2.new(1, 0, 0, 150),
	BackgroundColor3 = Color3.fromRGB(6, 10, 20),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = rollUi.ReelClipFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.25,
	Transparency = 0.3,
	Parent = rollUi.ReelClipFrame,
})

rollUi.ReelContainer = create("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 9),
	Size = UDim2.fromOffset(0, reelConfig.CardHeight),
	Parent = rollUi.ReelClipFrame,
})

create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0),
	Size = UDim2.fromOffset(6, 150),
	BackgroundColor3 = Color3.fromRGB(250, 204, 21),
	BorderSizePixel = 0,
	ZIndex = 5,
	Parent = rollUi.ReelClipFrame,
})

rollUi.ResultFrame = create("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 1, -82),
	Size = UDim2.new(1, -210, 0, 82),
	Parent = rollPanel,
})

rollUi.NameLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 30),
	Font = Enum.Font.GothamBlack,
	Text = "Press ROLL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.ResultFrame,
})

rollUi.ChanceLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 30),
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "Chance: -",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.ResultFrame,
})

rollUi.QuoteLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 48),
	Size = UDim2.new(1, 0, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(250, 204, 21),
	TextSize = 15,
	TextTransparency = 1,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = rollUi.ResultFrame,
})

rollUi.RollButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, 0, 1, 0),
	Size = UDim2.fromOffset(190, 60),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBlack,
	Text = "ROLL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = rollUi.RollButton,
})

create("UIStroke", {
	Color = Color3.fromRGB(191, 219, 254),
	Thickness = 1.4,
	Transparency = 0.15,
	Parent = rollUi.RollButton,
})

create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(99, 102, 241)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(37, 99, 235)),
	}),
	Rotation = 20,
	Parent = rollUi.RollButton,
})

rollUi.SukunaButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, 0, 1, -70),
	Size = UDim2.fromOffset(190, 44),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(127, 29, 29),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "SUKUNA ROLL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.SukunaButton,
})

rollUi.SukunaInfoLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -206, 1, -96),
	Size = UDim2.fromOffset(360, 18),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(248, 113, 113),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = rollPanel,
})

rollUi.LelouchButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, 0, 1, -170),
	Size = UDim2.fromOffset(190, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(67, 56, 202),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "LELOUCH ROLL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.LelouchButton,
})

rollUi.LelouchInfoLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -206, 1, -192),
	Size = UDim2.fromOffset(360, 16),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(196, 181, 253),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = rollPanel,
})

rollUi.AutoRollButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, 0, 1, -220),
	Size = UDim2.fromOffset(190, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(51, 65, 85),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "AUTO ROLL: OFF",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = rollPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.AutoRollButton,
})

rollUi.AutoRollInfoLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -206, 1, -244),
	Size = UDim2.fromOffset(360, 16),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = rollPanel,
})

rollUi.StatusLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -26, 1, -14),
	Size = UDim2.fromOffset(420, 24),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(248, 113, 113),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = rootFrame,
})

rollUi.RollDockFrame = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -18),
	Size = UDim2.fromOffset(520, 68),
	BackgroundTransparency = 1,
	Parent = screenGui,
})

rollUi.RollDockAutoButton = create("TextButton", {
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(150, 54),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(20, 24, 44),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "AUTO: OFF",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = rollUi.RollDockFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.RollDockAutoButton,
})

create("UIStroke", {
	Color = Color3.fromRGB(255, 255, 255),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = rollUi.RollDockAutoButton,
})

rollUi.RollDockQuickButton = create("TextButton", {
	Position = UDim2.fromOffset(162, 0),
	Size = UDim2.fromOffset(126, 54),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(20, 24, 44),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "QUICK",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = rollUi.RollDockFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.RollDockQuickButton,
})

create("UIStroke", {
	Color = Color3.fromRGB(255, 255, 255),
	Thickness = 1.2,
	Transparency = 0.2,
	Parent = rollUi.RollDockQuickButton,
})

rollUi.RollDockRollButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.fromOffset(220, 54),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(34, 33, 122),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBlack,
	Text = "ROLL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	Parent = rollUi.RollDockFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = rollUi.RollDockRollButton,
})

create("UIStroke", {
	Color = Color3.fromRGB(255, 255, 255),
	Thickness = 1.4,
	Transparency = 0.12,
	Parent = rollUi.RollDockRollButton,
})

rollUi.RollDockSubLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -2),
	Size = UDim2.new(1, -20, 0, 14),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(217, 255, 73),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = rollUi.RollDockRollButton,
})

rollUi.RollPreviewFrame = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.46),
	Size = UDim2.fromOffset(720, 212),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = screenGui,
})

rollUi.RollButton.Visible = false
rollUi.AutoRollButton.Visible = false
rollUi.AutoRollInfoLabel.Visible = false
end

do
local myProfileFrame = create("Frame", {
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0.36, -8, 1, 0),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = profilePanel,
})
profileUi.MyProfileFrame = myProfileFrame

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = myProfileFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = myProfileFrame,
})

local myProfileTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "MY PROFILE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = myProfileFrame,
})

profileUi.MyProfileInfo = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 52),
	Size = UDim2.new(1, -36, 0, 110),
	Font = Enum.Font.Gotham,
	Text = "Loading...",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 15,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = myProfileFrame,
})

local myEquippedTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 172),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "EQUIPPED",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = myProfileFrame,
})

profileUi.MyEquippedLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 198),
	Size = UDim2.new(1, -130, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "None",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = myProfileFrame,
})

profileUi.MyEquippedViewport = create("ViewportFrame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 168),
	Size = UDim2.fromOffset(88, 88),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = myProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = profileUi.MyEquippedViewport,
})

profileUi.TitleHeader = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 270),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "EQUIPPED TITLE",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = myProfileFrame,
})

profileUi.EquippedTitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 294),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "None",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 18,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = myProfileFrame,
})

profileUi.EquippedTitleDescLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 320),
	Size = UDim2.new(1, -36, 0, 44),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = myProfileFrame,
})

profileUi.TitleListHeader = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 372),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "TITLES",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = myProfileFrame,
})

profileUi.TitleListFrame = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 396),
	Size = UDim2.new(1, -36, 1, -414),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = myProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = profileUi.TitleListFrame,
})

local equipListTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.36, 12, 0, 0),
	Size = UDim2.new(0.32, -6, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "CHARACTER LOADOUT",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = profilePanel,
})
profileUi.EquipListTitle = equipListTitle

profileUi.EquipListScroll = create("ScrollingFrame", {
	Position = UDim2.new(0.36, 12, 0, 34),
	Size = UDim2.new(0.32, -6, 1, -34),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 5,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = profilePanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = profileUi.EquipListScroll,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = profileUi.EquipListScroll,
})

local otherProfileFrame = create("Frame", {
	Position = UDim2.new(0.68, 12, 0, 0),
	Size = UDim2.new(0.32, -12, 1, 0),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = profilePanel,
})
profileUi.OtherProfileFrame = otherProfileFrame

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = otherProfileFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = otherProfileFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "LOOK UP PROFILE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = otherProfileFrame,
})

profileUi.LookupBox = create("TextBox", {
	Position = UDim2.fromOffset(18, 54),
	Size = UDim2.new(1, -126, 0, 40),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	PlaceholderText = "Enter Name or UserId",
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = otherProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = profileUi.LookupBox,
})

profileUi.SearchButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 54),
	Size = UDim2.fromOffset(96, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "LOOK UP",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = otherProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = profileUi.SearchButton,
})

profileUi.ViewedProfileInfo = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 300),
	Size = UDim2.new(1, -134, 0, 124),
	Font = Enum.Font.Gotham,
	Text = "Search for another player's total rolls and equipped character.",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = otherProfileFrame,
})

profileUi.ViewedProfileViewport = create("ViewportFrame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 300),
	Size = UDim2.fromOffset(104, 104),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = otherProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = profileUi.ViewedProfileViewport,
})

profileUi.OnlinePlayersTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 106),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "ONLINE PLAYERS",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = otherProfileFrame,
})

profileUi.OnlinePlayersScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 128),
	Size = UDim2.new(1, -36, 0, 150),
	BackgroundColor3 = Color3.fromRGB(17, 24, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = otherProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = profileUi.OnlinePlayersScroll,
})

profileUi.RankingTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 418),
	Size = UDim2.new(1, -120, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "RANKINGS",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = otherProfileFrame,
})

profileUi.RankingRefreshButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 414),
	Size = UDim2.fromOffset(92, 30),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "REFRESH",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = otherProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = profileUi.RankingRefreshButton,
})

profileUi.RankingScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 450),
	Size = UDim2.new(1, -36, 1, -468),
	BackgroundColor3 = Color3.fromRGB(17, 24, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = otherProfileFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = profileUi.RankingScroll,
})

profileUi.RankingInfoLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 10),
	Size = UDim2.new(1, -20, 0, 0),
	Font = Enum.Font.Gotham,
	Text = "Loading rankings...",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	AutomaticSize = Enum.AutomaticSize.Y,
	Parent = profileUi.RankingScroll,
})
end

do
local tradeRequestFrame = create("Frame", {
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(0.38, -8, 1, 0),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = tradePanel,
})
tradeUi.RequestFrame = tradeRequestFrame

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = tradeRequestFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = tradeRequestFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "TRADE REQUESTS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = tradeRequestFrame,
})

tradeUi.TargetBox = create("TextBox", {
	Position = UDim2.fromOffset(18, 56),
	Size = UDim2.new(1, -36, 0, 42),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	PlaceholderText = "Select Player Below",
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = tradeRequestFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.TargetBox,
})

tradeUi.RequestButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 238),
	Size = UDim2.new(1, -36, 0, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "SEND TRADE REQUEST",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	Parent = tradeRequestFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.RequestButton,
})

tradeUi.PendingInfo = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 292),
	Size = UDim2.new(1, -36, 0, 70),
	Font = Enum.Font.Gotham,
	Text = "No pending request.",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 15,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = tradeRequestFrame,
})

tradeUi.AcceptButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 382),
	Size = UDim2.new(0.5, -24, 0, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(22, 163, 74),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "ACCEPT",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Visible = false,
	Parent = tradeRequestFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.AcceptButton,
})

tradeUi.DeclineButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 382),
	Size = UDim2.new(0.5, -24, 0, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(220, 38, 38),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "DECLINE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Visible = false,
	Parent = tradeRequestFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.DeclineButton,
})

tradeUi.PlayersScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 108),
	Size = UDim2.new(1, -36, 0, 118),
	BackgroundColor3 = Color3.fromRGB(17, 24, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = tradeRequestFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.PlayersScroll,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1,
	Transparency = 0.28,
	Parent = tradeUi.PlayersScroll,
})

local tradeActiveFrame = create("Frame", {
	Position = UDim2.new(0.38, 12, 0, 0),
	Size = UDim2.new(0.62, -12, 1, 0),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = tradePanel,
})
tradeUi.ActiveFrame = tradeActiveFrame

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = tradeActiveFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = tradeActiveFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "ACTIVE TRADE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = tradeActiveFrame,
})

tradeUi.ActiveInfo = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 54),
	Size = UDim2.new(1, -36, 0, 54),
	Font = Enum.Font.Gotham,
	Text = "Start a trade or accept one to begin.",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 15,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = tradeActiveFrame,
})

local yourTradeOfferFrame = create("Frame", {
	Position = UDim2.fromOffset(18, 114),
	Size = UDim2.new(0.5, -24, 0, 82),
	BackgroundColor3 = Color3.fromRGB(17, 24, 39),
	BorderSizePixel = 0,
	Parent = tradeActiveFrame,
})
tradeUi.YourOfferFrame = yourTradeOfferFrame

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = yourTradeOfferFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(59, 130, 246),
	Thickness = 1.1,
	Transparency = 0.2,
	Parent = yourTradeOfferFrame,
})

local yourTradeOfferTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 10),
	Size = UDim2.new(1, -24, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "YOUR OFFER",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = yourTradeOfferFrame,
})
tradeUi.YourOfferTitle = yourTradeOfferTitle

tradeUi.YourOfferViewport = create("ViewportFrame", {
	Position = UDim2.fromOffset(12, 34),
	Size = UDim2.new(1, -24, 0, 38),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = yourTradeOfferFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.YourOfferViewport,
})

tradeUi.YourOfferLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 76),
	Size = UDim2.new(1, -24, 0, 14),
	Font = Enum.Font.Gotham,
	Text = "No offer selected",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = yourTradeOfferFrame,
})

local partnerTradeOfferFrame = create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 114),
	Size = UDim2.new(0.5, -24, 0, 82),
	BackgroundColor3 = Color3.fromRGB(17, 24, 39),
	BorderSizePixel = 0,
	Parent = tradeActiveFrame,
})
tradeUi.PartnerOfferFrame = partnerTradeOfferFrame

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = partnerTradeOfferFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(250, 204, 21),
	Thickness = 1.1,
	Transparency = 0.2,
	Parent = partnerTradeOfferFrame,
})

local partnerTradeOfferTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 10),
	Size = UDim2.new(1, -24, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "PARTNER OFFER",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = partnerTradeOfferFrame,
})
tradeUi.PartnerOfferTitle = partnerTradeOfferTitle

tradeUi.PartnerOfferViewport = create("ViewportFrame", {
	Position = UDim2.fromOffset(12, 34),
	Size = UDim2.new(1, -24, 0, 38),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = partnerTradeOfferFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.PartnerOfferViewport,
})

tradeUi.PartnerOfferLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(12, 76),
	Size = UDim2.new(1, -24, 0, 14),
	Font = Enum.Font.Gotham,
	Text = "Waiting for partner",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = partnerTradeOfferFrame,
})

tradeUi.SelectedModelLabel = create("TextLabel", {
	Position = UDim2.fromOffset(18, 202),
	Size = UDim2.new(1, -36, 0, 20),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "Selected Offer: None",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = tradeActiveFrame,
})

tradeUi.CharacterScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 228),
	Size = UDim2.new(1, -36, 0, 90),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = tradeActiveFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.CharacterScroll,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1,
	Transparency = 0.28,
	Parent = tradeUi.CharacterScroll,
})

tradeUi.OfferShardsBox = create("TextBox", {
	Position = UDim2.fromOffset(18, 326),
	Size = UDim2.new(0.5, -24, 0, 40),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	PlaceholderText = "Shard Offer",
	Text = "0",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	Parent = tradeActiveFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.OfferShardsBox,
})

tradeUi.OfferJJKBox = create("TextBox", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 326),
	Size = UDim2.new(0.5, -24, 0, 40),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	PlaceholderText = "JJK Offer",
	Text = "0",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	Parent = tradeActiveFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.OfferJJKBox,
})

tradeUi.UpdateOfferButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 380),
	Size = UDim2.new(1, -36, 0, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "UPDATE OFFER",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	Parent = tradeActiveFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.UpdateOfferButton,
})

tradeUi.AcceptFinalButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 434),
	Size = UDim2.new(0.5, -24, 0, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(22, 163, 74),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "ACCEPT TRADE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = tradeActiveFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.AcceptFinalButton,
})

tradeUi.CancelButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 434),
	Size = UDim2.new(0.5, -24, 0, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(220, 38, 38),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "CANCEL TRADE",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Parent = tradeActiveFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = tradeUi.CancelButton,
})

tradeUi.OfferSummary = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 486),
	Size = UDim2.new(1, -36, 1, -504),
	Font = Enum.Font.Gotham,
	Text = "Your and partner offers will appear here.",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 15,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = tradeActiveFrame,
})
end

shopUi.Title = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "SHOP",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = shopPanel,
})

shopUi.CurrencyInfo = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 28),
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "Shards 0 | JJK 0 | PVP 0",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = shopPanel,
})

shopUi.Tabs.UraharaShop = createHeaderButton("URAHARA", -184)
shopUi.Tabs.JJKEventShop = createHeaderButton("JJK EVENT", -60)
shopUi.Tabs.PVPShop = createHeaderButton("PVP SHOP", 64)
shopUi.Tabs.GamePassShop = createHeaderButton(uiText.Pick(shopConfig.GetPremiumShop(), "DisplayName", "GAME PASSES"), 188)
shopUi.Tabs.UraharaShop.Parent = shopPanel
shopUi.Tabs.JJKEventShop.Parent = shopPanel
shopUi.Tabs.PVPShop.Parent = shopPanel
shopUi.Tabs.GamePassShop.Parent = shopPanel
shopUi.Tabs.UraharaShop.Position = UDim2.new(0, 0, 0, 56)
shopUi.Tabs.JJKEventShop.Position = UDim2.new(0, 126, 0, 56)
shopUi.Tabs.PVPShop.Position = UDim2.new(0, 252, 0, 56)
shopUi.Tabs.GamePassShop.Position = UDim2.new(0, 378, 0, 56)
shopUi.Tabs.UraharaShop.AnchorPoint = Vector2.new(0, 0)
shopUi.Tabs.JJKEventShop.AnchorPoint = Vector2.new(0, 0)
shopUi.Tabs.PVPShop.AnchorPoint = Vector2.new(0, 0)
shopUi.Tabs.GamePassShop.AnchorPoint = Vector2.new(0, 0)

shopUi.GiftRecipientBox = create("TextBox", {
	Position = UDim2.fromOffset(0, 92),
	Size = UDim2.new(1, -160, 0, 32),
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	ClearTextOnFocus = false,
	Font = Enum.Font.Gotham,
	PlaceholderText = "\u{30AE}\u{30D5}\u{30C8}\u{5148}\u{306E}\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}\u{540D} / UserId",
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	PlaceholderColor3 = Color3.fromRGB(100, 116, 139),
	TextSize = 13,
	Parent = shopPanel,
	Visible = false,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = shopUi.GiftRecipientBox,
})

shopUi.GiftHintLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 98),
	Size = UDim2.fromOffset(146, 22),
	Font = Enum.Font.Gotham,
	Text = "\u{30AA}\u{30D5}\u{30E9}\u{30A4}\u{30F3}\u{914D}\u{9001}OK",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = shopPanel,
	Visible = false,
})

shopUi.Scroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 132),
	Size = UDim2.new(1, 0, 1, -132),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 5,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = shopPanel,
})

craftUi.Title = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, -140, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "CRAFT",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = craftPanel,
})

craftUi.PrevRecipeButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -82, 0, 0),
	Size = UDim2.fromOffset(34, 24),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(51, 65, 85),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBlack,
	Text = "<",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = craftPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = craftUi.PrevRecipeButton,
})

craftUi.NextRecipeButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.fromOffset(34, 24),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(51, 65, 85),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBlack,
	Text = ">",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = craftPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 10),
	Parent = craftUi.NextRecipeButton,
})

craftUi.PageLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -40, 0, 0),
	Size = UDim2.fromOffset(34, 24),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "1/1",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = craftPanel,
})

craftUi.InfoLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, 28),
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "\u{7D20}\u{6750}\u{3092}\u{96C6}\u{3081}\u{3066}\u{7279}\u{5225}\u{306A}\u{30AD}\u{30E3}\u{30E9}\u{306B}\u{8FD1}\u{3065}\u{3053}\u{3046}\u{3002}",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = craftPanel,
})

craftUi.MainFrame = create("Frame", {
	Position = UDim2.fromOffset(0, 64),
	Size = UDim2.new(1, 0, 1, -64),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = craftPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = craftUi.MainFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.2,
	Parent = craftUi.MainFrame,
})

craftUi.ResultViewport = create("ViewportFrame", {
	Position = UDim2.fromOffset(18, 18),
	Size = UDim2.fromOffset(160, 160),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = craftUi.MainFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 14),
	Parent = craftUi.ResultViewport,
})

craftUi.ResultName = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(196, 18),
	Size = UDim2.new(1, -214, 0, 28),
	Font = Enum.Font.GothamBlack,
	Text = "\u{5D29}\u{7389}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = craftUi.MainFrame,
})

craftUi.ResultDescription = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(196, 52),
	Size = UDim2.new(1, -214, 0, 64),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = craftUi.MainFrame,
})

craftUi.RequirementsLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 194),
	Size = UDim2.new(0.48, -24, 0, 182),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = craftUi.MainFrame,
})

craftUi.QuestLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0.52, 6, 0, 194),
	Size = UDim2.new(0.48, -24, 0, 182),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = craftUi.MainFrame,
})

craftUi.StatusLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 386),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = craftUi.MainFrame,
})

craftUi.CraftButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 420),
	Size = UDim2.fromOffset(170, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "\u{5D29}\u{7389}\u{3092}\u{30AF}\u{30E9}\u{30D5}\u{30C8}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = craftUi.MainFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = craftUi.CraftButton,
})

craftUi.ClaimButton = create("TextButton", {
	Position = UDim2.fromOffset(204, 420),
	Size = UDim2.fromOffset(210, 40),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(168, 85, 247),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "\u{85CD}\u{67D3}\u{3092}\u{7372}\u{5F97}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = craftUi.MainFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = craftUi.ClaimButton,
})

seasonPassUi.Title = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 12),
	Size = UDim2.new(0.4, 0, 0, 28),
	Font = Enum.Font.GothamBlack,
	Text = "SEASON PASS",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = seasonPassPanel,
})

seasonPassUi.InfoLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 42),
	Size = UDim2.new(0.6, 0, 0, 36),
	Font = Enum.Font.Gotham,
	Text = "Daily missions, rolls, dungeons, and raids grant season XP.",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = seasonPassPanel,
})

seasonPassUi.ProgressFrame = create("Frame", {
	Position = UDim2.fromOffset(18, 84),
	Size = UDim2.new(1, -36, 0, 74),
	BackgroundColor3 = Color3.fromRGB(15, 23, 42),
	BorderSizePixel = 0,
	Parent = seasonPassPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = seasonPassUi.ProgressFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(59, 130, 246),
	Thickness = 1.1,
	Transparency = 0.2,
	Parent = seasonPassUi.ProgressFrame,
})

seasonPassUi.LevelLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 10),
	Size = UDim2.new(0.4, 0, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "Lv.1",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = seasonPassUi.ProgressFrame,
})

seasonPassUi.ExpLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 12),
	Size = UDim2.new(0.4, 0, 0, 18),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium,
	Text = "0 / 100 XP",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = seasonPassUi.ProgressFrame,
})

seasonPassUi.ProgressBarBack = create("Frame", {
	Position = UDim2.fromOffset(16, 40),
	Size = UDim2.new(1, -32, 0, 14),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Parent = seasonPassUi.ProgressFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 999),
	Parent = seasonPassUi.ProgressBarBack,
})

seasonPassUi.ProgressBarFill = create("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Parent = seasonPassUi.ProgressBarBack,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 999),
	Parent = seasonPassUi.ProgressBarFill,
})

seasonPassUi.ClaimAllButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 170),
	Size = UDim2.fromOffset(154, 32),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(22, 163, 74),
	BorderSizePixel = 0,
	Text = "CLAIM ALL",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	Parent = seasonPassPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = seasonPassUi.ClaimAllButton,
})

seasonPassUi.DailyLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 170),
	Size = UDim2.new(0.5, -20, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "DAILY MISSIONS",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = seasonPassPanel,
})

seasonPassUi.DailyMissionsLabel = create("TextLabel", {
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	Position = UDim2.fromOffset(18, 194),
	Size = UDim2.new(1, -36, 0, 114),
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = seasonPassPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = seasonPassUi.DailyMissionsLabel,
})

create("UIStroke", {
	Color = Color3.fromRGB(71, 85, 105),
	Thickness = 1,
	Transparency = 0.24,
	Parent = seasonPassUi.DailyMissionsLabel,
})

seasonPassUi.RewardLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 320),
	Size = UDim2.new(0.5, -20, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "REWARDS",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = seasonPassPanel,
})

seasonPassUi.Scroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 344),
	Size = UDim2.new(1, -36, 1, -362),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(59, 130, 246),
	ScrollingDirection = Enum.ScrollingDirection.X,
	Parent = seasonPassPanel,
})

seasonPassUi.ModeSeasonButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -120, 0, 18),
	Size = UDim2.fromOffset(96, 30),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "SEASON",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = seasonPassPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = seasonPassUi.ModeSeasonButton,
})

seasonPassUi.ModeBeginnerButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 18),
	Size = UDim2.fromOffset(96, 30),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(51, 65, 85),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "BEGINNER",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = seasonPassPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = seasonPassUi.ModeBeginnerButton,
})

seasonPassUi.BeginnerSummaryLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 96),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Visible = false,
	Parent = seasonPassPanel,
})

seasonPassUi.BeginnerScroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(18, 124),
	Size = UDim2.new(1, -36, 1, -218),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Color3.fromRGB(245, 158, 11),
	Visible = false,
	Parent = seasonPassPanel,
})

seasonPassUi.BeginnerCompletionFrame = create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 18, 1, -18),
	Size = UDim2.new(1, -36, 0, 76),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Visible = false,
	Parent = seasonPassPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = seasonPassUi.BeginnerCompletionFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(245, 158, 11),
	Thickness = 1.1,
	Transparency = 0.18,
	Parent = seasonPassUi.BeginnerCompletionFrame,
})

seasonPassUi.BeginnerCompletionLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 10),
	Size = UDim2.new(1, -160, 0, 52),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = seasonPassUi.BeginnerCompletionFrame,
})

seasonPassUi.BeginnerClaimButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -14, 0.5, 0),
	Size = UDim2.fromOffset(126, 34),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(245, 158, 11),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "CLAIM",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 12,
	Parent = seasonPassUi.BeginnerCompletionFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = seasonPassUi.BeginnerClaimButton,
})

updatesUi.HeroFrame = create("Frame", {
	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(1, 0, 0, 118),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = updatesPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = updatesUi.HeroFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.5,
	Transparency = 0.2,
	Parent = updatesUi.HeroFrame,
})

create("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 32, 52)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 14, 27)),
	}),
	Rotation = 25,
	Parent = updatesUi.HeroFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 16),
	Size = UDim2.new(1, -44, 0, 28),
	Font = Enum.Font.GothamBlack,
	Text = "\u{30A2}\u{30C3}\u{30D7}\u{30C7}\u{30FC}\u{30C8}\u{30ED}\u{30B0}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.HeroFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 48),
	Size = UDim2.new(0, 260, 0, 28),
	Font = Enum.Font.GothamBold,
	Text = ("\u{73FE}\u{5728}\u{306E}\u{30D0}\u{30FC}\u{30B8}\u{30E7}\u{30F3}: %s"):format(updateLogConfig.GetCurrentVersion()),
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.HeroFrame,
})

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 78),
	Size = UDim2.new(1, -44, 0, 20),
	Font = Enum.Font.Gotham,
	Text = "\u{5DE6}\u{306E}\u{4E00}\u{89A7}\u{3092}\u{30AF}\u{30EA}\u{30C3}\u{30AF}\u{3059}\u{308B}\u{3068}\u{3001}\u{8A73}\u{7D30}\u{3068}\u{30AD}\u{30E3}\u{30E9}\u{8868}\u{793A}\u{3092}\u{78BA}\u{8A8D}\u{3067}\u{304D}\u{307E}\u{3059}\u{3002}",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.HeroFrame,
})

updatesUi.Scroll = create("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 138),
	Size = UDim2.new(0.34, -8, 1, -138),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	ScrollBarThickness = 5,
	ScrollBarImageColor3 = Color3.fromRGB(99, 102, 241),
	Parent = updatesPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = updatesUi.Scroll,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = updatesUi.Scroll,
})

updatesUi.DetailFrame = create("Frame", {
	Position = UDim2.new(0.34, 12, 0, 138),
	Size = UDim2.new(0.66, -12, 1, -138),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = updatesPanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = updatesUi.DetailFrame,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = updatesUi.DetailFrame,
})

updatesUi.DetailVersionLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 22),
	Font = Enum.Font.GothamBlack,
	Text = "Ver.1.0",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.DetailFrame,
})

updatesUi.DetailDateLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 42),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.DetailFrame,
})

updatesUi.DetailTitleLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 66),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(250, 204, 21),
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.DetailFrame,
})

updatesUi.CharacterNameLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 98),
	Size = UDim2.new(1, -36, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "\u{6DFB}\u{4ED8}\u{30AD}\u{30E3}\u{30E9}: \u{306A}\u{3057}",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = updatesUi.DetailFrame,
})

updatesUi.CharacterViewport = create("ViewportFrame", {
	Position = UDim2.fromOffset(18, 128),
	Size = UDim2.new(1, -36, 0, 208),
	BackgroundColor3 = Color3.fromRGB(8, 13, 26),
	BorderSizePixel = 0,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 255, 255),
	LightDirection = Vector3.new(-1, -0.7, -1),
	Parent = updatesUi.DetailFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 16),
	Parent = updatesUi.CharacterViewport,
})

create("UIStroke", {
	Color = Color3.fromRGB(103, 232, 249),
	Thickness = 1.2,
	Transparency = 0.22,
	Parent = updatesUi.CharacterViewport,
})

updatesUi.CharacterViewportHintLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -32, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "\u{6DFB}\u{4ED8}\u{30AD}\u{30E3}\u{30E9}\u{306A}\u{3057}",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = updatesUi.CharacterViewport,
})

updatesUi.DetailHighlightsLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 350),
	Size = UDim2.new(1, -36, 1, -368),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 14,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = updatesUi.DetailFrame,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = shopUi.Scroll,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.28,
	Parent = shopUi.Scroll,
})

local function getRarityColor(rarityName)
	return config.GetRarityColor(rarityName)
end

local function clearViewport()
	for _, child in ipairs(rollUi.WorldModel:GetChildren()) do
		child:Destroy()
	end
	displayedModel = nil
	rotationAngle = 0
end

local function createFallbackModel(labelText)
	local model = Instance.new("Model")
	model.Name = labelText

	local part = Instance.new("Part")
	part.Name = "DisplayPart"
	part.Size = Vector3.new(4, 6, 2)
	part.Color = Color3.fromRGB(99, 102, 241)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.Parent = model

	return model
end

local function cloneDisplayModel(modelName, displayName)
	local source = modelFolder:FindFirstChild(modelName)
	if not source then
		return createFallbackModel(displayName)
	end

	if source:IsA("Model") then
		return source:Clone()
	end

	local wrapper = Instance.new("Model")
	wrapper.Name = source.Name
	source:Clone().Parent = wrapper
	return wrapper
end

local function sanitizeModel(model)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
		elseif descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant:Destroy()
		end
	end
end

local function createViewportPreview(viewport, modelName, displayName, fieldOfView)
	clearStandaloneViewport(viewport)
	local previewWorldModel = create("WorldModel", {
		Parent = viewport,
	})

	local previewCamera = create("Camera", {
		FieldOfView = fieldOfView or 35,
		Parent = viewport,
	})
	viewport.CurrentCamera = previewCamera

	local model = cloneDisplayModel(modelName, displayName)
	sanitizeModel(model)
	model.Parent = previewWorldModel
	model:PivotTo(CFrame.new())

	local _, size = model:GetBoundingBox()
	local maxSize = math.max(size.X, size.Y, size.Z)
	local heightOffset = math.max(size.Y * 0.15, 0.5)
	local distance = math.max(maxSize * 2.2, 8)

	previewCamera.CFrame = CFrame.lookAt(
		Vector3.new(0, heightOffset, distance),
		Vector3.new(0, heightOffset, 0)
	)
end

clearStandaloneViewport = function(viewport)
	viewport.CurrentCamera = nil
	for _, child in ipairs(viewport:GetChildren()) do
		if child:IsA("WorldModel") or child:IsA("Camera") then
			child:Destroy()
		end
	end
end

local function createSilhouetteViewportPreview(viewport, modelName, displayName, fieldOfView)
	clearStandaloneViewport(viewport)
	local previewWorldModel = create("WorldModel", {
		Parent = viewport,
	})

	local previewCamera = create("Camera", {
		FieldOfView = fieldOfView or 35,
		Parent = viewport,
	})
	viewport.CurrentCamera = previewCamera

	local model = cloneDisplayModel(modelName, displayName)
	sanitizeModel(model)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Color = Color3.fromRGB(10, 10, 10)
			descendant.Material = Enum.Material.SmoothPlastic
			descendant.Transparency = 0
		end
	end
	model.Parent = previewWorldModel
	model:PivotTo(CFrame.new())

	local _, size = model:GetBoundingBox()
	local maxSize = math.max(size.X, size.Y, size.Z)
	local heightOffset = math.max(size.Y * 0.15, 0.5)
	local distance = math.max(maxSize * 2.2, 8)

	previewCamera.CFrame = CFrame.lookAt(
		Vector3.new(0, heightOffset, distance),
		Vector3.new(0, heightOffset, 0)
	)
end

local function createCharacterCloseupPreview(viewport, modelName, displayName)
	clearStandaloneViewport(viewport)
	local previewWorldModel = create("WorldModel", {
		Parent = viewport,
	})

	local previewCamera = create("Camera", {
		FieldOfView = 24,
		Parent = viewport,
	})
	viewport.CurrentCamera = previewCamera

	local model = cloneDisplayModel(modelName, displayName)
	sanitizeModel(model)
	model.Parent = previewWorldModel
	model:PivotTo(CFrame.new())

	local focusPart = model:FindFirstChild("Head", true)
	if not focusPart or not focusPart:IsA("BasePart") then
		focusPart = model.PrimaryPart
	end

	if not focusPart or not focusPart:IsA("BasePart") then
		for _, descendant in ipairs(model:GetDescendants()) do
			if descendant:IsA("BasePart") then
				focusPart = descendant
				break
			end
		end
	end

	if not focusPart or not focusPart:IsA("BasePart") then
		return
	end

	local headSize = focusPart.Size
	local focusPosition = focusPart.Position + Vector3.new(0, math.max(headSize.Y * 0.1, 0.15), 0)
	local lookVector = focusPart.CFrame.LookVector
	if lookVector.Magnitude < 0.01 then
		lookVector = Vector3.new(0, 0, -1)
	end

	local distance = math.max(headSize.Magnitude * 2.6, 2.8)
	local cameraPosition = focusPosition + lookVector * distance + Vector3.new(0, headSize.Y * 0.1, 0)

	previewCamera.CFrame = CFrame.lookAt(cameraPosition, focusPosition)
end

local function getUserThumbnail(userId)
	local cached = thumbnailCacheByUserId[userId]
	if cached then
		return cached
	end

	local image = ""
	pcall(function()
		image = Players:GetUserThumbnailAsync(
			userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
	end)

	thumbnailCacheByUserId[userId] = image
	return image
end

local function getInventoryEntryByModelName(modelName)
	if not selfState or not selfState.Inventory then
		return nil
	end

	for _, entry in ipairs(selfState.Inventory.Entries) do
		if entry.ModelName == modelName then
			return entry
		end
	end

	return nil
end

inventoryUi.FormatLuckEffectText = function(activeEffect)
	if not activeEffect or (activeEffect.LuckExpiresAt or 0) <= os.time() or (activeEffect.LuckPercent or 0) <= 0 then
		return uiText.Text("\u{6709}\u{52B9}\u{30D0}\u{30D5}: \u{306A}\u{3057}", "Active Buff: None")
	end

	local remaining = math.max((activeEffect.LuckExpiresAt or 0) - os.time(), 0)
	local minutes = math.floor(remaining / 60)
	local seconds = remaining % 60
	return uiText.Text("\u{6709}\u{52B9}\u{30D0}\u{30D5}: \u{30E9}\u{30C3}\u{30AF} +%d%% (%02d:%02d)", "Active Buff: Luck +%d%% (%02d:%02d)"):format(activeEffect.LuckPercent or 0, minutes, seconds)
end

local function setDungeonActionButtonState(button, enabled, activeColor)
	button.Active = enabled
	button.AutoButtonColor = enabled
	button.BackgroundColor3 = enabled and activeColor or Color3.fromRGB(51, 65, 85)
	button.TextTransparency = enabled and 0 or 0.25
end

local function updateDungeonCard(cardRef, unitData, fallbackEntry, isEnemy, isSelected)
	clearStandaloneViewport(cardRef.Viewport)
	cardRef.UnitId = unitData and unitData.UnitId or nil

	local displayName = fallbackEntry
		and uiText.GetCharacterDisplayName(fallbackEntry.ModelName, fallbackEntry.DisplayName)
		or (isEnemy and uiText.Text("\u{6575}", "ENEMY") or uiText.Text("\u{5473}\u{65B9}", "ALLY"))
	local rarity = fallbackEntry and fallbackEntry.Rarity or "Common"

	if unitData then
		displayName = unitData.DisplayName
		rarity = unitData.Rarity
	end

	cardRef.Stroke.Color = isSelected and Color3.fromRGB(250, 204, 21) or getRarityColor(rarity)
	cardRef.NameLabel.Text = displayName
	dungeonUi.UpdateStatusIcons(cardRef, unitData)

	if unitData then
		cardRef.NameLabel.TextColor3 = unitData.IsAlive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 116, 139)
		cardRef.HPLabel.Text = ("HP %d / %d"):format(unitData.HP, unitData.MaxHP)
		cardRef.HPLabel.TextColor3 = unitData.HP > 0 and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
		cardRef.StatsLabel.Text = ("ATK %d | SPD %d"):format(unitData.ATK or 0, unitData.SPD or 0)
		local statusBits = {}
		if unitData.SkillName and unitData.SkillName ~= "" then
			if unitData.SkillCooldownRemaining and unitData.SkillCooldownRemaining > 0 then
				statusBits[#statusBits + 1] = ("%s CD%d"):format(unitData.SkillName, unitData.SkillCooldownRemaining)
			else
				statusBits[#statusBits + 1] = unitData.SkillName
			end
		end
		if unitData.AttackBuffPercent and unitData.AttackBuffPercent ~= 0 then
			statusBits[#statusBits + 1] = ("ATK %+d%%"):format(unitData.AttackBuffPercent)
		end
		if unitData.SpeedBuffPercent and unitData.SpeedBuffPercent ~= 0 then
			statusBits[#statusBits + 1] = ("SPD %+d%%"):format(unitData.SpeedBuffPercent)
		end
		if unitData.NextDamageBonusPercent and unitData.NextDamageBonusPercent > 0 then
			statusBits[#statusBits + 1] = ("NEXT %+d%%"):format(unitData.NextDamageBonusPercent)
		end
		if unitData.NextDamageReductionPercent and unitData.NextDamageReductionPercent > 0 then
			statusBits[#statusBits + 1] = ("GUARD %d%%"):format(unitData.NextDamageReductionPercent)
		end
		if unitData.EvadeNextHitPercent and unitData.EvadeNextHitPercent > 0 then
			statusBits[#statusBits + 1] = ("EVADE %d%%"):format(unitData.EvadeNextHitPercent)
		end
		if unitData.BurnNextActionPercent and unitData.BurnNextActionPercent > 0 then
			statusBits[#statusBits + 1] = ("BURN %d%%"):format(unitData.BurnNextActionPercent)
		end
		cardRef.SkillLabel.Text = #statusBits > 0 and table.concat(statusBits, " | ") or "-"

		if unitData.IsAlive then
			createCharacterCloseupPreview(cardRef.Viewport, unitData.ModelName, unitData.DisplayName)
		else
			createSilhouetteViewportPreview(cardRef.Viewport, unitData.ModelName, unitData.DisplayName, 24)
		end
	elseif fallbackEntry then
		cardRef.NameLabel.TextColor3 = Color3.fromRGB(226, 232, 240)
		cardRef.HPLabel.Text = ("HP %d"):format(fallbackEntry.HP or 0)
		cardRef.HPLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
		cardRef.StatsLabel.Text = ("ATK %d | SPD %d"):format(fallbackEntry.ATK or 0, fallbackEntry.SPD or 0)
		cardRef.SkillLabel.Text = (fallbackEntry.SkillName and fallbackEntry.SkillName ~= "") and fallbackEntry.SkillName or "\u{901A}\u{5E38}\u{653B}\u{6483}"
		createCharacterCloseupPreview(cardRef.Viewport, fallbackEntry.ModelName, fallbackEntry.DisplayName)
	else
		cardRef.NameLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		cardRef.HPLabel.Text = "HP - / -"
		cardRef.HPLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		cardRef.StatsLabel.Text = "ATK 0 | SPD 0"
		cardRef.SkillLabel.Text = "-"
	end
end

local function invokeDungeonAction(actionName, payload)
	if dungeonActionBusy then
		return false
	end

	dungeonActionBusy = true
	local success, response = pcall(function()
		return dungeonRemote:InvokeServer(actionName, payload or {})
	end)
	dungeonActionBusy = false

	if success and response and response.Success and response.State then
		setSelfState(response.State)
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
	end

	rollUi.StatusLabel.Text = success and response and response.Message or "Dungeon action failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)

	return success and response and response.Success, response
end

local function rebuildDungeonTeamEditor(dungeonState)
	for _, frame in ipairs(dungeonUi.TeamEntryFrames) do
		frame:Destroy()
	end
	dungeonUi.TeamEntryFrames = {}

	local availableTeam = dungeonState and dungeonState.AvailableTeam or {}
	local suggestedTeam = dungeonState and dungeonState.SuggestedTeam or {}
	dungeonUi.TeamSelectedSlotLabel.Text = ("Selected Slot: %d"):format(selectedDungeonTeamSlotIndex)

	local yOffset = 0
	for _, entry in ipairs(availableTeam) do
		local assignedSlotIndex = nil
		for slotIndex, slottedEntry in ipairs(suggestedTeam) do
			if slottedEntry.ModelName == entry.ModelName then
				assignedSlotIndex = slotIndex
				break
			end
		end

		local row = create("TextButton", {
			Position = UDim2.fromOffset(0, yOffset),
			Size = UDim2.new(1, -4, 0, 76),
			AutoButtonColor = false,
			BackgroundColor3 = assignedSlotIndex == selectedDungeonTeamSlotIndex and Color3.fromRGB(30, 64, 175)
				or (assignedSlotIndex and Color3.fromRGB(17, 24, 39) or Color3.fromRGB(10, 14, 22)),
			BorderSizePixel = 0,
			Text = "",
			Parent = dungeonUi.TeamScroll,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = row,
		})

		create("UIStroke", {
			Color = assignedSlotIndex and Color3.fromRGB(103, 232, 249) or getRarityColor(entry.Rarity),
			Thickness = 1,
			Transparency = 0.2,
			Parent = row,
		})

		local viewport = create("ViewportFrame", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.fromOffset(60, 60),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -0.7, -1),
			Parent = row,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = viewport,
		})

		createCharacterCloseupPreview(viewport, entry.ModelName, entry.DisplayName)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(78, 8),
			Size = UDim2.new(1, -88, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = entry.DisplayName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(78, 28),
			Size = UDim2.new(1, -88, 0, 14),
			Font = Enum.Font.Gotham,
			Text = ("%s | ATK %d HP %d SPD %d"):format(entry.Rarity or "Common", entry.ATK or 0, entry.HP or 0, entry.SPD or 0),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(78, 44),
			Size = UDim2.new(1, -88, 0, 20),
			Font = Enum.Font.GothamMedium,
			Text = assignedSlotIndex and ("Assigned to Slot " .. assignedSlotIndex) or (entry.SkillName ~= "" and entry.SkillName or "Normal Attack"),
			TextColor3 = assignedSlotIndex and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(226, 232, 240),
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		row.MouseButton1Click:Connect(function()
			invokeDungeonAction("SetTeamSlot", {
				SlotIndex = selectedDungeonTeamSlotIndex,
				ModelName = entry.ModelName,
			})
		end)

		dungeonUi.TeamEntryFrames[#dungeonUi.TeamEntryFrames + 1] = row
		yOffset += 84
	end

	dungeonUi.TeamScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end

local function getDungeonSkillPreviewInfo()
	local dungeonState = selfState and selfState.DungeonState or nil
	if not dungeonState then
		return nil, nil
	end

	if dungeonState.HasActiveBattle and dungeonState.CurrentActorId ~= "" then
		for _, unitData in ipairs(dungeonState.PlayerTeam or {}) do
			if unitData.UnitId == dungeonState.CurrentActorId and unitData.SkillName ~= "" then
				return unitData.SkillName, unitData.SkillDescription
			end
		end
	end

	local selectedEntry = dungeonState.SuggestedTeam and dungeonState.SuggestedTeam[selectedDungeonTeamSlotIndex] or nil
	if selectedEntry and selectedEntry.SkillName ~= "" then
		return selectedEntry.SkillName, selectedEntry.SkillDescription
	end

	return nil, nil
end

local function updateDungeonView()
	local dungeonState = selfState and selfState.DungeonState or nil
	if not dungeonState then
		dungeonUi.TitleLabel.Text = "FRIEREN DUNGEON"
		dungeonUi.DescriptionLabel.Text = "\u{30ED}\u{30FC}\u{30C9}\u{4E2D}..."
		dungeonUi.RewardLabel.Text = ""
		dungeonUi.TurnLabel.Text = ""
		dungeonUi.TargetLabel.Text = ""
		dungeonUi.LogLabel.Text = ""
		dungeonUi.StagePageLabel.Text = "1/1"
		return
	end

	if dungeonState.HasActiveBattle and dungeonState.StageId and dungeonState.StageId ~= "" then
		dungeonUi.SelectedStageId = dungeonState.StageId
	elseif not dungeonState.HasActiveBattle and (dungeonUi.SelectedStageId == nil or dungeonUi.SelectedStageId == "") then
		dungeonUi.SelectedStageId = dungeonState.StageId or ""
	end

	local previewStage, previewStageIndex, previewStageCount = dungeonUi.GetSelectedStage()
	local displayStageId = dungeonState.StageId or ""
	local displayStageName = dungeonState.StageName or "Dungeon"
	local displayDescription = dungeonState.Description or ""
	local rewardDisplayName = dungeonState.RewardDisplayName
	local rewardChancePercent = dungeonState.RewardChancePercent or 0
	local extraRewardPreview = dungeonState.ExtraRewardPreview or {}
	local enemyUnits = dungeonState.HasActiveBattle and (dungeonState.EnemyTeam or {}) or (dungeonState.EnemyPreview or {})

	if not dungeonState.HasActiveBattle and previewStage then
		displayStageId = previewStage.Id or displayStageId
		displayStageName = uiText.GetDungeonStageDisplayName(previewStage.Id, previewStage.DisplayName or displayStageName)
		displayDescription = uiText.GetDungeonStageDescription(previewStage.Id, previewStage.Description or displayDescription)
		rewardDisplayName = previewStage.RewardModelName ~= "" and uiText.GetCharacterDisplayName(previewStage.RewardModelName, previewStage.RewardModelName) or ""
		rewardChancePercent = math.floor(((previewStage.RewardChance or 0) * 100) + 0.5)
		extraRewardPreview = {}
		for _, reward in ipairs(previewStage.ExtraRewards or {}) do
			local rewardItemId = reward.ItemId or ""
			local rewardCurrency = reward.Currency or ""
			extraRewardPreview[#extraRewardPreview + 1] = {
				Type = reward.Type,
				ItemId = rewardItemId,
				Currency = rewardCurrency,
				DisplayName = rewardItemId ~= "" and uiText.GetItemDisplayName(rewardItemId, rewardItemId)
					or (rewardCurrency ~= "" and uiText.GetCurrencyDisplayName(rewardCurrency, rewardCurrency) or (reward.Type or "Reward")),
				Amount = math.max(math.floor(tonumber(reward.Amount) or 1), 1),
				ChancePercent = math.floor(((reward.Chance or 0) * 100) + 0.5),
			}
		end
		enemyUnits = {}
		for _, enemyModelName in ipairs(previewStage.EnemyModelNames or {}) do
			enemyUnits[#enemyUnits + 1] = {
				ModelName = enemyModelName,
				DisplayName = uiText.GetCharacterDisplayName(enemyModelName, enemyModelName),
				Rarity = uiText.Pick(uiText.CharacterByModelName[enemyModelName], "Rarity", "Common"),
				Attribute = uiText.Pick(uiText.CharacterByModelName[enemyModelName], "Attribute", ""),
				ATK = uiText.Pick(uiText.CharacterByModelName[enemyModelName], "ATK", 0),
				HP = uiText.Pick(uiText.CharacterByModelName[enemyModelName], "HP", 0),
				SPD = uiText.Pick(uiText.CharacterByModelName[enemyModelName], "SPD", 0),
				SkillName = uiText.Pick(uiText.CharacterByModelName[enemyModelName], "SkillName", ""),
			}
		end
	end

	dungeonUi.TitleLabel.Text = string.upper(displayStageName or "Dungeon")
	dungeonUi.DescriptionLabel.Text = displayDescription or ""
	dungeonUi.StagePageLabel.Text = ("%d/%d"):format(math.max(previewStageIndex or 1, 1), math.max(previewStageCount or 1, 1))
	local rewardParts = {}
	if rewardDisplayName and rewardDisplayName ~= "" and rewardChancePercent > 0 then
		rewardParts[#rewardParts + 1] = ("%s %d%%"):format(
			rewardDisplayName,
			rewardChancePercent
		)
	end
	for _, reward in ipairs(extraRewardPreview) do
		rewardParts[#rewardParts + 1] = ("%s x%d %d%%"):format(
			reward.DisplayName or "Reward",
			reward.Amount or 1,
			reward.ChancePercent or 0
		)
	end
	dungeonUi.RewardLabel.Text = #rewardParts > 0 and table.concat(rewardParts, "  |  ") or uiText.Text("\u{5831}\u{916C}\u{306A}\u{3057}", "No listed rewards")

	if dungeonState.HasActiveBattle then
		dungeonUi.TurnLabel.Text = dungeonState.PlayerCanAct
			and ("\u{884C}\u{52D5}\u{4E2D}: %s"):format(dungeonState.CurrentActorName ~= "" and dungeonState.CurrentActorName or "Player")
			or ("\u{76F8}\u{624B}\u{30BF}\u{30FC}\u{30F3}: %s"):format(dungeonState.CurrentActorName ~= "" and dungeonState.CurrentActorName or "-")
	else
		dungeonUi.TurnLabel.Text = "\u{5F85}\u{6A5F}\u{4E2D}"
	end

	dungeonUi.LogLabel.Visible = dungeonState.HasActiveBattle
	dungeonUi.TeamEditFrame.Visible = not dungeonState.HasActiveBattle
	dungeonUi.TeamEditHint.Text = dungeonState.HasActiveBattle
		and "Battle in progress."
		or "Click an ally slot, then choose a character below. Use BEST TEAM for auto setup."
	rebuildDungeonTeamEditor(dungeonState)

	local playerUnits = dungeonState.HasActiveBattle and (dungeonState.PlayerTeam or {}) or (dungeonState.SuggestedTeam or {})

	for index, cardRef in ipairs(dungeonUi.PlayerCardRefs) do
		local unitData = playerUnits[index]
		local fallbackEntry = unitData or nil
		local isSelectedSlot = not dungeonState.HasActiveBattle and index == selectedDungeonTeamSlotIndex
		updateDungeonCard(cardRef, dungeonState.HasActiveBattle and unitData or nil, fallbackEntry, false, isSelectedSlot)
	end

	local selectedTargetAlive = false
	for index, cardRef in ipairs(dungeonUi.EnemyCardRefs) do
		local unitData = enemyUnits[index]
		if unitData and unitData.UnitId == selectedDungeonTargetUnitId and (not unitData.IsAlive or dungeonState.Status ~= "InProgress") then
			selectedDungeonTargetUnitId = nil
		end
		if unitData and unitData.UnitId == selectedDungeonTargetUnitId then
			selectedTargetAlive = true
		end
		updateDungeonCard(cardRef, dungeonState.HasActiveBattle and unitData or nil, unitData or nil, true, unitData and unitData.UnitId == selectedDungeonTargetUnitId)
	end

	if not selectedTargetAlive and dungeonState.HasActiveBattle and dungeonState.EnemyTeam then
		for _, unitData in ipairs(dungeonState.EnemyTeam) do
			if unitData.IsAlive then
				selectedDungeonTargetUnitId = unitData.UnitId
				break
			end
		end
	end

	local selectedTargetName = nil
	for _, unitData in ipairs(dungeonState.EnemyTeam or {}) do
		if unitData.UnitId == selectedDungeonTargetUnitId then
			selectedTargetName = unitData.DisplayName
			break
		end
	end
	if dungeonState.HasActiveBattle then
		dungeonUi.TargetLabel.Text = selectedTargetName
			and ("\u{9078}\u{629E}\u{30BF}\u{30FC}\u{30B2}\u{30C3}\u{30C8}: %s"):format(selectedTargetName)
			or "\u{6575}\u{30AB}\u{30FC}\u{30C9}\u{3092}\u{30AF}\u{30EA}\u{30C3}\u{30AF}\u{3057}\u{3066}\u{9078}\u{629E}"
	else
		dungeonUi.TargetLabel.Text = ("\u{7DE8}\u{6210}\u{4E2D}: \u{30B9}\u{30ED}\u{30C3}\u{30C8}%d"):format(selectedDungeonTeamSlotIndex)
	end

	local currentPlayerUnit = nil
	if dungeonState.HasActiveBattle and dungeonState.CurrentActorId ~= "" then
		for _, unitData in ipairs(dungeonState.PlayerTeam or {}) do
			if unitData.UnitId == dungeonState.CurrentActorId then
				currentPlayerUnit = unitData
				break
			end
		end
	end

	local canAct = dungeonState.HasActiveBattle and dungeonState.PlayerCanAct and dungeonState.Status == "InProgress"
	setDungeonActionButtonState(dungeonUi.StartButton, not dungeonState.HasActiveBattle or dungeonState.Status ~= "InProgress", Color3.fromRGB(79, 70, 229))
	setDungeonActionButtonState(dungeonUi.BestButton, not dungeonState.HasActiveBattle, Color3.fromRGB(8, 145, 178))
	setDungeonActionButtonState(dungeonUi.AttackButton, canAct, Color3.fromRGB(37, 99, 235))
	setDungeonActionButtonState(
		dungeonUi.SkillButton,
		canAct and currentPlayerUnit and currentPlayerUnit.SkillName ~= "" and (currentPlayerUnit.SkillCooldownRemaining or 0) <= 0,
		Color3.fromRGB(168, 85, 247)
	)
	setDungeonActionButtonState(dungeonUi.CancelButton, dungeonState.HasActiveBattle, Color3.fromRGB(220, 38, 38))
	dungeonUi.PrevStageButton.Visible = not dungeonState.HasActiveBattle and (previewStageCount or 0) > 1
	dungeonUi.NextStageButton.Visible = not dungeonState.HasActiveBattle and (previewStageCount or 0) > 1
	dungeonUi.StagePageLabel.Visible = (previewStageCount or 0) > 1

	if currentPlayerUnit and currentPlayerUnit.SkillName ~= "" then
		dungeonUi.SkillButton.Text = currentPlayerUnit.SkillName
	else
		dungeonUi.SkillButton.Text = "SKILL"
	end

	local logLines = dungeonState.Log or {}
	if dungeonState.RewardResult and dungeonState.Status == "Victory" then
		if dungeonState.RewardResult.Awarded then
			logLines = table.clone(logLines)
			logLines[#logLines + 1] = dungeonState.RewardResult.ShardReward > 0
				and ("%s \u{91CD}\u{8907}: +%d \u{304B}\u{3051}\u{3089}"):format(dungeonState.RewardResult.RewardDisplayName, dungeonState.RewardResult.ShardReward)
				or ("%s \u{3092}\u{7372}\u{5F97}\u{FF01}"):format(dungeonState.RewardResult.RewardDisplayName)
		end
		for _, reward in ipairs(dungeonState.RewardResult.ExtraRewards or {}) do
			logLines = table.clone(logLines)
			logLines[#logLines + 1] = ("%s x%d \u{3092}\u{7372}\u{5F97}\u{FF01}"):format(reward.DisplayName or "Reward", reward.Amount or 1)
		end
	end
	dungeonUi.LogLabel.Text = #logLines > 0 and table.concat(logLines, "\n") or "\u{30D0}\u{30C8}\u{30EB}\u{30ED}\u{30B0}\u{306F}\u{3053}\u{3053}\u{306B}\u{51FA}\u{307E}\u{3059}\u{3002}"
end

local function invokeRaidAction(actionName, payload)
	if raidActionBusy then
		return false
	end

	raidActionBusy = true
	local success, response = pcall(function()
		return raidRemote:InvokeServer(actionName, payload or {})
	end)
	raidActionBusy = false

	if success and response and response.Success and response.State then
		setSelfState(response.State)
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
	end

	rollUi.StatusLabel.Text = success and response and response.Message or "Raid action failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
	return success and response and response.Success, response
end

local function rebuildRaidLobbyList(raidState)
	for _, frame in ipairs(raidUi.LobbyEntryFrames) do
		frame:Destroy()
	end
	raidUi.LobbyEntryFrames = {}

	local yOffset = 0
	for _, entry in ipairs((raidState and raidState.Lobbies) or {}) do
		local selected = selectedRaidLobbyId == entry.RaidId
		local button = create("TextButton", {
			Position = UDim2.fromOffset(0, yOffset),
			Size = UDim2.new(1, -4, 0, 68),
			AutoButtonColor = false,
			BackgroundColor3 = selected and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(17, 24, 39),
			BorderSizePixel = 0,
			Text = "",
			Parent = raidUi.LobbyScroll,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = button,
		})

		create("UIStroke", {
			Color = entry.IsJoinable and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(148, 163, 184),
			Thickness = 1,
			Transparency = 0.2,
			Parent = button,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 8),
			Size = UDim2.new(1, -20, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = ("%s  |  %s"):format(uiText.GetCharacterDisplayName(entry.BossModelName, entry.RaidDisplayName or "Raid"), entry.LeaderName or "Leader"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = button,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 28),
			Size = UDim2.new(1, -20, 0, 14),
			Font = Enum.Font.Gotham,
			Text = ("Mode %s  |  %d/%d"):format(entry.ModeName or "Normal", entry.MemberCount or 0, entry.MaxPartySize or 6),
			TextColor3 = Color3.fromRGB(226, 232, 240),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = button,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 44),
			Size = UDim2.new(1, -20, 0, 14),
			Font = Enum.Font.GothamMedium,
			Text = entry.Status or "Lobby",
			TextColor3 = entry.IsJoinable and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = button,
		})

		button.MouseButton1Click:Connect(function()
			selectedRaidLobbyId = entry.RaidId
			raidUi.SelectedDefinitionId = entry.RaidDefinitionId or raidUi.SelectedDefinitionId
			rebuildRaidLobbyList(selfState and selfState.RaidState or nil)
		end)

		raidUi.LobbyEntryFrames[#raidUi.LobbyEntryFrames + 1] = button
		yOffset += 76
	end

	raidUi.LobbyScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end

local function rebuildRaidCharacterList(raidState)
	for _, frame in ipairs(raidUi.CharacterEntryFrames) do
		frame:Destroy()
	end
	raidUi.CharacterEntryFrames = {}

	local currentRaid = raidState and raidState.CurrentRaid or nil
	if currentRaid and currentRaid.YourSelectedModelName and currentRaid.YourSelectedModelName ~= "" then
		selectedRaidCharacterModelName = currentRaid.YourSelectedModelName
	end

	local yOffset = 0
	local hasEntries = false
	for _, entry in ipairs(selfState and selfState.Inventory and selfState.Inventory.Entries or {}) do
		if entry.Owned and entry.Count > 0 then
			hasEntries = true
			local rarityColor = getRarityColor(entry.Rarity)
			local selected = selectedRaidCharacterModelName == entry.ModelName
			local button = create("TextButton", {
				Position = UDim2.fromOffset(0, yOffset),
				Size = UDim2.new(1, -4, 0, 72),
				AutoButtonColor = false,
				BackgroundColor3 = selected and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(17, 24, 39),
				BorderSizePixel = 0,
				Text = "",
				Parent = raidUi.CharacterScroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = button,
			})

			create("UIStroke", {
				Color = rarityColor,
				Thickness = 1,
				Transparency = 0.18,
				Parent = button,
			})

			local viewport = create("ViewportFrame", {
				Position = UDim2.fromOffset(8, 6),
				Size = UDim2.fromOffset(58, 58),
				BackgroundColor3 = Color3.fromRGB(8, 13, 26),
				BorderSizePixel = 0,
				Ambient = Color3.fromRGB(200, 200, 200),
				LightColor = Color3.fromRGB(255, 255, 255),
				LightDirection = Vector3.new(-1, -0.7, -1),
				Parent = button,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 10),
				Parent = viewport,
			})

			createCharacterCloseupPreview(viewport, entry.ModelName, entry.DisplayName)

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(76, 8),
				Size = UDim2.new(1, -86, 0, 18),
				Font = Enum.Font.GothamBold,
				Text = entry.DisplayName,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = button,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(76, 28),
				Size = UDim2.new(1, -86, 0, 14),
				Font = Enum.Font.GothamMedium,
				Text = ("%s  |  x%d"):format(entry.Rarity or "Common", entry.Count or 0),
				TextColor3 = rarityColor,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = button,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(76, 44),
				Size = UDim2.new(1, -86, 0, 14),
				Font = Enum.Font.Gotham,
				Text = ("ATK %d  HP %d  SPD %d"):format(entry.ATK or 0, entry.HP or 0, entry.SPD or 0),
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = button,
			})

			button.MouseButton1Click:Connect(function()
				selectedRaidCharacterModelName = entry.ModelName
				if currentRaid then
					invokeRaidAction("SelectCharacter", {
						ModelName = entry.ModelName,
					})
				else
					rebuildRaidCharacterList(selfState and selfState.RaidState or nil)
					rollUi.StatusLabel.Text = "Create or join a raid, then your selection will apply."
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
				end
			end)

			raidUi.CharacterEntryFrames[#raidUi.CharacterEntryFrames + 1] = button
			yOffset += 80
		end
	end

	if not hasEntries then
		local label = create("TextLabel", {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, -4, 0, 32),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = "No owned characters yet.",
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = raidUi.CharacterScroll,
		})
		raidUi.CharacterEntryFrames[1] = label
		yOffset = 40
	end

	raidUi.CharacterScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end

local function getRaidSkillPreviewInfo()
	local raidState = selfState and selfState.RaidState or nil
	local currentRaid = raidState and raidState.CurrentRaid or nil
	local battle = currentRaid and currentRaid.Battle or nil
	if not battle or not battle.HasActiveBattle then
		return nil, nil
	end

	local currentActorId = battle.CurrentActorId
	for _, unitData in ipairs(battle.PlayerTeam or {}) do
		if unitData.UnitId == currentActorId and unitData.OwnerUserId == localPlayer.UserId and unitData.SkillName ~= "" then
			return unitData.SkillName, unitData.SkillDescription
		end
	end

	return nil, nil
end

local function updateRaidView()
	local raidState = selfState and selfState.RaidState or nil
	local currentRaid = raidState and raidState.CurrentRaid or nil
	local availableRaids = raidState and raidState.AvailableRaids or {}
	local activeMode = currentRaid and currentRaid.ModeName or selectedRaidMode
	local hasSelectedLobby = false
	local selectedRaidDefinition = nil

	if currentRaid and currentRaid.RaidDefinitionId then
		raidUi.SelectedDefinitionId = currentRaid.RaidDefinitionId
	end

	for _, raidDefinition in ipairs(availableRaids or {}) do
		if raidDefinition.Id == raidUi.SelectedDefinitionId then
			selectedRaidDefinition = raidDefinition
			break
		end
	end
	if not selectedRaidDefinition then
		selectedRaidDefinition = availableRaids[1]
		if selectedRaidDefinition then
			raidUi.SelectedDefinitionId = selectedRaidDefinition.Id
		end
	end

	for _, entry in ipairs((raidState and raidState.Lobbies) or {}) do
		if entry.RaidId == selectedRaidLobbyId then
			hasSelectedLobby = true
			break
		end
	end
	if not hasSelectedLobby then
		selectedRaidLobbyId = nil
	end

	for modeName, button in pairs(raidUi.ModeButtons) do
		button.BackgroundColor3 = modeName == activeMode and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(30, 41, 59)
	end
	for raidDefinitionId, button in pairs(raidUi.DefinitionButtons) do
		button.BackgroundColor3 = raidDefinitionId == raidUi.SelectedDefinitionId and Color3.fromRGB(239, 68, 68) or Color3.fromRGB(30, 41, 59)
	end

	rebuildRaidLobbyList(raidState)
	rebuildRaidCharacterList(raidState)

	local selectedBossModelName = currentRaid and currentRaid.BossModelName or (selectedRaidDefinition and selectedRaidDefinition.BossModelName) or "Gojo"
	local selectedBossDisplayName = currentRaid and currentRaid.BossDisplayName or uiText.GetCharacterDisplayName(selectedBossModelName, selectedRaidDefinition and (selectedRaidDefinition.DisplayName or selectedRaidDefinition.DisplayNameEn) or "Raid Boss")
	raidUi.TitleLabel.Text = currentRaid and ("%s RAID  |  #%d"):format(selectedBossDisplayName, currentRaid.RaidId) or ("%s RAID"):format(selectedBossDisplayName)
	raidUi.InfoLabel.Text = currentRaid
		and ("%s leading  |  Mode %s  |  Members %d/%d"):format(
			currentRaid.LeaderName or "Leader",
			currentRaid.ModeDisplayName or currentRaid.ModeName or "Normal",
			currentRaid.MemberCount or 0,
			currentRaid.MaxPartySize or 6
		)
		or "Create a party or join one. Each player brings one character into the raid."

	local bossDisplayName = selectedBossDisplayName
	local battle = currentRaid and currentRaid.Battle or nil
	local bossUnit = battle and battle.EnemyTeam and battle.EnemyTeam[1] or nil
	raidUi.BossNameLabel.Text = bossDisplayName
	if bossUnit then
		raidUi.BossStatsLabel.Text = ("HP %d / %d  |  ATK %d  SPD %d"):format(bossUnit.HP or 0, bossUnit.MaxHP or 0, bossUnit.ATK or 0, bossUnit.SPD or 0)
		raidUi.BossTurnLabel.Text = battle.PlayerCanAct
			and ("\u{3042}\u{306A}\u{305F}\u{306E}\u{30BF}\u{30FC}\u{30F3}: %s"):format(battle.CurrentActorName or "")
			or ((battle.CurrentActorOwnerName and battle.CurrentActorOwnerName ~= "")
				and ("%s \u{306E}\u{884C}\u{52D5}\u{5F85}\u{3061}"):format(battle.CurrentActorOwnerName)
				or ("\u{76F8}\u{624B}\u{306E}\u{30BF}\u{30FC}\u{30F3}: %s"):format(battle.CurrentActorName or bossDisplayName))
		createCharacterCloseupPreview(raidUi.BossViewport, bossUnit.ModelName, bossUnit.DisplayName)
	else
		raidUi.BossStatsLabel.Text = currentRaid and ("Mode %s  |  Party %d/%d"):format(
			currentRaid.ModeDisplayName or currentRaid.ModeName or "Normal",
			currentRaid.MemberCount or 0,
			currentRaid.MaxPartySize or 6
		) or ("Create a raid to challenge %s."):format(bossDisplayName)
		raidUi.BossTurnLabel.Text = currentRaid and "Waiting for the raid to begin." or "No current raid."
		createCharacterCloseupPreview(raidUi.BossViewport, selectedBossModelName, bossDisplayName)
	end

	local memberSource = {}
	if battle and battle.HasActiveBattle then
		memberSource = battle.PlayerTeam or {}
	else
		memberSource = currentRaid and currentRaid.Members or {}
	end

	for index, cardRef in ipairs(raidUi.MemberCardRefs) do
		local member = memberSource[index]
		if member then
			local modelName = member.ModelName or member.SelectedModelName or ""
			local displayName = member.DisplayName or member.SelectedDisplayName or "None"
			local rarity = member.Rarity or member.SelectedRarity or "Common"
			cardRef.Stroke.Color = getRarityColor(rarity)
			cardRef.OwnerLabel.Text = member.OwnerName or member.UserName or ("Member " .. index)
			if member.IsLeader then
				cardRef.OwnerLabel.Text = cardRef.OwnerLabel.Text .. " [Leader]"
			end
			cardRef.CharacterLabel.Text = displayName
			if member.HP then
				cardRef.StatsLabel.Text = ("HP %d/%d  |  ATK %d SPD %d"):format(member.HP or 0, member.MaxHP or 0, member.ATK or 0, member.SPD or 0)
			else
				cardRef.StatsLabel.Text = ("ATK %d  HP %d  SPD %d"):format(member.SelectedATK or 0, member.SelectedHP or 0, member.SelectedSPD or 0)
			end
			if modelName ~= "" then
				if member.HP and member.IsAlive == false then
					createSilhouetteViewportPreview(cardRef.Viewport, modelName, displayName, 22)
				else
					createCharacterCloseupPreview(cardRef.Viewport, modelName, displayName)
				end
			else
				clearStandaloneViewport(cardRef.Viewport)
			end
		else
			cardRef.Stroke.Color = Color3.fromRGB(71, 85, 105)
			cardRef.OwnerLabel.Text = ("Slot %d"):format(index)
			cardRef.CharacterLabel.Text = "Waiting..."
			cardRef.StatsLabel.Text = "-"
			clearStandaloneViewport(cardRef.Viewport)
		end
	end

	local canJoinSelected = currentRaid == nil and selectedRaidLobbyId ~= nil
	local canManageRaid = currentRaid ~= nil
	local canStartRaid = currentRaid and currentRaid.IsLeader and battle and battle.HasActiveBattle == false
	local canAct = battle and battle.HasActiveBattle and battle.PlayerCanAct

	setDungeonActionButtonState(raidUi.CreateButton, currentRaid == nil, Color3.fromRGB(79, 70, 229))
	setDungeonActionButtonState(raidUi.JoinButton, canJoinSelected, Color3.fromRGB(59, 130, 246))
	setDungeonActionButtonState(raidUi.StartButton, canStartRaid, Color3.fromRGB(22, 163, 74))
	setDungeonActionButtonState(raidUi.LeaveButton, canManageRaid, Color3.fromRGB(220, 38, 38))
	setDungeonActionButtonState(raidUi.AttackButton, canAct, Color3.fromRGB(37, 99, 235))
	setDungeonActionButtonState(
		raidUi.SkillButton,
		canAct and battle and battle.PlayerTeam and true,
		Color3.fromRGB(168, 85, 247)
	)

	if battle and battle.HasActiveBattle then
		local currentPlayerUnit = nil
		for _, unitData in ipairs(battle.PlayerTeam or {}) do
			if unitData.UnitId == battle.CurrentActorId and unitData.OwnerUserId == localPlayer.UserId then
				currentPlayerUnit = unitData
				break
			end
		end
		if currentPlayerUnit and currentPlayerUnit.SkillName ~= "" then
			raidUi.SkillButton.Text = currentPlayerUnit.SkillName
			setDungeonActionButtonState(raidUi.SkillButton, canAct and (currentPlayerUnit.SkillCooldownRemaining or 0) <= 0, Color3.fromRGB(168, 85, 247))
		else
			raidUi.SkillButton.Text = "SKILL"
			setDungeonActionButtonState(raidUi.SkillButton, false, Color3.fromRGB(168, 85, 247))
		end
	end

	if not battle or not battle.HasActiveBattle then
		raidUi.SkillButton.Text = "SKILL"
	end

	local logLines = battle and battle.Log or nil
	if battle and battle.RewardResult and battle.RewardResult.Awarded then
		logLines = table.clone(logLines or {})
		local rewardDisplayName = battle.RewardResult.RewardDisplayName or bossDisplayName
		logLines[#logLines + 1] = battle.RewardResult.ShardReward and battle.RewardResult.ShardReward > 0
			and ("%s \u{91CD}\u{8907}: +%d \u{304B}\u{3051}\u{3089}"):format(rewardDisplayName, battle.RewardResult.ShardReward)
			or ("%s \u{3092}\u{7372}\u{5F97}\u{FF01}"):format(rewardDisplayName)
	end
	if logLines and #logLines > 0 then
		raidUi.LogLabel.Text = table.concat(logLines, "\n")
	else
		raidUi.LogLabel.Text = currentRaid
			and "\u{30E1}\u{30F3}\u{30D0}\u{30FC}\u{304C}\u{63C3}\u{3063}\u{305F}\u{3089} START RAID \u{3002}\u{6226}\u{95D8}\u{4E2D}\u{306F}\u{81EA}\u{5206}\u{306E}\u{30BF}\u{30FC}\u{30F3}\u{3067} ATTACK / SKILL \u{3092}\u{62BC}\u{3057}\u{307E}\u{3059}\u{3002}"
			or "\u{5DE6}\u{3067}\u{30ED}\u{30D3}\u{30FC}\u{3092}\u{9078}\u{3093}\u{3067}\u{53C2}\u{52A0}\u{3001}\u{307E}\u{305F}\u{306F} CREATE RAID \u{3067}\u{4F5C}\u{6210}\u{3057}\u{307E}\u{3059}\u{3002}"
	end
end

local function invokePvpAction(actionName, payload)
	if pvpActionBusy then
		return false
	end

	pvpActionBusy = true
	local success, response = pcall(function()
		return pvpRemote:InvokeServer(actionName, payload or {})
	end)
	pvpActionBusy = false

	if success and response and response.Success and response.State then
		setSelfState(response.State)
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
	end

	rollUi.StatusLabel.Text = success and response and response.Message or "PVP action failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
	return success and response and response.Success, response
end

local function invokeSeasonPassAction(actionName, payload)
	local success, response = pcall(function()
		return seasonPassRemote:InvokeServer(actionName, payload or {})
	end)
	if success and response and response.Success and response.State then
		setSelfState(response.State)
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
	end
	rollUi.StatusLabel.Text = success and response and response.Message or "Season pass action failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
	return success and response and response.Success, response
end

local function getEffectivePvpLoadoutSize(pvpState)
	local currentLobby = pvpState and pvpState.CurrentLobby or nil
	local formatName = (currentLobby and currentLobby.Format) or selectedPvpFormat
	return pvpConfig.GetLoadoutSize and pvpConfig.GetLoadoutSize(formatName) or pvpConfig.LoadoutSize or 3
end

local function updateCompactLoadoutCard(cardRef, slotIndex, entry, isSelected)
	cardRef.Stroke.Color = isSelected and Color3.fromRGB(250, 204, 21) or getRarityColor(entry and entry.Rarity or "Common")
	cardRef.OwnerLabel.Text = uiText.Text(("\u{30B9}\u{30ED}\u{30C3}\u{30C8}%d"):format(slotIndex), ("SLOT %d"):format(slotIndex))
	if entry then
		cardRef.CharacterLabel.Text = entry.DisplayName or entry.ModelName or "-"
		cardRef.StatsLabel.Text = ("ATK %d  HP %d  SPD %d"):format(entry.ATK or 0, entry.HP or 0, entry.SPD or 0)
		createCharacterCloseupPreview(cardRef.Viewport, entry.ModelName, entry.DisplayName)
	else
		cardRef.CharacterLabel.Text = uiText.Text("\u{672A}\u{8A2D}\u{5B9A}", "Empty")
		cardRef.StatsLabel.Text = uiText.Text("\u{4E0B}\u{306E}\u{30AB}\u{30FC}\u{30C9}\u{3092}\u{30AF}\u{30EA}\u{30C3}\u{30AF}", "Select from the list below")
		clearStandaloneViewport(cardRef.Viewport)
	end
end

local function getAssignedPvpSlotIndex(pvpState, modelName)
	if not pvpState or not modelName then
		return nil
	end
	for index, entry in ipairs(pvpState.SelectedLoadout or {}) do
		if entry.ModelName == modelName then
			return entry.SlotIndex or index
		end
	end
	return nil
end

local function rebuildPvpLobbyList(pvpState)
	for _, frame in ipairs(pvpUi.LobbyEntryFrames) do
		frame:Destroy()
	end
	pvpUi.LobbyEntryFrames = {}

	local yOffset = 0
	for _, entry in ipairs((pvpState and pvpState.Lobbies) or {}) do
		local isSelected = selectedPvpLobbyId == entry.PvpLobbyId
		local button = create("TextButton", {
			Position = UDim2.fromOffset(0, yOffset),
			Size = UDim2.new(1, -4, 0, 74),
			AutoButtonColor = false,
			BackgroundColor3 = isSelected and Color3.fromRGB(22, 101, 52) or Color3.fromRGB(17, 24, 39),
			BorderSizePixel = 0,
			Text = "",
			Parent = pvpUi.LobbyScroll,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = button,
		})

		create("UIStroke", {
			Color = entry.PasswordProtected and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(34, 197, 94),
			Thickness = 1,
			Transparency = 0.18,
			Parent = button,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 10),
			Size = UDim2.new(1, -24, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = ("%s  |  %s"):format(entry.LeaderName or "Leader", entry.Format or "1v1"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = button,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 31),
			Size = UDim2.new(1, -24, 0, 14),
			Font = Enum.Font.Gotham,
			Text = ("%s  |  %d / %d"):format(entry.LobbyType or "Private", entry.MemberCount or 0, entry.Capacity or 2),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = button,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 47),
			Size = UDim2.new(1, -24, 0, 14),
			Font = Enum.Font.GothamMedium,
			Text = entry.PasswordProtected and uiText.Text("\u{30D1}\u{30B9}\u{30EF}\u{30FC}\u{30C9}\u{3042}\u{308A}", "Password Required") or uiText.Text("\u{8AB0}\u{3067}\u{3082}\u{53C2}\u{52A0}\u{53EF}\u{80FD}", "Open to Join"),
			TextColor3 = entry.PasswordProtected and Color3.fromRGB(196, 181, 253) or Color3.fromRGB(134, 239, 172),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = button,
		})

		button.MouseButton1Click:Connect(function()
			selectedPvpLobbyId = entry.PvpLobbyId
			updateStateDrivenViews()
		end)

		pvpUi.LobbyEntryFrames[#pvpUi.LobbyEntryFrames + 1] = button
		yOffset += 82
	end

	pvpUi.LobbyScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end

local function rebuildPvpLoadoutList(pvpState)
	for _, frame in ipairs(pvpUi.LoadoutEntryFrames) do
		frame:Destroy()
	end
	pvpUi.LoadoutEntryFrames = {}

	local yOffset = 0
	for _, entry in ipairs((pvpState and pvpState.AvailableLoadout) or {}) do
		local assignedSlotIndex = getAssignedPvpSlotIndex(pvpState, entry.ModelName)
		local isSelected = assignedSlotIndex == selectedPvpLoadoutSlotIndex
		local row = create("TextButton", {
			Position = UDim2.fromOffset(0, yOffset),
			Size = UDim2.new(1, -4, 0, 76),
			AutoButtonColor = false,
			BackgroundColor3 = isSelected and Color3.fromRGB(21, 128, 61) or Color3.fromRGB(10, 14, 22),
			BorderSizePixel = 0,
			Text = "",
			Parent = pvpUi.LoadoutScroll,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = row,
		})

		create("UIStroke", {
			Color = assignedSlotIndex and Color3.fromRGB(103, 232, 249) or getRarityColor(entry.Rarity),
			Thickness = 1,
			Transparency = 0.18,
			Parent = row,
		})

		local viewport = create("ViewportFrame", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.fromOffset(60, 60),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -0.7, -1),
			Parent = row,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = viewport,
		})

		createCharacterCloseupPreview(viewport, entry.ModelName, entry.DisplayName)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(76, 8),
			Size = UDim2.new(1, -86, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = entry.DisplayName or entry.ModelName or "-",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(76, 28),
			Size = UDim2.new(1, -86, 0, 14),
			Font = Enum.Font.Gotham,
			Text = ("%s | ATK %d HP %d SPD %d"):format(entry.Rarity or "Common", entry.ATK or 0, entry.HP or 0, entry.SPD or 0),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(76, 44),
			Size = UDim2.new(1, -86, 0, 18),
			Font = Enum.Font.GothamMedium,
			Text = assignedSlotIndex and uiText.Text(("\u{30B9}\u{30ED}\u{30C3}\u{30C8}%d\u{306B}\u{914D}\u{7F6E}\u{4E2D}"):format(assignedSlotIndex), ("Assigned to Slot %d"):format(assignedSlotIndex))
				or (entry.SkillName ~= "" and entry.SkillName or uiText.Text("\u{901A}\u{5E38}\u{653B}\u{6483}", "Normal Attack")),
			TextColor3 = assignedSlotIndex and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(226, 232, 240),
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})

		row.MouseButton1Click:Connect(function()
			invokePvpAction("SetLoadoutSlot", {
				SlotIndex = selectedPvpLoadoutSlotIndex,
				ModelName = entry.ModelName,
			})
		end)

		pvpUi.LoadoutEntryFrames[#pvpUi.LoadoutEntryFrames + 1] = row
		yOffset += 84
	end

	pvpUi.LoadoutScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end

local function getPvpSkillPreviewInfo()
	local pvpState = selfState and selfState.PvpState or nil
	local battle = pvpState and pvpState.CurrentLobby and pvpState.CurrentLobby.Battle or nil
	if not battle or not battle.HasActiveBattle then
		return nil, nil
	end

	for _, unitData in ipairs(battle.MyTeam or {}) do
		if unitData.UnitId == battle.CurrentActorId and unitData.SkillName ~= "" then
			return unitData.SkillName, unitData.SkillDescription
		end
	end

	return nil, nil
end

local function updatePvpView()
	local pvpState = selfState and selfState.PvpState or nil
	if not pvpState then
		pvpUi.InfoLabel.Text = "Loading PVP..."
		pvpUi.StatusLabel.Text = "No PVP data yet."
		pvpUi.LogLabel.Text = ""
		return
	end

	local selectedLobbyStillExists = false
	for _, entry in ipairs(pvpState.Lobbies or {}) do
		if entry.PvpLobbyId == selectedPvpLobbyId then
			selectedLobbyStillExists = true
			break
		end
	end
	if not selectedLobbyStillExists then
		selectedPvpLobbyId = nil
	end

	for formatName, button in pairs(pvpUi.FormatButtons) do
		button.BackgroundColor3 = formatName == selectedPvpFormat and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(30, 41, 59)
	end

	local pvpCoins = selfState and selfState.Profile and selfState.Profile.EventCurrencies and selfState.Profile.EventCurrencies.PVP or 0
	local effectiveLoadoutSize = getEffectivePvpLoadoutSize(pvpState)
	if selectedPvpLoadoutSlotIndex > effectiveLoadoutSize then
		selectedPvpLoadoutSlotIndex = 1
	end
	pvpUi.InfoLabel.Text = uiText.Text(
		("1v1\u{306F}3\u{4F53}\u{7DE8}\u{6210}\u{3001}2v2\u{306F}1\u{4EBA}1\u{4F53}\u{3067}\u{6311}\u{6226}\u{3002}  PVP\u{30B3}\u{30A4}\u{30F3}: %d"):format(pvpCoins),
		("Use 3 characters in 1v1, and 1 character per player in 2v2.  PVP Coins: %d"):format(pvpCoins)
	)

	rebuildPvpLobbyList(pvpState)
	rebuildPvpLoadoutList(pvpState)

	for slotIndex = 1, pvpConfig.LoadoutSize do
		local selectedEntry = nil
		for _, entry in ipairs(pvpState.SelectedLoadout or {}) do
			if (entry.SlotIndex or 0) == slotIndex then
				selectedEntry = entry
				break
			end
		end
		local cardRef = pvpUi.SelectedCardRefs[slotIndex]
		cardRef.Root.Visible = slotIndex <= effectiveLoadoutSize
		if slotIndex <= effectiveLoadoutSize then
			updateCompactLoadoutCard(
				cardRef,
				slotIndex,
				selectedEntry,
				selectedPvpLoadoutSlotIndex == slotIndex
			)
		end
	end

	local currentLobby = pvpState.CurrentLobby
	local currentBattle = currentLobby and currentLobby.Battle or nil
	local localIsTeamA = true
	if currentLobby then
		for _, member in ipairs(currentLobby.Members or {}) do
			if member.UserId == localPlayer.UserId then
				localIsTeamA = member.IsTeamA == true
				break
			end
		end
	end

	local myPreviewTeam = {}
	local enemyPreviewTeam = {}
	if currentLobby and (not currentBattle or not currentBattle.HasActiveBattle) then
		for _, member in ipairs(currentLobby.Members or {}) do
			local targetList = (member.IsTeamA == localIsTeamA) and myPreviewTeam or enemyPreviewTeam
			local previewLimit = pvpConfig.GetLoadoutSize and pvpConfig.GetLoadoutSize(currentLobby.Format) or pvpConfig.LoadoutSize or 3
			for index, entry in ipairs(member.SelectedLoadout or {}) do
				if index > previewLimit then
					break
				end
				targetList[#targetList + 1] = entry
			end
		end
	end

	local myTeamData = currentBattle and currentBattle.MyTeam or myPreviewTeam
	local enemyTeamData = currentBattle and currentBattle.OpponentTeam or enemyPreviewTeam

	local selectedTargetAlive = false
	for _, unitData in ipairs(currentBattle and currentBattle.OpponentTeam or {}) do
		if unitData.UnitId == selectedPvpTargetUnitId and unitData.IsAlive then
			selectedTargetAlive = true
			break
		end
	end
	if currentBattle and currentBattle.HasActiveBattle and not selectedTargetAlive then
		selectedPvpTargetUnitId = nil
		for _, unitData in ipairs(currentBattle.OpponentTeam or {}) do
			if unitData.IsAlive then
				selectedPvpTargetUnitId = unitData.UnitId
				break
			end
		end
	end

	for index, cardRef in ipairs(pvpUi.MyBattleCardRefs) do
		local unitData = myTeamData[index]
		updateDungeonCard(cardRef, currentBattle and currentBattle.HasActiveBattle and unitData or nil, unitData or nil, false, false)
	end
	for index, cardRef in ipairs(pvpUi.OpponentBattleCardRefs) do
		local unitData = enemyTeamData[index]
		updateDungeonCard(
			cardRef,
			currentBattle and currentBattle.HasActiveBattle and unitData or nil,
			unitData or nil,
			true,
			currentBattle and currentBattle.HasActiveBattle and unitData and unitData.UnitId == selectedPvpTargetUnitId
		)
	end

	pvpUi.AlliesFrame.CanvasSize = UDim2.fromOffset(0, math.max(#myTeamData * 112 + 16, 0))
	pvpUi.EnemiesFrame.CanvasSize = UDim2.fromOffset(0, math.max(#enemyTeamData * 112 + 16, 0))

	local canQueue = not currentLobby
	local canJoinPrivate = not currentLobby and not pvpState.QueuedForBattle and selectedPvpLobbyId ~= nil
	local canCreatePrivate = not currentLobby and not pvpState.QueuedForBattle
	local canStartPrivate = currentLobby and currentLobby.LobbyType == "Private" and currentLobby.IsLeader and (not currentBattle or not currentBattle.HasActiveBattle) and (currentLobby.MemberCount or 0) >= (currentLobby.Capacity or 2)
	local canDisbandPrivate = currentLobby and currentLobby.LobbyType == "Private" and currentLobby.IsLeader and (not currentBattle or not currentBattle.HasActiveBattle) and not canStartPrivate
	local canLeaveCurrent = currentLobby ~= nil or pvpState.QueuedForBattle
	local canAct = currentBattle and currentBattle.HasActiveBattle and currentBattle.CurrentActorOwnedByYou

	local battleTitle = currentLobby and ("PVP %s | %s"):format(currentLobby.Format or "1v1", currentLobby.LobbyType or "Lobby") or "PVP BATTLE"
	pvpUi.BattleInfoLabel.Text = battleTitle
	if currentBattle and currentBattle.Status == "Finished" and currentBattle.RewardResult then
		pvpUi.StatusLabel.Text = uiText.Text(
			("%s  |  PVP\u{30B3}\u{30A4}\u{30F3} %+d"):format(currentBattle.RewardResult.Result or "-", currentBattle.RewardResult.CoinReward or 0),
			("%s  |  PVP Coins %+d"):format(currentBattle.RewardResult.Result or "-", currentBattle.RewardResult.CoinReward or 0)
		)
	elseif currentBattle then
		pvpUi.StatusLabel.Text = currentBattle.Message or "Battle in progress."
	elseif currentLobby then
		pvpUi.StatusLabel.Text = uiText.Text(
			("\u{30ED}\u{30D3}\u{30FC} #%d  |  %d/%d \u{4EBA}"):format(currentLobby.PvpLobbyId or 0, currentLobby.MemberCount or 0, currentLobby.Capacity or 2),
			("Lobby #%d  |  %d/%d players"):format(currentLobby.PvpLobbyId or 0, currentLobby.MemberCount or 0, currentLobby.Capacity or 2)
		)
	else
		pvpUi.StatusLabel.Text = pvpState.QueuedForBattle
			and uiText.Text(("\u{30D0}\u{30C8}\u{30EB}\u{5F85}\u{6A5F}\u{4E2D}: %s"):format(pvpState.QueuedFormat or selectedPvpFormat), ("Queued for battle: %s"):format(pvpState.QueuedFormat or selectedPvpFormat))
			or uiText.Text("\u{307E}\u{3060}PVP\u{30DE}\u{30C3}\u{30C1}\u{306B}\u{53C2}\u{52A0}\u{3057}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}", "You are not in a PVP match yet.")
	end

	local logLines = {}
	if currentBattle and currentBattle.Log and #currentBattle.Log > 0 then
		logLines = currentBattle.Log
	elseif currentLobby then
		for _, member in ipairs(currentLobby.Members or {}) do
			local loadoutNames = {}
			for _, entry in ipairs(member.SelectedLoadout or {}) do
				loadoutNames[#loadoutNames + 1] = entry.DisplayName or entry.ModelName or "?"
			end
			logLines[#logLines + 1] = ("%s [%s] : %s"):format(
				member.UserName or "Player",
				member.IsTeamA and "A" or "B",
				#loadoutNames > 0 and table.concat(loadoutNames, ", ") or uiText.Text("\u{672A}\u{8A2D}\u{5B9A}", "No loadout")
			)
		end
	else
		logLines[1] = uiText.Text(
			"\u{5DE6}\u{5074}\u{3067}\u{30D7}\u{30E9}\u{30A4}\u{30D9}\u{30FC}\u{30C8}\u{30ED}\u{30D3}\u{30FC}\u{3092}\u{63A2}\u{3059}\u{304B}\u{3001}\u{30D0}\u{30C8}\u{30EB}\u{30AD}\u{30E5}\u{30FC}\u{306B}\u{5165}\u{3063}\u{3066}\u{30DE}\u{30C3}\u{30C1}\u{3057}\u{307E}\u{3057}\u{3087}\u{3046}\u{3002}",
			"Browse private lobbies on the left, or queue for battle to get matched."
		)
		logLines[2] = uiText.Text(
			effectiveLoadoutSize == 1
				and "\u{4E0B}\u{306E}\u{30AB}\u{30FC}\u{30C9}\u{304B}\u{3089}1\u{4F53}\u{9078}\u{3073}\u{307E}\u{3059}\u{3002}"
				or "\u{4E0B}\u{306E}\u{30AB}\u{30FC}\u{30C9}\u{4E00}\u{89A7}\u{304B}\u{3089}\u{30B9}\u{30ED}\u{30C3}\u{30C8}\u{3054}\u{3068}\u{306B}3\u{4F53}\u{3092}\u{7DE8}\u{6210}\u{3057}\u{307E}\u{3059}\u{3002}",
			effectiveLoadoutSize == 1
				and "Choose 1 character from the list below."
				or "Build your 3-character loadout by selecting a slot and then choosing a card below."
		)
	end
	pvpUi.LogLabel.Text = table.concat(logLines, "\n")

	pvpUi.QueueButton.Text = pvpState.QueuedForBattle and "LEAVE QUEUE" or "QUEUE BATTLE"
	pvpUi.CreatePrivateButton.Text = "CREATE PRIVATE"
	pvpUi.StartButton.Text = canStartPrivate and "START PRIVATE"
		or (canDisbandPrivate and "DISBAND LOBBY" or (currentLobby and "LEAVE LOBBY" or (pvpState.QueuedForBattle and "LEAVE QUEUE" or "BEST LOADOUT")))

	setDungeonActionButtonState(pvpUi.QueueButton, canQueue or pvpState.QueuedForBattle, Color3.fromRGB(37, 99, 235))
	setDungeonActionButtonState(pvpUi.CreatePrivateButton, canCreatePrivate, Color3.fromRGB(168, 85, 247))
	setDungeonActionButtonState(pvpUi.JoinButton, canJoinPrivate, Color3.fromRGB(37, 99, 235))
	setDungeonActionButtonState(pvpUi.StartButton, canStartPrivate or canLeaveCurrent or #((pvpState and pvpState.AvailableLoadout) or {}) > 0, Color3.fromRGB(22, 163, 74))
	setDungeonActionButtonState(pvpUi.AttackButton, canAct, Color3.fromRGB(37, 99, 235))

	local currentActorUnit = nil
	for _, unitData in ipairs((currentBattle and currentBattle.MyTeam) or {}) do
		if unitData.UnitId == (currentBattle and currentBattle.CurrentActorId or nil) then
			currentActorUnit = unitData
			break
		end
	end
	local skillReady = canAct and currentActorUnit and currentActorUnit.SkillName ~= "" and (currentActorUnit.SkillCooldownRemaining or 0) <= 0
	pvpUi.SkillButton.Text = currentActorUnit and currentActorUnit.SkillName ~= "" and currentActorUnit.SkillName or "SKILL"
	setDungeonActionButtonState(pvpUi.SkillButton, skillReady, Color3.fromRGB(168, 85, 247))
end

local function prepareModel(model)
	sanitizeModel(model)
	model.Parent = rollUi.WorldModel
	model:PivotTo(CFrame.new())

	local _, size = model:GetBoundingBox()
	local maxSize = math.max(size.X, size.Y, size.Z)
	local heightOffset = math.max(size.Y * 0.15, 0.5)
	local distance = math.max(maxSize * 2.2, 8)

	rollUi.ViewportCamera.CFrame = CFrame.lookAt(
		Vector3.new(0, heightOffset, distance),
		Vector3.new(0, heightOffset, 0)
	)

	displayedModel = model
end

local function showModel(modelName, displayName)
	clearViewport()
	local model = cloneDisplayModel(modelName, displayName)
	prepareModel(model)
end

local function setQuote(text, visible)
	rollUi.QuoteLabel.Text = text or ""
	TweenService:Create(
		rollUi.QuoteLabel,
		TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextTransparency = visible and 0 or 1 }
	):Play()
end

local function updateUiScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local viewportSize = camera.ViewportSize
	local compact = isCompactViewport(viewportSize)
	local scale
	if compact then
		scale = math.min(viewportSize.X / 460, viewportSize.Y / 1040, 1)
		scale = math.max(scale, 0.72)
	else
		scale = math.min(viewportSize.X / 1280, viewportSize.Y / 860, 1)
		scale = math.max(scale, 0.68)
	end
	rootScale.Scale = scale
	inventoryUi.Scale.Scale = compact and 1 or scale
	applyResponsiveLayout(viewportSize)
	updateHeaderTabCanvas()
end

local bgmSound = create("Sound", {
	Name = "AnimeSkinBgm",
	Parent = SoundService,
	Volume = bgmConfig.DefaultVolume or 0.35,
	Looped = false,
})

local function getBgmTrackById(trackId)
	for index, track in ipairs(bgmConfig.Tracks) do
		if track.Id == trackId then
			return track, index
		end
	end
	return nil, nil
end

local function playBgmTrack(identifier)
	if not bgmConfig.Enabled or #bgmConfig.Tracks == 0 then
		return
	end

	local track
	local trackIndex

	if type(identifier) == "string" then
		track, trackIndex = getBgmTrackById(identifier)
	else
		trackIndex = ((identifier or 1) - 1) % #bgmConfig.Tracks + 1
		track = bgmConfig.Tracks[trackIndex]
	end

	if not track then
		return
	end

	if currentBgmTrackId == track.Id and bgmSound.IsPlaying then
		return
	end

	currentBgmTrackIndex = trackIndex
	currentBgmTrackId = track.Id
	bgmSound:Stop()
	bgmSound.SoundId = track.SoundId
	bgmSound.Volume = 0
	bgmSound:Play()

	TweenService:Create(
		bgmSound,
		TweenInfo.new(bgmConfig.FadeTime or 1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Volume = bgmConfig.DefaultVolume or 0.35 }
	):Play()
end

bgmSound.Ended:Connect(function()
	if selfState and selfState.EventState and selfState.EventState.Status == "Active" then
		local eventTrackId = bgmConfig.EventTrackByEventId and bgmConfig.EventTrackByEventId[selfState.EventState.ActiveEventId]
		if eventTrackId then
			playBgmTrack(eventTrackId)
			return
		end
	end

	playBgmTrack(currentBgmTrackIndex + 1)
end)

local function flashResult(isRare)
	rollUi.FlashFrame.BackgroundColor3 = isRare and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(96, 165, 250)
	rollUi.FlashFrame.BackgroundTransparency = 0.92

	local fadeIn = TweenService:Create(
		rollUi.FlashFrame,
		TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 0.58 }
	)

	local fadeOut = TweenService:Create(
		rollUi.FlashFrame,
		TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	)

	fadeIn:Play()
	local connection
	connection = fadeIn.Completed:Connect(function()
		connection:Disconnect()
		fadeOut:Play()
	end)
end

local function setRollingState(rolling)
	isRolling = rolling
	rollUi.RollButton.Active = not rolling
	rollUi.RollButton.Text = rolling and "ROLLING..." or "ROLL"
	rollUi.RollButton.BackgroundColor3 = rolling and Color3.fromRGB(67, 56, 202) or Color3.fromRGB(79, 70, 229)
	rollUi.AutoRollButton.Active = not rolling and selfState and selfState.Profile and selfState.Profile.HasAutoRoll == true
	local showReel = currentTab == "Roll" and rolling
	local previewOnly = showReel and not uiVisible
	rollUi.RollPreviewFrame.Visible = previewOnly
	if previewOnly then
		rollUi.ReelTitleLabel.Parent = rollUi.RollPreviewFrame
		rollUi.ReelHintLabel.Parent = rollUi.RollPreviewFrame
		rollUi.ReelClipFrame.Parent = rollUi.RollPreviewFrame
	else
		rollUi.ReelTitleLabel.Parent = rollPanel
		rollUi.ReelHintLabel.Parent = rollPanel
		rollUi.ReelClipFrame.Parent = rollPanel
	end
	rollUi.ReelTitleLabel.Visible = showReel
	rollUi.ReelHintLabel.Visible = showReel
	rollUi.ReelClipFrame.Visible = showReel
	if not rolling then
		clearReelContainer()
	end
	if updateStateDrivenViews and selfState and selfState.Profile then
		updateStateDrivenViews()
	end
end

local function createReelCard(character, lightweightPreview)
	local rarityColor = getRarityColor(character.Rarity)

	local card = create("Frame", {
		Name = character.ModelName or character.DisplayName,
		Size = UDim2.fromOffset(reelConfig.CardWidth, reelConfig.CardHeight),
		BackgroundColor3 = Color3.fromRGB(15, 23, 42),
		BorderSizePixel = 0,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 16),
		Parent = card,
	})

	create("UIStroke", {
		Color = rarityColor,
		Thickness = 1.2,
		Transparency = 0.15,
		Parent = card,
	})

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = rarityColor,
		BorderSizePixel = 0,
		Parent = card,
	})

	if lightweightPreview then
		local previewFrame = create("Frame", {
			Position = UDim2.fromOffset(10, 12),
			Size = UDim2.new(1, -20, 0, 68),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Parent = card,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = previewFrame,
		})

		create("UIStroke", {
			Color = rarityColor,
			Thickness = 1,
			Transparency = 0.2,
			Parent = previewFrame,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = character.Rarity or "Common",
			TextColor3 = rarityColor,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = previewFrame,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.62, 0),
			Size = UDim2.new(1, -16, 0, 24),
			Font = Enum.Font.GothamBlack,
			Text = string.upper(string.sub(character.ModelName or character.DisplayName or "ROLL", 1, 10)),
			TextColor3 = Color3.fromRGB(226, 232, 240),
			TextSize = 16,
			TextScaled = false,
			TextTransparency = 0.08,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = previewFrame,
		})
	else
		local cardViewport = create("ViewportFrame", {
			Position = UDim2.fromOffset(10, 12),
			Size = UDim2.new(1, -20, 0, 68),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -0.7, -1),
			Parent = card,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = cardViewport,
		})

		create("UIStroke", {
			Color = rarityColor,
			Thickness = 1,
			Transparency = 0.2,
			Parent = cardViewport,
		})

		createViewportPreview(cardViewport, character.ModelName, character.DisplayName, 28)
	end

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 84),
		Size = UDim2.new(1, -24, 0, 24),
		Font = Enum.Font.GothamBold,
		Text = character.DisplayName,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 104),
		Size = UDim2.new(1, -24, 0, 18),
		Font = Enum.Font.GothamMedium,
		Text = character.IsRollable == false and "Special" or ("%.2f%%"):format(character.ChancePercent or 0),
		TextColor3 = rarityColor,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 120),
		Size = UDim2.new(1, -24, 0, 16),
		Font = Enum.Font.Gotham,
		Text = character.Rarity or "Common",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	return card
end

local function highlightClosestCard()
	local clipCenterX = rollUi.ReelClipFrame.AbsolutePosition.X + rollUi.ReelClipFrame.AbsoluteSize.X / 2
	local closestDistance = math.huge
	local closestCard

	for _, record in ipairs(reelCards) do
		local frame = record.Frame
		local cardCenterX = frame.AbsolutePosition.X + frame.AbsoluteSize.X / 2
		local distance = math.abs(cardCenterX - clipCenterX)
		if distance < closestDistance then
			closestDistance = distance
			closestCard = frame
		end
	end

	activeCardFrame = closestCard

	for _, record in ipairs(reelCards) do
		local stroke = record.Frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			if record.Frame == closestCard then
				stroke.Color = Color3.fromRGB(250, 204, 21)
				stroke.Thickness = 2.2
				stroke.Transparency = 0
				record.Frame.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
			else
				stroke.Color = getRarityColor(record.Character.Rarity)
				stroke.Thickness = 1.2
				stroke.Transparency = 0.15
				record.Frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
			end
		end
	end
end

rollFns.BuildReelSequence = function(result)
	local rollableCharacters = {}
	for _, character in ipairs(config.GetCharacters()) do
		if result.RollMode == "Sukuna" then
			if character.ModelName == "Sukuna" then
				rollableCharacters[#rollableCharacters + 1] = character
			end
		elseif result.RollMode == "Lelouch" then
			if character.ModelName == "IchigoWhite"
				or character.ModelName == "Nobara"
				or character.ModelName == "Sukuna"
				or character.ModelName == "UraharaKisuke"
				or character.ModelName == "Lelouch" then
				rollableCharacters[#rollableCharacters + 1] = character
			end
		elseif character.IsRollable ~= false then
			rollableCharacters[#rollableCharacters + 1] = character
		end
	end

	local activeEventId = result.SourceEventId
	if result.EventState and result.EventState.ActiveEventId then
		activeEventId = result.EventState.ActiveEventId
	end

	if result.RollMode ~= "Sukuna" and result.RollMode ~= "Lelouch" and activeEventId == "ShinigamiEvent" then
		local eventCharacters = require(waitForChildOrError(ReplicatedStorage, "ShinigamiEventCharacters"))
		for _, eventCharacter in ipairs(eventCharacters) do
			rollableCharacters[#rollableCharacters + 1] = eventCharacter
		end
	end

	local totalWeight = 0
	for _, character in ipairs(rollableCharacters) do
		totalWeight += character.Chance
	end

	local sequence = {}
	for index = 1, reelConfig.CardCount do
		local chosen = rollableCharacters[randomSource:NextInteger(1, #rollableCharacters)]
		sequence[index] = {
			DisplayName = uiText.GetCharacterDisplayName(chosen.ModelName, chosen.DisplayName),
			ModelName = chosen.ModelName,
			Rarity = chosen.Rarity,
			ChancePercent = totalWeight > 0 and (chosen.Chance / totalWeight) * 100 or 0,
			IsRollable = chosen.IsRollable,
		}
	end

	sequence[reelConfig.StopIndex] = {
		DisplayName = uiText.GetCharacterDisplayName(result.ModelName, result.DisplayName),
		ModelName = result.ModelName,
		Rarity = result.Rarity,
		ChancePercent = result.ChancePercent,
		IsRollable = true,
	}

	return sequence
end

local function renderReel(sequence)
	for _, child in ipairs(rollUi.ReelContainer:GetChildren()) do
		child:Destroy()
	end

	reelCards = {}
	activeCardFrame = nil

	local totalWidth = (#sequence * reelConfig.CardWidth) + ((#sequence - 1) * reelConfig.CardGap)
	rollUi.ReelContainer.Size = UDim2.fromOffset(totalWidth, reelConfig.CardHeight)
	rollUi.ReelContainer.Position = UDim2.fromOffset(0, 9)
	local lightweightPreview = autoRollEnabled

	for index, character in ipairs(sequence) do
		local card = createReelCard(character, lightweightPreview)
		card.Position = UDim2.fromOffset((index - 1) * (reelConfig.CardWidth + reelConfig.CardGap), 0)
		card.Parent = rollUi.ReelContainer

		reelCards[#reelCards + 1] = {
			Frame = card,
			Character = character,
		}
	end

	task.wait()
	highlightClosestCard()
end

clearReelContainer = function()
	for _, child in ipairs(rollUi.ReelContainer:GetChildren()) do
		child:Destroy()
	end
	reelCards = {}
	activeCardFrame = nil
	rollUi.ReelContainer.Position = UDim2.fromOffset(0, 9)
	rollUi.ReelContainer.Size = UDim2.fromOffset(0, reelConfig.CardHeight)
end

rollFns.SetCurrentTab = function(tabName)
	currentTab = tabName
	updatesPanel.Visible = tabName == "Updates"
	rollPanel.Visible = tabName == "Roll"
	dungeonUi.Panel.Visible = tabName == "Dungeon"
	raidUi.Panel.Visible = tabName == "Raid"
	pvpPanel.Visible = tabName == "PVP"
	profilePanel.Visible = tabName == "Profile"
	tradePanel.Visible = tabName == "Trade"
	shopPanel.Visible = tabName == "Shop"
	craftPanel.Visible = tabName == "Craft"
	seasonPassPanel.Visible = tabName == "Pass"
	inventoryUi.IndexPanel.Visible = tabName == "Index"
	if tabName == "Index" then
		rollFlowModule.SetInventoryOpen(false)
	end
	local showReel = tabName == "Roll" and isRolling
	local previewOnly = showReel and not uiVisible
	rollUi.RollPreviewFrame.Visible = previewOnly
	if previewOnly then
		rollUi.ReelTitleLabel.Parent = rollUi.RollPreviewFrame
		rollUi.ReelHintLabel.Parent = rollUi.RollPreviewFrame
		rollUi.ReelClipFrame.Parent = rollUi.RollPreviewFrame
	else
		rollUi.ReelTitleLabel.Parent = rollPanel
		rollUi.ReelHintLabel.Parent = rollPanel
		rollUi.ReelClipFrame.Parent = rollPanel
	end
	rollUi.ReelTitleLabel.Visible = showReel
	rollUi.ReelHintLabel.Visible = showReel
	rollUi.ReelClipFrame.Visible = showReel

	for name, button in pairs(tabButtons) do
		button.BackgroundColor3 = name == tabName and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(30, 41, 59)
	end

	if tabName == "Profile" then
		profileUi.RebuildOnlinePlayers()
		if not profileUi.HasLeaderboardState or not profileUi.HasLeaderboardState() then
			profileUi.RefreshLeaderboards(false)
		end
	elseif tabName == "Index" then
		inventoryUi.UpdateIndexView()
	end
end

rollFns.UpdateMenuToggleText = function()
	if not rollUi.MenuToggleButton then
		return
	end
	rollUi.MenuToggleButton.Text = uiVisible
		and uiText.Text("\u{9589}\u{3058}\u{308B}", "CLOSE")
		or uiText.Text("\u{30E1}\u{30CB}\u{30E5}\u{30FC}", "MENU")
end

rollFns.SetUiVisible = function(visible)
	uiVisible = visible
	rootFrame.Visible = visible
	if not visible then
		rollFlowModule.SetInventoryOpen(false)
		rollFns.HideWorldDialog()
	end
	local showReel = currentTab == "Roll" and isRolling
	local previewOnly = showReel and not visible
	rollUi.RollPreviewFrame.Visible = previewOnly
	if previewOnly then
		rollUi.ReelTitleLabel.Parent = rollUi.RollPreviewFrame
		rollUi.ReelHintLabel.Parent = rollUi.RollPreviewFrame
		rollUi.ReelClipFrame.Parent = rollUi.RollPreviewFrame
	else
		rollUi.ReelTitleLabel.Parent = rollPanel
		rollUi.ReelHintLabel.Parent = rollPanel
		rollUi.ReelClipFrame.Parent = rollPanel
	end
	rollFns.UpdateMenuToggleText()
	applyResponsiveLayout(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720))
end

showSystemMessage = function(title, body, color)
	currentSystemMessageToken += 1
	local token = currentSystemMessageToken

	systemMessageUi.Title.Text = title or "Notice"
	systemMessageUi.Body.Text = body or ""
	systemMessageUi.Stroke.Color = color or Color3.fromRGB(103, 232, 249)

	TweenService:Create(
		systemMessageUi.Frame,
		TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = UDim2.fromScale(0.5, 0.02) }
	):Play()

	task.delay(4, function()
		if currentSystemMessageToken ~= token then
			return
		end

		TweenService:Create(
			systemMessageUi.Frame,
			TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = UDim2.fromScale(0.5, -0.2) }
		):Play()
	end)
end

profileUi.ClientModule = setupProfileClientModule({
	profileUi = profileUi,
	uiText = uiText,
	inventoryUi = inventoryUi,
	config = config,
	create = create,
	Players = Players,
	localPlayer = localPlayer,
	getUserThumbnail = getUserThumbnail,
	getRarityColor = getRarityColor,
	clearStandaloneViewport = clearStandaloneViewport,
	createCharacterCloseupPreview = createCharacterCloseupPreview,
	equipRemote = equipRemote,
	equipTitleRemote = equipTitleRemote,
	profileRemote = profileRemote,
	leaderboardRemote = leaderboardRemote,
	showSystemMessage = function(...)
		return showSystemMessage(...)
	end,
	rollUi = rollUi,
	getSelfState = function()
		return selfState
	end,
	onStateUpdated = function(newState)
		selfState = newState
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
	end,
	refreshStateViews = function()
		updateStateDrivenViews()
	end,
	localizeViewedProfile = function(profile)
		return uiText.LocalizeViewedProfile(profile)
	end,
})

updateProfileView = profileUi.ClientModule.UpdateProfileView
updateViewedProfileText = profileUi.ClientModule.UpdateViewedProfileText
profileUi.HasLeaderboardState = profileUi.ClientModule.HasLeaderboardState

rollFlowModule = setupRollFlowModule({
	TweenService = TweenService,
	RunService = RunService,
	SoundService = SoundService,
	config = config,
	rootScale = rootScale,
	rollUi = rollUi,
	inventoryUi = inventoryUi,
	inventoryButton = inventoryButton,
	workspaceRef = workspace,
	create = create,
	clearStandaloneViewport = clearStandaloneViewport,
	createCharacterCloseupPreview = createCharacterCloseupPreview,
	CARD_WIDTH = reelConfig.CardWidth,
	CARD_GAP = reelConfig.CardGap,
	STOP_INDEX = reelConfig.StopIndex,
	buildReelSequence = rollFns.BuildReelSequence,
	renderReel = renderReel,
	highlightClosestCard = highlightClosestCard,
	getInventoryTargetPosition = getInventoryTargetPosition,
	isCompactViewport = isCompactViewport,
	getSelfState = function()
		return selfState
	end,
	setInventoryOpenState = function(open)
		inventoryOpen = open
	end,
	uiText = uiText,
})

rollFns.PlayRareCinematic = function(cinematicData)
	if type(cinematicData) ~= "table" or not rollUi.Cinematic or not rollUi.Cinematic.Overlay then
		return
	end

	if rollFlowModule and type(rollFlowModule.PlayRareCinematic) == "function" and tostring(cinematicData.CinematicId or cinematicData.ModelName or "") ~= "Lelouch" then
		rollFlowModule.PlayRareCinematic(cinematicData)
		return
	end

	local cinematicUi = rollUi.Cinematic
	local overlay = cinematicUi.Overlay
	local viewport = cinematicUi.Viewport
	local nameLabel = cinematicUi.NameLabel
	local subtitleLabel = cinematicUi.SubtitleLabel
	local token = (tonumber(cinematicUi.ActiveToken) or 0) + 1
	cinematicUi.ActiveToken = token

	local function cleanup()
		if cinematicUi.ActiveToken ~= token then
			return
		end
		overlay.Visible = false
		overlay.BackgroundTransparency = 1
		cinematicUi.Wash.BackgroundTransparency = 1
		cinematicUi.CenterRing.Visible = false
		cinematicUi.HourHand.Visible = false
		cinematicUi.MinuteHand.Visible = false
		cinematicUi.ClockLabel.Visible = false
		cinematicUi.CrackContainer.Visible = false
		cinematicUi.CrackImage.Visible = false
		cinematicUi.CrackImage.ImageTransparency = 1
		cinematicUi.Mask.Visible = false
		cinematicUi.MaskImage.Visible = false
		cinematicUi.MaskImage.Image = ""
		cinematicUi.MorphClip.Visible = false
		cinematicUi.MorphClip.Size = UDim2.fromOffset(340, 0)
		cinematicUi.MorphViewport.Visible = false
		viewport.Visible = false
		nameLabel.Visible = false
		subtitleLabel.Visible = false
		cinematicUi.BoomImage.Visible = false
		cinematicUi.BoomImage.ImageTransparency = 1
		cinematicUi.BoomImage.Size = UDim2.fromOffset(420, 180)
		clearStandaloneViewport(viewport)
		clearStandaloneViewport(cinematicUi.MorphViewport)
		for _, child in ipairs(cinematicUi.CrackContainer:GetChildren()) do
			child:Destroy()
		end
		for _, bird in ipairs(cinematicUi.Birds or {}) do
			bird.Visible = false
			bird.BackgroundTransparency = 0
		end
	end

	local function reveal(subtitleText, subtitleColor)
		if cinematicUi.ActiveToken ~= token then
			return
		end
		clearStandaloneViewport(viewport)
		createCharacterCloseupPreview(
			viewport,
			cinematicData.ModelName or cinematicData.CinematicId or "",
			cinematicData.DisplayName or cinematicData.ModelName or cinematicData.CinematicId or "Rare"
		)
		viewport.Visible = true
		nameLabel.Text = cinematicData.DisplayName or cinematicData.ModelName or cinematicData.CinematicId or "Rare"
		nameLabel.Visible = true
		subtitleLabel.Text = subtitleText or uiText.Text("\u{8D85}\u{30EC}\u{30A2}\u{6F14}\u{51FA}", "Rare Reveal")
		subtitleLabel.TextColor3 = subtitleColor or Color3.fromRGB(191, 219, 254)
		subtitleLabel.Visible = true
	end

	cleanup()
	overlay.Visible = true

	task.spawn(function()
		local cinematicId = tostring(cinematicData.CinematicId or cinematicData.ModelName or "")
		if cinematicId == "DIO" then
			overlay.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
			overlay.BackgroundTransparency = 0.16
			cinematicUi.Wash.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
			cinematicUi.Wash.BackgroundTransparency = 0.62
			cinematicUi.CenterRing.Visible = true
			cinematicUi.HourHand.Visible = true
			cinematicUi.MinuteHand.Visible = true
			cinematicUi.ClockLabel.Visible = true
			local startTime = os.clock()
			while os.clock() - startTime < 1.25 and cinematicUi.ActiveToken == token do
				local elapsed = os.clock() - startTime
				cinematicUi.HourHand.Rotation = elapsed * 220
				cinematicUi.MinuteHand.Rotation = elapsed * 520
				cinematicUi.ClockLabel.Text = (math.floor(elapsed * 8) % 2 == 0) and "TICK... TOCK..." or "TIME LOCK"
				RunService.RenderStepped:Wait()
			end
			cinematicUi.CrackContainer.Visible = true
			local crackImageId = config.RareCinematicImageIds and config.RareCinematicImageIds.DioCrack or ""
			if type(crackImageId) == "string" and crackImageId ~= "" then
				cinematicUi.CrackImage.Image = crackImageId
				cinematicUi.CrackImage.Visible = true
				cinematicUi.CrackImage.ImageTransparency = 1
				TweenService:Create(cinematicUi.CrackImage, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					ImageTransparency = 0,
				}):Play()
			else
				for crackIndex = 1, 8 do
					local line = create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(4, 420),
						Rotation = (360 / 8) * crackIndex,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 0.1,
						BorderSizePixel = 0,
						ZIndex = 185,
						Parent = cinematicUi.CrackContainer,
					})
					line.Size = UDim2.fromOffset(4, 0)
					TweenService:Create(line, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.fromOffset(4, 420),
					}):Play()
				end
			end
			task.wait(0.18)
			local dioBoomSoundId = config.RareCinematicSoundIds and config.RareCinematicSoundIds.DioBoom or ""
			if type(dioBoomSoundId) == "string" and dioBoomSoundId ~= "" then
				local boomSound = create("Sound", {
					SoundId = dioBoomSoundId,
					Volume = 1,
					Parent = SoundService,
				})
				boomSound:Play()
				boomSound.Ended:Connect(function()
					boomSound:Destroy()
				end)
			end
			local boomImageId = config.RareCinematicImageIds and config.RareCinematicImageIds.DioBoom or ""
			if type(boomImageId) == "string" and boomImageId ~= "" then
				cinematicUi.BoomImage.Image = boomImageId
				cinematicUi.BoomImage.Size = UDim2.fromOffset(420, 180)
				cinematicUi.BoomImage.Visible = true
				cinematicUi.BoomImage.ImageTransparency = 1
				TweenService:Create(cinematicUi.BoomImage, TweenInfo.new(0.08, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					ImageTransparency = 0,
					Size = UDim2.fromOffset(540, 240),
				}):Play()
			end
			reveal(uiText.Text("\u{6642}\u{304C}\u{6B62}\u{307E}\u{3063}\u{305F}", "Time Stopped"), Color3.fromRGB(250, 204, 21))
		elseif cinematicId == "Gin" then
			overlay.BackgroundColor3 = Color3.fromRGB(6, 10, 18)
			overlay.BackgroundTransparency = 0.22
			cinematicUi.CrackContainer.Visible = true
			local slash = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.48),
				Size = UDim2.fromOffset(0, 14),
				Rotation = -18,
				BackgroundColor3 = Color3.fromRGB(226, 232, 240),
				BorderSizePixel = 0,
				ZIndex = 186,
				Parent = cinematicUi.CrackContainer,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 999),
				Parent = slash,
			})
			TweenService:Create(slash, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(860, 14),
			}):Play()
			task.wait(0.3)
			reveal(uiText.Text("\u{5203}\u{304C}\u{5C4A}\u{3044}\u{305F}", "Blade Reached You"), Color3.fromRGB(226, 232, 240))
		elseif cinematicId == "IchigoWhite" then
			overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			overlay.BackgroundTransparency = 0.12
			cinematicUi.Mask.Visible = true
			local whiteMaskImageId = config.RareCinematicImageIds and config.RareCinematicImageIds.WhiteMask or ""
			local hasWhiteMaskImage = type(whiteMaskImageId) == "string" and whiteMaskImageId ~= ""
			cinematicUi.MaskImage.Visible = hasWhiteMaskImage
			cinematicUi.MaskImage.Image = hasWhiteMaskImage and whiteMaskImageId or ""
			cinematicUi.MaskLeftEye.Visible = not hasWhiteMaskImage
			cinematicUi.MaskRightEye.Visible = not hasWhiteMaskImage
			local startSize = 120
			local targetSize = math.max(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280, workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 720) * 1.8
			local startTime = os.clock()
			while os.clock() - startTime < 0.85 and cinematicUi.ActiveToken == token do
				local progress = math.clamp((os.clock() - startTime) / 0.85, 0, 1)
				local currentSize = startSize + ((targetSize - startSize) * progress)
				cinematicUi.Mask.Size = UDim2.fromOffset(currentSize, currentSize)
				cinematicUi.Mask.Rotation = progress * 20
				RunService.RenderStepped:Wait()
			end
			cinematicUi.Mask.Visible = false
			reveal(uiText.Text("\u{4EEE}\u{9762}\u{306E}\u{5965}", "Behind the Mask"), Color3.fromRGB(248, 250, 252))
		elseif cinematicId == "Lelouch" then
			overlay.BackgroundColor3 = Color3.fromRGB(18, 0, 0)
			overlay.BackgroundTransparency = 0.16
			local morphCandidates = { "Luffy", "Isagi", "Gin", "Gojo", "IchigoWhite", "DIO" }
			local morphViewport = cinematicUi.MorphViewport
			local morphClip = cinematicUi.MorphClip
			for birdIndex, bird in ipairs(cinematicUi.Birds or {}) do
				bird.Visible = true
				bird.Position = UDim2.fromScale(-0.2 - (birdIndex * 0.08), 0.32 + (birdIndex * 0.1))
			end
			clearStandaloneViewport(morphViewport)
			createCharacterCloseupPreview(morphViewport, "Lelouch", "Lelouch")
			morphViewport.Visible = true
			morphClip.Visible = true
			morphClip.Size = UDim2.fromOffset(340, 0)
			local startTime = os.clock()
			local activeBaseModel = nil
			while os.clock() - startTime < 1.1 and cinematicUi.ActiveToken == token do
				local elapsed = os.clock() - startTime
				local progress = math.clamp(elapsed / 1.1, 0, 1)
				for birdIndex, bird in ipairs(cinematicUi.Birds or {}) do
					local xPosition = ((elapsed * 0.9) + (birdIndex * 0.12)) % 1.4
					bird.Position = UDim2.fromScale(-0.2 + xPosition, 0.28 + (birdIndex * 0.13))
					bird.Rotation = 45 + math.sin(elapsed * 6 + birdIndex) * 25
					bird.BackgroundTransparency = 0.12 + (birdIndex * 0.05)
				end
				cinematicUi.Wash.BackgroundColor3 = Color3.fromRGB(120 + math.floor(progress * 90), 12, 12)
				cinematicUi.Wash.BackgroundTransparency = math.max(0.42, 0.9 - (progress * 0.45))
				local morphStep = math.floor(elapsed * (7 + (progress * 12)))
				local candidateIndex = math.max(1, (morphStep % #morphCandidates) + 1)
				local baseModel = morphCandidates[candidateIndex]
				if progress >= 0.82 and (morphStep % 4) ~= 0 then
					baseModel = "Lelouch"
				end
				if activeBaseModel ~= baseModel then
					activeBaseModel = baseModel
					clearStandaloneViewport(viewport)
					createCharacterCloseupPreview(viewport, baseModel, baseModel)
				end
				morphClip.Size = UDim2.fromOffset(340, math.floor(340 * progress))
				viewport.Visible = true
				nameLabel.Text = uiText.Text("\u{66F8}\u{304D}\u{63DB}\u{3048}\u{4E2D}...", "Rewriting...")
				nameLabel.Visible = true
				subtitleLabel.Text = uiText.Text("\u{738B}\u{547D}\u{306E}\u{773C}\u{304C}\u{904B}\u{547D}\u{3092}\u{4FB5}\u{98DF}\u{3057}\u{3001}\u{66F8}\u{304D}\u{63DB}\u{3048}\u{308B}", "The royal eye consumes fate and rewrites it")
				subtitleLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
				subtitleLabel.Visible = true
				RunService.RenderStepped:Wait()
			end
			morphClip.Visible = false
			morphViewport.Visible = false
			reveal(uiText.Text("\u{738B}\u{547D}\u{767A}\u{52D5}", "Royal Command"), Color3.fromRGB(248, 113, 113))
		else
			overlay.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
			overlay.BackgroundTransparency = 0.14
			reveal(uiText.Text("\u{8D85}\u{30EC}\u{30A2}\u{6F14}\u{51FA}", "Rare Reveal"), Color3.fromRGB(191, 219, 254))
		end

		task.wait(1.0)
		cleanup()
	end)
end

craftUi.UpdateView = function()
	local craftState = selfState and selfState.CraftState or nil
	local recipeCount = craftState and craftState.Recipes and #craftState.Recipes or 0
	craftUi.SelectedRecipeIndex = math.clamp(tonumber(craftUi.SelectedRecipeIndex) or 1, 1, math.max(recipeCount, 1))
	local recipe = craftState and craftState.Recipes and craftState.Recipes[craftUi.SelectedRecipeIndex] or nil
	craftUi.PageLabel.Text = ("%d/%d"):format(math.min(craftUi.SelectedRecipeIndex, math.max(recipeCount, 1)), math.max(recipeCount, 1))
	local canSwitchRecipe = recipeCount > 1
	craftUi.PrevRecipeButton.Active = canSwitchRecipe
	craftUi.PrevRecipeButton.AutoButtonColor = canSwitchRecipe
	craftUi.PrevRecipeButton.BackgroundColor3 = canSwitchRecipe and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(51, 65, 85)
	craftUi.NextRecipeButton.Active = canSwitchRecipe
	craftUi.NextRecipeButton.AutoButtonColor = canSwitchRecipe
	craftUi.NextRecipeButton.BackgroundColor3 = canSwitchRecipe and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(51, 65, 85)
	if not recipe then
		craftUi.ResultName.Text = uiText.Text("\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{60C5}\u{5831}\u{306A}\u{3057}", "No craft recipe")
		craftUi.ResultDescription.Text = ""
		craftUi.RequirementsLabel.Text = ""
		craftUi.QuestLabel.Text = ""
		craftUi.StatusLabel.Text = ""
		clearStandaloneViewport(craftUi.ResultViewport)
		return
	end

	craftUi.ResultName.Text = recipe.ResultModelName and recipe.ResultModelName ~= ""
		and tostring(recipe.ResultDisplayName or recipe.DisplayName)
		or ("%s  x%d"):format(recipe.ResultItemDisplayName or recipe.ResultDisplayName or recipe.DisplayName, recipe.ResultItemCount or 0)
	craftUi.ResultDescription.Text = recipe.Description or ""
	if recipe.PreviewModelName and recipe.PreviewModelName ~= "" then
		createCharacterCloseupPreview(craftUi.ResultViewport, recipe.PreviewModelName, recipe.ResultDisplayName or recipe.ResultItemDisplayName or recipe.DisplayName)
	else
		clearStandaloneViewport(craftUi.ResultViewport)
	end

	local requirementLines = {
		uiText.Text("\u{30EC}\u{30B7}\u{30D4}", "Recipe"),
	}
	for _, requirement in ipairs(recipe.RequiredCharacters or {}) do
		requirementLines[#requirementLines + 1] = ("- %s  %d / %d"):format(
			requirement.DisplayName,
			requirement.OwnedCount or 0,
			requirement.RequiredCount or 0
		)
	end
	for _, requirement in ipairs(recipe.RequiredItems or {}) do
		requirementLines[#requirementLines + 1] = ("- %s  %d / %d"):format(
			requirement.DisplayName,
			requirement.OwnedCount or 0,
			requirement.RequiredCount or 0
		)
	end
	requirementLines[#requirementLines + 1] = ""
	if recipe.ResultItemId and recipe.ResultItemId ~= "" then
		requirementLines[#requirementLines + 1] = uiText.Text("\u{6240}\u{6301}: %d", "Owned: %d"):format(recipe.ResultItemCount or 0)
	end
	craftUi.RequirementsLabel.Text = table.concat(requirementLines, "\n")

	local questLines = {
		recipe.Quest and recipe.Quest.DisplayName or uiText.Text("\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{4E0D}\u{8981}", "No quest required"),
	}
	for _, objective in ipairs(recipe.Quest and recipe.Quest.Objectives or {}) do
		local mark = objective.IsComplete and "[OK]" or "[ ]"
		questLines[#questLines + 1] = ("%s %s  %d / %d"):format(
			mark,
			objective.DisplayName,
			objective.Progress or 0,
			objective.Target or 0
		)
	end
	questLines[#questLines + 1] = ""
	questLines[#questLines + 1] = uiText.Text("\u{5831}\u{916C}: %s", "Reward: %s"):format(recipe.Quest and recipe.Quest.RewardDisplayName or recipe.ResultDisplayName or recipe.DisplayName)
	craftUi.QuestLabel.Text = table.concat(questLines, "\n")

	if recipe.Quest and recipe.Quest.RewardOwned then
		craftUi.StatusLabel.Text = uiText.Text("\u{85CD}\u{67D3}\u{306F}\u{3059}\u{3067}\u{306B}\u{7372}\u{5F97}\u{6E08}\u{307F}\u{3067}\u{3059}\u{3002}", "Aizen is already unlocked.")
		craftUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
	else
		craftUi.StatusLabel.Text = recipe.Quest and recipe.Quest.HasCatalyst
			and uiText.Text("\u{5D29}\u{7389}\u{306E}\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{304C}\u{9032}\u{884C}\u{4E2D}\u{3067}\u{3059}\u{3002}", "The Hogyoku quest is now in progress.")
			or (recipe.ResultModelName and recipe.ResultModelName ~= ""
				and uiText.Text("\u{7D20}\u{6750}\u{3092}\u{63C3}\u{3048}\u{3066}\u{7279}\u{5225}\u{306A}\u{30AD}\u{30E3}\u{30E9}\u{3092}\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{3057}\u{3088}\u{3046}\u{3002}", "Gather the materials and craft the special character.")
				or uiText.Text("\u{7D20}\u{6750}\u{3092}\u{63C3}\u{3048}\u{3066}\u{5D29}\u{7389}\u{3092}\u{4F5C}\u{308D}\u{3046}\u{3002}", "Gather the materials to craft the Hogyoku."))
		craftUi.StatusLabel.TextColor3 = Color3.fromRGB(103, 232, 249)
	end

	local canCraft = recipe.CanCraft == true
	craftUi.CraftButton.Active = canCraft
	craftUi.CraftButton.AutoButtonColor = canCraft
	craftUi.CraftButton.BackgroundColor3 = canCraft and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(51, 65, 85)
	craftUi.CraftButton.Text = recipe.ResultModelName and recipe.ResultModelName ~= ""
		and uiText.Text("\u{30AD}\u{30E3}\u{30E9}\u{3092}\u{30AF}\u{30E9}\u{30D5}\u{30C8}", "CRAFT CHARACTER")
		or uiText.Text("\u{5D29}\u{7389}\u{3092}\u{30AF}\u{30E9}\u{30D5}\u{30C8}", "CRAFT CATALYST")

	local canClaim = recipe.Quest and recipe.Quest.CanClaim == true
	craftUi.ClaimButton.Active = canClaim
	craftUi.ClaimButton.AutoButtonColor = canClaim
	craftUi.ClaimButton.BackgroundColor3 = canClaim and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(51, 65, 85)
	craftUi.ClaimButton.Text = recipe.Quest and uiText.Text("\u{5831}\u{916C}\u{3092}\u{53D7}\u{53D6}", "CLAIM REWARD") or uiText.Text("\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{306A}\u{3057}", "NO QUEST")
end

seasonPassUi.UpdateView = function()
	local seasonState = selfState and selfState.SeasonPassState or nil
	local beginnerState = selfState and selfState.BeginnerMissionState or nil
	for _, frame in ipairs(seasonPassUi.RewardFrames) do
		frame:Destroy()
	end
	seasonPassUi.RewardFrames = {}
	for _, frame in ipairs(seasonPassUi.BeginnerMissionFrames) do
		frame:Destroy()
	end
	seasonPassUi.BeginnerMissionFrames = {}

	local isBeginnerMode = seasonPassUi.Mode == "Beginner"
	seasonPassUi.ProgressFrame.Visible = not isBeginnerMode
	seasonPassUi.ClaimAllButton.Visible = not isBeginnerMode
	seasonPassUi.DailyLabel.Visible = not isBeginnerMode
	seasonPassUi.DailyMissionsLabel.Visible = not isBeginnerMode
	seasonPassUi.RewardLabel.Visible = not isBeginnerMode
	seasonPassUi.Scroll.Visible = not isBeginnerMode
	seasonPassUi.BeginnerSummaryLabel.Visible = isBeginnerMode
	seasonPassUi.BeginnerScroll.Visible = isBeginnerMode
	seasonPassUi.BeginnerCompletionFrame.Visible = isBeginnerMode
	seasonPassUi.ModeSeasonButton.BackgroundColor3 = isBeginnerMode and Color3.fromRGB(51, 65, 85) or Color3.fromRGB(59, 130, 246)
	seasonPassUi.ModeBeginnerButton.BackgroundColor3 = isBeginnerMode and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(51, 65, 85)

	if isBeginnerMode then
		seasonPassUi.Title.Text = uiText.Pick(beginnerState, "DisplayName", "BEGINNER MISSIONS")
		seasonPassUi.InfoLabel.Text = uiText.Text(
			"\u{57FA}\u{672C}\u{3092}\u{904A}\u{3073}\u{306A}\u{304C}\u{3089}\u{5831}\u{916C}\u{3068}\u{65B0}\u{30AD}\u{30E3}\u{30E9}\u{3092}\u{7372}\u{5F97}\u{3057}\u{3088}\u{3046}\u{3002}",
			"Learn the core modes and earn starter rewards along the way."
		)
		if not beginnerState then
			seasonPassUi.BeginnerSummaryLabel.Text = uiText.Text("\u{521D}\u{5FC3}\u{8005}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}...", "Loading beginner missions...")
			seasonPassUi.BeginnerCompletionLabel.Text = ""
			seasonPassUi.BeginnerScroll.CanvasSize = UDim2.fromOffset(0, 0)
			seasonPassUi.BeginnerClaimButton.Active = false
			seasonPassUi.BeginnerClaimButton.AutoButtonColor = false
			seasonPassUi.BeginnerClaimButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
			seasonPassUi.BeginnerClaimButton.Text = uiText.Text("\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}", "LOADING")
			return
		end

		seasonPassUi.BeginnerSummaryLabel.Text = uiText.Text(
			"\u{9032}\u{884C}: %d / %d \u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}",
			"Progress: %d / %d missions"
		):format(beginnerState.CompletedCount or 0, beginnerState.TotalCount or 0)

		local yOffset = 0
		for _, mission in ipairs(beginnerState.Missions or {}) do
			local card = create("Frame", {
				Position = UDim2.fromOffset(0, yOffset),
				Size = UDim2.new(1, 0, 0, 118),
				BackgroundColor3 = Color3.fromRGB(12, 21, 39),
				BorderSizePixel = 0,
				Parent = seasonPassUi.BeginnerScroll,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 14),
				Parent = card,
			})
			create("UIStroke", {
				Color = mission.IsClaimed and Color3.fromRGB(74, 222, 128)
					or (mission.IsComplete and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(71, 85, 105)),
				Thickness = 1,
				Transparency = 0.18,
				Parent = card,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 10),
				Size = UDim2.new(1, -148, 0, 22),
				Font = Enum.Font.GothamBlack,
				Text = mission.DisplayName or mission.Id or "-",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = card,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 38),
				Size = UDim2.new(1, -148, 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = ("%d / %d"):format(mission.Progress or 0, mission.Target or 0),
				TextColor3 = Color3.fromRGB(125, 211, 252),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = card,
			})

			local rewardNames = {}
			for _, reward in ipairs(mission.Rewards or {}) do
				local rewardName = reward.DisplayName or reward.ItemId or reward.ModelName or reward.Currency or "Reward"
				local amount = reward.Type == "Currency" and (reward.Amount or 0) or (reward.Type == "Item" and (reward.Amount or 1) or 1)
				rewardNames[#rewardNames + 1] = reward.Type == "Character" and rewardName or ("%s x%d"):format(rewardName, amount)
			end

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 62),
				Size = UDim2.new(1, -148, 0, 42),
				Font = Enum.Font.Gotham,
				Text = table.concat(rewardNames, "\n"),
				TextColor3 = Color3.fromRGB(226, 232, 240),
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Parent = card,
			})

			local claimButton = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(112, 34),
				AutoButtonColor = mission.IsComplete and not mission.IsClaimed,
				Active = mission.IsComplete and not mission.IsClaimed,
				BackgroundColor3 = mission.IsClaimed and Color3.fromRGB(22, 163, 74)
					or (mission.IsComplete and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(51, 65, 85)),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = mission.IsClaimed and uiText.Text("\u{53D7}\u{53D6}\u{6E08}", "CLAIMED")
					or (mission.IsComplete and uiText.Text("\u{53D7}\u{53D6}", "CLAIM") or uiText.Text("\u{9032}\u{884C}\u{4E2D}", "IN PROGRESS")),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 12,
				Parent = card,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = claimButton,
			})

			if mission.IsComplete and not mission.IsClaimed then
				claimButton.MouseButton1Click:Connect(function()
					invokeSeasonPassAction("ClaimBeginnerMission", {
						MissionId = mission.Id,
					})
				end)
			end

			seasonPassUi.BeginnerMissionFrames[#seasonPassUi.BeginnerMissionFrames + 1] = card
			yOffset += 128
		end

		seasonPassUi.BeginnerScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
		local completionRewards = {}
		for _, reward in ipairs(beginnerState.CompletionRewards or {}) do
			local rewardName = reward.DisplayName or reward.ItemId or reward.ModelName or reward.Currency or "Reward"
			local amount = reward.Type == "Currency" and (reward.Amount or 0) or (reward.Type == "Item" and (reward.Amount or 1) or 1)
			completionRewards[#completionRewards + 1] = reward.Type == "Character" and rewardName or ("%s x%d"):format(rewardName, amount)
		end
		seasonPassUi.BeginnerCompletionLabel.Text = uiText.Text(
			"\u{5168}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}\u{9054}\u{6210}\u{5831}\u{916C}\n%s",
			"Full clear reward\n%s"
		):format(table.concat(completionRewards, ", "))
		seasonPassUi.BeginnerClaimButton.Active = beginnerState.CanClaimCompletionReward == true
		seasonPassUi.BeginnerClaimButton.AutoButtonColor = beginnerState.CanClaimCompletionReward == true
		seasonPassUi.BeginnerClaimButton.BackgroundColor3 = beginnerState.CompletionRewardClaimed and Color3.fromRGB(22, 163, 74)
			or (beginnerState.CanClaimCompletionReward and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(51, 65, 85))
		seasonPassUi.BeginnerClaimButton.Text = beginnerState.CompletionRewardClaimed
			and uiText.Text("\u{53D7}\u{53D6}\u{6E08}", "CLAIMED")
			or (beginnerState.CanClaimCompletionReward and uiText.Text("\u{5168}\u{9054}\u{6210}\u{5831}\u{916C}", "FINAL CLAIM") or uiText.Text("\u{5168}\u{9054}\u{6210}\u{307E}\u{3067}\u{5F85}\u{6A5F}", "CLEAR ALL MISSIONS"))
		return
	end

	if not seasonState then
		seasonPassUi.LevelLabel.Text = "Lv.-"
		seasonPassUi.ExpLabel.Text = "0 / 0 XP"
		seasonPassUi.ProgressBarFill.Size = UDim2.fromScale(0, 1)
		seasonPassUi.DailyMissionsLabel.Text = uiText.Text("\u{30B7}\u{30FC}\u{30BA}\u{30F3}\u{30D1}\u{30B9}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}...", "Loading season pass...")
		seasonPassUi.Scroll.CanvasSize = UDim2.fromOffset(0, 0)
		return
	end

	seasonPassUi.Title.Text = uiText.Pick(seasonState, "DisplayName", "SEASON PASS")
	seasonPassUi.InfoLabel.Text = uiText.Text(
		"\u{30C7}\u{30A4}\u{30EA}\u{30FC}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}\u{3068}\u{5404}\u{30B3}\u{30F3}\u{30C6}\u{30F3}\u{30C4}\u{3067}XP\u{3092}\u{7A3C}\u{3044}\u{3067}\u{5831}\u{916C}\u{3092}\u{7372}\u{5F97}\u{3002}",
		"Earn XP from daily missions, rolls, dungeons, and raids to unlock rewards."
	)
	seasonPassUi.ClaimAllButton.Text = uiText.Text("\u{4E00}\u{62EC}\u{53D7}\u{53D6}", "CLAIM ALL")
	seasonPassUi.DailyLabel.Text = uiText.Text("\u{30C7}\u{30A4}\u{30EA}\u{30FC}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}", "DAILY MISSIONS")
	seasonPassUi.RewardLabel.Text = uiText.Text("\u{5831}\u{916C}\u{4E00}\u{89A7}", "REWARDS")

	local currentLevel = seasonState.CurrentLevel or 1
	local maxLevel = seasonState.MaxLevel or 10
	local currentExp = seasonState.Exp or 0
	local levelStartExp = seasonState.CurrentLevelStartExp or 0
	local nextLevelExp = seasonState.NextLevelExp or levelStartExp
	local expIntoLevel = math.max(currentExp - levelStartExp, 0)
	local expNeeded = math.max(nextLevelExp - levelStartExp, 1)
	local progressRatio = currentLevel >= maxLevel and 1 or math.clamp(expIntoLevel / expNeeded, 0, 1)
	seasonPassUi.LevelLabel.Text = ("Lv.%d / %d"):format(currentLevel, maxLevel)
	seasonPassUi.ExpLabel.Text = currentLevel >= maxLevel
		and uiText.Text("MAX", "MAX")
		or ("%d / %d XP"):format(expIntoLevel, expNeeded)
	seasonPassUi.ProgressBarFill.Size = UDim2.fromScale(progressRatio, 1)

	local missionLines = {}
	for _, mission in ipairs(seasonState.DailyMissions or {}) do
		local marker = mission.Claimed and "[OK]" or "[ ]"
		missionLines[#missionLines + 1] = ("%s %s  %d / %d  |  XP +%d"):format(
			marker,
			mission.DisplayName or mission.Id or "-",
			mission.Progress or 0,
			mission.Target or 0,
			mission.ExpReward or 0
		)
	end
	if #missionLines == 0 then
		missionLines[1] = uiText.Text("\u{4ECA}\u{65E5}\u{306E}\u{30DF}\u{30C3}\u{30B7}\u{30E7}\u{30F3}\u{306F}\u{307E}\u{3060}\u{3042}\u{308A}\u{307E}\u{305B}\u{3093}\u{3002}", "No daily missions right now.")
	end
	seasonPassUi.DailyMissionsLabel.Text = table.concat(missionLines, "\n")

	local xOffset = 0
	local claimableCount = 0
	for _, rewardEntry in ipairs(seasonState.Rewards or {}) do
		if rewardEntry.CanClaim then
			claimableCount += 1
		end

		local reward = rewardEntry.Reward or {}
		local rewardName = reward.DisplayName or reward.ItemId or reward.ModelName or reward.Currency or "Reward"
		local rewardAmount = reward.Type == "Currency" and (reward.Amount or 0) or (reward.Type == "Item" and (reward.Amount or 1) or 1)
		local rewardIcon = reward.Type == "Item"
			and ((titleConfig.GetItemDefinition(reward.ItemId) or {}).IconImage or "")
			or (reward.Type == "Currency" and uiText.GetCurrencyIcon(reward.Currency) or "")

		local row = create("Frame", {
			Size = UDim2.fromOffset(156, 198),
			Position = UDim2.fromOffset(xOffset, 0),
			BackgroundColor3 = Color3.fromRGB(17, 24, 39),
			BorderSizePixel = 0,
			Parent = seasonPassUi.Scroll,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 14),
			Parent = row,
		})
		create("UIStroke", {
			Color = rewardEntry.Claimed and Color3.fromRGB(74, 222, 128) or (rewardEntry.CanClaim and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(71, 85, 105)),
			Thickness = 1,
			Transparency = 0.22,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 10),
			Size = UDim2.new(1, -24, 0, 22),
			Font = Enum.Font.GothamBlack,
			Text = uiText.Text("Lv.%d \u{5831}\u{916C}", "Lv.%d Reward"):format(rewardEntry.Level or 0),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = row,
		})

		local iconFrame = create("Frame", {
			Position = UDim2.new(0.5, -42, 0, 40),
			Size = UDim2.fromOffset(84, 84),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Parent = row,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 14),
			Parent = iconFrame,
		})
		create("UIStroke", {
			Color = rewardEntry.Claimed and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(99, 102, 241),
			Thickness = 1,
			Transparency = 0.15,
			Parent = iconFrame,
		})

		if reward.Type == "Character" and reward.ModelName and reward.ModelName ~= "" then
			local iconViewport = create("ViewportFrame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Ambient = Color3.fromRGB(200, 200, 200),
				LightColor = Color3.fromRGB(255, 255, 255),
				LightDirection = Vector3.new(-1, -0.7, -1),
				Parent = iconFrame,
			})
			createCharacterCloseupPreview(iconViewport, reward.ModelName, rewardName)
		elseif rewardIcon ~= "" then
			create("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = rewardIcon,
				ScaleType = Enum.ScaleType.Fit,
				Parent = iconFrame,
			})
		else
			create("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Font = Enum.Font.GothamBlack,
				Text = reward.Type == "Currency" and (reward.Currency or "C") or (reward.Type == "Item" and "ITEM" or "?"),
				TextColor3 = Color3.fromRGB(103, 232, 249),
				TextScaled = true,
				Parent = iconFrame,
			})
		end

		local amountChip = create("TextLabel", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -6, 1, -4),
			Size = UDim2.fromOffset(44, 22),
			BackgroundColor3 = Color3.fromRGB(15, 23, 42),
			BorderSizePixel = 0,
			Font = Enum.Font.GothamBlack,
			Text = ("x%d"):format(rewardAmount),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			Parent = iconFrame,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = amountChip,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 132),
			Size = UDim2.new(1, -20, 0, 26),
			Font = Enum.Font.GothamBold,
			Text = rewardName,
			TextColor3 = Color3.fromRGB(103, 232, 249),
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 156),
			Size = UDim2.new(1, -20, 0, 16),
			Font = Enum.Font.Gotham,
			Text = rewardEntry.Claimed and uiText.Text("\u{53D7}\u{53D6}\u{6E08}\u{307F}", "Already claimed")
				or (rewardEntry.CanClaim and uiText.Text("\u{53D7}\u{3051}\u{53D6}\u{308A}\u{53EF}\u{80FD}", "Ready to claim") or uiText.Text("\u{307E}\u{3060}\u{672A}\u{89E3}\u{653E}", "Locked")),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = row,
		})

		local claimButton = create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.fromOffset(108, 30),
			AutoButtonColor = rewardEntry.CanClaim == true,
			Active = rewardEntry.CanClaim == true,
			BackgroundColor3 = rewardEntry.Claimed and Color3.fromRGB(22, 163, 74) or (rewardEntry.CanClaim and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(51, 65, 85)),
			BorderSizePixel = 0,
			Font = Enum.Font.GothamBold,
			Text = rewardEntry.Claimed and uiText.Text("\u{53D7}\u{53D6}\u{6E08}", "CLAIMED")
				or (rewardEntry.CanClaim and uiText.Text("\u{53D7}\u{53D6}", "CLAIM") or uiText.Text("\u{672A}\u{89E3}\u{653E}", "LOCKED")),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			Parent = row,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = claimButton,
		})

		if rewardEntry.CanClaim then
			claimButton.MouseButton1Click:Connect(function()
				invokeSeasonPassAction("ClaimLevel", {
					Level = rewardEntry.Level,
				})
			end)
		end

		seasonPassUi.RewardFrames[#seasonPassUi.RewardFrames + 1] = row
		xOffset += 168
	end

	seasonPassUi.Scroll.CanvasSize = UDim2.fromOffset(math.max(xOffset, 0), 0)
	seasonPassUi.ClaimAllButton.Active = claimableCount > 0
	seasonPassUi.ClaimAllButton.AutoButtonColor = claimableCount > 0
	seasonPassUi.ClaimAllButton.BackgroundColor3 = claimableCount > 0 and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
end

inventoryUi.RebuildList = function()
	for _, frame in ipairs(inventoryEntryFrames) do
		frame:Destroy()
	end
	inventoryEntryFrames = {}

	if not selfState or not selfState.Inventory then
		inventoryUi.SummaryLabel.Text = uiText.Translate("Inventory unavailable")
		inventoryUi.Scroll.CanvasSize = UDim2.fromOffset(0, 0)
		return
	end

	local inventory = selfState.Inventory
	local profile = selfState.Profile or {}
	inventoryUi.CharactersTabButton.BackgroundColor3 = inventoryViewMode == "Characters" and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(30, 41, 59)
	inventoryUi.ItemsTabButton.BackgroundColor3 = inventoryViewMode == "Items" and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(30, 41, 59)
	inventoryUi.GiftsTabButton.BackgroundColor3 = inventoryViewMode == "Gifts" and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(30, 41, 59)
	inventoryUi.ActiveEffectLabel.Text = inventoryUi.FormatLuckEffectText(inventory.Items and inventory.Items.ActiveEffect or profile.ActiveEffects)

	local yOffset = 0
	if inventoryViewMode == "Characters" then
		inventoryUi.SummaryLabel.Text = uiText.Text("%d / %d \u{53CE}\u{96C6}\u{6E08}\u{307F}", "%d / %d collected"):format(
			inventory.Summary.UniqueOwned,
			inventory.Summary.TotalCharacters
		)
		inventoryUi.ItemLabel.Text = uiText.Text("\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}: 30m x%d | 1h x%d", "Potions: 30m x%d | 1h x%d"):format(
			profile.Items and profile.Items.LuckPotion30m or 0,
			profile.Items and profile.Items.LuckPotion1h or 0
		)

		for _, entry in ipairs(inventory.Entries) do
			local rarityColor = getRarityColor(entry.Rarity)

			local row = create("Frame", {
				Size = UDim2.new(1, -8, 0, 106),
				Position = UDim2.fromOffset(0, yOffset),
				BackgroundColor3 = entry.Owned and Color3.fromRGB(17, 24, 39) or Color3.fromRGB(10, 14, 22),
				BorderSizePixel = 0,
				Parent = inventoryUi.Scroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 14),
				Parent = row,
			})

			create("UIStroke", {
				Color = entry.Owned and rarityColor or Color3.fromRGB(51, 65, 85),
				Thickness = 1.1,
				Transparency = entry.Owned and 0.15 or 0.45,
				Parent = row,
			})

			create("Frame", {
				Size = UDim2.fromOffset(6, 62),
				Position = UDim2.fromOffset(10, 12),
				BackgroundColor3 = rarityColor,
				BorderSizePixel = 0,
				Parent = row,
			})

			local cardViewport = create("ViewportFrame", {
				Position = UDim2.fromOffset(24, 10),
				Size = UDim2.fromOffset(62, 62),
				BackgroundColor3 = Color3.fromRGB(8, 13, 26),
				BorderSizePixel = 0,
				Ambient = Color3.fromRGB(200, 200, 200),
				LightColor = Color3.fromRGB(255, 255, 255),
				LightDirection = Vector3.new(-1, -0.7, -1),
				Parent = row,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 10),
				Parent = cardViewport,
			})

			create("UIStroke", {
				Color = entry.Owned and rarityColor or Color3.fromRGB(51, 65, 85),
				Thickness = 1,
				Transparency = 0.2,
				Parent = cardViewport,
			})

			if entry.Owned then
				createCharacterCloseupPreview(cardViewport, entry.ModelName, entry.DisplayName)
			else
				createSilhouetteViewportPreview(cardViewport, entry.ModelName, entry.DisplayName, 28)
				create("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, -10, 0, 20),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBlack,
					Text = "???",
					TextColor3 = Color3.fromRGB(226, 232, 240),
					TextSize = 18,
					TextXAlignment = Enum.TextXAlignment.Center,
					Parent = cardViewport,
				})
			end

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(98, 10),
				Size = UDim2.new(1, -180, 0, 24),
				Font = Enum.Font.GothamBold,
				Text = entry.DisplayName,
				TextColor3 = entry.Owned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(100, 116, 139),
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			local sourceText = entry.SourceEventName and entry.SourceEventName
				or (entry.IsRollable
					and uiText.Text("\u{51FA}\u{73FE}\u{7387} %.2f%%", "Chance %.2f%%"):format(entry.ChancePercent)
					or uiText.Text("%s \u{7279}\u{6B8A}\u{5165}\u{624B}", "%s Special"):format(entry.Rarity))
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(98, 34),
				Size = UDim2.new(1, -190, 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = sourceText,
				TextColor3 = rarityColor,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(98, 52),
				Size = UDim2.new(1, -190, 0, 16),
				Font = Enum.Font.Gotham,
				Text = ("%s  |  ATK %d  HP %d  SPD %d"):format(entry.Rarity, entry.ATK or 0, entry.HP or 0, entry.SPD or 0),
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(98, 70),
				Size = UDim2.new(1, -190, 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = entry.SkillName ~= "" and (uiText.Text("\u{6280}: ", "Skill: ") .. entry.SkillName) or uiText.Text("\u{6280}: \u{306A}\u{3057}", "Skill: None"),
				TextColor3 = entry.SkillName ~= "" and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(100, 116, 139),
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(92, 28),
				Font = Enum.Font.GothamBlack,
				Text = entry.Owned and ("x" .. entry.Count) or uiText.Translate("LOCKED"),
				TextColor3 = entry.Owned and Color3.fromRGB(226, 232, 240) or Color3.fromRGB(100, 116, 139),
				TextSize = 15,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = row,
			})

			inventoryEntryFrames[#inventoryEntryFrames + 1] = row
			yOffset += 116
		end
	elseif inventoryViewMode == "Items" then
		inventoryUi.SummaryLabel.Text = uiText.Translate("Item inventory")
		inventoryUi.ItemLabel.Text = uiText.Translate("Use potions here")

		for _, itemEntry in ipairs(inventory.Items and inventory.Items.Entries or {}) do
			local hasIcon = itemEntry.IconImage and itemEntry.IconImage ~= ""
			local textOffsetX = hasIcon and 78 or 14
			local row = create("Frame", {
				Size = UDim2.new(1, -8, 0, 88),
				Position = UDim2.fromOffset(0, yOffset),
				BackgroundColor3 = Color3.fromRGB(17, 24, 39),
				BorderSizePixel = 0,
				Parent = inventoryUi.Scroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 14),
				Parent = row,
			})

			create("UIStroke", {
				Color = Color3.fromRGB(103, 232, 249),
				Thickness = 1,
				Transparency = 0.2,
				Parent = row,
			})

			if hasIcon then
				local iconFrame = create("ImageLabel", {
					Position = UDim2.fromOffset(14, 12),
					Size = UDim2.fromOffset(48, 48),
					BackgroundColor3 = Color3.fromRGB(8, 13, 26),
					BorderSizePixel = 0,
					Image = itemEntry.IconImage,
					ScaleType = Enum.ScaleType.Fit,
					Parent = row,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 10),
					Parent = iconFrame,
				})
			end

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(textOffsetX, 10),
				Size = UDim2.new(1, -(textOffsetX + 112), 0, 20),
				Font = Enum.Font.GothamBold,
				Text = itemEntry.DisplayName,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(textOffsetX, 34),
				Size = UDim2.new(1, -(textOffsetX + 112), 0, 16),
				Font = Enum.Font.Gotham,
				Text = itemEntry.IsUsable == false
					and (itemEntry.Description or "")
					or (((itemEntry.DurationSeconds or 0) > 0)
					and uiText.Text("\u{30E9}\u{30C3}\u{30AF} +%d%%  |  %d\u{5206}", "Luck +%d%%  |  %d min"):format(itemEntry.LuckPercent or 0, math.floor((itemEntry.DurationSeconds or 0) / 60))
					or (itemEntry.Description or "")),
				TextColor3 = Color3.fromRGB(103, 232, 249),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(textOffsetX, 54),
				Size = UDim2.new(1, -(textOffsetX + 112), 0, 16),
				Font = Enum.Font.GothamMedium,
				Text = uiText.Text("\u{6240}\u{6301} x%d", "Owned x%d"):format(itemEntry.Count or 0),
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			local useButton = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(92, 34),
				AutoButtonColor = itemEntry.Count > 0 and itemEntry.IsUsable ~= false,
				Active = itemEntry.Count > 0 and itemEntry.IsUsable ~= false,
				BackgroundColor3 = (itemEntry.Count > 0 and itemEntry.IsUsable ~= false) and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = itemEntry.IsUsable == false
					and uiText.Text("\u{30AD}\u{30FC}\u{30A2}\u{30A4}\u{30C6}\u{30E0}", "KEY ITEM")
					or (itemEntry.Count > 0 and uiText.Translate("USE") or uiText.Translate("EMPTY")),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				Parent = row,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = useButton,
			})

			if itemEntry.Count > 0 and itemEntry.IsUsable ~= false then
				useButton.MouseButton1Click:Connect(function()
					local success, response = pcall(function()
						return useItemRemote:InvokeServer(itemEntry.ItemId)
					end)

					if success and response and response.Success and response.State then
						setSelfState(response.State)
						eventStateUpdatedAt = os.clock()
						updateStateDrivenViews()
						if response.QuickRollResults and #response.QuickRollResults > 0 then
							rollFns.ShowQuickRollResults(response.QuickRollResults, itemEntry.DisplayName)
						end
						rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{3092}\u{4F7F}\u{7528}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Item used.")
						rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
					else
						rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{4F7F}\u{7528}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Item use failed.")
						rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
					end
				end)
			end

			inventoryEntryFrames[#inventoryEntryFrames + 1] = row
			yOffset += 98
		end
	else
		local giftCount = inventory.Gifts and inventory.Gifts.Count or 0
		inventoryUi.SummaryLabel.Text = uiText.Text("\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8} %d\u{4EF6}", "Gifts %d"):format(giftCount)
		inventoryUi.ItemLabel.Text = uiText.Text("\u{53D7}\u{3051}\u{53D6}\u{308B}\u{3068}\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{3084}\u{6C38}\u{7D9A}\u{7279}\u{5178}\u{304C}\u{5C4A}\u{304D}\u{307E}\u{3059}\u{3002}", "Claim gifts to receive items and permanent perks.")
		inventoryUi.ActiveEffectLabel.Text = giftCount > 0
			and uiText.Text("\u{30AA}\u{30D5}\u{30E9}\u{30A4}\u{30F3}\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}\u{3078}\u{306E}\u{30AE}\u{30D5}\u{30C8}\u{3082}\u{3053}\u{3053}\u{306B}\u{5C4A}\u{304D}\u{307E}\u{3059}\u{3002}", "Offline gifts are delivered here too.")
			or ""

		if giftCount > 0 then
			local claimAllButton = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -6, 0, 0),
				Size = UDim2.fromOffset(104, 30),
				AutoButtonColor = true,
				BackgroundColor3 = Color3.fromRGB(59, 130, 246),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = uiText.Text("\u{4E00}\u{62EC}\u{53D7}\u{53D6}", "CLAIM ALL"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 12,
				Parent = inventoryUi.Scroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 10),
				Parent = claimAllButton,
			})

			claimAllButton.MouseButton1Click:Connect(function()
				local success, response = pcall(function()
					return giftRemote:InvokeServer("ClaimAllGifts")
				end)
				if success and response and response.Success and response.State then
					selfState = response.State
					eventStateUpdatedAt = os.clock()
					updateStateDrivenViews()
					rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{3092}\u{53D7}\u{3051}\u{53D6}\u{308A}\u{307E}\u{3057}\u{305F}\u{3002}", "Gifts claimed.")
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
				else
					rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{53D7}\u{53D6}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Gift claim failed.")
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
				end
			end)

			inventoryEntryFrames[#inventoryEntryFrames + 1] = claimAllButton
			yOffset += 40
		end

		for _, giftEntry in ipairs(inventory.Gifts and inventory.Gifts.Entries or {}) do
			local rewardText = #giftEntry.RewardNames > 0 and table.concat(giftEntry.RewardNames, ", ") or giftEntry.ItemDisplayName
			local row = create("Frame", {
				Size = UDim2.new(1, -8, 0, 96),
				Position = UDim2.fromOffset(0, yOffset),
				BackgroundColor3 = Color3.fromRGB(17, 24, 39),
				BorderSizePixel = 0,
				Parent = inventoryUi.Scroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 14),
				Parent = row,
			})

			create("UIStroke", {
				Color = Color3.fromRGB(168, 85, 247),
				Thickness = 1,
				Transparency = 0.18,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 10),
				Size = UDim2.new(1, -126, 0, 22),
				Font = Enum.Font.GothamBold,
				Text = giftEntry.ItemDisplayName or uiText.Text("\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}", "Gift"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 34),
				Size = UDim2.new(1, -126, 0, 16),
				Font = Enum.Font.GothamMedium,
				Text = uiText.Text("\u{9001}\u{4FE1}\u{8005}: %s", "From: %s"):format(giftEntry.FromUserName or ("User " .. tostring(giftEntry.FromUserId or 0))),
				TextColor3 = Color3.fromRGB(103, 232, 249),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(14, 54),
				Size = UDim2.new(1, -126, 0, 28),
				Font = Enum.Font.Gotham,
				Text = rewardText,
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Parent = row,
			})

			local claimButton = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(92, 34),
				AutoButtonColor = true,
				BackgroundColor3 = Color3.fromRGB(168, 85, 247),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = uiText.Text("\u{53D7}\u{53D6}", "CLAIM"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				Parent = row,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = claimButton,
			})

			claimButton.MouseButton1Click:Connect(function()
				local success, response = pcall(function()
					return giftRemote:InvokeServer("ClaimGift", {
						GiftId = giftEntry.Id,
					})
				end)
				if success and response and response.Success and response.State then
					selfState = response.State
					eventStateUpdatedAt = os.clock()
					updateStateDrivenViews()
					rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{3092}\u{53D7}\u{3051}\u{53D6}\u{308A}\u{307E}\u{3057}\u{305F}\u{3002}", "Gift claimed.")
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
				else
					rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{30D7}\u{30EC}\u{30BC}\u{30F3}\u{30C8}\u{53D7}\u{53D6}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Gift claim failed.")
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
				end
			end)

			inventoryEntryFrames[#inventoryEntryFrames + 1] = row
			yOffset += 106
		end
	end

	inventoryUi.Scroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end



setupShopClientModule({
	shopUi = shopUi,
	shopFns = shopFns,
	uiText = uiText,
	shopConfig = shopConfig,
	titleConfig = titleConfig,
	localPlayer = localPlayer,
	MarketplaceService = MarketplaceService,
	purchaseRemote = purchaseRemote,
	giftRemote = giftRemote,
	rollUi = rollUi,
	create = create,
	createCharacterCloseupPreview = createCharacterCloseupPreview,
	getSelfState = function()
		return selfState
	end,
	getActiveShopTab = function()
		return activeShopTab
	end,
	onStateUpdated = function(newState)
		selfState = newState
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
	end,
})

rollUi.AdminClientModule = require(script.Parent:WaitForChild("AnimeAdminClientModule"))({
	create = create,
	screenGui = screenGui,
	uiText = uiText,
	adminRemote = adminRemote,
	localPlayer = localPlayer,
	getUserThumbnail = getUserThumbnail,
	createCharacterCloseupPreview = createCharacterCloseupPreview,
	clearStandaloneViewport = clearStandaloneViewport,
	getRarityColor = getRarityColor,
	showSystemMessage = function(...)
		return showSystemMessage(...)
	end,
	isAdmin = config.IsAdminUserId(localPlayer.UserId),
})

updatesFns.RebuildView = function()
	for _, frame in ipairs(updateEntryFrames) do
		frame:Destroy()
	end
	updateEntryFrames = {}

	local entries = updateLogConfig.GetEntries()
	if #entries == 0 then
		updatesUi.Scroll.CanvasSize = UDim2.fromOffset(0, 0)
		updatesUi.DetailVersionLabel.Text = "Ver.-"
		updatesUi.DetailDateLabel.Text = ""
		updatesUi.DetailTitleLabel.Text = "\u{66F4}\u{65B0}\u{60C5}\u{5831}\u{306F}\u{307E}\u{3060}\u{3042}\u{308A}\u{307E}\u{305B}\u{3093}"
		updatesUi.CharacterNameLabel.Text = "\u{6DFB}\u{4ED8}\u{30AD}\u{30E3}\u{30E9}: \u{306A}\u{3057}"
		updatesUi.CharacterViewport.CurrentCamera = nil
		for _, child in ipairs(updatesUi.CharacterViewport:GetChildren()) do
			if child:IsA("WorldModel") or child:IsA("Camera") then
				child:Destroy()
			end
		end
		updatesUi.CharacterViewportHintLabel.Visible = true
		updatesUi.DetailHighlightsLabel.Text = ""
		return
	end

	selectedUpdateIndex = math.clamp(selectedUpdateIndex, 1, #entries)

	local function showUpdateEntry(entry)
		updatesUi.DetailVersionLabel.Text = ("Ver.%s"):format(entry.Version or "-")
		updatesUi.DetailDateLabel.Text = entry.Date or ""
		updatesUi.DetailTitleLabel.Text = uiText.NormalizeLegacyCharacterNames(uiText.Pick(entry, "Title", entry.Title or ""))

		local highlights = uiText.PickArray(entry, "Highlights")
		local highlightText = ""
		for index, highlight in ipairs(highlights) do
			highlightText ..= ("・%s"):format(uiText.NormalizeLegacyCharacterNames(highlight))
			if index < #highlights then
				highlightText ..= "\n"
			end
		end
		updatesUi.DetailHighlightsLabel.Text = highlightText

		for _, child in ipairs(updatesUi.CharacterViewport:GetChildren()) do
			if child:IsA("WorldModel") or child:IsA("Camera") then
				child:Destroy()
			end
		end
		updatesUi.CharacterViewport.CurrentCamera = nil

		local attachedModelName = entry.AttachedCharacterModelName
		local attachedDisplayName = uiText.GetCharacterDisplayName(
			attachedModelName,
			uiText.Pick(entry, "AttachedCharacterDisplayName", attachedModelName or "")
		)
		if attachedModelName and attachedModelName ~= "" then
			updatesUi.CharacterNameLabel.Text = ("\u{6DFB}\u{4ED8}\u{30AD}\u{30E3}\u{30E9}: %s"):format(attachedDisplayName)
			updatesUi.CharacterViewportHintLabel.Visible = false
			createCharacterCloseupPreview(updatesUi.CharacterViewport, attachedModelName, attachedDisplayName)
		else
			updatesUi.CharacterNameLabel.Text = "\u{6DFB}\u{4ED8}\u{30AD}\u{30E3}\u{30E9}: \u{306A}\u{3057}"
			updatesUi.CharacterViewportHintLabel.Visible = true
		end
	end

	local yOffset = 14
	for index, entry in ipairs(entries) do
		local highlights = uiText.PickArray(entry, "Highlights")
		local isSelected = index == selectedUpdateIndex
		local card = create("TextButton", {
			Size = UDim2.new(1, -20, 0, 94),
			Position = UDim2.fromOffset(10, yOffset),
			AutoButtonColor = false,
			BackgroundColor3 = isSelected and Color3.fromRGB(30, 41, 59) or Color3.fromRGB(17, 24, 39),
			BorderSizePixel = 0,
			Text = "",
			Parent = updatesUi.Scroll,
		})

		create("UICorner", {
			CornerRadius = UDim.new(0, 16),
			Parent = card,
		})

		create("UIStroke", {
			Color = isSelected and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(99, 102, 241),
			Thickness = isSelected and 1.4 or 1.1,
			Transparency = 0.18,
			Parent = card,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 12),
			Size = UDim2.new(0, 88, 0, 20),
			Font = Enum.Font.GothamBlack,
			Text = ("Ver.%s"):format(entry.Version or "-"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -126, 0, 14),
			Size = UDim2.fromOffset(110, 16),
			Font = Enum.Font.GothamMedium,
			Text = entry.Date or "",
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = card,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 36),
			Size = UDim2.new(1, -32, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = uiText.NormalizeLegacyCharacterNames(uiText.Pick(entry, "Title", entry.Title or "")),
			TextColor3 = Color3.fromRGB(250, 204, 21),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = card,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 58),
			Size = UDim2.new(1, -32, 0, 20),
			Font = Enum.Font.Gotham,
			Text = uiText.NormalizeLegacyCharacterNames((highlights[1]) or "\u{30AF}\u{30EA}\u{30C3}\u{30AF}\u{3057}\u{3066}\u{8A73}\u{7D30}\u{3092}\u{898B}\u{308B}"),
			TextColor3 = Color3.fromRGB(226, 232, 240),
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = card,
		})

		card.MouseButton1Click:Connect(function()
			selectedUpdateIndex = index
			updatesFns.RebuildView()
		end)

		updateEntryFrames[#updateEntryFrames + 1] = card
		yOffset += card.Size.Y.Offset + 12
	end

	updatesUi.Scroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
	showUpdateEntry(entries[selectedUpdateIndex])
end

do
tradeUi.PendingCharacters = tradeUi.PendingCharacters or {}
tradeUi.PendingItems = tradeUi.PendingItems or {}

tradeUi.NormalizeOfferMaps = function(offer)
	local characterMap = {}
	local itemMap = {}
	local shards = 0
	local jjk = 0

	if type(offer) == "table" then
		for _, entry in ipairs(offer.Characters or {}) do
			if type(entry) == "table" and type(entry.ModelName) == "string" and entry.ModelName ~= "" then
				local amount = math.max(math.floor(tonumber(entry.Amount) or 0), 0)
				if amount > 0 then
					characterMap[entry.ModelName] = amount
				end
			end
		end
		for _, entry in ipairs(offer.Items or {}) do
			if type(entry) == "table" and type(entry.ItemId) == "string" and entry.ItemId ~= "" then
				local amount = math.max(math.floor(tonumber(entry.Amount) or 0), 0)
				if amount > 0 then
					itemMap[entry.ItemId] = amount
				end
			end
		end
		shards = math.max(math.floor(tonumber(offer.Shards) or 0), 0)
		jjk = math.max(math.floor(tonumber(offer.JJK) or 0), 0)
	end

	return characterMap, itemMap, shards, jjk
end

tradeUi.BuildOfferPayload = function()
	local characters = {}
	local items = {}

	for modelName, amount in pairs(tradeUi.PendingCharacters or {}) do
		local normalizedAmount = math.max(math.floor(tonumber(amount) or 0), 0)
		if normalizedAmount > 0 then
			characters[#characters + 1] = {
				ModelName = modelName,
				Amount = normalizedAmount,
			}
		end
	end

	for itemId, amount in pairs(tradeUi.PendingItems or {}) do
		local normalizedAmount = math.max(math.floor(tonumber(amount) or 0), 0)
		if normalizedAmount > 0 then
			items[#items + 1] = {
				ItemId = itemId,
				Amount = normalizedAmount,
			}
		end
	end

	table.sort(characters, function(left, right)
		return left.ModelName < right.ModelName
	end)
	table.sort(items, function(left, right)
		return left.ItemId < right.ItemId
	end)

	return {
		Characters = characters,
		Items = items,
		Shards = math.max(math.floor(tonumber(tradeUi.OfferShardsBox.Text) or 0), 0),
		JJK = math.max(math.floor(tonumber(tradeUi.OfferJJKBox.Text) or 0), 0),
	}
end

tradeUi.SerializeOfferPayload = function(offer)
	offer = offer or tradeUi.BuildOfferPayload()
	local parts = {
		("S:%d"):format(math.max(math.floor(tonumber(offer.Shards) or 0), 0)),
		("J:%d"):format(math.max(math.floor(tonumber(offer.JJK) or 0), 0)),
	}
	for _, entry in ipairs(offer.Characters or {}) do
		parts[#parts + 1] = ("C:%s:%d"):format(entry.ModelName, entry.Amount)
	end
	for _, entry in ipairs(offer.Items or {}) do
		parts[#parts + 1] = ("I:%s:%d"):format(entry.ItemId, entry.Amount)
	end
	table.sort(parts)
	return table.concat(parts, "|")
end

tradeUi.GetCharacterDisplayName = function(modelName)
	if selfState and selfState.Inventory then
		for _, entry in ipairs(selfState.Inventory.Entries or {}) do
			if entry.ModelName == modelName then
				return entry.DisplayName
			end
		end
	end
	return modelName
end

tradeUi.GetItemDisplayName = function(itemId)
	if selfState and selfState.Inventory and selfState.Inventory.Items then
		for _, entry in ipairs(selfState.Inventory.Items.Entries or {}) do
			if entry.ItemId == itemId then
				return entry.DisplayName
			end
		end
	end
	return itemId
end

tradeUi.GetPrimaryCharacterModelName = function(offer)
	for _, entry in ipairs((offer and offer.Characters) or {}) do
		if entry.ModelName and entry.ModelName ~= "" and (entry.Amount or 0) > 0 then
			return entry.ModelName
		end
	end
	return ""
end

tradeUi.GetOfferSummaryText = function(offer)
	offer = offer or tradeUi.BuildOfferPayload()
	local parts = {}
	for _, entry in ipairs(offer.Characters or {}) do
		parts[#parts + 1] = ("%s x%d"):format(tradeUi.GetCharacterDisplayName(entry.ModelName), entry.Amount or 0)
	end
	for _, entry in ipairs(offer.Items or {}) do
		parts[#parts + 1] = ("%s x%d"):format(tradeUi.GetItemDisplayName(entry.ItemId), entry.Amount or 0)
	end
	if (offer.Shards or 0) > 0 then
		parts[#parts + 1] = uiText.Text("\u{304B}\u{3051}\u{3089} x%d", "Shards x%d"):format(offer.Shards)
	end
	if (offer.JJK or 0) > 0 then
		parts[#parts + 1] = ("JJK x%d"):format(offer.JJK)
	end
	if #parts == 0 then
		return uiText.Text("\u{306A}\u{3057}", "None")
	end
	if #parts > 3 then
		return table.concat({ parts[1], parts[2], parts[3] }, ", ") .. (" +%d"):format(#parts - 3)
	end
	return table.concat(parts, ", ")
end

tradeUi.CycleSelectionCount = function(storeTable, key, maxCount)
	if type(storeTable) ~= "table" or type(key) ~= "string" or key == "" then
		return
	end
	local nextAmount = (storeTable[key] or 0) + 1
	if nextAmount > maxCount then
		storeTable[key] = nil
	else
		storeTable[key] = nextAmount
	end
end

tradeFns.RebuildTargetList = function()
	for _, frame in ipairs(tradePlayerEntryFrames) do
		frame:Destroy()
	end
	tradePlayerEntryFrames = {}

	local yOffset = 8
	local foundOtherPlayer = false
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer then
			foundOtherPlayer = true
			local isSelected = selectedTradeTargetUserId == player.UserId
			local row = create("TextButton", {
				Position = UDim2.fromOffset(8, yOffset),
				Size = UDim2.new(1, -16, 0, 52),
				AutoButtonColor = false,
				BackgroundColor3 = isSelected and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(17, 24, 39),
				BorderSizePixel = 0,
				Text = "",
				Parent = tradeUi.PlayersScroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 10),
				Parent = row,
			})

			create("UIStroke", {
				Color = isSelected and Color3.fromRGB(191, 219, 254) or Color3.fromRGB(99, 102, 241),
				Thickness = 1,
				Transparency = 0.22,
				Parent = row,
			})

			create("ImageLabel", {
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.fromOffset(36, 36),
				BackgroundTransparency = 1,
				Image = getUserThumbnail(player.UserId),
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(54, 8),
				Size = UDim2.new(1, -64, 0, 18),
				Font = Enum.Font.GothamBold,
				Text = player.Name,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(54, 26),
				Size = UDim2.new(1, -64, 0, 14),
				Font = Enum.Font.Gotham,
				Text = ("ID: %d"):format(player.UserId),
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			row.MouseButton1Click:Connect(function()
				selectedTradeTargetUserId = player.UserId
				tradeUi.TargetBox.Text = ("%s (%d)"):format(player.Name, player.UserId)
				tradeFns.RebuildTargetList()
			end)

			tradePlayerEntryFrames[#tradePlayerEntryFrames + 1] = row
			yOffset += 58
		end
	end

	if not foundOtherPlayer then
		local label = create("TextLabel", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 0, 24),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = uiText.Translate("No other players online."),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 13,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = tradeUi.PlayersScroll,
		})
		tradePlayerEntryFrames[#tradePlayerEntryFrames + 1] = label
	end

	tradeUi.PlayersScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 60))
end


tradeFns.PushOfferUpdate = function()
	if suppressTradeAutoSync then
		return
	end

	if not selfState or not selfState.TradeState or not selfState.TradeState.ActiveTrade then
		return
	end

	local offerSnapshot = tradeUi.BuildOfferPayload()
	local serializedOffer = tradeUi.SerializeOfferPayload(offerSnapshot)

	if lastSyncedTradeOffer and lastSyncedTradeOffer == serializedOffer then
		return
	end

	local success, response = pcall(function()
		return tradeRemote:InvokeServer("UpdateOffer", offerSnapshot)
	end)

	if success and response and response.Success then
		lastSyncedTradeOffer = serializedOffer
		tradeOfferDirty = false
		rollUi.StatusLabel.Text = uiText.Translate("Trade offer synced.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
	else
		rollUi.StatusLabel.Text = response and response.Message or uiText.Translate("Trade sync failed.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
	end
end

tradeFns.ScheduleOfferAutoSync = function()
	if suppressTradeAutoSync then
		return
	end

	tradeAutoSyncToken += 1
	local token = tradeAutoSyncToken
	task.delay(0.2, function()
		if token ~= tradeAutoSyncToken then
			return
		end
		tradeFns.PushOfferUpdate()
	end)
end


updateRollHeader = function()
	if not selfState or not selfState.Profile then
		shardChip.Text = uiText.Text("\u{304B}\u{3051}\u{3089}: 0", "Shards: 0")
		jjkChip.Text = "JJK: 0"
		rollUi.LelouchInfoLabel.Text = uiText.Text("\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{3092}\u{4F7F}\u{3046}\u{3068}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Use a Lelouch Potion to unlock this roll.")
		rollUi.LelouchInfoLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		rollUi.LelouchButton.Active = false
		rollUi.LelouchButton.AutoButtonColor = false
		rollUi.LelouchButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.SukunaInfoLabel.Text = uiText.Text("\u{300C}\u{4E21}\u{9762}\u{5BBF}\u{513A}\u{306E}\u{5668}\u{300D}\u{3092}\u{88C5}\u{5099}\u{3059}\u{308B}\u{3068}\u{5BBF}\u{513A}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{6E9C}\u{3081}\u{3089}\u{308C}\u{307E}\u{3059}\u{3002}", "Equip the Sukuna title to charge this roll.")
		rollUi.SukunaInfoLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		rollUi.SukunaButton.Active = false
		rollUi.SukunaButton.AutoButtonColor = false
		rollUi.SukunaButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		autoRollEnabled = false
		quickRollEnabled = false
		rollUi.AutoRollButton.Text = "AUTO ROLL: OFF"
		rollUi.AutoRollButton.Active = false
		rollUi.AutoRollButton.AutoButtonColor = false
		rollUi.AutoRollButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.AutoRollInfoLabel.Text = uiText.Text("\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{306F}\u{672A}\u{89E3}\u{653E}\u{3067}\u{3059}\u{3002}", "Auto Roll is locked.")
		rollUi.RollDockAutoButton.Active = false
		rollUi.RollDockAutoButton.AutoButtonColor = false
		rollUi.RollDockAutoButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.RollDockAutoButton.Text = uiText.Text("\u{30AA}\u{30FC}\u{30C8}: \u{30ED}\u{30C3}\u{30AF}", "AUTO: LOCKED")
		rollUi.RollDockQuickButton.Active = false
		rollUi.RollDockQuickButton.AutoButtonColor = false
		rollUi.RollDockQuickButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.RollDockQuickButton.Text = uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}: \u{30ED}\u{30C3}\u{30AF}", "QUICK: LOCKED")
		rollUi.RollDockRollButton.Text = "ROLL"
		rollUi.RollDockSubLabel.Text = ""
		return
	end

	shardChip.Text = uiText.Text("\u{304B}\u{3051}\u{3089}: %d", "Shards: %d"):format(selfState.Profile.Shards)
	jjkChip.Text = ("JJK: %d"):format(selfState.Profile.EventCurrencies.JJK or 0)

	local lelouchCharges = selfState.Profile.LelouchRollCharges or 0
	local lelouchReady = selfState.Profile.LelouchRollReady == true
	rollUi.LelouchButton.Active = lelouchReady and not isRolling
	rollUi.LelouchButton.AutoButtonColor = lelouchReady and not isRolling
	rollUi.LelouchButton.BackgroundColor3 = lelouchReady and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(51, 65, 85)
	rollUi.LelouchInfoLabel.TextColor3 = lelouchReady and Color3.fromRGB(196, 181, 253) or Color3.fromRGB(148, 163, 184)
	rollUi.LelouchInfoLabel.Text = lelouchReady
		and uiText.Text("\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30ED}\u{30FC}\u{30EB}\u{6E96}\u{5099}\u{5B8C}\u{4E86} x%d", "Lelouch Roll ready x%d"):format(lelouchCharges)
		or uiText.Text("\u{30EB}\u{30EB}\u{30FC}\u{30B7}\u{30E5}\u{30DD}\u{30FC}\u{30B7}\u{30E7}\u{30F3}\u{3092}\u{4F7F}\u{3046}\u{3068}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Use a Lelouch Potion to unlock this roll.")

	local hasSukunaTitle = false
	if selfState.Inventory and selfState.Inventory.Titles then
		for _, titleEntry in ipairs(selfState.Inventory.Titles) do
			if titleEntry.Id == "SukunaVessel" and titleEntry.Equipped then
				hasSukunaTitle = true
				break
			end
		end
	end

	if hasSukunaTitle then
		local ready = selfState.Profile.SukunaRollReady == true
		rollUi.SukunaButton.Active = ready and not isRolling
		rollUi.SukunaButton.AutoButtonColor = ready and not isRolling
		rollUi.SukunaButton.BackgroundColor3 = ready and Color3.fromRGB(185, 28, 28) or Color3.fromRGB(87, 24, 24)
		rollUi.SukunaInfoLabel.TextColor3 = ready and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(253, 186, 116)
		rollUi.SukunaInfoLabel.Text = ready
			and uiText.Text("\u{5BBF}\u{513A}\u{30ED}\u{30FC}\u{30EB}\u{6E96}\u{5099}\u{5B8C}\u{4E86}", "Sukuna roll ready")
			or uiText.Text("\u{5BBF}\u{513A}\u{30ED}\u{30FC}\u{30EB}\u{30C1}\u{30E3}\u{30FC}\u{30B8}: %d / %d", "Sukuna roll charge: %d / %d"):format(selfState.Profile.SukunaCharge or 0, selfState.Profile.SukunaChargeRequired or config.SukunaChargeRequired)
	else
		rollUi.SukunaInfoLabel.Text = uiText.Text("\u{79F0}\u{53F7}\u{300C}\u{4E21}\u{9762}\u{5BBF}\u{513A}\u{306E}\u{5668}\u{300D}\u{3092}\u{88C5}\u{5099}\u{3059}\u{308B}\u{3068}\u{5BBF}\u{513A}\u{30ED}\u{30FC}\u{30EB}\u{304C}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Equip the title 両面宿儺の器 to unlock Sukuna Roll.")
		rollUi.SukunaInfoLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		rollUi.SukunaButton.Active = false
		rollUi.SukunaButton.AutoButtonColor = false
		rollUi.SukunaButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
	end

	if selfState.Profile.HasAutoRoll then
		rollUi.AutoRollButton.Active = not isRolling
		rollUi.AutoRollButton.AutoButtonColor = not isRolling
		rollUi.AutoRollButton.BackgroundColor3 = autoRollEnabled and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(59, 130, 246)
		rollUi.AutoRollButton.Text = autoRollEnabled and "AUTO ROLL: ON" or "AUTO ROLL: OFF"
		rollUi.AutoRollInfoLabel.Text = autoRollEnabled
			and uiText.Text("\u{81EA}\u{52D5}\u{3067}\u{901A}\u{5E38}\u{30ED}\u{30FC}\u{30EB}\u{3092}\u{7D99}\u{7D9A}\u{3057}\u{307E}\u{3059}\u{3002}", "Normal rolls will continue automatically.")
			or uiText.Text("\u{6240}\u{6301}\u{6E08}\u{307F}\u{3002}\u{62BC}\u{3059}\u{3068}\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{304C}\u{958B}\u{59CB}\u{3057}\u{307E}\u{3059}\u{3002}", "Owned. Press to start Auto Roll.")
		rollUi.AutoRollInfoLabel.TextColor3 = autoRollEnabled and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(148, 163, 184)
		rollUi.RollDockAutoButton.Active = not isRolling
		rollUi.RollDockAutoButton.AutoButtonColor = not isRolling
		rollUi.RollDockAutoButton.BackgroundColor3 = autoRollEnabled and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(20, 24, 44)
		rollUi.RollDockAutoButton.Text = autoRollEnabled and uiText.Text("\u{30AA}\u{30FC}\u{30C8}: ON", "AUTO: ON") or uiText.Text("\u{30AA}\u{30FC}\u{30C8}: OFF", "AUTO: OFF")
	else
		autoRollEnabled = false
		rollUi.AutoRollButton.Active = false
		rollUi.AutoRollButton.AutoButtonColor = false
		rollUi.AutoRollButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.AutoRollButton.Text = "AUTO ROLL: LOCKED"
		rollUi.AutoRollInfoLabel.Text = uiText.Text("\u{30B2}\u{30FC}\u{30E0}\u{30D1}\u{30B9}\u{3092}\u{8CFC}\u{5165}\u{3059}\u{308B}\u{3068}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Purchase the pass to unlock Auto Roll.")
		rollUi.AutoRollInfoLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		rollUi.RollDockAutoButton.Active = false
		rollUi.RollDockAutoButton.AutoButtonColor = false
		rollUi.RollDockAutoButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.RollDockAutoButton.Text = uiText.Text("\u{30AA}\u{30FC}\u{30C8}: \u{30ED}\u{30C3}\u{30AF}", "AUTO: LOCKED")
	end

	if selfState.Profile.HasQuickRoll then
		rollUi.RollDockQuickButton.Active = not isRolling
		rollUi.RollDockQuickButton.AutoButtonColor = not isRolling
		rollUi.RollDockQuickButton.BackgroundColor3 = quickRollEnabled and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(20, 24, 44)
		rollUi.RollDockQuickButton.Text = quickRollEnabled and uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}: ON", "QUICK: ON") or uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}: OFF", "QUICK: OFF")
	else
		quickRollEnabled = false
		rollUi.RollDockQuickButton.Active = false
		rollUi.RollDockQuickButton.AutoButtonColor = false
		rollUi.RollDockQuickButton.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
		rollUi.RollDockQuickButton.Text = uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}: \u{30ED}\u{30C3}\u{30AF}", "QUICK: LOCKED")
	end

	rollUi.RollDockRollButton.Active = not isRolling
	rollUi.RollDockRollButton.AutoButtonColor = not isRolling
	rollUi.RollDockRollButton.BackgroundColor3 = isRolling and Color3.fromRGB(67, 56, 202) or Color3.fromRGB(34, 33, 122)
	rollUi.RollDockRollButton.Text = isRolling and uiText.Text("\u{30ED}\u{30FC}\u{30EB}\u{4E2D}", "ROLLING") or "ROLL"
	rollUi.RollDockSubLabel.Text = autoRollEnabled
		and uiText.Text("\u{4E0A}\u{90E8}\u{306E}\u{30DF}\u{30CB}\u{30EA}\u{30FC}\u{30EB}\u{3067}\u{8868}\u{793A}\u{4E2D}", "Showing the mini reel above")
		or (quickRollEnabled and uiText.Text("\u{30A2}\u{30CB}\u{30E1}\u{3092}\u{30B9}\u{30AD}\u{30C3}\u{30D7}", "Animation skip enabled") or "")
end

inventoryUi.UpdateIndexView = function()
	for _, frame in ipairs(inventoryUi.IndexEntryFrames) do
		frame:Destroy()
	end
	inventoryUi.IndexEntryFrames = {}
	for _, frame in ipairs(inventoryUi.IndexRewardFrames) do
		frame:Destroy()
	end
	inventoryUi.IndexRewardFrames = {}

	if not selfState or not selfState.IndexState then
		inventoryUi.IndexSummaryLabel.Text = uiText.Text("\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}", "INDEX")
		inventoryUi.IndexCompletionLabel.Text = uiText.Text("\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}...", "Loading...")
		inventoryUi.IndexDetailName.Text = uiText.Text("\u{307E}\u{3060}\u{9078}\u{629E}\u{3055}\u{308C}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}", "No character selected")
		inventoryUi.IndexDetailStats.Text = ""
		inventoryUi.IndexDetailSource.Text = ""
		clearStandaloneViewport(inventoryUi.IndexDetailViewport)
		inventoryUi.IndexScroll.CanvasSize = UDim2.fromOffset(0, 0)
		return
	end

	local indexState = selfState.IndexState
	inventoryUi.IndexSummaryLabel.Text = uiText.Text("\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}", "INDEX")
	inventoryUi.IndexCompletionLabel.Text = uiText.Text(
		"\u{30B3}\u{30F3}\u{30D7}\u{7387}: %.1f%%  (%d / %d)",
		"Completion: %.1f%%  (%d / %d)"
	):format(indexState.CompletionPercent or 0, indexState.UniqueOwned or 0, indexState.TotalCharacters or 0)

	local sortOptions = { "Rarity", "ATK", "HP", "SPD" }
	local ownedOptions = { "All", "Owned", "Locked" }
	local rarityOptions = { "All", "Common", "Uncommon", "Rare", "Epic", "Legend", "Mythic", "SP" }
	local sortLabelMap = {
		Rarity = uiText.Text("\u{30EC}\u{30A2}\u{5EA6}", "Rarity"),
		ATK = "ATK",
		HP = "HP",
		SPD = "SPD",
	}
	local ownedLabelMap = {
		All = uiText.Text("\u{3059}\u{3079}\u{3066}", "All"),
		Owned = uiText.Text("\u{6240}\u{6301}", "Owned"),
		Locked = uiText.Text("\u{672A}\u{6240}\u{6301}", "Locked"),
	}

	inventoryUi.IndexSortButton.Text = uiText.Text("\u{4E26}\u{3073}\u{66FF}\u{3048}: ", "Sort: ") .. (sortLabelMap[inventoryUi.IndexSortMode] or inventoryUi.IndexSortMode)
	inventoryUi.IndexOwnedFilterButton.Text = uiText.Text("\u{6240}\u{6301}: ", "Owned: ") .. (ownedLabelMap[inventoryUi.IndexOwnedFilter] or inventoryUi.IndexOwnedFilter)
	inventoryUi.IndexRarityFilterButton.Text = uiText.Text("\u{7D5E}\u{308A}\u{8FBC}\u{307F}: ", "Filter: ") .. (inventoryUi.IndexRarityFilter == "All" and uiText.Text("\u{3059}\u{3079}\u{3066}", "All") or inventoryUi.IndexRarityFilter)

	local entries = {}
	for _, entry in ipairs(indexState.Entries or {}) do
		if (inventoryUi.IndexOwnedFilter == "All" or (inventoryUi.IndexOwnedFilter == "Owned" and entry.Owned) or (inventoryUi.IndexOwnedFilter == "Locked" and not entry.Owned))
			and (inventoryUi.IndexRarityFilter == "All" or entry.Rarity == inventoryUi.IndexRarityFilter) then
			entries[#entries + 1] = entry
		end
	end

	table.sort(entries, function(left, right)
		if inventoryUi.IndexSortMode == "ATK" and (left.ATK or 0) ~= (right.ATK or 0) then
			return (left.ATK or 0) > (right.ATK or 0)
		end
		if inventoryUi.IndexSortMode == "HP" and (left.HP or 0) ~= (right.HP or 0) then
			return (left.HP or 0) > (right.HP or 0)
		end
		if inventoryUi.IndexSortMode == "SPD" and (left.SPD or 0) ~= (right.SPD or 0) then
			return (left.SPD or 0) > (right.SPD or 0)
		end
		local leftOrder = config.GetRarityOrder(left.Rarity)
		local rightOrder = config.GetRarityOrder(right.Rarity)
		if leftOrder ~= rightOrder then
			return leftOrder > rightOrder
		end
		if (left.SPD or 0) ~= (right.SPD or 0) then
			return (left.SPD or 0) > (right.SPD or 0)
		end
		return tostring(left.DisplayName) < tostring(right.DisplayName)
	end)

	if inventoryUi.IndexSelectedModelName == "" and entries[1] then
		inventoryUi.IndexSelectedModelName = entries[1].ModelName
	end

	local selectedEntry = nil
	for _, entry in ipairs(indexState.Entries or {}) do
		if entry.ModelName == inventoryUi.IndexSelectedModelName then
			selectedEntry = entry
			break
		end
	end
	if not selectedEntry and entries[1] then
		selectedEntry = entries[1]
		inventoryUi.IndexSelectedModelName = entries[1].ModelName
	end

	clearStandaloneViewport(inventoryUi.IndexDetailViewport)
	if selectedEntry then
		local rarityColor = getRarityColor(selectedEntry.Rarity)
		local detailDisplayName = selectedEntry.Owned and selectedEntry.DisplayName
			or ((selectedEntry.Known == true and selectedEntry.DisplayName) or ("???  /  " .. (selectedEntry.DisplayName or "")))
		inventoryUi.IndexDetailName.Text = detailDisplayName
		inventoryUi.IndexDetailName.TextColor3 = selectedEntry.Owned and rarityColor or Color3.fromRGB(226, 232, 240)
		inventoryUi.IndexDetailStats.Text = ("%s  |  %s  |  ATK %d  HP %d  SPD %d"):format(
			selectedEntry.Rarity or "Common",
			selectedEntry.Attribute or config.DefaultAttribute,
			selectedEntry.ATK or 0,
			selectedEntry.HP or 0,
			selectedEntry.SPD or 0
		)
		inventoryUi.IndexDetailSource.Text = selectedEntry.Owned
			and (selectedEntry.SkillName ~= "" and (uiText.Text("\u{6280}: ", "Skill: ") .. selectedEntry.SkillName) or uiText.Text("\u{6280}\u{306A}\u{3057}", "No skill"))
			or (selectedEntry.AcquisitionMethod or uiText.Text("\u{5165}\u{624B}\u{65B9}\u{6CD5}\u{4E0D}\u{660E}", "Unknown acquisition method"))
		if selectedEntry.Owned then
			createCharacterCloseupPreview(inventoryUi.IndexDetailViewport, selectedEntry.ModelName, selectedEntry.DisplayName)
		else
			createSilhouetteViewportPreview(inventoryUi.IndexDetailViewport, selectedEntry.ModelName, selectedEntry.DisplayName, 30)
		end
	else
		inventoryUi.IndexDetailName.Text = uiText.Text("\u{8868}\u{793A}\u{3067}\u{304D}\u{308B}\u{30AD}\u{30E3}\u{30E9}\u{304C}\u{3042}\u{308A}\u{307E}\u{305B}\u{3093}", "No character matches the filter")
		inventoryUi.IndexDetailStats.Text = ""
		inventoryUi.IndexDetailSource.Text = ""
	end

	local yOffset = 0
	for _, entry in ipairs(entries) do
		local rarityColor = getRarityColor(entry.Rarity)
		local isSelected = entry.ModelName == inventoryUi.IndexSelectedModelName
		local row = create("TextButton", {
			Size = UDim2.new(1, -8, 0, 92),
			Position = UDim2.fromOffset(0, yOffset),
			AutoButtonColor = false,
			BackgroundColor3 = isSelected and Color3.fromRGB(30, 41, 59) or Color3.fromRGB(12, 21, 39),
			BorderSizePixel = 0,
			Text = "",
			Parent = inventoryUi.IndexScroll,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 14),
			Parent = row,
		})
		create("UIStroke", {
			Color = entry.Owned and rarityColor or Color3.fromRGB(71, 85, 105),
			Thickness = isSelected and 1.5 or 1,
			Transparency = 0.18,
			Parent = row,
		})

		local viewport = create("ViewportFrame", {
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(58, 58),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -0.7, -1),
			Parent = row,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = viewport,
		})
		if entry.Owned then
			createCharacterCloseupPreview(viewport, entry.ModelName, entry.DisplayName)
		else
			createSilhouetteViewportPreview(viewport, entry.ModelName, entry.DisplayName, 28)
		end

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(82, 10),
			Size = UDim2.new(1, -164, 0, 22),
			Font = Enum.Font.GothamBold,
			Text = entry.Owned and entry.DisplayName or (entry.Known == true and entry.DisplayName or "???"),
			TextColor3 = entry.Owned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(148, 163, 184),
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(82, 34),
			Size = UDim2.new(1, -164, 0, 16),
			Font = Enum.Font.GothamMedium,
			Text = ("%s  |  %s"):format(entry.Rarity or "Common", entry.Attribute or config.DefaultAttribute),
			TextColor3 = rarityColor,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(82, 52),
			Size = UDim2.new(1, -164, 0, 16),
			Font = Enum.Font.Gotham,
			Text = ("ATK %d  HP %d  SPD %d"):format(entry.ATK or 0, entry.HP or 0, entry.SPD or 0),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(76, 26),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBlack,
			Text = entry.Owned and ("x" .. tostring(entry.Count or 0)) or uiText.Text("\u{672A}\u{6240}\u{6301}", "LOCKED"),
			TextColor3 = entry.Owned and rarityColor or Color3.fromRGB(100, 116, 139),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row,
		})

		row.MouseButton1Click:Connect(function()
			inventoryUi.IndexSelectedModelName = entry.ModelName
			inventoryUi.UpdateIndexView()
		end)

		inventoryUi.IndexEntryFrames[#inventoryUi.IndexEntryFrames + 1] = row
		yOffset += 102
	end

	local rewardsTitle = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, yOffset + 4),
		Size = UDim2.new(1, 0, 0, 24),
		Font = Enum.Font.GothamBlack,
		Text = uiText.Text("\u{30B3}\u{30F3}\u{30D7}\u{5831}\u{916C}", "COMPLETION REWARDS"),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inventoryUi.IndexScroll,
	})
	inventoryUi.IndexRewardFrames[#inventoryUi.IndexRewardFrames + 1] = rewardsTitle
	yOffset += 34

	for _, rewardEntry in ipairs(indexState.Rewards or {}) do
		local rewardText = {}
		for _, reward in ipairs(rewardEntry.Rewards or {}) do
			local amount = math.max(math.floor(tonumber(reward.Amount) or 1), 1)
			local displayName = reward.DisplayName or reward.Currency or reward.ItemId or reward.ModelName or reward.TitleId or "Reward"
			if reward.Type == "Currency" or reward.Type == "Item" then
				rewardText[#rewardText + 1] = ("%s x%d"):format(displayName, amount)
			else
				rewardText[#rewardText + 1] = displayName
			end
		end

		local row = create("Frame", {
			Size = UDim2.new(1, -8, 0, 72),
			Position = UDim2.fromOffset(0, yOffset),
			BackgroundColor3 = Color3.fromRGB(12, 21, 39),
			BorderSizePixel = 0,
			Parent = inventoryUi.IndexScroll,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 14),
			Parent = row,
		})
		create("UIStroke", {
			Color = rewardEntry.Claimed and Color3.fromRGB(22, 163, 74) or (rewardEntry.CanClaim and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(71, 85, 105)),
			Thickness = 1.1,
			Transparency = 0.2,
			Parent = row,
		})

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 10),
			Size = UDim2.new(1, -124, 0, 20),
			Font = Enum.Font.GothamBlack,
			Text = ("%d%%"):format(rewardEntry.ThresholdPercent or 0),
			TextColor3 = Color3.fromRGB(103, 232, 249),
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 34),
			Size = UDim2.new(1, -124, 0, 28),
			Font = Enum.Font.Gotham,
			Text = table.concat(rewardText, ", "),
			TextColor3 = Color3.fromRGB(226, 232, 240),
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = row,
		})

		local claimButton = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(92, 32),
			AutoButtonColor = rewardEntry.CanClaim == true,
			Active = rewardEntry.CanClaim == true,
			BackgroundColor3 = rewardEntry.Claimed and Color3.fromRGB(22, 163, 74) or (rewardEntry.CanClaim and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(51, 65, 85)),
			BorderSizePixel = 0,
			Font = Enum.Font.GothamBold,
			Text = rewardEntry.Claimed and uiText.Text("\u{53D7}\u{53D6}\u{6E08}", "CLAIMED")
				or (rewardEntry.CanClaim and uiText.Text("\u{53D7}\u{53D6}", "CLAIM") or uiText.Text("\u{672A}\u{9054}\u{6210}", "LOCKED")),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			Parent = row,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = claimButton,
		})
		if rewardEntry.CanClaim then
			claimButton.MouseButton1Click:Connect(function()
				invokeSeasonPassAction("ClaimIndexReward", {
					ThresholdPercent = rewardEntry.ThresholdPercent,
				})
			end)
		end

		inventoryUi.IndexRewardFrames[#inventoryUi.IndexRewardFrames + 1] = row
		yOffset += 82
	end

	inventoryUi.IndexScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset + 8, 0))

end

rollFns.HideQuickRollResults = function()
	rollUi.QuickResultOverlay.Visible = false
	for _, child in ipairs(rollUi.QuickResultScroll:GetChildren()) do
		child:Destroy()
	end
	rollUi.QuickResultScroll.CanvasSize = UDim2.fromOffset(0, 0)
end

rollFns.ShowQuickRollResults = function(results, itemDisplayName)
	rollFns.HideQuickRollResults()
	rollUi.QuickResultTitle.Text = uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}\u{7D50}\u{679C}", "QUICK ROLL RESULTS")
	if itemDisplayName and itemDisplayName ~= "" then
		rollUi.QuickResultTitle.Text = rollUi.QuickResultTitle.Text .. "  -  " .. itemDisplayName
	end
	rollUi.QuickResultOverlay.Visible = true

	local yOffset = 0
	for _, result in ipairs(results or {}) do
		uiText.LocalizeCharacterPayload(result)
		local rarityColor = getRarityColor(result.Rarity)
		local row = create("Frame", {
			Size = UDim2.new(1, -8, 0, 72),
			Position = UDim2.fromOffset(0, yOffset),
			BackgroundColor3 = Color3.fromRGB(12, 21, 39),
			BorderSizePixel = 0,
			ZIndex = 63,
			Parent = rollUi.QuickResultScroll,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 12),
			Parent = row,
		})
		create("UIStroke", {
			Color = rarityColor,
			Thickness = 1,
			Transparency = 0.18,
			Parent = row,
		})

		local viewport = create("ViewportFrame", {
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(52, 52),
			BackgroundColor3 = Color3.fromRGB(8, 13, 26),
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -0.7, -1),
			ZIndex = 64,
			Parent = row,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = viewport,
		})
		createViewportPreview(viewport, result.ModelName, result.DisplayName, 28)

		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(74, 10),
			Size = UDim2.new(1, -86, 0, 20),
			Font = Enum.Font.GothamBold,
			Text = result.DisplayName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 64,
			Parent = row,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(74, 32),
			Size = UDim2.new(1, -86, 0, 16),
			Font = Enum.Font.GothamMedium,
			Text = ("%s  |  %s"):format(result.Rarity or "Common", result.WasNew and uiText.Text("\u{65B0}\u{898F}", "NEW") or uiText.Text("\u{91CD}\u{8907}", "DUP")),
			TextColor3 = rarityColor,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 64,
			Parent = row,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(74, 48),
			Size = UDim2.new(1, -86, 0, 14),
			Font = Enum.Font.Gotham,
			Text = ((result.ShardReward or 0) > 0)
				and uiText.Text("\u{91CD}\u{8907}\u{304B}\u{3051}\u{3089} +%d", "Duplicate shards +%d"):format(result.ShardReward or 0)
				or uiText.Text("\u{6240}\u{6301}\u{6570} x%d", "Owned count x%d"):format(result.OwnedCount or 0),
			TextColor3 = Color3.fromRGB(148, 163, 184),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 64,
			Parent = row,
		})

		yOffset += 80
	end

	rollUi.QuickResultScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
end

updateEventView = function()
	if not selfState or not selfState.EventState then
		return
	end

	local eventState = selfState.EventState
	local elapsed = os.clock() - eventStateUpdatedAt
	local secondsRemaining = math.max(eventState.SecondsRemaining - elapsed, 0)

	if eventState.Status == "Active" then
		rollUi.EventNameLabel.Text = eventState.ActiveEventName
		rollUi.EventNameLabel.TextColor3 = Color3.fromRGB(132, 204, 22)
		rollUi.EventTimerLabel.Text = uiText.Text("\u{7D42}\u{4E86}\u{307E}\u{3067} %s", "Ends in %s"):format(rollFlowModule.FormatSeconds(secondsRemaining))
	else
		rollUi.EventNameLabel.Text = eventState.NextEventName ~= "" and (uiText.Text("\u{6B21}: ", "Next: ") .. eventState.NextEventName) or uiText.Translate("Waiting")
		rollUi.EventNameLabel.TextColor3 = Color3.fromRGB(103, 232, 249)
		rollUi.EventTimerLabel.Text = uiText.Text("\u{958B}\u{59CB}\u{307E}\u{3067} %s", "Starts in %s"):format(rollFlowModule.FormatSeconds(secondsRemaining))
	end

	rollUi.EventDescriptionLabel.Text = eventState.Description or uiText.Text("\u{30B5}\u{30FC}\u{30D0}\u{30FC}\u{3067}\u{6642}\u{9650}\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{304C}\u{9806}\u{756A}\u{306B}\u{5207}\u{308A}\u{66FF}\u{308F}\u{308A}\u{307E}\u{3059}\u{3002}", "Timed events rotate on the server.")

	local desiredTrackId = nil
	if eventState.Status == "Active" and bgmConfig.EventTrackByEventId then
		desiredTrackId = bgmConfig.EventTrackByEventId[eventState.ActiveEventId]
	end

	if desiredTrackId then
		playBgmTrack(desiredTrackId)
	elseif currentBgmTrackId and bgmConfig.EventTrackByEventId and bgmConfig.EventTrackByEventId[eventState.ActiveEventId] ~= currentBgmTrackId then
		local lobbyTrackId = bgmConfig.Tracks[1] and bgmConfig.Tracks[1].Id
		if lobbyTrackId and currentBgmTrackId ~= lobbyTrackId then
			playBgmTrack(lobbyTrackId)
		end
	end
end

tradeFns.RebuildView = function()
	if not selfState or not selfState.TradeState then
		tradeUi.PendingInfo.Text = uiText.Text("\u{30C8}\u{30EC}\u{30FC}\u{30C9}\u{72B6}\u{614B}\u{3092}\u{53D6}\u{5F97}\u{3067}\u{304D}\u{307E}\u{305B}\u{3093}\u{3002}", "Trade state unavailable.")
		tradeUi.ActiveInfo.Text = uiText.Text("\u{30C8}\u{30EC}\u{30FC}\u{30C9}\u{3092}\u{958B}\u{59CB}\u{3059}\u{308B}\u{304B}\u{3001}\u{627F}\u{8A8D}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Start a trade or accept one to begin.")
		tradeUi.AcceptButton.Visible = false
		tradeUi.DeclineButton.Visible = false
		return
	end

	local tradeState = selfState.TradeState
	local pendingRequest = tradeState.PendingRequest
	local activeTrade = tradeState.ActiveTrade
	local selectedTradeDisplayName = "None"

	if selectedTradeModelName ~= "" and selfState and selfState.Inventory then
		for _, entry in ipairs(selfState.Inventory.Entries) do
			if entry.ModelName == selectedTradeModelName then
				selectedTradeDisplayName = entry.DisplayName
				break
			end
		end
	end

	if pendingRequest then
		tradeUi.PendingInfo.Text = ("Pending request from %s (%d)"):format(
			pendingRequest.FromUserName,
			pendingRequest.FromUserId
		)
		tradeUi.AcceptButton.Visible = true
		tradeUi.DeclineButton.Visible = true
	else
		tradeUi.PendingInfo.Text = "No pending request."
		tradeUi.AcceptButton.Visible = false
		tradeUi.DeclineButton.Visible = false
	end

	if activeTrade then
		tradeUi.ActiveInfo.Text = ("Trading with %s (%d)"):format(
			activeTrade.PartnerUserName,
			activeTrade.PartnerUserId
		)

		local yourOffer = activeTrade.YourOffer
		local partnerOffer = activeTrade.PartnerOffer
		if not tradeOfferDirty then
			suppressTradeAutoSync = true
			local normalizedCharacters, normalizedItems, normalizedShards, normalizedJJK = tradeUi.NormalizeOfferMaps(yourOffer)
			tradeUi.PendingCharacters = normalizedCharacters
			tradeUi.PendingItems = normalizedItems
			tradeUi.OfferShardsBox.Text = tostring(normalizedShards)
			tradeUi.OfferJJKBox.Text = tostring(normalizedJJK)
			lastSyncedTradeOffer = tradeUi.SerializeOfferPayload(yourOffer)
			suppressTradeAutoSync = false
		end
		selectedTradeModelName = tradeUi.GetPrimaryCharacterModelName(tradeUi.BuildOfferPayload())
		selectedTradeDisplayName = selectedTradeModelName ~= "" and tradeUi.GetCharacterDisplayName(selectedTradeModelName) or uiText.Text("\u{306A}\u{3057}", "None")
		tradeUi.SelectedModelLabel.Text = uiText.Text("\u{9078}\u{629E}\u{4E2D}\u{30AA}\u{30D5}\u{30A1}\u{30FC}: ", "Selected Offer: ") .. tradeUi.GetOfferSummaryText()
		tradeUi.OfferSummary.Text = table.concat({
			uiText.Text(
				"\u{81EA}\u{5206}\u{306E}\u{30AA}\u{30D5}\u{30A1}\u{30FC}: %s | \u{627F}\u{8A8D} %s",
				"Your offer: %s | Accepted %s"
			):format(
				tradeUi.GetOfferSummaryText(yourOffer),
				activeTrade.AcceptedByYou and uiText.Text("\u{306F}\u{3044}", "Yes") or uiText.Text("\u{3044}\u{3044}\u{3048}", "No")
			),
			uiText.Text(
				"\u{76F8}\u{624B}\u{306E}\u{30AA}\u{30D5}\u{30A1}\u{30FC}: %s | \u{627F}\u{8A8D} %s",
				"Partner offer: %s | Accepted %s"
			):format(
				tradeUi.GetOfferSummaryText(partnerOffer),
				activeTrade.AcceptedByPartner and uiText.Text("\u{306F}\u{3044}", "Yes") or uiText.Text("\u{3044}\u{3044}\u{3048}", "No")
			),
		}, "\n")

		clearStandaloneViewport(tradeUi.YourOfferViewport)
		clearStandaloneViewport(tradeUi.PartnerOfferViewport)

		local yourPrimaryModelName = tradeUi.GetPrimaryCharacterModelName(yourOffer)
		if yourPrimaryModelName ~= "" then
			createCharacterCloseupPreview(tradeUi.YourOfferViewport, yourPrimaryModelName, tradeUi.GetCharacterDisplayName(yourPrimaryModelName))
			tradeUi.YourOfferLabel.Text = tradeUi.GetOfferSummaryText(yourOffer)
			tradeUi.YourOfferLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			tradeUi.YourOfferLabel.Text = uiText.Translate("No offer selected")
			tradeUi.YourOfferLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		end

		local partnerPrimaryModelName = tradeUi.GetPrimaryCharacterModelName(partnerOffer)
		if partnerPrimaryModelName ~= "" then
			local partnerDisplayName = tradeUi.GetCharacterDisplayName(partnerPrimaryModelName)
			createCharacterCloseupPreview(tradeUi.PartnerOfferViewport, partnerPrimaryModelName, partnerDisplayName)
			tradeUi.PartnerOfferLabel.Text = tradeUi.GetOfferSummaryText(partnerOffer)
			tradeUi.PartnerOfferLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			tradeUi.PartnerOfferLabel.Text = uiText.Translate("Waiting for partner")
			tradeUi.PartnerOfferLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		end

		tradeUi.UpdateOfferButton.Active = true
		tradeUi.AcceptFinalButton.Active = true
		tradeUi.CancelButton.Active = true
	else
		tradeUi.ActiveInfo.Text = uiText.Text("\u{30C8}\u{30EC}\u{30FC}\u{30C9}\u{3092}\u{958B}\u{59CB}\u{3059}\u{308B}\u{304B}\u{3001}\u{627F}\u{8A8D}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Start a trade or accept one to begin.")
		tradeUi.OfferSummary.Text = uiText.Text("\u{81EA}\u{5206}\u{3068}\u{76F8}\u{624B}\u{306E}\u{63D0}\u{793A}\u{5185}\u{5BB9}\u{304C}\u{3053}\u{3053}\u{306B}\u{8868}\u{793A}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Your and partner offers will appear here.")
		selectedTradeModelName = tradeUi.GetPrimaryCharacterModelName(tradeUi.BuildOfferPayload())
		selectedTradeDisplayName = selectedTradeModelName ~= "" and tradeUi.GetCharacterDisplayName(selectedTradeModelName) or uiText.Text("\u{306A}\u{3057}", "None")
		tradeUi.SelectedModelLabel.Text = uiText.Text("\u{9078}\u{629E}\u{4E2D}\u{30AA}\u{30D5}\u{30A1}\u{30FC}: ", "Selected Offer: ") .. tradeUi.GetOfferSummaryText()
		lastSyncedTradeOffer = nil
		tradeOfferDirty = false
		clearStandaloneViewport(tradeUi.YourOfferViewport)
		clearStandaloneViewport(tradeUi.PartnerOfferViewport)
		if selectedTradeModelName ~= "" then
			createCharacterCloseupPreview(tradeUi.YourOfferViewport, selectedTradeModelName, selectedTradeDisplayName)
			tradeUi.YourOfferLabel.Text = tradeUi.GetOfferSummaryText()
			tradeUi.YourOfferLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			tradeUi.YourOfferLabel.Text = uiText.Translate("No offer selected")
			tradeUi.YourOfferLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
		end
		tradeUi.PartnerOfferLabel.Text = uiText.Translate("Waiting for partner")
		tradeUi.PartnerOfferLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
	end

	for _, frame in ipairs(tradeCharacterEntryFrames) do
		frame:Destroy()
	end
	tradeCharacterEntryFrames = {}

	local yOffset = 8
	if selfState and selfState.Inventory then
		for _, entry in ipairs(selfState.Inventory.Entries) do
			if entry.Owned and entry.Count > 0 then
				local offeredAmount = tradeUi.PendingCharacters[entry.ModelName] or 0
				local rarityColor = getRarityColor(entry.Rarity)
				local button = create("TextButton", {
					Position = UDim2.fromOffset(8, yOffset),
					Size = UDim2.new(1, -16, 0, 78),
					AutoButtonColor = false,
					BackgroundColor3 = offeredAmount > 0 and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(17, 24, 39),
					BorderSizePixel = 0,
					Text = "",
					Parent = tradeUi.CharacterScroll,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 10),
					Parent = button,
				})

				create("UIStroke", {
					Color = rarityColor,
					Thickness = 1,
					Transparency = 0.2,
					Parent = button,
				})

				local viewport = create("ViewportFrame", {
					Position = UDim2.fromOffset(8, 8),
					Size = UDim2.fromOffset(62, 62),
					BackgroundColor3 = Color3.fromRGB(8, 13, 26),
					BorderSizePixel = 0,
					Ambient = Color3.fromRGB(200, 200, 200),
					LightColor = Color3.fromRGB(255, 255, 255),
					LightDirection = Vector3.new(-1, -0.7, -1),
					Parent = button,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 10),
					Parent = viewport,
				})

				create("UIStroke", {
					Color = rarityColor,
					Thickness = 1,
					Transparency = 0.18,
					Parent = viewport,
				})

				createCharacterCloseupPreview(viewport, entry.ModelName, entry.DisplayName)

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(80, 10),
					Size = UDim2.new(1, -90, 0, 20),
					Font = Enum.Font.GothamBold,
					Text = entry.DisplayName,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = button,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(80, 32),
					Size = UDim2.new(1, -90, 0, 16),
					Font = Enum.Font.GothamMedium,
					Text = ("%s  |  x%d"):format(entry.Rarity, entry.Count),
					TextColor3 = rarityColor,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = button,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(80, 50),
					Size = UDim2.new(1, -90, 0, 14),
					Font = Enum.Font.Gotham,
					Text = offeredAmount > 0
						and uiText.Text("\u{63D0}\u{793A} x%d", "Offer x%d"):format(offeredAmount)
						or uiText.Text("\u{30AF}\u{30EA}\u{30C3}\u{30AF}\u{3067}\u{8FFD}\u{52A0}", "Click to add"),
					TextColor3 = Color3.fromRGB(148, 163, 184),
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = button,
				})

				button.MouseButton1Click:Connect(function()
					tradeOfferDirty = true
					tradeUi.CycleSelectionCount(tradeUi.PendingCharacters, entry.ModelName, entry.Count)
					tradeFns.RebuildView()
					tradeFns.ScheduleOfferAutoSync()
				end)

				tradeCharacterEntryFrames[#tradeCharacterEntryFrames + 1] = button
				yOffset += 84
			end
		end

		for _, itemEntry in ipairs(selfState.Inventory.Items and selfState.Inventory.Items.Entries or {}) do
			if (itemEntry.Count or 0) > 0 then
				local offeredAmount = tradeUi.PendingItems[itemEntry.ItemId] or 0
				local hasIcon = itemEntry.IconImage and itemEntry.IconImage ~= ""
				local button = create("TextButton", {
					Position = UDim2.fromOffset(8, yOffset),
					Size = UDim2.new(1, -16, 0, 70),
					AutoButtonColor = false,
					BackgroundColor3 = offeredAmount > 0 and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(17, 24, 39),
					BorderSizePixel = 0,
					Text = "",
					Parent = tradeUi.CharacterScroll,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 10),
					Parent = button,
				})

				create("UIStroke", {
					Color = Color3.fromRGB(103, 232, 249),
					Thickness = 1,
					Transparency = 0.2,
					Parent = button,
				})

				if hasIcon then
					create("ImageLabel", {
						Position = UDim2.fromOffset(10, 9),
						Size = UDim2.fromOffset(52, 52),
						BackgroundTransparency = 1,
						Image = itemEntry.IconImage,
						ScaleType = Enum.ScaleType.Fit,
						Parent = button,
					})
				end

				local textOffsetX = hasIcon and 72 or 12
				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(textOffsetX, 10),
					Size = UDim2.new(1, -(textOffsetX + 10), 0, 18),
					Font = Enum.Font.GothamBold,
					Text = itemEntry.DisplayName,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = button,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(textOffsetX, 30),
					Size = UDim2.new(1, -(textOffsetX + 10), 0, 16),
					Font = Enum.Font.Gotham,
					Text = itemEntry.Description or "",
					TextColor3 = Color3.fromRGB(103, 232, 249),
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = button,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(textOffsetX, 48),
					Size = UDim2.new(1, -(textOffsetX + 10), 0, 14),
					Font = Enum.Font.GothamMedium,
					Text = offeredAmount > 0
						and uiText.Text("\u{6240}\u{6301} x%d | \u{63D0}\u{793A} x%d", "Owned x%d | Offer x%d"):format(itemEntry.Count, offeredAmount)
						or uiText.Text("\u{6240}\u{6301} x%d | \u{30AF}\u{30EA}\u{30C3}\u{30AF}\u{3067}\u{8FFD}\u{52A0}", "Owned x%d | Click to add"):format(itemEntry.Count),
					TextColor3 = Color3.fromRGB(148, 163, 184),
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = button,
				})

				button.MouseButton1Click:Connect(function()
					tradeOfferDirty = true
					tradeUi.CycleSelectionCount(tradeUi.PendingItems, itemEntry.ItemId, itemEntry.Count)
					tradeFns.RebuildView()
					tradeFns.ScheduleOfferAutoSync()
				end)

				tradeCharacterEntryFrames[#tradeCharacterEntryFrames + 1] = button
				yOffset += 76
			end
		end
	end

	tradeUi.CharacterScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 84))
end
end

updateStateDrivenViews = function()
	if selfState then
		uiText.LocalizeState(selfState)
	end
	tabButtons.Updates.Text = uiText.Text("\u{66F4}\u{65B0}\u{5C65}\u{6B74}", "UPDATES")
	tabButtons.Roll.Text = "ROLL"
	tabButtons.Dungeon.Text = uiText.Text("\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}", "DUNGEON")
	tabButtons.Raid.Text = "RAID"
	tabButtons.PVP.Text = "PVP"
	tabButtons.Trade.Text = uiText.Text("\u{30C8}\u{30EC}\u{30FC}\u{30C9}", "TRADE")
	tabButtons.Craft.Text = uiText.Text("\u{30AF}\u{30E9}\u{30D5}\u{30C8}", "CRAFT")
	tabButtons.Pass.Text = uiText.Text("\u{30D1}\u{30B9}", "PASS")
	seasonPassUi.ModeSeasonButton.Text = uiText.Text("\u{30B7}\u{30FC}\u{30BA}\u{30F3}", "SEASON")
	seasonPassUi.ModeBeginnerButton.Text = uiText.Text("\u{521D}\u{5FC3}\u{8005}", "BEGINNER")
	local inventoryButtonLabel = inventoryButton:FindFirstChild("ButtonLabel")
	if inventoryButtonLabel and inventoryButtonLabel:IsA("TextLabel") then
		inventoryButtonLabel.Text = inventoryOpen and uiText.Text("X", "X") or ""
	end
	rollFns.UpdateMenuToggleText()
	shopUi.Tabs.UraharaShop.Text = uiText.Pick(shopConfig.GetMainShop(), "DisplayName", "URAHARA")
	shopUi.Tabs.JJKEventShop.Text = uiText.Pick(shopConfig.GetEventShops()[1], "DisplayName", "JJK EVENT")
	if shopUi.Tabs.PVPShop and shopConfig.GetEventShops()[2] then
		shopUi.Tabs.PVPShop.Text = uiText.Pick(shopConfig.GetEventShops()[2], "DisplayName", "PVP SHOP")
	end
	shopUi.Tabs.GamePassShop.Text = uiText.Pick(shopConfig.GetPremiumShop(), "DisplayName", "GAME PASSES")
	updateRollHeader()
	updateEventView()
	updateDungeonView()
	updateRaidView()
	updatePvpView()
	updateProfileView()
	craftUi.UpdateView()
	seasonPassUi.UpdateView()
	inventoryUi.UpdateIndexView()
	inventoryUi.RebuildList()
	if not inventoryOpen then
		local giftCount = selfState and selfState.Profile and selfState.Profile.GiftInboxCount or 0
		local inventoryBadge = inventoryButton:FindFirstChild("GiftBadge")
		if inventoryBadge and inventoryBadge:IsA("TextLabel") then
			inventoryBadge.Visible = giftCount > 0
			inventoryBadge.Text = tostring(giftCount)
		end
	end
	profileUi.RebuildEquipList()
	tradeFns.RebuildView()
	tradeFns.RebuildTargetList()
	shopFns.RebuildList()
	updatesFns.RebuildView()
	if rollUi.AdminClientModule and type(rollUi.AdminClientModule.RefreshText) == "function" then
		rollUi.AdminClientModule.RefreshText()
	end
end

rollUi.Utf8Prefix = function(text, characterCount)
	if not text or text == "" then
		return ""
	end
	local boundary = utf8.offset(text, characterCount + 1)
	if boundary then
		return string.sub(text, 1, boundary - 1)
	end
	return text
end

rollFns.HideWorldDialog = function()
	worldDialogTypeToken += 1
	worldDialogTypingComplete = true
	rollUi.WorldDialogOverlay.Visible = false
	rollUi.WorldDialogTargetTab = nil
	rollUi.WorldDialogTargetShopId = nil
	rollUi.WorldDialogMessage.Text = ""
	rollUi.WorldDialogQuestion.Text = ""
	rollUi.WorldDialogContinueLabel.Visible = false
	rollUi.WorldDialogYesButton.Visible = false
	rollUi.WorldDialogNoButton.Visible = false
end

rollFns.CompleteWorldDialogTyping = function()
	if worldDialogTypingComplete then
		return
	end
	worldDialogTypeToken += 1
	worldDialogTypingComplete = true
	rollUi.WorldDialogMessage.Text = rollUi.WorldDialogFullMessage or ""
	rollUi.WorldDialogQuestion.Text = rollUi.WorldDialogFullQuestion or ""
	rollUi.WorldDialogContinueLabel.Visible = false
	rollUi.WorldDialogYesButton.Visible = true
	rollUi.WorldDialogNoButton.Visible = true
end

rollFns.ShowWorldDialog = function(dialogId)
	local speakerJa = ""
	local speakerEn = ""
	local messageJa = ""
	local messageEn = ""
	local questionJa = ""
	local questionEn = ""
	local previewModelName = ""

	if dialogId == "UraharaShop" then
		speakerJa = "浦見キスケ"
		speakerEn = "Kisuke Urami"
		messageJa = "\u{304A}\u{3084}\u{304A}\u{3084}\u{3001}\u{304A}\u{5BA2}\u{3055}\u{3093}\u{3002}\u{305A}\u{3044}\u{3076}\u{3093}\u{9762}\u{767D}\u{3044}\u{6C17}\u{914D}\u{3092}\u{3057}\u{3066}\u{307E}\u{3059}\u{306D}\u{3047}\u{3002}\u{305B}\u{3063}\u{304B}\u{304F}\u{3067}\u{3059}\u{3057}\u{3001}\u{3061}\u{3087}\u{3044}\u{3068}\u{8997}\u{3044}\u{3066}\u{3044}\u{304D}\u{307E}\u{3059}\u{FF1F}"
		messageEn = "My, my. You've got quite an interesting aura about you. Since you're here, care to take a quick look?"
		questionJa = "\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3092}\u{958B}\u{304D}\u{307E}\u{3059}\u{304B}\u{FF1F}"
		questionEn = "Open the shop?"
		previewModelName = "UraharaKisuke"
		rollUi.WorldDialogTargetTab = "Shop"
		rollUi.WorldDialogTargetShopId = "UraharaShop"
	elseif dialogId == "Profile" then
		speakerJa = "虎堂ユウマ"
		speakerEn = "Yuma Torado"
		messageJa = "\u{304A}\u{3001}\u{6765}\u{305F}\u{6765}\u{305F}\u{FF01}\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{5909}\u{3048}\u{308B}\u{FF1F}\u{540D}\u{524D}\u{3068}\u{304B}\u{79F0}\u{53F7}\u{3068}\u{304B}\u{3001}\u{3061}\u{3083}\u{3093}\u{3068}\u{81EA}\u{5206}\u{3063}\u{307D}\u{304F}\u{3057}\u{3068}\u{3053}\u{3046}\u{305C}\u{FF01}"
		messageEn = "Oh, there you are! Want to update your profile? Let's make sure your name and title really feel like you!"
		questionJa = "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{958B}\u{304D}\u{307E}\u{3059}\u{304B}\u{FF1F}"
		questionEn = "Open your profile?"
		previewModelName = "YujiItadori"
		rollUi.WorldDialogTargetTab = "Profile"
		rollUi.WorldDialogTargetShopId = nil
	elseif dialogId == "Dungeon" then
		speakerJa = "古杖フリナ"
		speakerEn = "Frina Oldwand"
		messageJa = "\u{3053}\u{3053}\u{304B}\u{3089}\u{5148}\u{306F}\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3060}\u{3088}\u{3002}\u{7F60}\u{3082}\u{9B54}\u{7269}\u{3082}\u{3042}\u{308B}\u{3002}\u{2026}\u{2026}\u{3067}\u{3082}\u{3001}\u{73CD}\u{3057}\u{3044}\u{9B54}\u{5C0E}\u{66F8}\u{304C}\u{7720}\u{3063}\u{3066}\u{308B}\u{304B}\u{3082}\u{3057}\u{308C}\u{306A}\u{3044}\u{3002}\u{5165}\u{308B}\u{FF1F}"
		messageEn = "Beyond here is a dungeon. There are traps and monsters ahead... but maybe a rare grimoire is sleeping in the dark. Want to go in?"
		questionJa = "\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{3092}\u{958B}\u{304D}\u{307E}\u{3059}\u{304B}\u{FF1F}"
		questionEn = "Open the dungeon?"
		previewModelName = "Frieren"
		rollUi.WorldDialogTargetTab = "Dungeon"
		rollUi.WorldDialogTargetShopId = nil
	elseif dialogId == "Index" then
		speakerJa = "爆花レイナ"
		speakerEn = "Reina Bombloom"
		messageJa = "\u{307F}\u{3093}\u{306A}\u{306E}\u{8A18}\u{9332}\u{3092}\u{307E}\u{3068}\u{3081}\u{305F}\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}\u{3002}\u{6301}\u{3063}\u{3066}\u{308B}\u{5B50}\u{3082}\u{3001}\u{307E}\u{3060}\u{4F1A}\u{3063}\u{3066}\u{306A}\u{3044}\u{5B50}\u{3082}\u{307E}\u{3068}\u{3081}\u{3066}\u{898B}\u{3089}\u{308C}\u{308B}\u{3088}\u{3002}\u{898B}\u{3066}\u{304F}\u{FF1F}"
		messageEn = "This index keeps track of everyone you've met... and everyone you still haven't. Want to take a look?"
		questionJa = "\u{30A4}\u{30F3}\u{30C7}\u{30C3}\u{30AF}\u{30B9}\u{3092}\u{958B}\u{304D}\u{307E}\u{3059}\u{304B}\u{FF1F}"
		questionEn = "Open the index?"
		previewModelName = "Reze"
		rollUi.WorldDialogTargetTab = "Index"
		rollUi.WorldDialogTargetShopId = nil
	else
		return
	end

	rollUi.WorldDialogSpeaker.Text = uiText.Text(speakerJa, speakerEn)
	rollUi.WorldDialogYesButton.Text = uiText.Text("\u{306F}\u{3044}", "Yes")
	rollUi.WorldDialogNoButton.Text = uiText.Text("\u{4ECA}\u{306F}\u{3084}\u{3081}\u{3068}\u{304F}", "Not now")
	rollUi.WorldDialogFullMessage = uiText.Text(messageJa, messageEn)
	rollUi.WorldDialogFullQuestion = uiText.Text(questionJa, questionEn)
	rollUi.WorldDialogMessage.Text = ""
	rollUi.WorldDialogQuestion.Text = ""
	rollUi.WorldDialogContinueLabel.Text = uiText.Text("\u{30BF}\u{30C3}\u{30D7}\u{3067}\u{7D9A}\u{304D}\u{3092}\u{8868}\u{793A}", "Tap to show the full line")
	rollUi.WorldDialogContinueLabel.Visible = false
	rollUi.WorldDialogYesButton.Visible = false
	rollUi.WorldDialogNoButton.Visible = false
	clearStandaloneViewport(rollUi.WorldDialogPortrait)
	if previewModelName ~= "" then
		createCharacterCloseupPreview(rollUi.WorldDialogPortrait, previewModelName, rollUi.WorldDialogSpeaker.Text)
	end
	rollUi.WorldDialogOverlay.Visible = true
	worldDialogTypeToken += 1
	local typeToken = worldDialogTypeToken
	worldDialogTypingComplete = false
	task.spawn(function()
		local fullMessage = rollUi.WorldDialogFullMessage or ""
		local charCount = utf8.len(fullMessage) or string.len(fullMessage)
		for index = 1, charCount do
			if typeToken ~= worldDialogTypeToken then
				return
			end
			rollUi.WorldDialogMessage.Text = rollUi.Utf8Prefix(fullMessage, index)
			task.wait(0.018)
		end
		if typeToken ~= worldDialogTypeToken then
			return
		end
		worldDialogTypingComplete = true
		rollUi.WorldDialogMessage.Text = fullMessage
		rollUi.WorldDialogQuestion.Text = rollUi.WorldDialogFullQuestion or ""
		rollUi.WorldDialogContinueLabel.Visible = false
		rollUi.WorldDialogYesButton.Visible = true
		rollUi.WorldDialogNoButton.Visible = true
	end)
	task.delay(0.45, function()
		if typeToken == worldDialogTypeToken and not worldDialogTypingComplete then
			rollUi.WorldDialogContinueLabel.Visible = true
		end
	end)
end

rollFns.ApplyResult = function(result)
	showModel(result.ModelName, result.DisplayName)
	rollUi.NameLabel.Text = result.DisplayName
	rollUi.NameLabel.TextColor3 = getRarityColor(result.Rarity)
	rollUi.ChanceLabel.Text = ("Chance: %.2f%%"):format(result.ChancePercent)
	rollUi.DisplayStroke.Color = getRarityColor(result.Rarity)

	if result.ShowQuote then
		setQuote(result.Quote, true)
	else
		setQuote("", false)
	end

	local statusParts = {}
	if result.WasNew then
		statusParts[#statusParts + 1] = "New skin unlocked"
	end
	if result.ShardReward and result.ShardReward > 0 then
		statusParts[#statusParts + 1] = ("+%d shards"):format(result.ShardReward)
	end
	if result.EventCoinReward and result.EventCoinReward > 0 then
		statusParts[#statusParts + 1] = ("+%d JJK"):format(result.EventCoinReward)
	end
	if result.BonusItemReward and result.BonusItemReward ~= "" then
		statusParts[#statusParts + 1] = ("Bonus %s"):format(result.BonusItemReward)
	end
	if result.RollMode == "Sukuna" then
		statusParts[#statusParts + 1] = "Sukuna Roll"
	elseif result.RollMode == "Lelouch" then
		statusParts[#statusParts + 1] = "Lelouch Roll"
	end

	if #statusParts == 0 then
		rollUi.StatusLabel.Text = ("Owned x%d"):format(result.OwnedCount or 1)
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
	else
		rollUi.StatusLabel.Text = table.concat(statusParts, "  |  ")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
	end

	flashResult(result.IsRare)
end

rollFns.FetchState = function()
	if isFetchingState then
		return false
	end

	isFetchingState = true

	local success, response = pcall(function()
		return stateRemote:InvokeServer()
	end)

	if not success or not response or not response.Success then
		rollUi.StatusLabel.Text = response and response.Message or "Failed to sync state."
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		isFetchingState = false
		return false
	end

	setSelfState(response)
	eventStateUpdatedAt = os.clock()
	updateStateDrivenViews()
	profileUi.ShowNewTitleMessages(response)

	local equippedModelName = selfState.Profile and selfState.Profile.EquippedModelName or ""
	if equippedModelName ~= "" then
		showModel(equippedModelName, selfState.Profile.EquippedDisplayName)
		rollUi.NameLabel.Text = selfState.Profile.EquippedDisplayName
		rollUi.NameLabel.TextColor3 = getRarityColor(selfState.Profile.EquippedRarity)
		rollUi.DisplayStroke.Color = getRarityColor(selfState.Profile.EquippedRarity)
	end

	isFetchingState = false
	return true
end

rollFns.EnsureInitialState = function()
	task.spawn(function()
		local attempt = 0
		while not selfState do
			attempt += 1
			local synced = rollFns.FetchState()
			if synced then
				return
			end

			if attempt == 1 then
				rollUi.StatusLabel.Text = uiText.Text("\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}...", "Loading profile...")
				rollUi.StatusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
			end

			task.wait(1)
		end
	end)
end

rollFns.BindClientEvents = function()
for tabName, button in pairs(tabButtons) do
	button.MouseButton1Click:Connect(function()
		rollFns.SetCurrentTab(tabName)
	end)
end

rollUi.MenuToggleButton.MouseButton1Click:Connect(function()
	rollFns.SetUiVisible(not uiVisible)
end)

rollUi.WorldDialogAdvanceButton.MouseButton1Click:Connect(function()
	rollFns.CompleteWorldDialogTyping()
end)

rollUi.WorldDialogYesButton.MouseButton1Click:Connect(function()
	if rollUi.WorldDialogTargetShopId and rollUi.WorldDialogTargetShopId ~= "" then
		activeShopTab = rollUi.WorldDialogTargetShopId
	end
	if rollUi.WorldDialogTargetTab and rollUi.WorldDialogTargetTab ~= "" then
		rollFns.SetUiVisible(true)
		rollFns.SetCurrentTab(rollUi.WorldDialogTargetTab)
	end
	rollFns.HideWorldDialog()
end)

rollUi.WorldDialogNoButton.MouseButton1Click:Connect(function()
	rollFns.HideWorldDialog()
end)

for shopId, button in pairs(shopUi.Tabs) do
	button.MouseButton1Click:Connect(function()
		activeShopTab = shopId
		shopFns.RebuildList()
	end)
end

inventoryButton.MouseButton1Click:Connect(function()
	rollFlowModule.SetInventoryOpen(not inventoryOpen)
end)

inventoryUi.CloseButton.MouseButton1Click:Connect(function()
	rollFlowModule.SetInventoryOpen(false)
end)

inventoryUi.IndexSortButton.MouseButton1Click:Connect(function()
	local sortModes = { "Rarity", "ATK", "HP", "SPD" }
	local currentIndex = table.find(sortModes, inventoryUi.IndexSortMode) or 1
	inventoryUi.IndexSortMode = sortModes[(currentIndex % #sortModes) + 1]
	inventoryUi.UpdateIndexView()
end)

inventoryUi.IndexOwnedFilterButton.MouseButton1Click:Connect(function()
	local filterModes = { "All", "Owned", "Locked" }
	local currentIndex = table.find(filterModes, inventoryUi.IndexOwnedFilter) or 1
	inventoryUi.IndexOwnedFilter = filterModes[(currentIndex % #filterModes) + 1]
	inventoryUi.UpdateIndexView()
end)

inventoryUi.IndexRarityFilterButton.MouseButton1Click:Connect(function()
	local rarityModes = { "All", "Common", "Uncommon", "Rare", "Epic", "Legend", "Mythic", "SP" }
	local currentIndex = table.find(rarityModes, inventoryUi.IndexRarityFilter) or 1
	inventoryUi.IndexRarityFilter = rarityModes[(currentIndex % #rarityModes) + 1]
	inventoryUi.UpdateIndexView()
end)

inventoryUi.CharactersTabButton.MouseButton1Click:Connect(function()
	inventoryViewMode = "Characters"
	inventoryUi.RebuildList()
end)

inventoryUi.ItemsTabButton.MouseButton1Click:Connect(function()
	inventoryViewMode = "Items"
	inventoryUi.RebuildList()
end)

inventoryUi.GiftsTabButton.MouseButton1Click:Connect(function()
	inventoryViewMode = "Gifts"
	inventoryUi.RebuildList()
end)

rollUi.QuickResultCloseButton.MouseButton1Click:Connect(function()
	rollFns.HideQuickRollResults()
end)

craftUi.CraftButton.MouseButton1Click:Connect(function()
	local recipe = selfState and selfState.CraftState and selfState.CraftState.Recipes and selfState.CraftState.Recipes[craftUi.SelectedRecipeIndex or 1] or nil
	if not recipe then
		return
	end
	local success, response = pcall(function()
		return craftRemote:InvokeServer("CraftRecipe", {
			RecipeId = recipe.Id,
		})
	end)
	if success and response and response.Success and response.State then
		selfState = response.State
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
		rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{6210}\u{529F}\u{3002}", "Craft complete.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
	else
		rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{30AF}\u{30E9}\u{30D5}\u{30C8}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Craft failed.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
	end
end)

craftUi.ClaimButton.MouseButton1Click:Connect(function()
	local recipe = selfState and selfState.CraftState and selfState.CraftState.Recipes and selfState.CraftState.Recipes[craftUi.SelectedRecipeIndex or 1] or nil
	if not recipe then
		return
	end
	local success, response = pcall(function()
		return craftRemote:InvokeServer("ClaimQuestReward", {
			RecipeId = recipe.Id,
		})
	end)
	if success and response and response.Success and response.State then
		selfState = response.State
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
		profileUi.ShowNewTitleMessages(response.State)
		rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{85CD}\u{67D3}\u{3092}\u{7372}\u{5F97}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Aizen unlocked.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
	else
		rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{30AF}\u{30A8}\u{30B9}\u{30C8}\u{5831}\u{916C}\u{306E}\u{53D7}\u{3051}\u{53D6}\u{308A}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Quest reward claim failed.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
	end
end)

craftUi.PrevRecipeButton.MouseButton1Click:Connect(function()
	local recipes = selfState and selfState.CraftState and selfState.CraftState.Recipes or nil
	local recipeCount = recipes and #recipes or 0
	if recipeCount <= 1 then
		return
	end
	craftUi.SelectedRecipeIndex = ((craftUi.SelectedRecipeIndex or 1) - 2) % recipeCount + 1
	craftUi.UpdateView()
end)

craftUi.NextRecipeButton.MouseButton1Click:Connect(function()
	local recipes = selfState and selfState.CraftState and selfState.CraftState.Recipes or nil
	local recipeCount = recipes and #recipes or 0
	if recipeCount <= 1 then
		return
	end
	craftUi.SelectedRecipeIndex = ((craftUi.SelectedRecipeIndex or 1) % recipeCount) + 1
	craftUi.UpdateView()
end)

profileUi.SearchButton.MouseButton1Click:Connect(function()
	profileUi.LookupProfile(profileUi.LookupBox.Text)
end)

profileUi.LookupBox.FocusLost:Connect(function(enterPressed)
	if enterPressed and profileUi.LookupBox.Text ~= "" then
		profileUi.LookupProfile(profileUi.LookupBox.Text)
	end
end)

profileUi.RankingRefreshButton.MouseButton1Click:Connect(function()
	profileUi.RefreshLeaderboards(true)
end)

tradeUi.RequestButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tradeRemote:InvokeServer("RequestTrade", {
			TargetUserId = selectedTradeTargetUserId or tradeUi.TargetBox.Text,
		})
	end)

	rollUi.StatusLabel.Text = success and response and response.Message or "Trade request failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
end)

tradeUi.AcceptButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tradeRemote:InvokeServer("RespondTradeRequest", {
			Accepted = true,
		})
	end)

	rollUi.StatusLabel.Text = success and response and response.Message or "Trade accept failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
end)

tradeUi.DeclineButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tradeRemote:InvokeServer("RespondTradeRequest", {
			Accepted = false,
		})
	end)

	rollUi.StatusLabel.Text = success and response and response.Message or "Trade decline failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
end)

tradeUi.UpdateOfferButton.MouseButton1Click:Connect(function()
	tradeFns.PushOfferUpdate()
end)

tradeUi.AcceptFinalButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tradeRemote:InvokeServer("AcceptTrade", {})
	end)

	rollUi.StatusLabel.Text = success and response and response.Message or "Trade accept failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
end)

tradeUi.CancelButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tradeRemote:InvokeServer("CancelTrade", {})
	end)

	rollUi.StatusLabel.Text = success and response and response.Message or "Trade cancel failed."
	rollUi.StatusLabel.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
end)

tradeUi.OfferShardsBox:GetPropertyChangedSignal("Text"):Connect(function()
	tradeOfferDirty = true
	tradeFns.ScheduleOfferAutoSync()
end)

tradeUi.OfferJJKBox:GetPropertyChangedSignal("Text"):Connect(function()
	tradeOfferDirty = true
	tradeFns.ScheduleOfferAutoSync()
end)

dungeonUi.StartButton.MouseButton1Click:Connect(function()
	selectedDungeonTargetUnitId = nil
	invokeDungeonAction("StartBattle", {
		StageId = dungeonUi.SelectedStageId or "",
	})
end)

dungeonUi.BestButton.MouseButton1Click:Connect(function()
	invokeDungeonAction("AutoTeam", {})
end)

dungeonUi.PrevStageButton.MouseButton1Click:Connect(function()
	local dungeonState = selfState and selfState.DungeonState or nil
	if dungeonState and dungeonState.HasActiveBattle then
		return
	end
	dungeonUi.StepStage(-1)
	updateDungeonView()
end)

dungeonUi.NextStageButton.MouseButton1Click:Connect(function()
	local dungeonState = selfState and selfState.DungeonState or nil
	if dungeonState and dungeonState.HasActiveBattle then
		return
	end
	dungeonUi.StepStage(1)
	updateDungeonView()
end)

dungeonUi.AttackButton.MouseButton1Click:Connect(function()
	invokeDungeonAction("NormalAttack", {
		TargetUnitId = selectedDungeonTargetUnitId,
	})
end)

dungeonUi.SkillButton.MouseButton1Click:Connect(function()
	invokeDungeonAction("UseSkill", {
		TargetUnitId = selectedDungeonTargetUnitId,
	})
end)

dungeonUi.CancelButton.MouseButton1Click:Connect(function()
	selectedDungeonTargetUnitId = nil
	invokeDungeonAction("CancelBattle", {})
end)

for modeName, button in pairs(raidUi.ModeButtons) do
	button.MouseButton1Click:Connect(function()
		selectedRaidMode = modeName
		if selfState and selfState.RaidState and selfState.RaidState.CurrentRaid then
			invokeRaidAction("SetMode", {
				ModeName = modeName,
			})
		else
			updateRaidView()
		end
	end)
end

for raidDefinitionId, button in pairs(raidUi.DefinitionButtons) do
	button.MouseButton1Click:Connect(function()
		raidUi.SelectedDefinitionId = raidDefinitionId
		local currentRaid = selfState and selfState.RaidState and selfState.RaidState.CurrentRaid or nil
		if currentRaid and currentRaid.IsLeader and (not currentRaid.Battle or currentRaid.Battle.HasActiveBattle == false) then
			invokeRaidAction("SetRaidDefinition", {
				RaidDefinitionId = raidDefinitionId,
			})
		else
			updateRaidView()
		end
	end)
end

raidUi.CreateButton.MouseButton1Click:Connect(function()
	invokeRaidAction("CreateRaid", {
		ModeName = selectedRaidMode,
		RaidDefinitionId = raidUi.SelectedDefinitionId,
	})
end)

raidUi.JoinButton.MouseButton1Click:Connect(function()
	if not selectedRaidLobbyId then
		rollUi.StatusLabel.Text = "Select a raid lobby first."
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		return
	end
	invokeRaidAction("JoinRaid", {
		RaidId = selectedRaidLobbyId,
	})
end)

raidUi.StartButton.MouseButton1Click:Connect(function()
	invokeRaidAction("StartRaid", {})
end)

raidUi.LeaveButton.MouseButton1Click:Connect(function()
	local currentRaid = selfState and selfState.RaidState and selfState.RaidState.CurrentRaid or nil
	if currentRaid and currentRaid.IsLeader then
		invokeRaidAction("CancelRaid", {})
	else
		invokeRaidAction("LeaveRaid", {})
	end
end)

raidUi.AttackButton.MouseButton1Click:Connect(function()
	invokeRaidAction("NormalAttack", {})
end)

raidUi.SkillButton.MouseButton1Click:Connect(function()
	invokeRaidAction("UseSkill", {})
end)

for formatName, button in pairs(pvpUi.FormatButtons) do
	button.MouseButton1Click:Connect(function()
		selectedPvpFormat = formatName
		local effectiveLoadoutSize = pvpConfig.GetLoadoutSize and pvpConfig.GetLoadoutSize(selectedPvpFormat) or pvpConfig.LoadoutSize or 3
		if selectedPvpLoadoutSlotIndex > effectiveLoadoutSize then
			selectedPvpLoadoutSlotIndex = 1
		end
		updatePvpView()
	end)
end

seasonPassUi.ClaimAllButton.MouseButton1Click:Connect(function()
	invokeSeasonPassAction("ClaimAll", {})
end)

seasonPassUi.ModeSeasonButton.MouseButton1Click:Connect(function()
	seasonPassUi.Mode = "Season"
	seasonPassUi.UpdateView()
end)

seasonPassUi.ModeBeginnerButton.MouseButton1Click:Connect(function()
	seasonPassUi.Mode = "Beginner"
	seasonPassUi.UpdateView()
end)

seasonPassUi.BeginnerClaimButton.MouseButton1Click:Connect(function()
	invokeSeasonPassAction("ClaimBeginnerCompletion", {})
end)

pvpUi.QueueButton.MouseButton1Click:Connect(function()
	local pvpState = selfState and selfState.PvpState or nil
	if pvpState and pvpState.QueuedForBattle then
		invokePvpAction("LeaveQueue", {})
	else
		invokePvpAction("QueueBattle", {
			Format = selectedPvpFormat,
		})
	end
end)

pvpUi.CreatePrivateButton.MouseButton1Click:Connect(function()
	invokePvpAction("CreatePrivate", {
		Format = selectedPvpFormat,
		Password = pvpUi.PasswordBox.Text,
	})
end)

pvpUi.JoinButton.MouseButton1Click:Connect(function()
	if not selectedPvpLobbyId then
		rollUi.StatusLabel.Text = uiText.Text("\u{307E}\u{305A}\u{306F}PVP\u{30ED}\u{30D3}\u{30FC}\u{3092}\u{9078}\u{3093}\u{3067}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Select a PVP lobby first.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		return
	end
	invokePvpAction("JoinPrivate", {
		PvpLobbyId = selectedPvpLobbyId,
		Password = pvpUi.PasswordBox.Text,
	})
end)

pvpUi.StartButton.MouseButton1Click:Connect(function()
	local pvpState = selfState and selfState.PvpState or nil
	local currentLobby = pvpState and pvpState.CurrentLobby or nil
	if currentLobby then
		local canStartPrivate = currentLobby.LobbyType == "Private"
			and currentLobby.IsLeader
			and (not currentLobby.Battle or not currentLobby.Battle.HasActiveBattle)
			and (currentLobby.MemberCount or 0) >= (currentLobby.Capacity or 2)
		if canStartPrivate then
			invokePvpAction("StartPrivate", {})
		elseif currentLobby.LobbyType == "Private" and currentLobby.IsLeader and (not currentLobby.Battle or not currentLobby.Battle.HasActiveBattle) then
			invokePvpAction("CancelPrivate", {})
		else
			invokePvpAction("LeaveLobby", {})
		end
		return
	end
	if pvpState and pvpState.QueuedForBattle then
		invokePvpAction("LeaveQueue", {})
		return
	end
	invokePvpAction("AutoLoadout", {})
end)

for index, cardRef in ipairs(pvpUi.SelectedCardRefs) do
	cardRef.Root.MouseButton1Click:Connect(function()
		selectedPvpLoadoutSlotIndex = index
		updatePvpView()
	end)
end

for _, cardRef in ipairs(pvpUi.OpponentBattleCardRefs) do
	cardRef.Root.MouseButton1Click:Connect(function()
		local currentBattle = selfState and selfState.PvpState and selfState.PvpState.CurrentLobby and selfState.PvpState.CurrentLobby.Battle or nil
		if not currentBattle or not currentBattle.HasActiveBattle then
			return
		end
		if cardRef.UnitId then
			selectedPvpTargetUnitId = cardRef.UnitId
			updatePvpView()
		end
	end)
end

pvpUi.AttackButton.MouseButton1Click:Connect(function()
	invokePvpAction("NormalAttack", {
		TargetUnitId = selectedPvpTargetUnitId,
	})
end)

pvpUi.SkillButton.MouseButton1Click:Connect(function()
	invokePvpAction("UseSkill", {
		TargetUnitId = selectedPvpTargetUnitId,
	})
end)

for index, cardRef in ipairs(dungeonUi.PlayerCardRefs) do
	if cardRef.Root:IsA("TextButton") then
		cardRef.Root.MouseButton1Click:Connect(function()
			local dungeonState = selfState and selfState.DungeonState
			if not dungeonState or dungeonState.HasActiveBattle then
				return
			end

			selectedDungeonTeamSlotIndex = index
			updateDungeonView()
		end)
	end
end

for _, cardRef in ipairs(dungeonUi.EnemyCardRefs) do
	if cardRef.Root:IsA("TextButton") then
		cardRef.Root.MouseButton1Click:Connect(function()
			local dungeonState = selfState and selfState.DungeonState
			if not dungeonState or not dungeonState.HasActiveBattle then
				return
			end

			if cardRef.UnitId then
				selectedDungeonTargetUnitId = cardRef.UnitId
				updateDungeonView()
			end
		end)
	end
end

do
	local holdToken = 0
	local function beginSkillHold()
		holdToken += 1
		local token = holdToken
		task.delay(0.45, function()
			if token ~= holdToken then
				return
			end
			local skillName, skillDescription = getDungeonSkillPreviewInfo()
			if skillName and skillDescription and skillDescription ~= "" then
				showSystemMessage(skillName, skillDescription, Color3.fromRGB(168, 85, 247))
			end
		end)
	end

	local function endSkillHold()
		holdToken += 1
	end

	dungeonUi.SkillButton.MouseButton1Down:Connect(beginSkillHold)
	dungeonUi.SkillButton.MouseButton1Up:Connect(endSkillHold)
	dungeonUi.SkillButton.MouseLeave:Connect(endSkillHold)
	dungeonUi.SkillButton.TouchLongPress:Connect(function(_, state)
		if state == Enum.UserInputState.Begin then
			local skillName, skillDescription = getDungeonSkillPreviewInfo()
			if skillName and skillDescription and skillDescription ~= "" then
				showSystemMessage(skillName, skillDescription, Color3.fromRGB(168, 85, 247))
			end
		end
	end)
end

do
	local holdToken = 0
	local function beginSkillHold()
		holdToken += 1
		local token = holdToken
		task.delay(0.45, function()
			if token ~= holdToken then
				return
			end
			local skillName, skillDescription = getPvpSkillPreviewInfo()
			if skillName and skillDescription and skillDescription ~= "" then
				showSystemMessage(skillName, skillDescription, Color3.fromRGB(168, 85, 247))
			end
		end)
	end

	local function endSkillHold()
		holdToken += 1
	end

	pvpUi.SkillButton.MouseButton1Down:Connect(beginSkillHold)
	pvpUi.SkillButton.MouseButton1Up:Connect(endSkillHold)
	pvpUi.SkillButton.MouseLeave:Connect(endSkillHold)
	pvpUi.SkillButton.TouchLongPress:Connect(function(_, state)
		if state == Enum.UserInputState.Begin then
			local skillName, skillDescription = getPvpSkillPreviewInfo()
			if skillName and skillDescription and skillDescription ~= "" then
				showSystemMessage(skillName, skillDescription, Color3.fromRGB(168, 85, 247))
			end
		end
	end)
end

do
	local holdToken = 0
	local function beginSkillHold()
		holdToken += 1
		local token = holdToken
		task.delay(0.45, function()
			if token ~= holdToken then
				return
			end
			local skillName, skillDescription = getRaidSkillPreviewInfo()
			if skillName and skillDescription and skillDescription ~= "" then
				showSystemMessage(skillName, skillDescription, Color3.fromRGB(168, 85, 247))
			end
		end)
	end

	local function endSkillHold()
		holdToken += 1
	end

	raidUi.SkillButton.MouseButton1Down:Connect(beginSkillHold)
	raidUi.SkillButton.MouseButton1Up:Connect(endSkillHold)
	raidUi.SkillButton.MouseLeave:Connect(endSkillHold)
	raidUi.SkillButton.TouchLongPress:Connect(function(_, state)
		if state == Enum.UserInputState.Begin then
			local skillName, skillDescription = getRaidSkillPreviewInfo()
			if skillName and skillDescription and skillDescription ~= "" then
				showSystemMessage(skillName, skillDescription, Color3.fromRGB(168, 85, 247))
			end
		end
	end)
end

local function requestRoll(rollMode)
	if isRolling then
		return false
	end
	if rollMode == "Sukuna" and (not selfState or not selfState.Profile or not selfState.Profile.SukunaRollReady) then
		return false
	end
	if rollMode == "Lelouch" and (not selfState or not selfState.Profile or not selfState.Profile.LelouchRollReady) then
		return false
	end

	setRollingState(true)
	rollUi.StatusLabel.Text = ""
	rollUi.NameLabel.Text = rollMode == "Sukuna" and "Sukuna Roll..."
		or (rollMode == "Lelouch" and "Lelouch Roll..." or "Rolling...")
	rollUi.NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	rollUi.ChanceLabel.Text = "Chance: ..."
	setQuote("", false)

	local success, response = pcall(function()
		return rollRemote:InvokeServer(rollMode)
	end)

	if not success or not response or not response.Success then
		setRollingState(false)
		rollUi.StatusLabel.Text = response and response.Message
			or (rollMode == "Sukuna" and "Sukuna roll failed."
			or (rollMode == "Lelouch" and "Lelouch roll failed." or "Roll request failed."))
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		rollUi.NameLabel.Text = "Roll failed"
		rollUi.ChanceLabel.Text = "Chance: -"
		return false
	end

	response = uiText.LocalizeRollResponse(response)

	if not (quickRollEnabled and selfState and selfState.Profile and selfState.Profile.HasQuickRoll) then
		rollFlowModule.AnimateReel(response)
	end
	if response.CinematicId then
		rollFns.PlayRareCinematic(response)
	end
	rollFns.ApplyResult(response)

	if response.State then
		selfState = response.State
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
		profileUi.ShowNewTitleMessages(response.State)
	end

	setRollingState(false)
	return true
end

rollFns.ToggleAutoRoll = function()
	if not selfState or not selfState.Profile or not selfState.Profile.HasAutoRoll then
		autoRollEnabled = false
		rollUi.StatusLabel.Text = uiText.Text("\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{306F}\u{30B2}\u{30FC}\u{30E0}\u{30D1}\u{30B9}\u{3067}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Auto Roll unlocks from the game pass.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		updateRollHeader()
		return
	end

	rollFns.SetCurrentTab("Roll")
	autoRollEnabled = not autoRollEnabled
	rollUi.StatusLabel.Text = autoRollEnabled
		and uiText.Text("\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{3092}ON\u{306B}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Auto Roll enabled.")
		or uiText.Text("\u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB}\u{3092}OFF\u{306B}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Auto Roll disabled.")
	rollUi.StatusLabel.TextColor3 = autoRollEnabled and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(148, 163, 184)
	updateRollHeader()
	applyResponsiveLayout(workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720))
end

rollFns.ToggleQuickRoll = function()
	if not selfState or not selfState.Profile or not selfState.Profile.HasQuickRoll then
		quickRollEnabled = false
		rollUi.StatusLabel.Text = uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}\u{306F}\u{8AB2}\u{91D1}\u{3067}\u{89E3}\u{653E}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}", "Quick Roll unlocks from premium purchase.")
		rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		updateRollHeader()
		return
	end

	quickRollEnabled = not quickRollEnabled
	rollUi.StatusLabel.Text = quickRollEnabled
		and uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}\u{3092}ON\u{306B}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Quick Roll enabled.")
		or uiText.Text("\u{30AF}\u{30A4}\u{30C3}\u{30AF}\u{30ED}\u{30FC}\u{30EB}\u{3092}OFF\u{306B}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Quick Roll disabled.")
	rollUi.StatusLabel.TextColor3 = quickRollEnabled and Color3.fromRGB(196, 181, 253) or Color3.fromRGB(148, 163, 184)
	updateRollHeader()
end

rollUi.RollButton.MouseButton1Click:Connect(function()
	requestRoll(nil)
end)

rollUi.SukunaButton.MouseButton1Click:Connect(function()
	requestRoll("Sukuna")
end)

rollUi.LelouchButton.MouseButton1Click:Connect(function()
	requestRoll("Lelouch")
end)

rollUi.AutoRollButton.MouseButton1Click:Connect(function()
	rollFns.ToggleAutoRoll()
end)

rollUi.RollDockAutoButton.MouseButton1Click:Connect(function()
	rollFns.ToggleAutoRoll()
end)

rollUi.RollDockQuickButton.MouseButton1Click:Connect(function()
	rollFns.ToggleQuickRoll()
end)

rollUi.RollDockRollButton.MouseButton1Click:Connect(function()
	rollFns.SetCurrentTab("Roll")
	requestRoll(nil)
end)

task.spawn(function()
	while screenGui.Parent do
		task.wait(0.25)
		if autoRollEnabled
			and not isRolling
			and currentTab == "Roll"
			and selfState
			and selfState.Profile
			and selfState.Profile.HasAutoRoll
			and not (selfState.Profile.Tutorial and selfState.Profile.Tutorial.Active)
		then
			requestRoll(nil)
			task.wait(math.max(config.RollCooldown or 1, 0.5) + 0.15)
		elseif autoRollEnabled and (not selfState or not selfState.Profile or not selfState.Profile.HasAutoRoll) then
			autoRollEnabled = false
			updateRollHeader()
		end
	end
end)

MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, _, isPurchased)
	if userId == localPlayer.UserId and isPurchased then
		task.delay(0.5, rollFns.FetchState)
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, _, wasPurchased)
	if player == localPlayer and wasPurchased then
		task.spawn(function()
			local success, response = pcall(function()
				return purchaseRemote:InvokeServer("__SYNC_PREMIUM__", "")
			end)
			if success and response and response.Success and response.State then
				selfState = response.State
				eventStateUpdatedAt = os.clock()
				updateStateDrivenViews()
				profileUi.ShowNewTitleMessages(response.State)
				rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{8AB2}\u{91D1}\u{7279}\u{5178}\u{3092}\u{53CD}\u{6620}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Premium ownership synced.")
				rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
			end
		end)
	end
end)

rollUi.WorldDialogEvent.Event:Connect(function(dialogId)
	rollFns.ShowWorldDialog(dialogId)
end)
end

rollFns.BindClientEvents()

stateUpdatedRemote.OnClientEvent:Connect(function(newState)
	if newState and newState.Success then
		setSelfState(newState)
		eventStateUpdatedAt = os.clock()
		updateStateDrivenViews()
		profileUi.ShowNewTitleMessages(newState)
	end
end)

Players.PlayerAdded:Connect(function()
	tradeFns.RebuildTargetList()
	profileUi.RebuildOnlinePlayers()
end)

Players.PlayerRemoving:Connect(function(player)
	if selectedTradeTargetUserId == player.UserId then
		selectedTradeTargetUserId = nil
		tradeUi.TargetBox.Text = ""
	end
	tradeFns.RebuildTargetList()
	profileUi.RebuildOnlinePlayers()
end)

if config.IsAdminUserId and config.IsAdminUserId(localPlayer.UserId) then
	localPlayer.Chatted:Connect(function(message)
		local normalizedMessage = string.lower(tostring(message or ""))
		local previewModelNameByToken = {
			dio = "DIO",
			dion = "DIO",
			gin = "Gin",
			white = "IchigoWhite",
			hollow = "IchigoWhite",
			ichigowhite = "IchigoWhite",
			lelouch = "Lelouch",
			lucius = "Lelouch",
		}

		if string.sub(normalizedMessage, 1, 24) ~= "!anime previewcinematic " and string.sub(normalizedMessage, 1, 19) ~= "!anime previewroll " then
			return
		end

		local args = string.split(tostring(message or ""), " ")
		local targetToken = string.lower(tostring(args[3] or ""))
		local modelName = previewModelNameByToken[targetToken]
		if not modelName then
			return
		end

		if rollFlowModule and type(rollFlowModule.PlayRareCinematic) == "function" then
			rollFlowModule.PlayRareCinematic({
				CinematicId = modelName,
				ModelName = modelName,
				DisplayName = uiText.GetCharacterDisplayName(modelName, modelName),
				Preview = true,
			})
		end
	end)
end

systemMessageRemote.OnClientEvent:Connect(function(messageData)
	if type(messageData) == "table" and messageData.CinematicId then
		messageData.DisplayName = uiText.GetCharacterDisplayName(messageData.ModelName or messageData.CinematicId, messageData.DisplayName or messageData.ModelName or messageData.CinematicId)
		rollFns.PlayRareCinematic(messageData)
		return
	end
	if type(messageData) == "table" then
		showSystemMessage(messageData.Title, messageData.Body, messageData.Color)
	end
end)

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateUiScale)

RunService.RenderStepped:Connect(function(deltaTime)
	if displayedModel then
		rotationAngle += deltaTime * math.rad(22)
		displayedModel:PivotTo(CFrame.Angles(0, rotationAngle, 0))
	end

	updateUiScale()
	updateEventView()
end)

rollFns.RunStartup = function()
	rollFns.EnsureInitialState()
	updatesFns.RebuildView()
	tradeFns.RebuildTargetList()
	profileUi.RebuildOnlinePlayers()
	updateUiScale()
	rollFns.SetCurrentTab("Roll")
	playBgmTrack(1)

	local baseCharacters = config.GetCharacters()
	if #baseCharacters > 0 and (not selfState or not selfState.Profile or selfState.Profile.EquippedModelName == "") then
		local firstCharacter = baseCharacters[1]
		local firstCharacterDisplayName = uiText.GetCharacterDisplayName(firstCharacter.ModelName, firstCharacter.DisplayName)
		showModel(firstCharacter.ModelName, firstCharacterDisplayName)
		rollUi.NameLabel.Text = firstCharacterDisplayName
		rollUi.NameLabel.TextColor3 = getRarityColor(firstCharacter.Rarity)
		rollUi.DisplayStroke.Color = getRarityColor(firstCharacter.Rarity)
	end
end

rollFns.RunStartup()


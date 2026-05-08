local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function waitForChildOrError(parent, childName, timeout)
	local child = parent:WaitForChild(childName, timeout or 15)
	if not child then
		error(("Missing required object '%s' under %s"):format(childName, parent:GetFullName()))
	end
	return child
end

local config = require(waitForChildOrError(ReplicatedStorage, "AnimeSkinConfig"))
local localizationConfig = require(waitForChildOrError(ReplicatedStorage, "LocalizationConfig"))

local remotesFolder = waitForChildOrError(ReplicatedStorage, "Remotes")
local stateRemote = waitForChildOrError(remotesFolder, config.StateRemoteFunctionName)
local stateUpdatedRemote = waitForChildOrError(remotesFolder, config.StateUpdatedRemoteEventName)
local tutorialRemote = waitForChildOrError(remotesFolder, config.TutorialRemoteFunctionName)
local codeRemote = waitForChildOrError(remotesFolder, config.CodeRemoteFunctionName)
local rollRemote = waitForChildOrError(remotesFolder, config.RemoteFunctionName)

local selfState = nil
local currentLanguage = localizationConfig.GetLanguageFromLocale(
	(function()
		local localeId = ""
		pcall(function()
			localeId = LocalizationService.RobloxLocaleId or ""
		end)
		pcall(function()
			if localeId == "" then
				localeId = LocalizationService.SystemLocaleId or ""
			end
		end)
		return localeId
	end)(),
	nil
)
local codePanelOpen = false
local tutorialPanelOpen = false
local getLanguage

local function create(instanceType, properties)
	local instance = Instance.new(instanceType)
	for key, value in pairs(properties) do
		instance[key] = value
	end
	return instance
end

local function getCharacterDisplayName(modelName, fallback)
	local entry = config.GetCharacterByModelName(modelName)
	return localizationConfig.Pick(entry, "DisplayName", currentLanguage, fallback or modelName or "")
end

local screenGui = create("ScreenGui", {
	Name = "AnimeTutorialCodeGui",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	Parent = playerGui,
})

local function getMainGuiRoot()
	local mainGui = playerGui:FindFirstChild("AnimeSkinRollGui")
	if not mainGui then
		return nil, nil
	end
	local rootFrame = mainGui:FindFirstChild("Root")
	return mainGui, rootFrame
end

local tutorialHighlightRefs = {}

local function clearTutorialHighlights()
	for _, instance in ipairs(tutorialHighlightRefs) do
		if instance and instance.Parent then
			instance:Destroy()
		end
	end
	tutorialHighlightRefs = {}
end

local function openProfileTabForTutorial()
	local mainGui, rootFrame = getMainGuiRoot()
	if not mainGui or not rootFrame then
		return false
	end

	local profilePanel = rootFrame:FindFirstChild("ProfilePanel", true)
	if not profilePanel or not profilePanel.Parent then
		return false
	end

	for _, child in ipairs(profilePanel.Parent:GetChildren()) do
		if child:IsA("Frame") and string.find(child.Name or "", "Panel", 1, true) then
			child.Visible = child == profilePanel
		end
	end

	for _, child in ipairs(rootFrame:GetChildren()) do
		if child:IsA("TextButton") then
			local targetText = string.upper(child.Text or "")
			if targetText == "PROFILE" or child.Text == "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}" then
				child.BackgroundColor3 = Color3.fromRGB(79, 70, 229)
			elseif child.Text ~= "INVENTORY" and child.Text ~= "\u{30A4}\u{30F3}\u{30D9}\u{30F3}\u{30C8}\u{30EA}" then
				child.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
			end
		end
	end

	return true
end

local function highlightTutorialEquipButton()
	clearTutorialHighlights()

	local mainGui = getMainGuiRoot()
	if not mainGui then
		return false
	end

	local luffyDisplayName = getCharacterDisplayName("Luffy", "Captain Lufi")
	local profilePanel = mainGui:FindFirstChild("ProfilePanel", true)
	if not profilePanel then
		return false
	end

	for _, descendant in ipairs(profilePanel:GetDescendants()) do
		if descendant:IsA("TextLabel") and descendant.Text == luffyDisplayName then
			local row = descendant.Parent
			if row and row:IsA("Frame") then
				local equipButton = row:FindFirstChildWhichIsA("TextButton")
				if equipButton and string.upper(equipButton.Text or "") ~= "EQUIPPED" then
					local rowStroke = create("UIStroke", {
						Color = Color3.fromRGB(250, 204, 21),
						Thickness = 2,
						Transparency = 0,
						Parent = row,
					})
					local buttonStroke = create("UIStroke", {
						Color = Color3.fromRGB(250, 204, 21),
						Thickness = 2,
						Transparency = 0,
						Parent = equipButton,
					})
					local hint = create("TextLabel", {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -12, 0, -20),
						Size = UDim2.fromOffset(118, 18),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBlack,
						Text = getLanguage() == "en" and "TAP EQUIP" or "\u{3053}\u{3053}\u{3092}\u{62BC}\u{3059}",
						TextColor3 = Color3.fromRGB(250, 204, 21),
						TextSize = 11,
						TextXAlignment = Enum.TextXAlignment.Right,
						Parent = row,
					})
					equipButton.BackgroundColor3 = Color3.fromRGB(234, 179, 8)
					tutorialHighlightRefs = { rowStroke, buttonStroke, hint }
					return true
				end
			end
		end
	end

	return false
end

local topBar = create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -28, 0, 102),
	Size = UDim2.fromOffset(214, 40),
	BackgroundTransparency = 1,
	Parent = screenGui,
})

local function createMiniButton(parent, positionX, text)
	local button = create("TextButton", {
		Position = UDim2.fromOffset(positionX, 0),
		Size = UDim2.fromOffset(66, 34),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(30, 41, 59),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 11,
		Parent = parent,
	})

	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = button,
	})

	return button
end

local guideButton = createMiniButton(topBar, 0, "GUIDE")
local codeButton = createMiniButton(topBar, 74, "CODE")
local langButton = createMiniButton(topBar, 148, "JA")

local codePanel = create("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 360, 0, 148),
	Size = UDim2.fromOffset(320, 220),
	BackgroundColor3 = Color3.fromRGB(10, 14, 27),
	BorderSizePixel = 0,
	Parent = screenGui,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 18),
	Parent = codePanel,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.2,
	Transparency = 0.18,
	Parent = codePanel,
})

local codeTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 16),
	Size = UDim2.new(1, -36, 0, 24),
	Font = Enum.Font.GothamBlack,
	Text = "\u{30B3}\u{30FC}\u{30C9}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = codePanel,
})

local codeHint = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 46),
	Size = UDim2.new(1, -36, 0, 34),
	Font = Enum.Font.Gotham,
	Text = "\u{30B3}\u{30FC}\u{30C9}\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{5831}\u{916C}\u{3092}\u{53D7}\u{3051}\u{53D6}\u{308D}\u{3046}\u{3002}",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 13,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = codePanel,
})

local codeBox = create("TextBox", {
	Position = UDim2.fromOffset(18, 92),
	Size = UDim2.new(1, -36, 0, 40),
	BackgroundColor3 = Color3.fromRGB(30, 41, 59),
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	PlaceholderText = "WELCOME",
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Parent = codePanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = codeBox,
})

local codeRedeemButton = create("TextButton", {
	Position = UDim2.fromOffset(18, 144),
	Size = UDim2.new(1, -36, 0, 38),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(59, 130, 246),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "\u{53D7}\u{3051}\u{53D6}\u{308B}",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 14,
	Parent = codePanel,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 12),
	Parent = codeRedeemButton,
})

local codeStatus = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 188),
	Size = UDim2.new(1, -36, 0, 20),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(148, 163, 184),
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = codePanel,
})

local tutorialOverlay = create("Frame", {
	Visible = false,
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.32,
	Size = UDim2.fromScale(1, 1),
	Parent = screenGui,
})

local tutorialCard = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(540, 300),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BorderSizePixel = 0,
	Parent = tutorialOverlay,
})

create("UICorner", {
	CornerRadius = UDim.new(0, 22),
	Parent = tutorialCard,
})

create("UIStroke", {
	Color = Color3.fromRGB(99, 102, 241),
	Thickness = 1.4,
	Transparency = 0.18,
	Parent = tutorialCard,
})

local tutorialTitle = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(24, 20),
	Size = UDim2.new(1, -48, 0, 28),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = tutorialCard,
})

local tutorialBody = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(24, 60),
	Size = UDim2.new(1, -48, 0, 126),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = Color3.fromRGB(226, 232, 240),
	TextSize = 16,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = tutorialCard,
})

local tutorialProgress = create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(24, 192),
	Size = UDim2.new(1, -48, 0, 20),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(103, 232, 249),
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = tutorialCard,
})

local tutorialActionButton = create("TextButton", {
	Position = UDim2.fromOffset(24, 230),
	Size = UDim2.new(0.5, -30, 0, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(79, 70, 229),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	Parent = tutorialCard,
})

local tutorialSkipButton = create("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -24, 0, 230),
	Size = UDim2.new(0.5, -30, 0, 42),
	AutoButtonColor = false,
	BackgroundColor3 = Color3.fromRGB(220, 38, 38),
	BorderSizePixel = 0,
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 15,
	Parent = tutorialCard,
})

for _, button in ipairs({ tutorialActionButton, tutorialSkipButton }) do
	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = button,
	})
end

local function setCodePanelOpen(open)
	codePanelOpen = open
	local compact = UserInputService.TouchEnabled
	local targetPosition
	if compact then
		codePanel.AnchorPoint = Vector2.new(0, 0)
		targetPosition = open and UDim2.new(0, 10, 0, 274) or UDim2.new(0, -312, 0, 274)
	else
		codePanel.AnchorPoint = Vector2.new(1, 0)
		targetPosition = open and UDim2.new(1, -20, 0, 148) or UDim2.new(1, 360, 0, 148)
	end
	codePanel:TweenPosition(targetPosition, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.22, true)
end

local function updateCompactTopBarLayout()
	local compact = UserInputService.TouchEnabled
	topBar.AnchorPoint = compact and Vector2.new(0, 0) or Vector2.new(1, 0)
	topBar.Position = compact and UDim2.new(0, 10, 0, 154) or UDim2.new(1, -28, 0, 102)
	topBar.Size = compact and UDim2.fromOffset(66, 106) or UDim2.fromOffset(214, 40)

	local miniWidth = compact and 66 or 66
	local miniHeight = compact and 30 or 34
	local miniGap = compact and 8 or 8

	if compact then
		guideButton.Position = UDim2.fromOffset(0, 0)
		codeButton.Position = UDim2.fromOffset(0, miniHeight + miniGap)
		langButton.Position = UDim2.fromOffset(0, (miniHeight + miniGap) * 2)
	else
		guideButton.Position = UDim2.fromOffset(0, 0)
		codeButton.Position = UDim2.fromOffset(miniWidth + miniGap, 0)
		langButton.Position = UDim2.fromOffset((miniWidth + miniGap) * 2, 0)
	end
	guideButton.Size = UDim2.fromOffset(miniWidth, miniHeight)
	codeButton.Size = UDim2.fromOffset(miniWidth, miniHeight)
	langButton.Size = UDim2.fromOffset(miniWidth, miniHeight)

	guideButton.TextSize = compact and 10 or 11
	codeButton.TextSize = compact and 10 or 11
	langButton.TextSize = compact and 10 or 11

	codePanel.Size = compact and UDim2.fromOffset(300, 212) or UDim2.fromOffset(320, 220)
	if not codePanelOpen then
		codePanel.AnchorPoint = compact and Vector2.new(0, 0) or Vector2.new(1, 0)
		codePanel.Position = compact and UDim2.new(0, -312, 0, 274) or UDim2.new(1, 360, 0, 148)
	end

	tutorialCard.Size = compact and UDim2.new(1, -28, 0, 284) or UDim2.fromOffset(540, 300)
	tutorialTitle.TextSize = compact and 21 or 24
	tutorialBody.TextSize = compact and 15 or 16
end

getLanguage = function()
	if selfState and selfState.Profile and selfState.Profile.Language == "en" then
		return "en"
	end
	return currentLanguage
end

local function localizeStaticTexts()
	local mainGui = getMainGuiRoot()
	if not mainGui then
		return
	end
	local targetLanguage = getLanguage()
	local staticMap = localizationConfig.GetStaticMap()
	for _, descendant in ipairs(mainGui:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			local mapping = staticMap[descendant.Text]
			if mapping then
				descendant.Text = mapping[targetLanguage] or descendant.Text
			else
				for _, variant in pairs(staticMap) do
					if descendant.Text == variant.ja or descendant.Text == variant.en then
						descendant.Text = variant[targetLanguage] or descendant.Text
						break
					end
				end
			end
		end
	end
end

local function updateLanguageUi()
	local targetLanguage = getLanguage()
	currentLanguage = targetLanguage
	langButton.Text = targetLanguage == "en" and "EN" or "JA"
	codeTitle.Text = targetLanguage == "en" and "Codes" or "\u{30B3}\u{30FC}\u{30C9}"
	codeHint.Text = targetLanguage == "en"
		and "Enter a gift code to receive rewards."
		or "\u{30B3}\u{30FC}\u{30C9}\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{5831}\u{916C}\u{3092}\u{53D7}\u{3051}\u{53D6}\u{308D}\u{3046}\u{3002}"
	codeRedeemButton.Text = targetLanguage == "en" and "Redeem" or "\u{53D7}\u{3051}\u{53D6}\u{308B}"
	guideButton.Text = targetLanguage == "en" and "GUIDE" or "\u{6848}\u{5185}"
	codeButton.Text = targetLanguage == "en" and "CODE" or "\u{30B3}\u{30FC}\u{30C9}"
	localizeStaticTexts()
end

local function updateTutorialUi()
	local tutorialState = selfState and selfState.TutorialState or nil
	if not tutorialState then
		tutorialOverlay.Visible = false
		return
	end

	tutorialPanelOpen = tutorialState.Active == true or tutorialPanelOpen
	tutorialOverlay.Visible = tutorialState.Active == true
	if not tutorialOverlay.Visible then
		clearTutorialHighlights()
		return
	end

	local stepKey = tutorialState.Step or "ForceRoll"
	if stepKey ~= "EquipProfile" then
		clearTutorialHighlights()
	end
	local localizedStep = localizationConfig.GetTutorialStep(stepKey, getLanguage())
	tutorialTitle.Text = localizedStep and localizedStep.Title or "Tutorial"
	tutorialBody.Text = localizedStep and localizedStep.Body or ""
	if stepKey == "RollThree" then
		local suffix = getLanguage() == "en"
			and ("Remaining rolls: " .. tostring(tutorialState.RollsRemaining or 0))
			or ("\u{6B8B}\u{308A}\u{30ED}\u{30FC}\u{30EB}\u{56DE}\u{6570}: " .. tostring(tutorialState.RollsRemaining or 0))
		tutorialProgress.Text = suffix
	else
		tutorialProgress.Text = tutorialState.RewardsClaimed
			and (getLanguage() == "en" and "First-clear rewards already claimed." or "\u{521D}\u{56DE}\u{5831}\u{916C}\u{306F}\u{53D7}\u{3051}\u{53D6}\u{308A}\u{6E08}\u{307F}\u{3067}\u{3059}\u{3002}")
			or (getLanguage() == "en" and "First-clear rewards are still available." or "\u{521D}\u{56DE}\u{5831}\u{916C}\u{3092}\u{307E}\u{3060}\u{53D7}\u{3051}\u{53D6}\u{3063}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}")
	end

	if stepKey == "ForceRoll" then
		tutorialActionButton.Active = true
		tutorialActionButton.BackgroundColor3 = Color3.fromRGB(79, 70, 229)
		tutorialActionButton.Text = getLanguage() == "en" and "Tutorial Roll" or "\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{30ED}\u{30FC}\u{30EB}"
	elseif stepKey == "EquipProfile" then
		tutorialActionButton.Active = true
		tutorialActionButton.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
		tutorialActionButton.Text = getLanguage() == "en" and "Open Profile" or "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{958B}\u{304F}"
		openProfileTabForTutorial()
		highlightTutorialEquipButton()
	elseif stepKey == "RollThree" then
		tutorialActionButton.Active = true
		tutorialActionButton.BackgroundColor3 = Color3.fromRGB(79, 70, 229)
		tutorialActionButton.Text = getLanguage() == "en" and "Normal Roll" or "\u{901A}\u{5E38}\u{30ED}\u{30FC}\u{30EB}"
	else
		tutorialActionButton.Active = true
		tutorialActionButton.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
		tutorialActionButton.Text = getLanguage() == "en" and "Close" or "\u{9589}\u{3058}\u{308B}"
		clearTutorialHighlights()
	end

	tutorialSkipButton.Text = getLanguage() == "en" and "Skip" or "\u{30B9}\u{30AD}\u{30C3}\u{30D7}"
end

local function applyState(newState)
	if not newState or not newState.Success then
		return
	end
	selfState = newState
	updateLanguageUi()
	updateTutorialUi()
end

tutorialActionButton.MouseButton1Click:Connect(function()
	local tutorialState = selfState and selfState.TutorialState or nil
	if not tutorialState then
		return
	end

	if tutorialState.Step == "ForceRoll" then
		local success, response = pcall(function()
			return rollRemote:InvokeServer("Tutorial")
		end)
		if success and response and response.Success then
			local tutorialResultName = getCharacterDisplayName(response.ModelName, tostring(response.DisplayName))
			codeStatus.TextColor3 = Color3.fromRGB(74, 222, 128)
			codeStatus.Text = getLanguage() == "en"
				and ("Tutorial roll result: " .. tutorialResultName)
				or ("\u{30C1}\u{30E5}\u{30FC}\u{30C8}\u{30EA}\u{30A2}\u{30EB}\u{7D50}\u{679C}: " .. tutorialResultName)
		else
			codeStatus.TextColor3 = Color3.fromRGB(248, 113, 113)
			codeStatus.Text = response and response.Message or "Tutorial roll failed."
		end
	elseif tutorialState.Step == "EquipProfile" then
		local opened = openProfileTabForTutorial()
		local highlighted = highlightTutorialEquipButton()
		codeStatus.TextColor3 = Color3.fromRGB(103, 232, 249)
		codeStatus.Text = opened and highlighted
			and (getLanguage() == "en" and "Profile opened. Tap the glowing Equip button for Captain Lufi." or "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{958B}\u{304D}\u{307E}\u{3057}\u{305F}\u{3002}\u{5149}\u{3063}\u{3066}\u{3044}\u{308B}\u{88C5}\u{5099}\u{30DC}\u{30BF}\u{30F3}\u{3092}\u{62BC}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}")
			or (getLanguage() == "en" and "Open Profile and equip Captain Lufi to continue." or "\u{30D7}\u{30ED}\u{30D5}\u{30A3}\u{30FC}\u{30EB}\u{3092}\u{958B}\u{3044}\u{3066}\u{30AD}\u{30E3}\u{30D7}\u{30C6}\u{30F3}\u{30FB}\u{30EB}\u{30D5}\u{30A3}\u{3092}\u{88C5}\u{5099}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}")
	elseif tutorialState.Step == "RollThree" then
		local success, response = pcall(function()
			return rollRemote:InvokeServer()
		end)
		if not success or not response or not response.Success then
			codeStatus.TextColor3 = Color3.fromRGB(248, 113, 113)
			codeStatus.Text = response and response.Message or "Roll failed."
		end
	else
		tutorialOverlay.Visible = false
		tutorialPanelOpen = false
		clearTutorialHighlights()
	end
end)

tutorialSkipButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tutorialRemote:InvokeServer("SkipTutorial", {})
	end)
	codeStatus.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
	codeStatus.Text = success and response and response.Message or "Skip failed."
end)

guideButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return tutorialRemote:InvokeServer("StartTutorial", {})
	end)
	codeStatus.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
	codeStatus.Text = success and response and response.Message or "Tutorial start failed."
end)

codeButton.MouseButton1Click:Connect(function()
	setCodePanelOpen(not codePanelOpen)
end)

langButton.MouseButton1Click:Connect(function()
	local targetLanguage = getLanguage() == "en" and "ja" or "en"
	local success, response = pcall(function()
		return tutorialRemote:InvokeServer("SetLanguage", {
			Language = targetLanguage,
		})
	end)
	if success and response and response.Success and response.State then
		applyState(response.State)
	end
end)

codeRedeemButton.MouseButton1Click:Connect(function()
	local success, response = pcall(function()
		return codeRemote:InvokeServer(codeBox.Text)
	end)
	codeStatus.TextColor3 = success and response and response.Success and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
	codeStatus.Text = success and response and response.Message or "Code redeem failed."
	if success and response and response.Success then
		codeBox.Text = ""
	end
end)

stateUpdatedRemote.OnClientEvent:Connect(applyState)

task.spawn(function()
	local success, response = pcall(function()
		return stateRemote:InvokeServer()
	end)
	if success and response and response.Success then
		applyState(response)
	end
end)

task.spawn(function()
	while screenGui.Parent do
		task.wait(1.5)
		updateCompactTopBarLayout()
		updateLanguageUi()
		updateTutorialUi()
	end
end)

updateCompactTopBarLayout()
setCodePanelOpen(false)

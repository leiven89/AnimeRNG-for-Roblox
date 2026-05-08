return function(deps)
	local create = deps.create :: any
	local screenGui = deps.screenGui :: any
	local uiText = deps.uiText :: any
	local adminRemote = deps.adminRemote :: any
	local getUserThumbnail = deps.getUserThumbnail :: any
	local createCharacterCloseupPreview = deps.createCharacterCloseupPreview :: any
	local clearStandaloneViewport = deps.clearStandaloneViewport :: any
	local getRarityColor = deps.getRarityColor :: any
	local showSystemMessage = deps.showSystemMessage :: any
	local isAdmin = deps.isAdmin == true

	local module = {}
	if not isAdmin then
		module.ApplyResponsiveLayout = function() end
		module.RefreshText = function() end
		module.RefreshState = function() end
		return module
	end

	local adminUi = {
		Visible = false,
		PanelState = nil,
		SelectedScope = "Player",
		SelectedTargetUserId = nil,
		SelectedTargetQuery = "",
		SelectedCharacterModelName = "",
		SelectedItemId = "",
		SelectedCurrency = "Shards",
		SelectedEventId = "",
		SelectedCinematicId = "DIO",
		SelectedBotRollMode = "Normal",
		SelectedBotStageId = "",
		SelectedBotRaidDefinitionId = "",
		SelectedBotRaidModeName = "Normal",
		PlayerButtons = {},
		CharacterButtons = {},
		ItemButtons = {},
		CurrencyButtons = {},
		EventButtons = {},
		CinematicButtons = {},
		BotRollModeButtons = {},
		BotStageButtons = {},
		BotRaidButtons = {},
		BotRaidModeButtons = {},
		AnalyticsRows = {},
	}

	local function pick(entry, fieldName, fallback)
		if not entry then
			return fallback
		end
		return uiText.Pick(entry, fieldName, fallback)
	end

	local function showAdminMessage(body, success)
		showSystemMessage("Admin", body, success and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(248, 113, 113))
	end

	local function getTargetQuery()
		local typed = ""
		if adminUi.TargetSearchBox then
			typed = tostring(adminUi.TargetSearchBox.Text or "")
		end
		if typed ~= "" then
			return typed
		end
		if adminUi.SelectedTargetUserId then
			return tostring(adminUi.SelectedTargetUserId)
		end
		return tostring(adminUi.SelectedTargetQuery or "")
	end

	local function buildTargetPayload()
		return {
			Scope = adminUi.SelectedScope,
			TargetUserId = adminUi.SelectedTargetUserId,
			TargetQuery = getTargetQuery(),
		}
	end

	local function invokeAdmin(actionName, payload)
		local success, response = pcall(function()
			return adminRemote:InvokeServer(actionName, payload)
		end)
		if not success or type(response) ~= "table" then
			showAdminMessage(uiText.Text("\u{30A2}\u{30C9}\u{30DF}\u{30F3}\u{901A}\u{4FE1}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Admin request failed."), false)
			return nil
		end
		if response.PanelState then
			adminUi.PanelState = response.PanelState
		end
		if response.Message and response.Message ~= "" then
			showAdminMessage(tostring(response.Message), response.Success == true)
		end
		return response
	end

	adminUi.ToggleButton = create("TextButton", {
		Name = "AdminToggleButton",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 74),
		Size = UDim2.fromOffset(58, 58),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(88, 28, 135),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBlack,
		Text = "GM",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		ZIndex = 8,
		Parent = screenGui,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 18),
		Parent = adminUi.ToggleButton,
	})
	create("UIStroke", {
		Color = Color3.fromRGB(216, 180, 254),
		Thickness = 1.2,
		Transparency = 0.18,
		Parent = adminUi.ToggleButton,
	})

	adminUi.Overlay = create("Frame", {
		Name = "AdminOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(2, 6, 16),
		BackgroundTransparency = 0.28,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 70,
		Parent = screenGui,
	})

	adminUi.Panel = create("Frame", {
		Name = "AdminPanel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.92, 0, 0.88, 0),
		BackgroundColor3 = Color3.fromRGB(8, 12, 24),
		BorderSizePixel = 0,
		ZIndex = 71,
		Parent = adminUi.Overlay,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 24),
		Parent = adminUi.Panel,
	})
	create("UIStroke", {
		Color = Color3.fromRGB(168, 85, 247),
		Thickness = 1.8,
		Transparency = 0.1,
		Parent = adminUi.Panel,
	})
	create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 13, 55)),
			ColorSequenceKeypoint.new(0.36, Color3.fromRGB(13, 18, 33)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 10, 19)),
		}),
		Rotation = 115,
		Parent = adminUi.Panel,
	})

	adminUi.Title = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 14),
		Size = UDim2.new(1, -120, 0, 30),
		Font = Enum.Font.GothamBlack,
		Text = "ADMIN PANEL",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 24,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 72,
		Parent = adminUi.Panel,
	})
	adminUi.Subtitle = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 42),
		Size = UDim2.new(1, -120, 0, 18),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Color3.fromRGB(196, 181, 253),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 72,
		Parent = adminUi.Panel,
	})
	adminUi.CloseButton = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 18),
		Size = UDim2.fromOffset(86, 34),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(55, 65, 81),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = "CLOSE",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 13,
		ZIndex = 72,
		Parent = adminUi.Panel,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 12),
		Parent = adminUi.CloseButton,
	})

	local function createCard(parent, color, zIndex)
		local frame = create("Frame", {
			BackgroundColor3 = color or Color3.fromRGB(13, 20, 37),
			BorderSizePixel = 0,
			ZIndex = zIndex or 72,
			Parent = parent,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 18),
			Parent = frame,
		})
		return frame
	end

	adminUi.TargetPanel = createCard(adminUi.Panel, Color3.fromRGB(13, 20, 37), 72)
	create("UIStroke", {
		Color = Color3.fromRGB(99, 102, 241),
		Thickness = 1.2,
		Transparency = 0.18,
		Parent = adminUi.TargetPanel,
	})

	adminUi.CenterPanel = create("Frame", {
		BackgroundTransparency = 1,
		ZIndex = 72,
		Parent = adminUi.Panel,
	})
	adminUi.ActionScroll = create("ScrollingFrame", {
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ZIndex = 73,
		Parent = adminUi.CenterPanel,
	})

	adminUi.AnalyticsPanel = createCard(adminUi.Panel, Color3.fromRGB(13, 20, 37), 72)
	create("UIStroke", {
		Color = Color3.fromRGB(103, 232, 249),
		Thickness = 1.2,
		Transparency = 0.18,
		Parent = adminUi.AnalyticsPanel,
	})

	adminUi.ScopeTitle = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 0, 20),
		Font = Enum.Font.GothamBlack,
		Text = "TARGET",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 73,
		Parent = adminUi.TargetPanel,
	})

	adminUi.ScopeFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 73,
		Parent = adminUi.TargetPanel,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.ScopeFrame,
	})

	local function createMiniButton(parent, text, width, color)
		local button = create("TextButton", {
			Size = UDim2.fromOffset(width, 30),
			AutoButtonColor = false,
			BackgroundColor3 = color or Color3.fromRGB(30, 41, 59),
			BorderSizePixel = 0,
			Font = Enum.Font.GothamBold,
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 11,
			ZIndex = 73,
			Parent = parent,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = button,
		})
		return button
	end

	adminUi.ScopeButtonPlayer = createMiniButton(adminUi.ScopeFrame, "PLAYER", 64)
	adminUi.ScopeButtonServer = createMiniButton(adminUi.ScopeFrame, "SERVER", 64)
	adminUi.ScopeButtonGlobal = createMiniButton(adminUi.ScopeFrame, "GLOBAL", 64)

	adminUi.TargetSummary = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 78),
		Size = UDim2.new(1, -24, 0, 34),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Color3.fromRGB(226, 232, 240),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 73,
		Parent = adminUi.TargetPanel,
	})

	adminUi.TargetSearchBox = create("TextBox", {
		Position = UDim2.fromOffset(12, 116),
		Size = UDim2.new(1, -24, 0, 34),
		BackgroundColor3 = Color3.fromRGB(17, 24, 39),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Enter username",
		Text = "",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 13,
		ZIndex = 73,
		Parent = adminUi.TargetPanel,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
		Parent = adminUi.TargetSearchBox,
	})
	adminUi.ApplyTargetButton = createMiniButton(adminUi.TargetPanel, "USE TYPED TARGET", 214, Color3.fromRGB(79, 70, 229))
	adminUi.ApplyTargetButton.Position = UDim2.fromOffset(12, 156)
	adminUi.PlayerListLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 192),
		Size = UDim2.new(1, -24, 0, 18),
		Font = Enum.Font.GothamBlack,
		Text = "SERVER PLAYERS",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 73,
		Parent = adminUi.TargetPanel,
	})
	adminUi.PlayerScroll = create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 214),
		Size = UDim2.new(1, -24, 1, -226),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ZIndex = 73,
		Parent = adminUi.TargetPanel,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = adminUi.PlayerScroll,
	})

	local function createSection(parent, titleText, yPosition, height)
		local section = createCard(parent, Color3.fromRGB(13, 20, 37), 73)
		section.Position = UDim2.fromOffset(0, yPosition)
		section.Size = UDim2.new(1, 0, 0, height)
		create("UIStroke", {
			Color = Color3.fromRGB(71, 85, 105),
			Thickness = 1.1,
			Transparency = 0.2,
			Parent = section,
		})
		create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 10),
			Size = UDim2.new(1, -24, 0, 20),
			Font = Enum.Font.GothamBlack,
			Text = titleText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 74,
			Parent = section,
		})
		return section
	end

	local function createActionButton(parent, text, x, y, width, color)
		local button = create("TextButton", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.new(0, width, 0, 32),
			AutoButtonColor = false,
			BackgroundColor3 = color or Color3.fromRGB(59, 130, 246),
			BorderSizePixel = 0,
			Font = Enum.Font.GothamBold,
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			ZIndex = 74,
			Parent = parent,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = button,
		})
		return button
	end

	local function createInput(parent, x, y, width, placeholderText)
		local box = create("TextBox", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.new(0, width, 0, 32),
			BackgroundColor3 = Color3.fromRGB(17, 24, 39),
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			PlaceholderText = placeholderText,
			Text = "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			ZIndex = 74,
			Parent = parent,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 10),
			Parent = box,
		})
		return box
	end

	adminUi.CharacterSection = createSection(adminUi.ActionScroll, "CHARACTER ACTIONS", 0, 318)
	adminUi.CharacterPreview = create("ViewportFrame", {
		Position = UDim2.fromOffset(12, 38),
		Size = UDim2.fromOffset(88, 88),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -0.7, -1),
		ZIndex = 74,
		Parent = adminUi.CharacterSection,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = adminUi.CharacterPreview,
	})
	adminUi.CharacterName = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(110, 42),
		Size = UDim2.new(1, -122, 0, 20),
		Font = Enum.Font.GothamBlack,
		Text = "",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 74,
		Parent = adminUi.CharacterSection,
	})
	adminUi.CharacterMeta = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(110, 66),
		Size = UDim2.new(1, -122, 0, 18),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Color3.fromRGB(148, 163, 184),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 74,
		Parent = adminUi.CharacterSection,
	})
	adminUi.AmountBox = createInput(adminUi.CharacterSection, 12, 138, 94, "Amount")
	adminUi.LuckBox = createInput(adminUi.CharacterSection, 114, 138, 94, "Luck %")
	adminUi.PassLevelBox = createInput(adminUi.CharacterSection, 216, 138, 94, "Pass Lv")
	adminUi.GiveCharacterButton = createActionButton(adminUi.CharacterSection, "GIVE", 12, 176, 94, Color3.fromRGB(59, 130, 246))
	adminUi.ForceRollButton = createActionButton(adminUi.CharacterSection, "FORCE NEXT ROLL", 114, 176, 196, Color3.fromRGB(124, 58, 237))
	adminUi.RevealIndexButton = createActionButton(adminUi.CharacterSection, "REVEAL INDEX", 12, 214, 144, Color3.fromRGB(245, 158, 11))
	adminUi.SetLuckButton = createActionButton(adminUi.CharacterSection, "SET LUCK", 164, 214, 146, Color3.fromRGB(16, 185, 129))
	adminUi.SetPassLevelButton = createActionButton(adminUi.CharacterSection, "SET PASS LEVEL", 12, 252, 144, Color3.fromRGB(14, 165, 233))
	adminUi.CharacterGrid = create("ScrollingFrame", {
		Position = UDim2.fromOffset(320, 38),
		Size = UDim2.new(1, -332, 1, -50),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ZIndex = 74,
		Parent = adminUi.CharacterSection,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = adminUi.CharacterGrid,
	})

	adminUi.ItemSection = createSection(adminUi.ActionScroll, "ITEMS / CURRENCY", 332, 252)
	adminUi.ItemName = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(0, 280, 0, 20),
		Font = Enum.Font.GothamBlack,
		Text = "",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 74,
		Parent = adminUi.ItemSection,
	})
	adminUi.ItemAmountBox = createInput(adminUi.ItemSection, 12, 72, 94, "Amount")
	adminUi.GiveItemButton = createActionButton(adminUi.ItemSection, "GIVE ITEM", 114, 72, 116, Color3.fromRGB(59, 130, 246))
	adminUi.GiveCurrencyButton = createActionButton(adminUi.ItemSection, "GIVE CURRENCY", 238, 72, 128, Color3.fromRGB(16, 185, 129))
	adminUi.CurrencyFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 112),
		Size = UDim2.new(0, 354, 0, 32),
		ZIndex = 74,
		Parent = adminUi.ItemSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.CurrencyFrame,
	})
	adminUi.ItemGrid = create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 152),
		Size = UDim2.new(1, -24, 1, -164),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ZIndex = 74,
		Parent = adminUi.ItemSection,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = adminUi.ItemGrid,
	})

	adminUi.EventSection = createSection(adminUi.ActionScroll, "EVENT / CINEMATIC", 598, 214)
	adminUi.EventDurationBox = createInput(adminUi.EventSection, 12, 42, 116, "Duration sec")
	adminUi.StartEventButton = createActionButton(adminUi.EventSection, "START EVENT", 136, 42, 124, Color3.fromRGB(124, 58, 237))
	adminUi.PreviewCinematicButton = createActionButton(adminUi.EventSection, "PLAY CINEMATIC", 268, 42, 128, Color3.fromRGB(239, 68, 68))
	adminUi.EventGrid = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 84),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 74,
		Parent = adminUi.EventSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.EventGrid,
	})
	adminUi.CinematicGrid = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 130),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 74,
		Parent = adminUi.EventSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.CinematicGrid,
	})

	adminUi.BotSection = createSection(adminUi.ActionScroll, "BOT TEST", 826, 272)
	adminUi.BotCountBox = createInput(adminUi.BotSection, 12, 42, 90, "Runs")
	adminUi.BotIntervalBox = createInput(adminUi.BotSection, 110, 42, 90, "Sec")
	adminUi.StartBotRollButton = createActionButton(adminUi.BotSection, "ROLL BOT", 208, 42, 96, Color3.fromRGB(59, 130, 246))
	adminUi.StartBotDungeonButton = createActionButton(adminUi.BotSection, "DUNGEON BOT", 312, 42, 124, Color3.fromRGB(16, 185, 129))
	adminUi.StartBotRaidButton = createActionButton(adminUi.BotSection, "RAID BOT", 444, 42, 96, Color3.fromRGB(245, 158, 11))
	adminUi.StopBotButton = createActionButton(adminUi.BotSection, "STOP", 548, 42, 72, Color3.fromRGB(220, 38, 38))
	adminUi.BotRollModeFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 84),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 74,
		Parent = adminUi.BotSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.BotRollModeFrame,
	})
	adminUi.BotStageFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 126),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 74,
		Parent = adminUi.BotSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.BotStageFrame,
	})
	adminUi.BotRaidFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 168),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 74,
		Parent = adminUi.BotSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.BotRaidFrame,
	})
	adminUi.BotRaidModeFrame = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 210),
		Size = UDim2.new(1, -24, 0, 34),
		ZIndex = 74,
		Parent = adminUi.BotSection,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = adminUi.BotRaidModeFrame,
	})
	adminUi.BotStatusLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 244),
		Size = UDim2.new(1, -24, 0, 18),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Color3.fromRGB(196, 181, 253),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 74,
		Parent = adminUi.BotSection,
	})

	adminUi.MessageSection = createSection(adminUi.ActionScroll, "MESSAGE / MODERATION", 1112, 260)
	adminUi.MessageTitleBox = createInput(adminUi.MessageSection, 12, 42, 500, "Title")
	adminUi.MessageBodyBox = create("TextBox", {
		Position = UDim2.fromOffset(12, 80),
		Size = UDim2.new(1, -24, 0, 70),
		BackgroundColor3 = Color3.fromRGB(17, 24, 39),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Message body",
		Text = "",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 74,
		Parent = adminUi.MessageSection,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 10),
		Parent = adminUi.MessageBodyBox,
	})
	adminUi.SendMessageButton = createActionButton(adminUi.MessageSection, "SEND MESSAGE", 12, 160, 132, Color3.fromRGB(14, 165, 233))
	adminUi.ResetRankingButton = createActionButton(adminUi.MessageSection, "RESET RANKING", 152, 160, 136, Color3.fromRGB(245, 158, 11))
	adminUi.ReasonBox = createInput(adminUi.MessageSection, 12, 202, 314, "Kick / ban reason")
	adminUi.KickButton = createActionButton(adminUi.MessageSection, "KICK", 334, 202, 70, Color3.fromRGB(249, 115, 22))
	adminUi.BanButton = createActionButton(adminUi.MessageSection, "BAN", 412, 202, 70, Color3.fromRGB(220, 38, 38))

	adminUi.AnalyticsTitle = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -72, 0, 20),
		Font = Enum.Font.GothamBlack,
		Text = "ANALYTICS",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 73,
		Parent = adminUi.AnalyticsPanel,
	})
	adminUi.AnalyticsRefreshButton = createMiniButton(adminUi.AnalyticsPanel, "SYNC", 54, Color3.fromRGB(14, 165, 233))
	adminUi.AnalyticsRefreshButton.AnchorPoint = Vector2.new(1, 0)
	adminUi.AnalyticsRefreshButton.Position = UDim2.new(1, -12, 0, 12)
	adminUi.AnalyticsSummary = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 40),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Color3.fromRGB(226, 232, 240),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 73,
		Parent = adminUi.AnalyticsPanel,
	})
	adminUi.AnalyticsScroll = create("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 86),
		Size = UDim2.new(1, -24, 1, -98),
		BackgroundColor3 = Color3.fromRGB(8, 13, 26),
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 4,
		ZIndex = 73,
		Parent = adminUi.AnalyticsPanel,
	})
	create("UICorner", {
		CornerRadius = UDim.new(0, 14),
		Parent = adminUi.AnalyticsScroll,
	})

	local function updateScopeButtons()
		local scopeButtons = {
			Player = adminUi.ScopeButtonPlayer,
			Server = adminUi.ScopeButtonServer,
			Global = adminUi.ScopeButtonGlobal,
		}
		for scopeName, button in pairs(scopeButtons) do
			button.BackgroundColor3 = adminUi.SelectedScope == scopeName and Color3.fromRGB(124, 58, 237) or Color3.fromRGB(30, 41, 59)
		end
	end

	local function rebuildPlayerList()
		for _, button in ipairs(adminUi.PlayerButtons) do
			button:Destroy()
		end
		adminUi.PlayerButtons = {}

		local panelState = adminUi.PanelState
		if type(panelState) ~= "table" then
			adminUi.PlayerScroll.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		local yOffset = 0
		for _, entry in ipairs(panelState.Players or {}) do
			local isSelected = tonumber(adminUi.SelectedTargetUserId) == tonumber(entry.UserId)
			local row = create("TextButton", {
				Size = UDim2.new(1, -8, 0, 52),
				Position = UDim2.fromOffset(0, yOffset),
				AutoButtonColor = false,
				BackgroundColor3 = isSelected and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(15, 23, 42),
				BorderSizePixel = 0,
				Text = "",
				ZIndex = 74,
				Parent = adminUi.PlayerScroll,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = row,
			})
			local avatar = create("ImageLabel", {
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.fromOffset(36, 36),
				BackgroundColor3 = Color3.fromRGB(30, 41, 59),
				BorderSizePixel = 0,
				Image = getUserThumbnail(entry.UserId),
				ZIndex = 75,
				Parent = row,
			})
			create("UICorner", {
				CornerRadius = UDim.new(1, 0),
				Parent = avatar,
			})
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(52, 8),
				Size = UDim2.new(1, -60, 0, 18),
				Font = Enum.Font.GothamBold,
				Text = entry.DisplayName or entry.UserName or ("User " .. tostring(entry.UserId)),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 75,
				Parent = row,
			})
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(52, 26),
				Size = UDim2.new(1, -60, 0, 16),
				Font = Enum.Font.Gotham,
				Text = ("@%s  |  %d"):format(entry.UserName or "Player", tonumber(entry.UserId) or 0),
				TextColor3 = Color3.fromRGB(191, 219, 254),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 75,
				Parent = row,
			})
			row.MouseButton1Click:Connect(function()
				adminUi.SelectedTargetUserId = entry.UserId
				adminUi.SelectedTargetQuery = entry.UserName or tostring(entry.UserId)
				adminUi.TargetSearchBox.Text = adminUi.SelectedTargetQuery
				rebuildPlayerList()
				module.RefreshText()
			end)
			adminUi.PlayerButtons[#adminUi.PlayerButtons + 1] = row
			yOffset += 60
		end
		adminUi.PlayerScroll.CanvasSize = UDim2.fromOffset(0, yOffset)
	end

	local function rebuildCharacterGrid()
		for _, button in ipairs(adminUi.CharacterButtons) do
			button:Destroy()
		end
		adminUi.CharacterButtons = {}
		clearStandaloneViewport(adminUi.CharacterPreview)

		local panelState = adminUi.PanelState
		if type(panelState) ~= "table" then
			adminUi.CharacterGrid.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		local selectedEntry = nil
		local x = 8
		local y = 8
		for _, entry in ipairs(panelState.Characters or {}) do
			if adminUi.SelectedCharacterModelName == entry.ModelName then
				selectedEntry = entry
			end
			local button = create("TextButton", {
				Size = UDim2.fromOffset(110, 116),
				Position = UDim2.fromOffset(x, y),
				AutoButtonColor = false,
				BackgroundColor3 = adminUi.SelectedCharacterModelName == entry.ModelName and Color3.fromRGB(30, 41, 59) or Color3.fromRGB(12, 21, 39),
				BorderSizePixel = 0,
				Text = "",
				ZIndex = 75,
				Parent = adminUi.CharacterGrid,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 14),
				Parent = button,
			})
			create("UIStroke", {
				Color = getRarityColor(entry.Rarity or "Common"),
				Thickness = adminUi.SelectedCharacterModelName == entry.ModelName and 1.5 or 1,
				Transparency = 0.18,
				Parent = button,
			})
			local viewport = create("ViewportFrame", {
				Position = UDim2.fromOffset(11, 10),
				Size = UDim2.fromOffset(88, 58),
				BackgroundColor3 = Color3.fromRGB(8, 13, 26),
				BorderSizePixel = 0,
				Ambient = Color3.fromRGB(200, 200, 200),
				LightColor = Color3.fromRGB(255, 255, 255),
				LightDirection = Vector3.new(-1, -0.7, -1),
				ZIndex = 76,
				Parent = button,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = viewport,
			})
			createCharacterCloseupPreview(viewport, entry.ModelName, pick(entry, "DisplayName", entry.ModelName))
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 72),
				Size = UDim2.new(1, -16, 0, 22),
				Font = Enum.Font.GothamBold,
				Text = pick(entry, "DisplayName", entry.ModelName),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 76,
				Parent = button,
			})
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 96),
				Size = UDim2.new(1, -16, 0, 14),
				Font = Enum.Font.GothamMedium,
				Text = ("%s / %s"):format(entry.Rarity or "Common", entry.Attribute or ""),
				TextColor3 = getRarityColor(entry.Rarity or "Common"),
				TextSize = 9,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 76,
				Parent = button,
			})
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedCharacterModelName = entry.ModelName
				rebuildCharacterGrid()
			end)
			adminUi.CharacterButtons[#adminUi.CharacterButtons + 1] = button
			x += 118
			if x + 110 > 700 then
				x = 8
				y += 124
			end
		end

		adminUi.CharacterGrid.CanvasSize = UDim2.fromOffset(0, y + 124)
		if not selectedEntry then
			selectedEntry = panelState.Characters and panelState.Characters[1] or nil
			adminUi.SelectedCharacterModelName = selectedEntry and selectedEntry.ModelName or ""
		end
		if selectedEntry then
			createCharacterCloseupPreview(adminUi.CharacterPreview, selectedEntry.ModelName, pick(selectedEntry, "DisplayName", selectedEntry.ModelName))
			adminUi.CharacterName.Text = pick(selectedEntry, "DisplayName", selectedEntry.ModelName)
			adminUi.CharacterName.TextColor3 = getRarityColor(selectedEntry.Rarity or "Common")
			adminUi.CharacterMeta.Text = ("%s  |  %s"):format(selectedEntry.Rarity or "Common", selectedEntry.Attribute or "")
		else
			adminUi.CharacterName.Text = uiText.Text("\u{30AD}\u{30E3}\u{30E9}\u{672A}\u{9078}\u{629E}", "No character selected")
			adminUi.CharacterMeta.Text = ""
		end
	end

	local function rebuildItemGrid()
		for _, button in ipairs(adminUi.ItemButtons) do
			button:Destroy()
		end
		adminUi.ItemButtons = {}
		for _, button in ipairs(adminUi.CurrencyButtons) do
			button:Destroy()
		end
		adminUi.CurrencyButtons = {}

		local panelState = adminUi.PanelState
		if type(panelState) ~= "table" then
			adminUi.ItemGrid.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		local selectedItemEntry = nil
		for _, entry in ipairs(panelState.Items or {}) do
			if adminUi.SelectedItemId == entry.ItemId then
				selectedItemEntry = entry
			end
		end
		if not selectedItemEntry and panelState.Items and panelState.Items[1] then
			selectedItemEntry = panelState.Items[1]
			adminUi.SelectedItemId = selectedItemEntry.ItemId
		end
		adminUi.ItemName.Text = selectedItemEntry and pick(selectedItemEntry, "DisplayName", selectedItemEntry.ItemId) or uiText.Text("\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{672A}\u{9078}\u{629E}", "No item selected")

		local x = 8
		local y = 8
		for _, entry in ipairs(panelState.Items or {}) do
			local button = create("TextButton", {
				Size = UDim2.fromOffset(96, 96),
				Position = UDim2.fromOffset(x, y),
				AutoButtonColor = false,
				BackgroundColor3 = adminUi.SelectedItemId == entry.ItemId and Color3.fromRGB(30, 41, 59) or Color3.fromRGB(12, 21, 39),
				BorderSizePixel = 0,
				Text = "",
				ZIndex = 75,
				Parent = adminUi.ItemGrid,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 14),
				Parent = button,
			})
			create("UIStroke", {
				Color = Color3.fromRGB(96, 165, 250),
				Thickness = adminUi.SelectedItemId == entry.ItemId and 1.4 or 1,
				Transparency = 0.18,
				Parent = button,
			})
			if entry.IconImage and entry.IconImage ~= "" then
				create("ImageLabel", {
					Position = UDim2.fromOffset(16, 10),
					Size = UDim2.fromOffset(64, 48),
					BackgroundTransparency = 1,
					Image = entry.IconImage,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 76,
					Parent = button,
				})
			end
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 60),
				Size = UDim2.new(1, -16, 0, 28),
				Font = Enum.Font.GothamBold,
				Text = pick(entry, "DisplayName", entry.ItemId),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 10,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 76,
				Parent = button,
			})
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedItemId = entry.ItemId
				rebuildItemGrid()
			end)
			adminUi.ItemButtons[#adminUi.ItemButtons + 1] = button
			x += 104
			if x + 96 > 720 then
				x = 8
				y += 104
			end
		end
		adminUi.ItemGrid.CanvasSize = UDim2.fromOffset(0, y + 104)

		for _, entry in ipairs(panelState.Currencies or {}) do
			local button = createMiniButton(adminUi.CurrencyFrame, pick(entry, "DisplayName", entry.Currency), 104, adminUi.SelectedCurrency == entry.Currency and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedCurrency = entry.Currency
				rebuildItemGrid()
			end)
			adminUi.CurrencyButtons[#adminUi.CurrencyButtons + 1] = button
		end
	end

	local function rebuildEventChoices()
		for _, button in ipairs(adminUi.EventButtons) do
			button:Destroy()
		end
		adminUi.EventButtons = {}
		for _, button in ipairs(adminUi.CinematicButtons) do
			button:Destroy()
		end
		adminUi.CinematicButtons = {}

		local panelState = adminUi.PanelState
		if type(panelState) ~= "table" then
			return
		end

		if adminUi.SelectedEventId == "" and panelState.Events and panelState.Events[1] then
			adminUi.SelectedEventId = panelState.Events[1].Id
		end
		if adminUi.SelectedCinematicId == "" and panelState.Cinematics and panelState.Cinematics[1] then
			adminUi.SelectedCinematicId = panelState.Cinematics[1].Id
		end

		for _, entry in ipairs(panelState.Events or {}) do
			local button = createMiniButton(adminUi.EventGrid, pick(entry, "DisplayName", entry.Id), 112, adminUi.SelectedEventId == entry.Id and Color3.fromRGB(124, 58, 237) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedEventId = entry.Id
				rebuildEventChoices()
			end)
			adminUi.EventButtons[#adminUi.EventButtons + 1] = button
		end
		for _, entry in ipairs(panelState.Cinematics or {}) do
			local button = createMiniButton(adminUi.CinematicGrid, pick(entry, "DisplayName", entry.Id), 112, adminUi.SelectedCinematicId == entry.Id and Color3.fromRGB(239, 68, 68) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedCinematicId = entry.Id
				rebuildEventChoices()
			end)
			adminUi.CinematicButtons[#adminUi.CinematicButtons + 1] = button
		end
	end

	local function rebuildBotChoices()
		for _, button in ipairs(adminUi.BotRollModeButtons) do
			button:Destroy()
		end
		adminUi.BotRollModeButtons = {}
		for _, button in ipairs(adminUi.BotStageButtons) do
			button:Destroy()
		end
		adminUi.BotStageButtons = {}
		for _, button in ipairs(adminUi.BotRaidButtons) do
			button:Destroy()
		end
		adminUi.BotRaidButtons = {}
		for _, button in ipairs(adminUi.BotRaidModeButtons) do
			button:Destroy()
		end
		adminUi.BotRaidModeButtons = {}

		local panelState = adminUi.PanelState
		if type(panelState) ~= "table" then
			adminUi.BotStatusLabel.Text = ""
			return
		end

		for _, entry in ipairs({
			{ Id = "Normal", DisplayName = uiText.Text("通常", "NORMAL") },
			{ Id = "Sukuna", DisplayName = uiText.Text("宿儺", "SUKUNA") },
			{ Id = "Lelouch", DisplayName = uiText.Text("ルルーシュ", "LELOUCH") },
		}) do
			local button = createMiniButton(adminUi.BotRollModeFrame, entry.DisplayName, 112, adminUi.SelectedBotRollMode == entry.Id and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedBotRollMode = entry.Id
				rebuildBotChoices()
			end)
			adminUi.BotRollModeButtons[#adminUi.BotRollModeButtons + 1] = button
		end

		if adminUi.SelectedBotStageId == "" and panelState.DungeonStages and panelState.DungeonStages[1] then
			adminUi.SelectedBotStageId = panelState.DungeonStages[1].Id
		end
		if adminUi.SelectedBotRaidDefinitionId == "" and panelState.RaidDefinitions and panelState.RaidDefinitions[1] then
			adminUi.SelectedBotRaidDefinitionId = panelState.RaidDefinitions[1].Id
		end
		if adminUi.SelectedBotRaidModeName == "" and panelState.RaidModes and panelState.RaidModes[1] then
			adminUi.SelectedBotRaidModeName = panelState.RaidModes[1].Id
		end

		for _, entry in ipairs(panelState.DungeonStages or {}) do
			local button = createMiniButton(adminUi.BotStageFrame, pick(entry, "DisplayName", entry.Id), 138, adminUi.SelectedBotStageId == entry.Id and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedBotStageId = entry.Id
				rebuildBotChoices()
			end)
			adminUi.BotStageButtons[#adminUi.BotStageButtons + 1] = button
		end

		for _, entry in ipairs(panelState.RaidDefinitions or {}) do
			local button = createMiniButton(adminUi.BotRaidFrame, pick(entry, "DisplayName", entry.Id), 132, adminUi.SelectedBotRaidDefinitionId == entry.Id and Color3.fromRGB(245, 158, 11) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedBotRaidDefinitionId = entry.Id
				rebuildBotChoices()
			end)
			adminUi.BotRaidButtons[#adminUi.BotRaidButtons + 1] = button
		end

		for _, entry in ipairs(panelState.RaidModes or {}) do
			local button = createMiniButton(adminUi.BotRaidModeFrame, pick(entry, "DisplayName", entry.Id), 108, adminUi.SelectedBotRaidModeName == entry.Id and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(30, 41, 59))
			button.MouseButton1Click:Connect(function()
				adminUi.SelectedBotRaidModeName = entry.Id
				rebuildBotChoices()
			end)
			adminUi.BotRaidModeButtons[#adminUi.BotRaidModeButtons + 1] = button
		end

		local statusText = uiText.Text("対象の bot は待機中です。", "Target bot is idle.")
		for _, entry in ipairs(panelState.BotJobs or {}) do
			if tonumber(entry.UserId) == tonumber(adminUi.SelectedTargetUserId) then
				statusText = uiText.Text(
					("%s | 残り %d | 成功 %d / 失敗 %d\n%s"):format(entry.Kind or "-", tonumber(entry.Remaining) or 0, tonumber(entry.SuccessCount) or 0, tonumber(entry.FailCount) or 0, tostring(entry.Message or "")),
					("%s | %d left | %d ok / %d fail\n%s"):format(entry.Kind or "-", tonumber(entry.Remaining) or 0, tonumber(entry.SuccessCount) or 0, tonumber(entry.FailCount) or 0, tostring(entry.Message or ""))
				)
				break
			end
		end
		adminUi.BotStatusLabel.Text = statusText
	end

	local function rebuildAnalytics()
		for _, row in ipairs(adminUi.AnalyticsRows) do
			row:Destroy()
		end
		adminUi.AnalyticsRows = {}

		local analytics = adminUi.PanelState and adminUi.PanelState.Analytics or nil
		if type(analytics) ~= "table" then
			adminUi.AnalyticsSummary.Text = uiText.Text("\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}...", "Loading...")
			adminUi.AnalyticsScroll.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		adminUi.AnalyticsSummary.Text = uiText.Text(
			("\u{7DCF}\u{30ED}\u{30FC}\u{30EB}\u{6570}: %d\n\u{4ECA}\u{65E5}\u{306E}\u{30ED}\u{30FC}\u{30EB}\u{6570}: %d"):format(analytics.TotalRolls or 0, analytics.TodayRolls or 0),
			("Total rolls: %d\nToday's rolls: %d"):format(analytics.TotalRolls or 0, analytics.TodayRolls or 0)
		)

		local yOffset = 0
		for _, entry in ipairs(analytics.CharacterEntries or {}) do
			local row = create("Frame", {
				Size = UDim2.new(1, -8, 0, 50),
				Position = UDim2.fromOffset(0, yOffset),
				BackgroundColor3 = Color3.fromRGB(15, 23, 42),
				BorderSizePixel = 0,
				ZIndex = 74,
				Parent = adminUi.AnalyticsScroll,
			})
			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = row,
			})
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 6),
				Size = UDim2.new(1, -20, 0, 16),
				Font = Enum.Font.GothamBold,
				Text = pick(entry, "DisplayName", entry.ModelName),
				TextColor3 = getRarityColor(entry.Rarity or "Common"),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 75,
				Parent = row,
			})
			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 24),
				Size = UDim2.new(1, -20, 0, 16),
				Font = Enum.Font.Gotham,
				Text = uiText.Text(("\u{5168}\u{4E16}\u{754C}: %d  |  \u{4ECA}\u{65E5}: %d"):format(entry.TotalCount or 0, entry.TodayCount or 0), ("Global: %d  |  Today: %d"):format(entry.TotalCount or 0, entry.TodayCount or 0)),
				TextColor3 = Color3.fromRGB(226, 232, 240),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 75,
				Parent = row,
			})
			adminUi.AnalyticsRows[#adminUi.AnalyticsRows + 1] = row
			yOffset += 58
		end
		adminUi.AnalyticsScroll.CanvasSize = UDim2.fromOffset(0, yOffset)
	end

	function module.RefreshText()
		adminUi.ToggleButton.Text = uiText.Text("管", "GM")
		adminUi.Title.Text = uiText.Text("\u{30A2}\u{30C9}\u{30DF}\u{30F3}\u{30D1}\u{30CD}\u{30EB}", "ADMIN PANEL")
		adminUi.Subtitle.Text = uiText.Text("\u{5BFE}\u{8C61}\u{3092}\u{9078}\u{3093}\u{3067}\u{3001}\u{30DC}\u{30BF}\u{30F3}\u{3067}\u{64CD}\u{4F5C}\u{3057}\u{307E}\u{3059}\u{3002}", "Pick a target and execute actions with buttons.")
		adminUi.CloseButton.Text = uiText.Text("\u{9589}\u{3058}\u{308B}", "CLOSE")
		adminUi.ScopeTitle.Text = uiText.Text("\u{5BFE}\u{8C61}", "TARGET")
		adminUi.ScopeButtonPlayer.Text = uiText.Text("\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}", "PLAYER")
		adminUi.ScopeButtonServer.Text = uiText.Text("\u{30B5}\u{30FC}\u{30D0}\u{30FC}", "SERVER")
		adminUi.ScopeButtonGlobal.Text = uiText.Text("\u{30B0}\u{30ED}\u{30FC}\u{30D0}\u{30EB}", "GLOBAL")
		adminUi.TargetSearchBox.PlaceholderText = uiText.Text("\u{30E6}\u{30FC}\u{30B6}\u{30FC}\u{30CD}\u{30FC}\u{30E0}\u{5165}\u{529B}", "Enter username")
		adminUi.ApplyTargetButton.Text = uiText.Text("\u{5165}\u{529B}\u{5BFE}\u{8C61}\u{3092}\u{4F7F}\u{3046}", "USE TYPED TARGET")
		adminUi.PlayerListLabel.Text = uiText.Text("\u{30B5}\u{30FC}\u{30D0}\u{30FC}\u{5185}\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}", "SERVER PLAYERS")
		adminUi.AnalyticsTitle.Text = uiText.Text("\u{30A2}\u{30C9}\u{30DF}\u{30F3}\u{30A2}\u{30CA}\u{30EA}\u{30C6}\u{30A3}\u{30AF}\u{30B9}", "ANALYTICS")
		adminUi.AnalyticsRefreshButton.Text = uiText.Text("\u{66F4}\u{65B0}", "SYNC")
		adminUi.GiveCharacterButton.Text = uiText.Text("\u{30AD}\u{30E3}\u{30E9}\u{4ED8}\u{4E0E}", "GIVE")
		adminUi.ForceRollButton.Text = uiText.Text("\u{6B21}\u{56DE}\u{30ED}\u{30FC}\u{30EB}\u{78BA}\u{5B9A}", "FORCE NEXT ROLL")
		adminUi.RevealIndexButton.Text = uiText.Text("\u{56F3}\u{9451}\u{3092}\u{57CB}\u{3081}\u{308B}", "REVEAL INDEX")
		adminUi.SetLuckButton.Text = uiText.Text("\u{30E9}\u{30C3}\u{30AF}\u{8A2D}\u{5B9A}", "SET LUCK")
		adminUi.SetPassLevelButton.Text = uiText.Text("\u{30D1}\u{30B9}Lv\u{8A2D}\u{5B9A}", "SET PASS LEVEL")
		adminUi.GiveItemButton.Text = uiText.Text("\u{30A2}\u{30A4}\u{30C6}\u{30E0}\u{4ED8}\u{4E0E}", "GIVE ITEM")
		adminUi.GiveCurrencyButton.Text = uiText.Text("\u{901A}\u{8CA8}\u{4ED8}\u{4E0E}", "GIVE CURRENCY")
		adminUi.StartEventButton.Text = uiText.Text("\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{958B}\u{59CB}", "START EVENT")
		adminUi.PreviewCinematicButton.Text = uiText.Text("\u{6F14}\u{51FA}\u{518D}\u{751F}", "PLAY CINEMATIC")
		adminUi.StartBotRollButton.Text = uiText.Text("\u{30ED}\u{30FC}\u{30EB}BOT", "ROLL BOT")
		adminUi.StartBotDungeonButton.Text = uiText.Text("\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}BOT", "DUNGEON BOT")
		adminUi.StartBotRaidButton.Text = uiText.Text("\u{30EC}\u{30A4}\u{30C9}BOT", "RAID BOT")
		adminUi.StopBotButton.Text = uiText.Text("\u{505C}\u{6B62}", "STOP")
		adminUi.SendMessageButton.Text = uiText.Text("\u{9001}\u{4FE1}", "SEND MESSAGE")
		adminUi.ResetRankingButton.Text = uiText.Text("\u{30E9}\u{30F3}\u{30AD}\u{30F3}\u{30B0}\u{521D}\u{671F}\u{5316}", "RESET RANKING")
		adminUi.KickButton.Text = uiText.Text("\u{30AD}\u{30C3}\u{30AF}", "KICK")
		adminUi.BanButton.Text = uiText.Text("\u{30D0}\u{30F3}", "BAN")

		if adminUi.SelectedScope == "Server" then
			adminUi.TargetSummary.Text = uiText.Text("\u{5BFE}\u{8C61}: \u{3053}\u{306E}\u{30B5}\u{30FC}\u{30D0}\u{30FC}\u{5168}\u{4F53}", "Target: This server")
		elseif adminUi.SelectedScope == "Global" then
			adminUi.TargetSummary.Text = uiText.Text("\u{5BFE}\u{8C61}: \u{30B0}\u{30ED}\u{30FC}\u{30D0}\u{30EB}", "Target: Global")
		else
			local token = getTargetQuery()
			adminUi.TargetSummary.Text = uiText.Text("\u{5BFE}\u{8C61}: ", "Target: ") .. (token ~= "" and token or uiText.Text("\u{672A}\u{9078}\u{629E}", "Not selected"))
		end

		updateScopeButtons()
		rebuildBotChoices()
		rebuildAnalytics()
	end

	function module.RefreshState()
		local response = invokeAdmin("GetState", {})
		if response and response.Success then
			rebuildPlayerList()
			rebuildCharacterGrid()
			rebuildItemGrid()
			rebuildEventChoices()
			rebuildBotChoices()
			module.RefreshText()
		end
	end

	local function executeAction(payload)
		local response = invokeAdmin("Execute", payload)
		if response and response.Success then
			rebuildPlayerList()
			rebuildCharacterGrid()
			rebuildItemGrid()
			rebuildEventChoices()
			rebuildBotChoices()
			module.RefreshText()
		end
	end

	local function setVisible(visible)
		adminUi.Visible = visible
		adminUi.Overlay.Visible = visible
		if visible then
			module.RefreshState()
		end
	end

	function module.ApplyResponsiveLayout(compact, safeTop)
		adminUi.ToggleButton.Position = compact and UDim2.new(0, 10, 0, safeTop + 148) or UDim2.new(0, 14, 0.5, 74)
		adminUi.ToggleButton.Size = compact and UDim2.fromOffset(52, 52) or UDim2.fromOffset(58, 58)
		adminUi.ToggleButton.TextSize = compact and 16 or 18
		adminUi.Panel.Size = compact and UDim2.new(1, -14, 1, -20) or UDim2.new(0.92, 0, 0.88, 0)
		adminUi.Panel.Position = UDim2.new(0.5, 0, 0.5, compact and math.floor(safeTop * 0.15) or 0)
		adminUi.Title.TextSize = compact and 20 or 24
		adminUi.Subtitle.TextSize = compact and 11 or 12
		adminUi.CloseButton.Size = compact and UDim2.fromOffset(72, 30) or UDim2.fromOffset(86, 34)
		adminUi.CloseButton.TextSize = compact and 11 or 13

		if compact then
			adminUi.TargetPanel.Position = UDim2.fromOffset(12, 72)
			adminUi.TargetPanel.Size = UDim2.new(1, -24, 0, 248)
			adminUi.CenterPanel.Position = UDim2.fromOffset(12, 332)
			adminUi.CenterPanel.Size = UDim2.new(1, -24, 1, -520)
			adminUi.AnalyticsPanel.Position = UDim2.new(0, 12, 1, -188)
			adminUi.AnalyticsPanel.Size = UDim2.new(1, -24, 0, 176)

			adminUi.ScopeTitle.TextSize = 16
			adminUi.ScopeFrame.Size = UDim2.new(1, -24, 0, 30)
			adminUi.TargetSummary.Position = UDim2.fromOffset(12, 76)
			adminUi.TargetSummary.Size = UDim2.new(1, -24, 0, 24)
			adminUi.TargetSummary.TextSize = 11
			adminUi.TargetSearchBox.Position = UDim2.fromOffset(12, 104)
			adminUi.TargetSearchBox.Size = UDim2.new(1, -24, 0, 32)
			adminUi.TargetSearchBox.TextSize = 12
			adminUi.ApplyTargetButton.Position = UDim2.fromOffset(12, 142)
			adminUi.ApplyTargetButton.Size = UDim2.new(1, -24, 0, 30)
			adminUi.PlayerListLabel.Position = UDim2.fromOffset(12, 176)
			adminUi.PlayerListLabel.TextSize = 13
			adminUi.PlayerScroll.Position = UDim2.fromOffset(12, 198)
			adminUi.PlayerScroll.Size = UDim2.new(1, -24, 1, -210)

			adminUi.CharacterSection.Size = UDim2.new(1, 0, 0, 452)
			adminUi.CharacterPreview.Position = UDim2.fromOffset(12, 38)
			adminUi.CharacterPreview.Size = UDim2.fromOffset(76, 76)
			adminUi.CharacterName.Position = UDim2.fromOffset(98, 42)
			adminUi.CharacterName.Size = UDim2.new(1, -110, 0, 18)
			adminUi.CharacterName.TextSize = 15
			adminUi.CharacterMeta.Position = UDim2.fromOffset(98, 62)
			adminUi.CharacterMeta.Size = UDim2.new(1, -110, 0, 16)
			adminUi.CharacterMeta.TextSize = 11
			adminUi.AmountBox.Position = UDim2.fromOffset(12, 124)
			adminUi.AmountBox.Size = UDim2.fromOffset(86, 30)
			adminUi.LuckBox.Position = UDim2.fromOffset(104, 124)
			adminUi.LuckBox.Size = UDim2.fromOffset(86, 30)
			adminUi.PassLevelBox.Position = UDim2.fromOffset(196, 124)
			adminUi.PassLevelBox.Size = UDim2.fromOffset(96, 30)
			adminUi.GiveCharacterButton.Position = UDim2.fromOffset(12, 162)
			adminUi.GiveCharacterButton.Size = UDim2.fromOffset(86, 30)
			adminUi.ForceRollButton.Position = UDim2.fromOffset(104, 162)
			adminUi.ForceRollButton.Size = UDim2.new(1, -116, 0, 30)
			adminUi.RevealIndexButton.Position = UDim2.fromOffset(12, 198)
			adminUi.RevealIndexButton.Size = UDim2.fromOffset(136, 30)
			adminUi.SetLuckButton.Position = UDim2.fromOffset(154, 198)
			adminUi.SetLuckButton.Size = UDim2.fromOffset(138, 30)
			adminUi.SetPassLevelButton.Position = UDim2.fromOffset(12, 234)
			adminUi.SetPassLevelButton.Size = UDim2.new(1, -24, 0, 30)
			adminUi.CharacterGrid.Position = UDim2.fromOffset(12, 272)
			adminUi.CharacterGrid.Size = UDim2.new(1, -24, 0, 168)

			adminUi.ItemSection.Position = UDim2.fromOffset(0, 466)
			adminUi.ItemSection.Size = UDim2.new(1, 0, 0, 278)
			adminUi.ItemName.Size = UDim2.new(1, -24, 0, 20)
			adminUi.ItemName.TextSize = 15
			adminUi.ItemAmountBox.Position = UDim2.fromOffset(12, 72)
			adminUi.ItemAmountBox.Size = UDim2.fromOffset(86, 30)
			adminUi.GiveItemButton.Position = UDim2.fromOffset(104, 72)
			adminUi.GiveItemButton.Size = UDim2.fromOffset(110, 30)
			adminUi.GiveCurrencyButton.Position = UDim2.fromOffset(220, 72)
			adminUi.GiveCurrencyButton.Size = UDim2.new(1, -232, 0, 30)
			adminUi.CurrencyFrame.Position = UDim2.fromOffset(12, 108)
			adminUi.CurrencyFrame.Size = UDim2.new(1, -24, 0, 30)
			adminUi.ItemGrid.Position = UDim2.fromOffset(12, 146)
			adminUi.ItemGrid.Size = UDim2.new(1, -24, 0, 120)

			adminUi.EventSection.Position = UDim2.fromOffset(0, 758)
			adminUi.EventSection.Size = UDim2.new(1, 0, 0, 226)
			adminUi.EventDurationBox.Position = UDim2.fromOffset(12, 42)
			adminUi.EventDurationBox.Size = UDim2.fromOffset(98, 30)
			adminUi.StartEventButton.Position = UDim2.fromOffset(116, 42)
			adminUi.StartEventButton.Size = UDim2.fromOffset(116, 30)
			adminUi.PreviewCinematicButton.Position = UDim2.fromOffset(238, 42)
			adminUi.PreviewCinematicButton.Size = UDim2.new(1, -250, 0, 30)
			adminUi.EventGrid.Position = UDim2.fromOffset(12, 82)
			adminUi.EventGrid.Size = UDim2.new(1, -24, 0, 30)
			adminUi.CinematicGrid.Position = UDim2.fromOffset(12, 124)
			adminUi.CinematicGrid.Size = UDim2.new(1, -24, 0, 30)

			adminUi.BotSection.Position = UDim2.fromOffset(0, 998)
			adminUi.BotSection.Size = UDim2.new(1, 0, 0, 340)
			adminUi.BotCountBox.Position = UDim2.fromOffset(12, 42)
			adminUi.BotCountBox.Size = UDim2.fromOffset(80, 30)
			adminUi.BotIntervalBox.Position = UDim2.fromOffset(98, 42)
			adminUi.BotIntervalBox.Size = UDim2.fromOffset(80, 30)
			adminUi.StartBotRollButton.Position = UDim2.fromOffset(184, 42)
			adminUi.StartBotRollButton.Size = UDim2.fromOffset(94, 30)
			adminUi.StartBotDungeonButton.Position = UDim2.fromOffset(12, 78)
			adminUi.StartBotDungeonButton.Size = UDim2.fromOffset(128, 30)
			adminUi.StartBotRaidButton.Position = UDim2.fromOffset(146, 78)
			adminUi.StartBotRaidButton.Size = UDim2.fromOffset(110, 30)
			adminUi.StopBotButton.Position = UDim2.new(1, -88, 0, 42)
			adminUi.StopBotButton.Size = UDim2.fromOffset(76, 30)
			adminUi.BotRollModeFrame.Position = UDim2.fromOffset(12, 118)
			adminUi.BotRollModeFrame.Size = UDim2.new(1, -24, 0, 30)
			adminUi.BotStageFrame.Position = UDim2.fromOffset(12, 156)
			adminUi.BotStageFrame.Size = UDim2.new(1, -24, 0, 52)
			adminUi.BotRaidFrame.Position = UDim2.fromOffset(12, 216)
			adminUi.BotRaidFrame.Size = UDim2.new(1, -24, 0, 52)
			adminUi.BotRaidModeFrame.Position = UDim2.fromOffset(12, 276)
			adminUi.BotRaidModeFrame.Size = UDim2.new(1, -24, 0, 30)
			adminUi.BotStatusLabel.Position = UDim2.fromOffset(12, 308)
			adminUi.BotStatusLabel.Size = UDim2.new(1, -24, 0, 28)
			adminUi.BotStatusLabel.TextSize = 10

			adminUi.MessageSection.Position = UDim2.fromOffset(0, 1352)
			adminUi.MessageSection.Size = UDim2.new(1, 0, 0, 306)
			adminUi.MessageTitleBox.Position = UDim2.fromOffset(12, 42)
			adminUi.MessageTitleBox.Size = UDim2.new(1, -24, 0, 30)
			adminUi.MessageBodyBox.Position = UDim2.fromOffset(12, 80)
			adminUi.MessageBodyBox.Size = UDim2.new(1, -24, 0, 80)
			adminUi.SendMessageButton.Position = UDim2.fromOffset(12, 168)
			adminUi.SendMessageButton.Size = UDim2.fromOffset(126, 30)
			adminUi.ResetRankingButton.Position = UDim2.fromOffset(144, 168)
			adminUi.ResetRankingButton.Size = UDim2.new(1, -156, 0, 30)
			adminUi.ReasonBox.Position = UDim2.fromOffset(12, 206)
			adminUi.ReasonBox.Size = UDim2.new(1, -124, 0, 30)
			adminUi.KickButton.Position = UDim2.new(1, -106, 0, 206)
			adminUi.KickButton.Size = UDim2.fromOffset(46, 30)
			adminUi.BanButton.Position = UDim2.new(1, -54, 0, 206)
			adminUi.BanButton.Size = UDim2.fromOffset(42, 30)

			adminUi.AnalyticsTitle.TextSize = 16
			adminUi.AnalyticsSummary.Position = UDim2.fromOffset(12, 38)
			adminUi.AnalyticsSummary.Size = UDim2.new(1, -84, 0, 34)
			adminUi.AnalyticsSummary.TextSize = 11
			adminUi.AnalyticsRefreshButton.Size = UDim2.fromOffset(50, 28)
			adminUi.AnalyticsRefreshButton.TextSize = 10
			adminUi.AnalyticsScroll.Position = UDim2.fromOffset(12, 76)
			adminUi.AnalyticsScroll.Size = UDim2.new(1, -24, 1, -88)
		else
			adminUi.TargetPanel.Position = UDim2.fromOffset(18, 72)
			adminUi.TargetPanel.Size = UDim2.fromOffset(238, 600)
			adminUi.CenterPanel.Position = UDim2.fromOffset(268, 72)
			adminUi.CenterPanel.Size = UDim2.new(1, -550, 1, -90)
			adminUi.AnalyticsPanel.Position = UDim2.new(1, -270, 0, 72)
			adminUi.AnalyticsPanel.Size = UDim2.fromOffset(252, 600)

			adminUi.ScopeTitle.TextSize = 18
			adminUi.ScopeFrame.Size = UDim2.new(1, -24, 0, 34)
			adminUi.TargetSummary.Position = UDim2.fromOffset(12, 78)
			adminUi.TargetSummary.Size = UDim2.new(1, -24, 0, 34)
			adminUi.TargetSummary.TextSize = 12
			adminUi.TargetSearchBox.Position = UDim2.fromOffset(12, 116)
			adminUi.TargetSearchBox.Size = UDim2.new(1, -24, 0, 34)
			adminUi.TargetSearchBox.TextSize = 13
			adminUi.ApplyTargetButton.Position = UDim2.fromOffset(12, 156)
			adminUi.ApplyTargetButton.Size = UDim2.fromOffset(214, 30)
			adminUi.PlayerListLabel.Position = UDim2.fromOffset(12, 192)
			adminUi.PlayerListLabel.TextSize = 14
			adminUi.PlayerScroll.Position = UDim2.fromOffset(12, 214)
			adminUi.PlayerScroll.Size = UDim2.new(1, -24, 1, -226)

			adminUi.CharacterSection.Size = UDim2.new(1, 0, 0, 318)
			adminUi.CharacterPreview.Position = UDim2.fromOffset(12, 38)
			adminUi.CharacterPreview.Size = UDim2.fromOffset(88, 88)
			adminUi.CharacterName.Position = UDim2.fromOffset(110, 42)
			adminUi.CharacterName.Size = UDim2.new(1, -122, 0, 20)
			adminUi.CharacterName.TextSize = 16
			adminUi.CharacterMeta.Position = UDim2.fromOffset(110, 66)
			adminUi.CharacterMeta.Size = UDim2.new(1, -122, 0, 18)
			adminUi.CharacterMeta.TextSize = 12
			adminUi.AmountBox.Position = UDim2.fromOffset(12, 138)
			adminUi.AmountBox.Size = UDim2.fromOffset(94, 32)
			adminUi.LuckBox.Position = UDim2.fromOffset(114, 138)
			adminUi.LuckBox.Size = UDim2.fromOffset(94, 32)
			adminUi.PassLevelBox.Position = UDim2.fromOffset(216, 138)
			adminUi.PassLevelBox.Size = UDim2.fromOffset(94, 32)
			adminUi.GiveCharacterButton.Position = UDim2.fromOffset(12, 176)
			adminUi.GiveCharacterButton.Size = UDim2.fromOffset(94, 32)
			adminUi.ForceRollButton.Position = UDim2.fromOffset(114, 176)
			adminUi.ForceRollButton.Size = UDim2.fromOffset(196, 32)
			adminUi.RevealIndexButton.Position = UDim2.fromOffset(12, 214)
			adminUi.RevealIndexButton.Size = UDim2.fromOffset(144, 32)
			adminUi.SetLuckButton.Position = UDim2.fromOffset(164, 214)
			adminUi.SetLuckButton.Size = UDim2.fromOffset(146, 32)
			adminUi.SetPassLevelButton.Position = UDim2.fromOffset(12, 252)
			adminUi.SetPassLevelButton.Size = UDim2.fromOffset(144, 32)
			adminUi.CharacterGrid.Position = UDim2.fromOffset(320, 38)
			adminUi.CharacterGrid.Size = UDim2.new(1, -332, 1, -50)

			adminUi.ItemSection.Position = UDim2.fromOffset(0, 332)
			adminUi.ItemSection.Size = UDim2.new(1, 0, 0, 252)
			adminUi.ItemName.Size = UDim2.new(0, 280, 0, 20)
			adminUi.ItemName.TextSize = 16
			adminUi.ItemAmountBox.Position = UDim2.fromOffset(12, 72)
			adminUi.ItemAmountBox.Size = UDim2.fromOffset(94, 32)
			adminUi.GiveItemButton.Position = UDim2.fromOffset(114, 72)
			adminUi.GiveItemButton.Size = UDim2.fromOffset(116, 32)
			adminUi.GiveCurrencyButton.Position = UDim2.fromOffset(238, 72)
			adminUi.GiveCurrencyButton.Size = UDim2.fromOffset(128, 32)
			adminUi.CurrencyFrame.Position = UDim2.fromOffset(12, 112)
			adminUi.CurrencyFrame.Size = UDim2.new(0, 354, 0, 32)
			adminUi.ItemGrid.Position = UDim2.fromOffset(12, 152)
			adminUi.ItemGrid.Size = UDim2.new(1, -24, 1, -164)

			adminUi.EventSection.Position = UDim2.fromOffset(0, 598)
			adminUi.EventSection.Size = UDim2.new(1, 0, 0, 214)
			adminUi.BotSection.Position = UDim2.fromOffset(0, 826)
			adminUi.BotSection.Size = UDim2.new(1, 0, 0, 272)
			adminUi.BotCountBox.Position = UDim2.fromOffset(12, 42)
			adminUi.BotCountBox.Size = UDim2.fromOffset(90, 32)
			adminUi.BotIntervalBox.Position = UDim2.fromOffset(110, 42)
			adminUi.BotIntervalBox.Size = UDim2.fromOffset(90, 32)
			adminUi.StartBotRollButton.Position = UDim2.fromOffset(208, 42)
			adminUi.StartBotRollButton.Size = UDim2.fromOffset(96, 32)
			adminUi.StartBotDungeonButton.Position = UDim2.fromOffset(312, 42)
			adminUi.StartBotDungeonButton.Size = UDim2.fromOffset(124, 32)
			adminUi.StartBotRaidButton.Position = UDim2.fromOffset(444, 42)
			adminUi.StartBotRaidButton.Size = UDim2.fromOffset(96, 32)
			adminUi.StopBotButton.Position = UDim2.fromOffset(548, 42)
			adminUi.StopBotButton.Size = UDim2.fromOffset(72, 32)
			adminUi.BotRollModeFrame.Position = UDim2.fromOffset(12, 84)
			adminUi.BotRollModeFrame.Size = UDim2.new(1, -24, 0, 34)
			adminUi.BotStageFrame.Position = UDim2.fromOffset(12, 126)
			adminUi.BotStageFrame.Size = UDim2.new(1, -24, 0, 34)
			adminUi.BotRaidFrame.Position = UDim2.fromOffset(12, 168)
			adminUi.BotRaidFrame.Size = UDim2.new(1, -24, 0, 34)
			adminUi.BotRaidModeFrame.Position = UDim2.fromOffset(12, 210)
			adminUi.BotRaidModeFrame.Size = UDim2.new(1, -24, 0, 34)
			adminUi.BotStatusLabel.Position = UDim2.fromOffset(12, 244)
			adminUi.BotStatusLabel.Size = UDim2.new(1, -24, 0, 18)
			adminUi.BotStatusLabel.TextSize = 11

			adminUi.MessageSection.Position = UDim2.fromOffset(0, 1112)
			adminUi.MessageSection.Size = UDim2.new(1, 0, 0, 260)
			adminUi.MessageTitleBox.Position = UDim2.fromOffset(12, 42)
			adminUi.MessageTitleBox.Size = UDim2.new(0, 500, 0, 32)
			adminUi.MessageBodyBox.Position = UDim2.fromOffset(12, 80)
			adminUi.MessageBodyBox.Size = UDim2.new(1, -24, 0, 70)
			adminUi.SendMessageButton.Position = UDim2.fromOffset(12, 160)
			adminUi.SendMessageButton.Size = UDim2.fromOffset(132, 32)
			adminUi.ResetRankingButton.Position = UDim2.fromOffset(152, 160)
			adminUi.ResetRankingButton.Size = UDim2.fromOffset(136, 32)
			adminUi.ReasonBox.Position = UDim2.fromOffset(12, 202)
			adminUi.ReasonBox.Size = UDim2.fromOffset(314, 32)
			adminUi.KickButton.Position = UDim2.fromOffset(334, 202)
			adminUi.KickButton.Size = UDim2.fromOffset(70, 32)
			adminUi.BanButton.Position = UDim2.fromOffset(412, 202)
			adminUi.BanButton.Size = UDim2.fromOffset(70, 32)

			adminUi.AnalyticsTitle.TextSize = 18
			adminUi.AnalyticsSummary.Position = UDim2.fromOffset(12, 40)
			adminUi.AnalyticsSummary.Size = UDim2.new(1, -24, 0, 40)
			adminUi.AnalyticsSummary.TextSize = 12
			adminUi.AnalyticsRefreshButton.Size = UDim2.fromOffset(54, 30)
			adminUi.AnalyticsRefreshButton.TextSize = 11
			adminUi.AnalyticsScroll.Position = UDim2.fromOffset(12, 86)
			adminUi.AnalyticsScroll.Size = UDim2.new(1, -24, 1, -98)
		end

		adminUi.ActionScroll.Size = UDim2.fromScale(1, 1)
		adminUi.ActionScroll.CanvasSize = UDim2.fromOffset(0, compact and 1674 or 1380)
	end

	adminUi.ToggleButton.MouseButton1Click:Connect(function()
		setVisible(not adminUi.Visible)
	end)
	adminUi.CloseButton.MouseButton1Click:Connect(function()
		setVisible(false)
	end)
	adminUi.ScopeButtonPlayer.MouseButton1Click:Connect(function()
		adminUi.SelectedScope = "Player"
		module.RefreshText()
	end)
	adminUi.ScopeButtonServer.MouseButton1Click:Connect(function()
		adminUi.SelectedScope = "Server"
		module.RefreshText()
	end)
	adminUi.ScopeButtonGlobal.MouseButton1Click:Connect(function()
		adminUi.SelectedScope = "Global"
		module.RefreshText()
	end)
	adminUi.ApplyTargetButton.MouseButton1Click:Connect(function()
		adminUi.SelectedTargetUserId = nil
		adminUi.SelectedTargetQuery = tostring(adminUi.TargetSearchBox.Text or "")
		rebuildPlayerList()
		module.RefreshText()
	end)
	adminUi.AnalyticsRefreshButton.MouseButton1Click:Connect(function()
		module.RefreshState()
	end)

	adminUi.GiveCharacterButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "GiveCharacter"
		payload.ModelName = adminUi.SelectedCharacterModelName
		payload.Amount = tonumber(adminUi.AmountBox.Text) or 1
		executeAction(payload)
	end)
	adminUi.ForceRollButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "SetForcedRoll"
		payload.ModelName = adminUi.SelectedCharacterModelName
		executeAction(payload)
	end)
	adminUi.RevealIndexButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "RevealIndexEntry"
		payload.ModelName = adminUi.SelectedCharacterModelName
		executeAction(payload)
	end)
	adminUi.SetLuckButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "SetLuckPercent"
		payload.LuckPercent = tonumber(adminUi.LuckBox.Text) or 0
		executeAction(payload)
	end)
	adminUi.SetPassLevelButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "SetSeasonPassLevel"
		payload.Level = tonumber(adminUi.PassLevelBox.Text) or 1
		executeAction(payload)
	end)
	adminUi.GiveItemButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "GiveItem"
		payload.ItemId = adminUi.SelectedItemId
		payload.Amount = tonumber(adminUi.ItemAmountBox.Text) or 1
		executeAction(payload)
	end)
	adminUi.GiveCurrencyButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "GiveCurrency"
		payload.Currency = adminUi.SelectedCurrency
		payload.Amount = tonumber(adminUi.ItemAmountBox.Text) or 1
		executeAction(payload)
	end)
	adminUi.StartEventButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "StartEvent"
		payload.EventId = adminUi.SelectedEventId
		payload.DurationSeconds = tonumber(adminUi.EventDurationBox.Text) or 300
		executeAction(payload)
	end)
	adminUi.PreviewCinematicButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "PreviewCinematic"
		payload.CinematicId = adminUi.SelectedCinematicId
		executeAction(payload)
	end)
	adminUi.StartBotRollButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "StartBotRoll"
		payload.Count = tonumber(adminUi.BotCountBox.Text) or 1
		payload.IntervalSeconds = tonumber(adminUi.BotIntervalBox.Text) or 0.12
		payload.RollMode = adminUi.SelectedBotRollMode
		executeAction(payload)
	end)
	adminUi.StartBotDungeonButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "StartBotDungeon"
		payload.Count = tonumber(adminUi.BotCountBox.Text) or 1
		payload.IntervalSeconds = tonumber(adminUi.BotIntervalBox.Text) or 0.12
		payload.StageId = adminUi.SelectedBotStageId
		executeAction(payload)
	end)
	adminUi.StartBotRaidButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "StartBotRaid"
		payload.Count = tonumber(adminUi.BotCountBox.Text) or 1
		payload.IntervalSeconds = tonumber(adminUi.BotIntervalBox.Text) or 0.12
		payload.RaidDefinitionId = adminUi.SelectedBotRaidDefinitionId
		payload.RaidModeName = adminUi.SelectedBotRaidModeName
		executeAction(payload)
	end)
	adminUi.StopBotButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "StopBotJob"
		payload.Reason = uiText.Text("\u{30A2}\u{30C9}\u{30DF}\u{30F3}\u{304C} bot \u{3092}\u{505C}\u{6B62}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Admin stopped the bot job.")
		executeAction(payload)
	end)
	adminUi.SendMessageButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "SendMessage"
		payload.Title = tostring(adminUi.MessageTitleBox.Text or "")
		payload.Body = tostring(adminUi.MessageBodyBox.Text or "")
		executeAction(payload)
	end)
	adminUi.ResetRankingButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "ResetRanking"
		executeAction(payload)
	end)
	adminUi.KickButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "KickPlayer"
		payload.Reason = tostring(adminUi.ReasonBox.Text or "")
		executeAction(payload)
	end)
	adminUi.BanButton.MouseButton1Click:Connect(function()
		local payload = buildTargetPayload()
		payload.ActionId = "BanPlayer"
		payload.Reason = tostring(adminUi.ReasonBox.Text or "")
		executeAction(payload)
	end)

	module.RefreshText()
	return module
end

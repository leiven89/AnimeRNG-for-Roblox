return function(deps)
	local TweenService = deps.TweenService :: any
	local RunService = deps.RunService :: any
	local SoundService = deps.SoundService :: any
	local config = deps.config :: any
	local rootScale = deps.rootScale :: any
	local rollUi = deps.rollUi :: any
	local inventoryUi = deps.inventoryUi :: any
	local inventoryButton = deps.inventoryButton :: any
	local workspaceRef = deps.workspaceRef :: any
	local CARD_WIDTH = deps.CARD_WIDTH :: any
	local CARD_GAP = deps.CARD_GAP :: any
	local STOP_INDEX = deps.STOP_INDEX :: any
	local buildReelSequence = deps.buildReelSequence :: any
	local renderReel = deps.renderReel :: any
	local highlightClosestCard = deps.highlightClosestCard :: any
	local getInventoryTargetPosition = deps.getInventoryTargetPosition :: any
	local isCompactViewport = deps.isCompactViewport :: any
	local getSelfState = deps.getSelfState :: any
	local setInventoryOpenState = deps.setInventoryOpenState :: any
	local uiText = deps.uiText :: any
	local create = deps.create :: any
	local clearStandaloneViewport = deps.clearStandaloneViewport :: any
	local createCharacterCloseupPreview = deps.createCharacterCloseupPreview :: any

	local module = {}
	local cinematicToken = 0
	local cinematicSound = create("Sound", {
		Name = "RareCinematicSound",
		Volume = 0.85,
		Parent = SoundService,
	})

	local function playTween(tween)
		local completed = false
		local connection
		connection = tween.Completed:Connect(function()
			completed = true
			connection:Disconnect()
		end)

		tween:Play()
		while not completed do
			RunService.RenderStepped:Wait()
			highlightClosestCard()
		end
	end

	function module.AnimateReel(result)
		local sequence = buildReelSequence(result)
		renderReel(sequence)

		local scale = rootScale.Scale
		if scale <= 0 then
			scale = 1
		end

		local clipWidth = rollUi.ReelClipFrame.AbsoluteSize.X / scale
		local resultCardLocalX = (STOP_INDEX - 1) * (CARD_WIDTH + CARD_GAP)
		local centerOffset = (clipWidth / 2) - (CARD_WIDTH / 2)
		local targetX = centerOffset - resultCardLocalX
		local overshootX = targetX - 18

		local firstTween = TweenService:Create(
			rollUi.ReelContainer,
			TweenInfo.new(config.RollAnimationDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(overshootX, 9) }
		)

		local settleTween = TweenService:Create(
			rollUi.ReelContainer,
			TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(targetX, 9) }
		)

		playTween(firstTween)
		playTween(settleTween)
		highlightClosestCard()
	end

	function module.SetInventoryOpen(open)
		setInventoryOpenState(open)
		local selfState = getSelfState()
		local giftCount = selfState and selfState.Profile and selfState.Profile.GiftInboxCount or 0
		local badgeLabel = inventoryButton and inventoryButton:FindFirstChild("GiftBadge")
		if badgeLabel and badgeLabel:IsA("TextLabel") then
			badgeLabel.Visible = (not open) and giftCount > 0
			badgeLabel.Text = tostring(giftCount)
		end
		local buttonLabel = inventoryButton and inventoryButton:FindFirstChild("ButtonLabel")
		if buttonLabel and buttonLabel:IsA("TextLabel") then
			buttonLabel.Text = open and uiText.Text("X", "X") or ""
		elseif inventoryButton and inventoryButton:IsA("TextButton") then
			local closedLabel = giftCount > 0 and ("INVENTORY (%d)"):format(giftCount) or uiText.Text("INVENTORY", "INVENTORY")
			inventoryButton.Text = open and uiText.Text("CLOSE", "CLOSE") or closedLabel
		end
		local viewportSize = workspaceRef.CurrentCamera and workspaceRef.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local targetPosition = getInventoryTargetPosition(open, isCompactViewport(viewportSize))
		TweenService:Create(
			inventoryUi.Panel,
			TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = targetPosition }
		):Play()
	end

	function module.FormatSeconds(totalSeconds)
		local seconds = math.max(math.floor(totalSeconds), 0)
		local minutes = math.floor(seconds / 60)
		local remainder = seconds % 60
		return string.format("%02d:%02d", minutes, remainder)
	end

	local function cleanupCinematicUi()
		if not rollUi.Cinematic or not rollUi.Cinematic.Overlay then
			return
		end

		local cinematicUi = rollUi.Cinematic
		cinematicUi.Overlay.Visible = false
		cinematicUi.Overlay.BackgroundTransparency = 1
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
		cinematicUi.MaskLeftEye.Visible = true
		cinematicUi.MaskRightEye.Visible = true
		cinematicUi.MorphClip.Visible = false
		cinematicUi.MorphClip.Size = UDim2.fromOffset(340, 0)
		cinematicUi.MorphViewport.Visible = false
		cinematicUi.Viewport.Visible = false
		cinematicUi.NameLabel.Visible = false
		cinematicUi.SubtitleLabel.Visible = false
		cinematicUi.BoomImage.Visible = false
		cinematicUi.BoomImage.ImageTransparency = 1
		cinematicUi.BoomImage.Size = UDim2.fromOffset(420, 180)
		cinematicUi.NameLabel.Text = ""
		cinematicUi.SubtitleLabel.Text = ""
		cinematicUi.ClockLabel.Text = ""
		clearStandaloneViewport(cinematicUi.Viewport)
		clearStandaloneViewport(cinematicUi.MorphViewport)

		for _, child in ipairs(cinematicUi.CrackContainer:GetChildren()) do
			child:Destroy()
		end

		for _, bird in ipairs(cinematicUi.Birds or {}) do
			bird.Visible = false
			bird.BackgroundTransparency = 0
		end
	end

	local function playCue(soundId, volume, playbackSpeed)
		if type(soundId) ~= "string" or soundId == "" then
			return
		end
		cinematicSound.SoundId = soundId
		cinematicSound.Volume = volume or 0.85
		cinematicSound.PlaybackSpeed = playbackSpeed or 1
		cinematicSound.TimePosition = 0
		cinematicSound:Play()
	end

	local function renderRevealCharacter(cinematicData, subtitleText, subtitleColor)
		local cinematicUi = rollUi.Cinematic
		clearStandaloneViewport(cinematicUi.Viewport)
		createCharacterCloseupPreview(
			cinematicUi.Viewport,
			cinematicData.ModelName or cinematicData.CinematicId or "",
			cinematicData.DisplayName or cinematicData.ModelName or cinematicData.CinematicId or "Rare"
		)
		cinematicUi.Viewport.Visible = true
		cinematicUi.NameLabel.Text = cinematicData.DisplayName or cinematicData.ModelName or cinematicData.CinematicId or "Rare"
		cinematicUi.NameLabel.Visible = true
		cinematicUi.SubtitleLabel.Text = subtitleText or uiText.Text("超レア演出", "Rare Reveal")
		cinematicUi.SubtitleLabel.TextColor3 = subtitleColor or Color3.fromRGB(191, 219, 254)
		cinematicUi.SubtitleLabel.Visible = true
	end

	local function waitSeconds(seconds, token, onStep)
		local endsAt = os.clock() + seconds
		while os.clock() < endsAt do
			if token ~= cinematicToken then
				return false
			end
			if onStep then
				onStep()
			end
			RunService.RenderStepped:Wait()
		end
		return token == cinematicToken
	end

	local function playDioCinematic(cinematicData, token)
		local cinematicUi = rollUi.Cinematic
		cinematicUi.Overlay.Visible = true
		cinematicUi.Overlay.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
		cinematicUi.CenterRing.Visible = true
		cinematicUi.HourHand.Visible = true
		cinematicUi.MinuteHand.Visible = true
		cinematicUi.ClockLabel.Visible = true
		cinematicUi.ClockLabel.Text = "TIME LOCK"
		cinematicUi.Wash.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.DioTimeStop, 0.9, 1)

		local overlayTween = TweenService:Create(cinematicUi.Overlay, TweenInfo.new(0.2), {
			BackgroundTransparency = 0.15,
		})
		overlayTween:Play()
		local washTween = TweenService:Create(cinematicUi.Wash, TweenInfo.new(0.2), {
			BackgroundTransparency = 0.58,
		})
		washTween:Play()

		local startTime = os.clock()
		if not waitSeconds(1.35, token, function()
			local elapsed = os.clock() - startTime
			cinematicUi.HourHand.Rotation = elapsed * 220
			cinematicUi.MinuteHand.Rotation = elapsed * 520
			cinematicUi.ClockLabel.Text = (math.floor(elapsed * 8) % 2 == 0) and "TICK... TOCK..." or "TIME LOCK"
		end) then
			return
		end
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.DioTick, 0.55, 1)

		cinematicUi.CrackContainer.Visible = true
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.DioShatter, 1, 1)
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
					Size = UDim2.fromOffset(4, 0),
					Rotation = (360 / 8) * crackIndex + ((crackIndex % 2 == 0) and 14 or -12),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					ZIndex = 185,
					Parent = cinematicUi.CrackContainer,
				})
				TweenService:Create(line, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(4, 420),
					BackgroundTransparency = 0.08,
				}):Play()
			end
		end

		cinematicUi.Wash.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		cinematicUi.Wash.BackgroundTransparency = 0.15
		waitSeconds(0.18, token)
		if token ~= cinematicToken then
			return
		end

		cinematicUi.CenterRing.Visible = false
		cinematicUi.HourHand.Visible = false
		cinematicUi.MinuteHand.Visible = false
		cinematicUi.ClockLabel.Visible = false
		cinematicUi.Wash.BackgroundTransparency = 0.8
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.DioBoom, 1, 1)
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
		renderRevealCharacter(cinematicData, uiText.Text("時が止まった", "Time Stopped"), Color3.fromRGB(250, 204, 21))
		waitSeconds(1.0, token)
	end

	local function playGinCinematic(cinematicData, token)
		local cinematicUi = rollUi.Cinematic
		cinematicUi.Overlay.Visible = true
		cinematicUi.Overlay.BackgroundColor3 = Color3.fromRGB(6, 10, 18)
		TweenService:Create(cinematicUi.Overlay, TweenInfo.new(0.15), {
			BackgroundTransparency = 0.22,
		}):Play()
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.GinSlash, 0.95, 1)

		local slash = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(0, 14),
			Rotation = -18,
			BackgroundColor3 = Color3.fromRGB(226, 232, 240),
			BorderSizePixel = 0,
			ZIndex = 186,
			Parent = cinematicUi.Overlay,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 999),
			Parent = slash,
		})

		local redTrail = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(0, 4),
			Rotation = -18,
			BackgroundColor3 = Color3.fromRGB(239, 68, 68),
			BorderSizePixel = 0,
			ZIndex = 185,
			Parent = cinematicUi.Overlay,
		})
		create("UICorner", {
			CornerRadius = UDim.new(0, 999),
			Parent = redTrail,
		})

		TweenService:Create(slash, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(840, 14),
		}):Play()
		TweenService:Create(redTrail, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(920, 4),
			BackgroundTransparency = 0.35,
		}):Play()

		waitSeconds(0.34, token)
		if token ~= cinematicToken then
			return
		end

		slash:Destroy()
		redTrail:Destroy()
		renderRevealCharacter(cinematicData, uiText.Text("刃が届いた", "Blade Reached You"), Color3.fromRGB(226, 232, 240))
		waitSeconds(0.95, token)
	end

	local function playWhiteCinematic(cinematicData, token)
		local cinematicUi = rollUi.Cinematic
		cinematicUi.Overlay.Visible = true
		cinematicUi.Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		TweenService:Create(cinematicUi.Overlay, TweenInfo.new(0.15), {
			BackgroundTransparency = 0.12,
		}):Play()
		cinematicUi.Mask.Visible = true
		local whiteMaskImageId = config.RareCinematicImageIds and config.RareCinematicImageIds.WhiteMask or ""
		local hasWhiteMaskImage = type(whiteMaskImageId) == "string" and whiteMaskImageId ~= ""
		cinematicUi.MaskImage.Visible = hasWhiteMaskImage
		cinematicUi.MaskImage.Image = hasWhiteMaskImage and whiteMaskImageId or ""
		cinematicUi.MaskLeftEye.Visible = not hasWhiteMaskImage
		cinematicUi.MaskRightEye.Visible = not hasWhiteMaskImage
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.WhiteMask, 0.95, 1)

		local maskStartSize = 120
		local maskTargetSize = math.max(
			workspaceRef.CurrentCamera and workspaceRef.CurrentCamera.ViewportSize.X or 1280,
			workspaceRef.CurrentCamera and workspaceRef.CurrentCamera.ViewportSize.Y or 720
		) * 1.8
		local maskStart = os.clock()
		if not waitSeconds(0.85, token, function()
			local progress = math.clamp((os.clock() - maskStart) / 0.85, 0, 1)
			local currentSize = maskStartSize + ((maskTargetSize - maskStartSize) * progress)
			cinematicUi.Mask.Size = UDim2.fromOffset(currentSize, currentSize)
			cinematicUi.Mask.Rotation = progress * 20
			cinematicUi.Mask.BackgroundTransparency = 0.04 * (1 - progress)
		end) then
			return
		end

		cinematicUi.Wash.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		cinematicUi.Wash.BackgroundTransparency = 0.08
		waitSeconds(0.16, token)
		if token ~= cinematicToken then
			return
		end

		cinematicUi.Mask.Visible = false
		cinematicUi.Wash.BackgroundTransparency = 0.82
		renderRevealCharacter(cinematicData, uiText.Text("仮面の奥", "Behind the Mask"), Color3.fromRGB(248, 250, 252))
		waitSeconds(1.0, token)
	end

	local function playLelouchCinematic(cinematicData, token)
		local cinematicUi = rollUi.Cinematic
		cinematicUi.Overlay.Visible = true
		cinematicUi.Overlay.BackgroundColor3 = Color3.fromRGB(18, 0, 0)
		TweenService:Create(cinematicUi.Overlay, TweenInfo.new(0.15), {
			BackgroundTransparency = 0.16,
		}):Play()
		playCue(config.RareCinematicSoundIds and config.RareCinematicSoundIds.LelouchBird, 0.8, 1)

		local morphCandidates = { "Luffy", "Isagi", "Gin", "Gojo", "IchigoWhite", "DIO" }
		for birdIndex, bird in ipairs(cinematicUi.Birds or {}) do
			bird.Visible = true
			bird.Position = UDim2.fromScale(-0.2 - (birdIndex * 0.08), 0.32 + (birdIndex * 0.1))
		end

		local cycleStart = os.clock()
		if not waitSeconds(1.15, token, function()
			local elapsed = os.clock() - cycleStart
			for birdIndex, bird in ipairs(cinematicUi.Birds or {}) do
				local xPosition = ((elapsed * 0.9) + (birdIndex * 0.12)) % 1.4
				bird.Position = UDim2.fromScale(-0.2 + xPosition, 0.28 + (birdIndex * 0.13))
				bird.Rotation = 45 + math.sin(elapsed * 6 + birdIndex) * 25
				bird.BackgroundTransparency = 0.12 + (birdIndex * 0.05)
			end

			local candidateIndex = math.max(1, (math.floor(elapsed * 8) % #morphCandidates) + 1)
			local candidateModel = morphCandidates[candidateIndex]
			clearStandaloneViewport(cinematicUi.Viewport)
			createCharacterCloseupPreview(cinematicUi.Viewport, candidateModel, candidateModel)
			cinematicUi.Viewport.Visible = true
			cinematicUi.NameLabel.Text = uiText.Text("書き換え中...", "Rewriting...")
			cinematicUi.NameLabel.Visible = true
			cinematicUi.SubtitleLabel.Text = uiText.Text("王命の眼が運命を塗り替える", "The royal eye rewrites fate")
			cinematicUi.SubtitleLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
			cinematicUi.SubtitleLabel.Visible = true
		end) then
			return
		end

		renderRevealCharacter(cinematicData, uiText.Text("王命発動", "Royal Command"), Color3.fromRGB(248, 113, 113))
		waitSeconds(1.0, token)
	end

	function module.PlayRareCinematic(cinematicData)
		if type(cinematicData) ~= "table" then
			return
		end

		local cinematicId = tostring(cinematicData.CinematicId or cinematicData.ModelName or "")
		if cinematicId == "" or not rollUi.Cinematic or not rollUi.Cinematic.Overlay then
			return
		end

		cinematicToken += 1
		local token = cinematicToken
		cleanupCinematicUi()

		if cinematicId == "DIO" then
			playDioCinematic(cinematicData, token)
		elseif cinematicId == "Gin" then
			playGinCinematic(cinematicData, token)
		elseif cinematicId == "IchigoWhite" then
			playWhiteCinematic(cinematicData, token)
		elseif cinematicId == "Lelouch" then
			playLelouchCinematic(cinematicData, token)
		end

		if token == cinematicToken then
			cleanupCinematicUi()
		end
	end

	return module
end

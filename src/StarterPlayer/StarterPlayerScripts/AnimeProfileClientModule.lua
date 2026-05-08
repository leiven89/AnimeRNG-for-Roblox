return function(deps)
	local profileUi = deps.profileUi :: any
	local uiText = deps.uiText :: any
	local inventoryUi = deps.inventoryUi :: any
	local config = deps.config :: any
	local create = deps.create :: any
	local Players = deps.Players :: any
	local localPlayer = deps.localPlayer :: any
	local getUserThumbnail = deps.getUserThumbnail :: any
	local getRarityColor = deps.getRarityColor :: any
	local clearStandaloneViewport = deps.clearStandaloneViewport :: any
	local createCharacterCloseupPreview = deps.createCharacterCloseupPreview :: any
	local equipRemote = deps.equipRemote :: any
	local equipTitleRemote = deps.equipTitleRemote :: any
	local profileRemote = deps.profileRemote :: any
	local leaderboardRemote = deps.leaderboardRemote :: any
	local showSystemMessage = deps.showSystemMessage :: any
	local rollUi = deps.rollUi :: any
	local onStateUpdated = deps.onStateUpdated :: any
	local refreshStateViews = deps.refreshStateViews :: any
	local localizeViewedProfile = deps.localizeViewedProfile :: any

	local viewedProfile = nil
	local leaderboardState = nil
	local equipEntryFrames = {}

	local module = {}

	profileUi.RebuildEquipList = function()
		for _, frame in ipairs(equipEntryFrames) do
			frame:Destroy()
		end
		equipEntryFrames = {}

		local selfState = deps.getSelfState()
		if not selfState or not selfState.Inventory then
			profileUi.EquipListScroll.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		local yOffset = 12
		for _, entry in ipairs(selfState.Inventory.Entries) do
			if entry.Owned then
				local rarityColor = getRarityColor(entry.Rarity)
				local row = create("Frame", {
					Size = UDim2.new(1, -18, 0, 72),
					Position = UDim2.fromOffset(10, yOffset),
					BackgroundColor3 = Color3.fromRGB(17, 24, 39),
					BorderSizePixel = 0,
					Parent = profileUi.EquipListScroll,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 14),
					Parent = row,
				})

				create("UIStroke", {
					Color = rarityColor,
					Thickness = 1.1,
					Transparency = 0.18,
					Parent = row,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(14, 10),
					Size = UDim2.new(1, -122, 0, 24),
					Font = Enum.Font.GothamBold,
					Text = entry.DisplayName,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 16,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = row,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(14, 34),
					Size = UDim2.new(1, -122, 0, 18),
					Font = Enum.Font.GothamMedium,
					Text = ("%s  |  x%d"):format(entry.Rarity, entry.Count),
					TextColor3 = rarityColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = row,
				})

				local isEquipped = selfState.Profile.EquippedModelName == entry.ModelName
				local button = create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -12, 0.5, 0),
					Size = UDim2.fromOffset(90, 34),
					AutoButtonColor = false,
					BackgroundColor3 = isEquipped and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(59, 130, 246),
					BorderSizePixel = 0,
					Font = Enum.Font.GothamBold,
					Text = isEquipped and "EQUIPPED" or "EQUIP",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 13,
					Parent = row,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 12),
					Parent = button,
				})

				if not isEquipped then
					button.MouseButton1Click:Connect(function()
						rollUi.StatusLabel.Text = "Equipping..."
						local success, response = pcall(function()
							return equipRemote:InvokeServer(entry.ModelName)
						end)

						if success and response and response.Success and response.State then
							onStateUpdated(response.State)
						else
							rollUi.StatusLabel.Text = response and response.Message or "Equip failed."
							rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
						end
					end)
				end

				equipEntryFrames[#equipEntryFrames + 1] = row
				yOffset += 82
			end
		end

		profileUi.EquipListScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
	end

	module.UpdateProfileView = function()
		local selfState = deps.getSelfState()
		if not selfState or not selfState.Profile then
			profileUi.MyProfileInfo.Text = uiText.Text("\u{8AAD}\u{307F}\u{8FBC}\u{307F}\u{4E2D}...", "Loading...")
			profileUi.MyEquippedLabel.Text = uiText.Text("\u{306A}\u{3057}", "None")
			profileUi.EquippedTitleLabel.Text = uiText.Text("\u{306A}\u{3057}", "None")
			profileUi.EquippedTitleDescLabel.Text = ""
			profileUi.TitleListFrame.CanvasSize = UDim2.fromOffset(0, 0)
			clearStandaloneViewport(profileUi.MyEquippedViewport)
			for _, button in ipairs(profileUi.TitleButtons) do
				button:Destroy()
			end
			profileUi.TitleButtons = {}
			return
		end

		local profile = selfState.Profile
		profileUi.MyProfileInfo.Text = table.concat({
			("%s: %s"):format(uiText.Text("\u{540D}\u{524D}", "Name"), profile.UserName),
			("UserId: %d"):format(profile.UserId),
			("%s: %d"):format(uiText.Text("\u{7DCF}\u{30ED}\u{30FC}\u{30EB}\u{56DE}\u{6570}", "Total Rolls"), profile.TotalRolls),
			("%s: %d"):format(uiText.Text("\u{304B}\u{3051}\u{3089}", "Shards"), profile.Shards),
			("%s: %d"):format(uiText.Text("JJK\u{30B3}\u{30A4}\u{30F3}", "JJK Coins"), profile.EventCurrencies.JJK or 0),
			("%s: %d"):format(uiText.Text("PVP\u{30B3}\u{30A4}\u{30F3}", "PVP Coins"), profile.EventCurrencies.PVP or 0),
			("%s: +%d%%"):format(uiText.Text("\u{30E9}\u{30C3}\u{30AF}", "Luck"), profile.TotalLuckPercent or 0),
			("%s: %d / %d"):format(uiText.Text("\u{5BBF}\u{513A}\u{30ED}\u{30FC}\u{30EB}", "Sukuna Roll"), profile.SukunaCharge or 0, profile.SukunaChargeRequired or config.SukunaChargeRequired),
			("%s: ATK %d | HP %d | SPD %d"):format(
				uiText.Text("\u{88C5}\u{5099}\u{30B9}\u{30C6}\u{30FC}\u{30BF}\u{30B9}", "Equipped Stats"),
				profile.EquippedATK or 0,
				profile.EquippedHP or 0,
				profile.EquippedSPD or 0
			),
			("%s: %s"):format(uiText.Text("\u{88C5}\u{5099}\u{6280}", "Equipped Skill"), profile.EquippedSkillName ~= "" and profile.EquippedSkillName or uiText.Text("\u{306A}\u{3057}", "None")),
			inventoryUi.FormatLuckEffectText(profile.ActiveEffects),
			("%s: %d"):format(uiText.Text("\u{30C0}\u{30F3}\u{30B8}\u{30E7}\u{30F3}\u{30AF}\u{30EA}\u{30A2}\u{6570}", "Dungeon Clears"), profile.DungeonClearCounts and (profile.DungeonClearCounts.FrierenDungeon or 0) or 0),
		}, "\n")

		profileUi.MyEquippedLabel.Text = profile.EquippedDisplayName or uiText.Text("\u{306A}\u{3057}", "None")
		profileUi.MyEquippedLabel.TextColor3 = getRarityColor(profile.EquippedRarity)
		profileUi.EquippedTitleLabel.Text = profile.EquippedTitleName ~= "" and profile.EquippedTitleName or uiText.Text("\u{306A}\u{3057}", "None")
		profileUi.EquippedTitleDescLabel.Text = profile.EquippedTitleDescription or ""

		clearStandaloneViewport(profileUi.MyEquippedViewport)
		if profile.EquippedModelName and profile.EquippedModelName ~= "" then
			createCharacterCloseupPreview(profileUi.MyEquippedViewport, profile.EquippedModelName, profile.EquippedDisplayName)
		end

		for _, button in ipairs(profileUi.TitleButtons) do
			button:Destroy()
		end
		profileUi.TitleButtons = {}

		if selfState.Inventory and selfState.Inventory.Titles then
			local yOffset = 0
			for _, titleEntry in ipairs(selfState.Inventory.Titles) do
				local owned = titleEntry.Owned
				local equipped = titleEntry.Equipped
				local row = create("TextButton", {
					Position = UDim2.fromOffset(0, yOffset),
					Size = UDim2.new(1, 0, 0, 72),
					AutoButtonColor = false,
					BackgroundColor3 = equipped and Color3.fromRGB(21, 101, 192) or (owned and Color3.fromRGB(17, 24, 39) or Color3.fromRGB(10, 14, 22)),
					BorderSizePixel = 0,
					Text = "",
					Parent = profileUi.TitleListFrame,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 12),
					Parent = row,
				})

				create("UIStroke", {
					Color = equipped and Color3.fromRGB(103, 232, 249) or (owned and Color3.fromRGB(99, 102, 241) or Color3.fromRGB(71, 85, 105)),
					Thickness = 1,
					Transparency = 0.18,
					Parent = row,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(10, 8),
					Size = UDim2.new(1, -96, 0, 18),
					Font = Enum.Font.GothamBold,
					Text = titleEntry.DisplayName,
					TextColor3 = owned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(148, 163, 184),
					TextSize = 13,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = row,
				})

				create("TextLabel", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(10, 28),
					Size = UDim2.new(1, -96, 0, 30),
					Font = Enum.Font.Gotham,
					Text = owned and (titleEntry.Description or "") or (titleEntry.UnlockDescription or uiText.Text("\u{672A}\u{89E3}\u{653E}", "Locked")),
					TextColor3 = owned and Color3.fromRGB(226, 232, 240) or Color3.fromRGB(100, 116, 139),
					TextSize = 11,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					Parent = row,
				})

				create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(72, 26),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBlack,
					Text = equipped and uiText.Translate("EQUIPPED") or (owned and uiText.Translate("EQUIP") or uiText.Translate("LOCKED")),
					TextColor3 = equipped and Color3.fromRGB(191, 219, 254) or (owned and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(100, 116, 139)),
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Right,
					Parent = row,
				})

				if owned then
					row.MouseButton1Click:Connect(function()
						local desiredTitleId = equipped and "" or titleEntry.Id
						local success, response = pcall(function()
							return equipTitleRemote:InvokeServer(desiredTitleId)
						end)

						if success and response and response.Success and response.State then
							onStateUpdated(response.State)
						else
							rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{79F0}\u{53F7}\u{88C5}\u{5099}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Title equip failed.")
							rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
						end
					end)
				end

				profileUi.TitleButtons[#profileUi.TitleButtons + 1] = row
				yOffset += 80
			end
			profileUi.TitleListFrame.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
		else
			profileUi.TitleListFrame.CanvasSize = UDim2.fromOffset(0, 0)
		end
	end

	profileUi.LookupProfile = function(queryText)
		local success, response = pcall(function()
			return profileRemote:InvokeServer(queryText)
		end)

		if success and response and response.Success then
			viewedProfile = localizeViewedProfile(response.Profile)
			module.UpdateViewedProfileText()
			profileUi.RebuildOnlinePlayers()
		else
			profileUi.ViewedProfileInfo.TextColor3 = Color3.fromRGB(248, 113, 113)
			profileUi.ViewedProfileInfo.Text = response and response.Message or uiText.Translate("Profile lookup failed.")
			clearStandaloneViewport(profileUi.ViewedProfileViewport)
		end
	end

	profileUi.RebuildOnlinePlayers = function()
		for _, frame in ipairs(profileUi.OnlinePlayerFrames) do
			frame:Destroy()
		end
		profileUi.OnlinePlayerFrames = {}

		local yOffset = 8
		local hasOther = false
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= localPlayer then
				hasOther = true
				local isSelected = viewedProfile and viewedProfile.UserId == player.UserId
				local row = create("TextButton", {
					Position = UDim2.fromOffset(8, yOffset),
					Size = UDim2.new(1, -16, 0, 52),
					AutoButtonColor = false,
					BackgroundColor3 = isSelected and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(17, 24, 39),
					BorderSizePixel = 0,
					Text = "",
					Parent = profileUi.OnlinePlayersScroll,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 10),
					Parent = row,
				})

				create("UIStroke", {
					Color = Color3.fromRGB(99, 102, 241),
					Thickness = 1,
					Transparency = 0.2,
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
					Position = UDim2.fromOffset(54, 7),
					Size = UDim2.new(1, -64, 0, 18),
					Font = Enum.Font.GothamBold,
					Text = player.DisplayName ~= player.Name and (player.DisplayName .. " (@" .. player.Name .. ")") or player.Name,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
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
					profileUi.LookupBox.Text = player.Name
					profileUi.LookupProfile(player.UserId)
				end)

				profileUi.OnlinePlayerFrames[#profileUi.OnlinePlayerFrames + 1] = row
				yOffset += 58
			end
		end

		if not hasOther then
			local label = create("TextLabel", {
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 0, 24),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = uiText.Translate("No other players online."),
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = profileUi.OnlinePlayersScroll,
			})
			profileUi.OnlinePlayerFrames[#profileUi.OnlinePlayerFrames + 1] = label
		end

		profileUi.OnlinePlayersScroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 60))
	end

	profileUi.RefreshLeaderboards = function(showStatus)
		local success, response = pcall(function()
			return leaderboardRemote:InvokeServer()
		end)

		if not success or not response or not response.Success then
			profileUi.RankingInfoLabel.Text = response and response.Message or uiText.Translate("Failed to load rankings.")
			profileUi.RankingScroll.CanvasSize = UDim2.fromOffset(0, math.max(profileUi.RankingInfoLabel.TextBounds.Y + 20, 0))
			if showStatus then
				rollUi.StatusLabel.Text = profileUi.RankingInfoLabel.Text
				rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
			end
			return
		end

		leaderboardState = response.Leaderboards
		if response.State then
			onStateUpdated(response.State)
			profileUi.ShowNewTitleMessages(response.State)
		end

		local lines = {
			uiText.Text("\u{7DCF}\u{30ED}\u{30FC}\u{30EB}\u{56DE}\u{6570}", "Total Rolls"),
		}
		for _, entry in ipairs(leaderboardState.TotalRolls or {}) do
			lines[#lines + 1] = ("%d. %s - %d"):format(entry.Rank or 0, entry.UserName or ("User " .. tostring(entry.UserId or 0)), entry.Value or 0)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = uiText.Text("SP\u{5408}\u{8A08}\u{6240}\u{6301}\u{6570}", "Total SP Owned")
		for _, entry in ipairs(leaderboardState.TotalSPOwned or {}) do
			lines[#lines + 1] = ("%d. %s - %d"):format(entry.Rank or 0, entry.UserName or ("User " .. tostring(entry.UserId or 0)), entry.Value or 0)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = uiText.Text("1\u{4F4D}\u{306F}\u{30AD}\u{30E9}\u{30E9}\u{30FB}\u{30DB}\u{30B7}\u{3092}\u{7372}\u{5F97}\u{3002}", "Top 1 gets Kirara.")
		profileUi.RankingInfoLabel.Text = table.concat(lines, "\n")
		profileUi.RankingScroll.CanvasSize = UDim2.fromOffset(0, math.max(profileUi.RankingInfoLabel.TextBounds.Y + 20, 0))

		if response.GrantedReward and response.RewardModelName ~= "" then
			showSystemMessage(
				uiText.Text("\u{30E9}\u{30F3}\u{30AD}\u{30F3}\u{30B0}\u{5831}\u{916C}", "Ranking Reward"),
				uiText.Text("%s \u{304C}\u{6240}\u{6301}\u{54C1}\u{306B}\u{8FFD}\u{52A0}\u{3055}\u{308C}\u{307E}\u{3057}\u{305F}\u{3002}", "%s has been added to your inventory."):format(response.RewardModelName),
				Color3.fromRGB(250, 204, 21)
			)
		end

		if showStatus then
			rollUi.StatusLabel.Text = uiText.Translate("Rankings updated.")
			rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
		end
	end

	profileUi.ShowNewTitleMessages = function(stateSnapshot)
		if not stateSnapshot or not stateSnapshot.NewlyUnlockedTitleIds or #stateSnapshot.NewlyUnlockedTitleIds == 0 then
			return
		end

		local titleNames = {}
		for _, unlockedId in ipairs(stateSnapshot.NewlyUnlockedTitleIds) do
			local foundName = unlockedId
			for _, titleEntry in ipairs(stateSnapshot.Inventory and stateSnapshot.Inventory.Titles or {}) do
				if titleEntry.Id == unlockedId then
					foundName = titleEntry.DisplayName
					break
				end
			end
			titleNames[#titleNames + 1] = foundName
		end

		if #titleNames > 0 then
			showSystemMessage(uiText.Translate("Title Unlocked"), table.concat(titleNames, ", "), Color3.fromRGB(103, 232, 249))
		end
	end

	module.UpdateViewedProfileText = function()
		if not viewedProfile then
			clearStandaloneViewport(profileUi.ViewedProfileViewport)
			return
		end

		local equippedColor = getRarityColor(viewedProfile.EquippedRarity)
		profileUi.ViewedProfileInfo.TextColor3 = equippedColor
		profileUi.ViewedProfileInfo.Text = table.concat({
			("%s: %s"):format(uiText.Text("\u{540D}\u{524D}", "Name"), viewedProfile.UserName),
			("UserId: %d"):format(viewedProfile.UserId),
			("%s: %d"):format(uiText.Text("\u{7DCF}\u{30ED}\u{30FC}\u{30EB}\u{56DE}\u{6570}", "Total Rolls"), viewedProfile.TotalRolls),
			("%s: %s"):format(uiText.Text("\u{88C5}\u{5099}", "Equipped"), viewedProfile.EquippedDisplayName),
			("%s: %s"):format(uiText.Text("\u{79F0}\u{53F7}", "Title"), viewedProfile.EquippedTitleName or uiText.Text("\u{306A}\u{3057}", "None")),
			("%s: +%d%%"):format(uiText.Text("\u{30E9}\u{30C3}\u{30AF}", "Luck"), viewedProfile.TotalLuckPercent or 0),
			("ATK %d | HP %d | SPD %d"):format(
				viewedProfile.EquippedATK or 0,
				viewedProfile.EquippedHP or 0,
				viewedProfile.EquippedSPD or 0
			),
		}, "\n")

		clearStandaloneViewport(profileUi.ViewedProfileViewport)
		if viewedProfile.EquippedModelName and viewedProfile.EquippedModelName ~= "" then
			createCharacterCloseupPreview(profileUi.ViewedProfileViewport, viewedProfile.EquippedModelName, viewedProfile.EquippedDisplayName)
		end
	end

	module.HasLeaderboardState = function()
		return leaderboardState ~= nil
	end

	return module
end

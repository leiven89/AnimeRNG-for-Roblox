return function(deps)
	local shopUi = deps.shopUi :: any
	local shopFns = deps.shopFns :: any
	local uiText = deps.uiText :: any
	local shopConfig = deps.shopConfig :: any
	local titleConfig = deps.titleConfig :: any
	local localPlayer = deps.localPlayer :: any
	local MarketplaceService = deps.MarketplaceService :: any
	local purchaseRemote = deps.purchaseRemote :: any
	local giftRemote = deps.giftRemote :: any
	local rollUi = deps.rollUi :: any
	local create = deps.create :: any
	local createCharacterCloseupPreview = deps.createCharacterCloseupPreview :: any

	local shopEntryFrames = {}

	shopFns.GetActiveDefinition = function()
		local activeShopTab = deps.getActiveShopTab()
		if shopConfig.GetMainShop().Id == activeShopTab then
			return shopConfig.GetMainShop()
		end

		for _, eventShop in ipairs(shopConfig.GetEventShops()) do
			if eventShop.Id == activeShopTab then
				return eventShop
			end
		end

		if shopConfig.GetPremiumShop and shopConfig.GetPremiumShop().Id == activeShopTab then
			return shopConfig.GetPremiumShop()
		end

		return shopConfig.GetMainShop()
	end

	shopFns.ProfileOwnsPremium = function(entitlementKey)
		local selfState = deps.getSelfState()
		if not selfState or not selfState.Profile or not entitlementKey then
			return false
		end

		if entitlementKey == "AutoRoll" then
			return selfState.Profile.HasAutoRoll == true
		end
		if entitlementKey == "DoubleCurrency" then
			return selfState.Profile.HasDoubleCurrency == true
		end
		return false
	end

	shopFns.RebuildList = function()
		for _, frame in ipairs(shopEntryFrames) do
			frame:Destroy()
		end
		shopEntryFrames = {}

		local selfState = deps.getSelfState()
		if not selfState or not selfState.Profile then
			shopUi.Scroll.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		local shopDefinition = shopFns.GetActiveDefinition()
		local isPremiumShop = shopDefinition.Currency == "Robux"
		shopUi.GiftRecipientBox.Visible = isPremiumShop
		shopUi.GiftHintLabel.Visible = isPremiumShop
		if shopDefinition.Currency == "Robux" then
			shopUi.CurrencyInfo.Text = uiText.Text(
				"\u{304B}\u{3051}\u{3089} %d  |  JJK %d  |  PVP %d  |  \u{30AA}\u{30FC}\u{30C8}\u{30ED}\u{30FC}\u{30EB} %s  |  \u{4E8C}\u{500D}\u{901A}\u{8CA8} %s",
				"Shards %d  |  JJK %d  |  PVP %d  |  Auto Roll %s  |  Double Currency %s"
			):format(
				selfState.Profile.Shards,
				selfState.Profile.EventCurrencies.JJK or 0,
				selfState.Profile.EventCurrencies.PVP or 0,
				selfState.Profile.HasAutoRoll and uiText.Text("\u{6240}\u{6301}", "Owned") or uiText.Text("\u{672A}\u{6240}\u{6301}", "Not owned"),
				selfState.Profile.HasDoubleCurrency and uiText.Text("\u{6240}\u{6301}", "Owned") or uiText.Text("\u{672A}\u{6240}\u{6301}", "Not owned")
			)
		else
			shopUi.CurrencyInfo.Text = ("Shards %d  |  JJK %d  |  PVP %d"):format(
				selfState.Profile.Shards,
				selfState.Profile.EventCurrencies.JJK or 0,
				selfState.Profile.EventCurrencies.PVP or 0
			)
		end

		for shopId, button in pairs(shopUi.Tabs) do
			button.BackgroundColor3 = shopId == deps.getActiveShopTab() and Color3.fromRGB(79, 70, 229) or Color3.fromRGB(30, 41, 59)
		end

		local yOffset = 14
		for _, item in ipairs(shopDefinition.Items) do
			local previewModelName = item.RewardModelName or item.PreviewModelName
			local itemDisplayName = uiText.Pick(item, "DisplayName", item.DisplayName)
			if item.ProductType == "Character" and previewModelName and previewModelName ~= "" then
				itemDisplayName = uiText.GetCharacterDisplayName(previewModelName, itemDisplayName)
			end
			local row = create("Frame", {
				Size = UDim2.new(1, -20, 0, 96),
				Position = UDim2.fromOffset(10, yOffset),
				BackgroundColor3 = Color3.fromRGB(17, 24, 39),
				BorderSizePixel = 0,
				Parent = shopUi.Scroll,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 16),
				Parent = row,
			})

			create("UIStroke", {
				Color = item.ProductType == "Character" and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(96, 165, 250),
				Thickness = 1.2,
				Transparency = 0.2,
				Parent = row,
			})

			local iconOffsetX = 16
			if previewModelName and previewModelName ~= "" then
				local iconViewport = create("ViewportFrame", {
					Position = UDim2.fromOffset(16, 14),
					Size = UDim2.fromOffset(68, 68),
					BackgroundColor3 = Color3.fromRGB(8, 13, 26),
					BorderSizePixel = 0,
					Ambient = Color3.fromRGB(200, 200, 200),
					LightColor = Color3.fromRGB(255, 255, 255),
					LightDirection = Vector3.new(-1, -0.7, -1),
					Parent = row,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 12),
					Parent = iconViewport,
				})

				create("UIStroke", {
					Color = Color3.fromRGB(250, 204, 21),
					Thickness = 1,
					Transparency = 0.18,
					Parent = iconViewport,
				})

				createCharacterCloseupPreview(iconViewport, previewModelName, itemDisplayName)
				iconOffsetX = 98
			elseif item.RewardItemId and item.RewardItemId ~= "" then
				local itemDefinition = titleConfig.GetItemDefinition(item.RewardItemId)
				if itemDefinition and itemDefinition.IconImage and itemDefinition.IconImage ~= "" then
					local iconImage = create("ImageLabel", {
						Position = UDim2.fromOffset(16, 14),
						Size = UDim2.fromOffset(68, 68),
						BackgroundColor3 = Color3.fromRGB(8, 13, 26),
						BorderSizePixel = 0,
						Image = itemDefinition.IconImage,
						ScaleType = Enum.ScaleType.Fit,
						Parent = row,
					})

					create("UICorner", {
						CornerRadius = UDim.new(0, 12),
						Parent = iconImage,
					})

					create("UIStroke", {
						Color = Color3.fromRGB(96, 165, 250),
						Thickness = 1,
						Transparency = 0.18,
						Parent = iconImage,
					})

					iconOffsetX = 98
				end
			end

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(iconOffsetX, 14),
				Size = UDim2.new(1, -(iconOffsetX + (isPremiumShop and 192 or 126)), 0, 24),
				Font = Enum.Font.GothamBold,
				Text = itemDisplayName,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 17,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(iconOffsetX, 42),
				Size = UDim2.new(1, -(iconOffsetX + (isPremiumShop and 192 or 126)), 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = shopDefinition.Currency == "Robux" and ("%d Robux"):format(item.Price) or ("%d %s"):format(item.Price, shopDefinition.Currency),
				TextColor3 = shopDefinition.Currency == "Shards" and Color3.fromRGB(250, 204, 21) or (shopDefinition.Currency == "Robux" and Color3.fromRGB(96, 165, 250) or Color3.fromRGB(103, 232, 249)),
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(iconOffsetX, 64),
				Size = UDim2.new(1, -(iconOffsetX + (isPremiumShop and 192 or 126)), 0, 16),
				Font = Enum.Font.Gotham,
				Text = uiText.Pick(item, "Description", item.Description or (item.ProductType == "Character" and "Special unlock" or "Consumable")),
				TextColor3 = Color3.fromRGB(148, 163, 184),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})

			local buyButton = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -16, 0.5, 0),
				Size = UDim2.fromOffset(isPremiumShop and 84 or 118, 40),
				AutoButtonColor = false,
				BackgroundColor3 = Color3.fromRGB(59, 130, 246),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				Text = shopDefinition.Currency == "Robux" and "BUY" or "PURCHASE",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				Parent = row,
			})

			create("UICorner", {
				CornerRadius = UDim.new(0, 12),
				Parent = buyButton,
			})

			local giftButton = nil
			if isPremiumShop then
				giftButton = create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -106, 0.5, 0),
					Size = UDim2.fromOffset(82, 40),
					AutoButtonColor = false,
					BackgroundColor3 = Color3.fromRGB(168, 85, 247),
					BorderSizePixel = 0,
					Font = Enum.Font.GothamBold,
					Text = "GIFT",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 13,
					Parent = row,
				})

				create("UICorner", {
					CornerRadius = UDim.new(0, 12),
					Parent = giftButton,
				})
			end

			buyButton.MouseButton1Click:Connect(function()
				rollUi.StatusLabel.Text = shopDefinition.Currency == "Robux" and "Opening purchase prompt..." or "Purchasing..."
				if shopDefinition.Id == (shopConfig.GetPremiumShop and shopConfig.GetPremiumShop().Id) then
					if item.PurchaseKind == "GamePass" then
						if shopFns.ProfileOwnsPremium(item.EntitlementKey) then
							rollUi.StatusLabel.Text = uiText.Text("\u{3059}\u{3067}\u{306B}\u{6240}\u{6301}\u{3057}\u{3066}\u{3044}\u{307E}\u{3059}\u{3002}", "You already own this pass.")
							rollUi.StatusLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
							return
						end
						if (tonumber(item.GamePassId) or 0) <= 0 then
							rollUi.StatusLabel.Text = uiText.Text("GamePassId\u{304C}\u{307E}\u{3060}\u{8A2D}\u{5B9A}\u{3055}\u{308C}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}", "GamePassId is not configured yet.")
							rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
							return
						end
						MarketplaceService:PromptGamePassPurchase(localPlayer, item.GamePassId)
					else
						if (tonumber(item.ProductId) or 0) <= 0 then
							rollUi.StatusLabel.Text = uiText.Text("ProductId\u{304C}\u{307E}\u{3060}\u{8A2D}\u{5B9A}\u{3055}\u{308C}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}", "ProductId is not configured yet.")
							rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
							return
						end
						MarketplaceService:PromptProductPurchase(localPlayer, item.ProductId)
					end
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(96, 165, 250)
					return
				end

				local success, response = pcall(function()
					return purchaseRemote:InvokeServer(shopDefinition.Id, item.Id)
				end)

				if success and response and response.Success then
					rollUi.StatusLabel.Text = response.Message or "Purchased."
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
					if response.State then
						deps.onStateUpdated(response.State)
					end
				else
					rollUi.StatusLabel.Text = response and response.Message or "Purchase failed."
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
				end
			end)

			if giftButton then
				giftButton.MouseButton1Click:Connect(function()
					local recipientText = shopUi.GiftRecipientBox.Text
					if recipientText == "" then
						rollUi.StatusLabel.Text = uiText.Text("\u{30AE}\u{30D5}\u{30C8}\u{5148}\u{306E}\u{30D7}\u{30EC}\u{30A4}\u{30E4}\u{30FC}\u{540D}\u{307E}\u{305F}\u{306F}UserId\u{3092}\u{5165}\u{529B}\u{3057}\u{3066}\u{304F}\u{3060}\u{3055}\u{3044}\u{3002}", "Enter a player name or UserId for the gift.")
						rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
						return
					end

					local success, response = pcall(function()
						return giftRemote:InvokeServer("PreparePremiumGift", {
							ItemId = item.Id,
							RecipientQuery = recipientText,
						})
					end)

					if not success or not response or not response.Success then
						rollUi.StatusLabel.Text = response and response.Message or uiText.Text("\u{30AE}\u{30D5}\u{30C8}\u{8CFC}\u{5165}\u{306E}\u{6E96}\u{5099}\u{306B}\u{5931}\u{6557}\u{3057}\u{307E}\u{3057}\u{305F}\u{3002}", "Failed to prepare the gift purchase.")
						rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
						return
					end

					if (tonumber(response.ProductId) or 0) <= 0 then
						rollUi.StatusLabel.Text = uiText.Text("GiftProductId\u{304C}\u{307E}\u{3060}\u{8A2D}\u{5B9A}\u{3055}\u{308C}\u{3066}\u{3044}\u{307E}\u{305B}\u{3093}\u{3002}", "GiftProductId is not configured yet.")
						rollUi.StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
						return
					end

					rollUi.StatusLabel.Text = response.Message or uiText.Text("\u{30AE}\u{30D5}\u{30C8}\u{8CFC}\u{5165}\u{3092}\u{958B}\u{304D}\u{307E}\u{3059}\u{3002}", "Opening gift purchase...")
					rollUi.StatusLabel.TextColor3 = Color3.fromRGB(168, 85, 247)
					MarketplaceService:PromptProductPurchase(localPlayer, response.ProductId)
				end)
			end

			shopEntryFrames[#shopEntryFrames + 1] = row
			yOffset += 106
		end

		shopUi.Scroll.CanvasSize = UDim2.fromOffset(0, math.max(yOffset, 0))
	end
end

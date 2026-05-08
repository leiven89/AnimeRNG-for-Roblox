local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function connectPrompt(prompt, dialogId, dialogEvent)
	if not prompt or not dialogEvent then
		return
	end

	prompt.Triggered:Connect(function(triggeredPlayer)
		if triggeredPlayer == nil or triggeredPlayer == localPlayer then
			dialogEvent:Fire(dialogId)
		end
	end)
end

task.spawn(function()
	local screenGui = playerGui:WaitForChild("AnimeSkinRollGui", 20)
	if not screenGui then
		return
	end

	local dialogEvent = screenGui:WaitForChild("AnimeWorldPromptEvent", 20)
	local npcFolder = workspace:WaitForChild("NPCS", 20)
	if not dialogEvent or not npcFolder then
		return
	end

	local uraharaNpc = npcFolder:FindFirstChild("UraharaKisuke")
	local yujiNpc = npcFolder:FindFirstChild("YujiItadori")
	local frierenNpc = npcFolder:FindFirstChild("Frieren")
	local rezeNpc = npcFolder:FindFirstChild("Reze")

	connectPrompt(uraharaNpc and uraharaNpc:FindFirstChild("ProximityPrompt"), "UraharaShop", dialogEvent)
	connectPrompt(yujiNpc and yujiNpc:FindFirstChild("ProximityPrompt"), "Profile", dialogEvent)
	connectPrompt(frierenNpc and frierenNpc:FindFirstChild("ProximityPrompt"), "Dungeon", dialogEvent)
	connectPrompt(rezeNpc and rezeNpc:FindFirstChild("ProximityPrompt"), "Index", dialogEvent)
end)

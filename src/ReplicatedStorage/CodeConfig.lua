local CodeConfig = {
	Codes = {
		WELCOME = {
			DisplayName = "WELCOME",
			Rewards = {
				{ Type = "Item", ItemId = "LuckPotion30m", Amount = 1 },
				{ Type = "Character", ModelName = "Nobara" },
			},
		},
	},
}

function CodeConfig.GetCode(codeText)
	if type(codeText) ~= "string" then
		return nil
	end
	return CodeConfig.Codes[string.upper(codeText)]
end

function CodeConfig.GetCodes()
	return CodeConfig.Codes
end

return CodeConfig

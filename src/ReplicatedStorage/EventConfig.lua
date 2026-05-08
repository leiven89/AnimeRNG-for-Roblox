local EventConfig = {
	TimedEvents = {
		{
			Id = "ShinigamiEvent",
			DisplayName = "\u{6B7B}\u{795E}\u{7CFB}\u{30A4}\u{30D9}\u{30F3}\u{30C8}",
			DisplayNameEn = "Shinigami Event",
			QueueDelay = 300,
			Duration = 600,
			CharacterModuleName = "ShinigamiEventCharacters",
			Description = "\u{6B7B}\u{795E}\u{30E2}\u{30C1}\u{30FC}\u{30D5}\u{306E}\u{30AD}\u{30E3}\u{30E9}\u{304C}\u{30ED}\u{30FC}\u{30EB}\u{30D7}\u{30FC}\u{30EB}\u{306B}\u{8FFD}\u{52A0}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}",
			DescriptionEn = "Shinigami-themed characters are added to the roll pool.",
			RareVariantChance = 0.05,
			RareVariantId = "TimeStopEvent",
			RareVariantDisplayName = "\u{6642}\u{9593}\u{505C}\u{6B62}\u{30A4}\u{30D9}\u{30F3}\u{30C8}",
			RareVariantDisplayNameEn = "Time Stop Event",
			RareVariantCharacterModuleName = "TimeStopEventCharacters",
			RareVariantDescription = "\u{307E}\u{308C}\u{306B}\u{300C}\u{6642}\u{300D}\u{304C}\u{3086}\u{304C}\u{307F}\u{3001}\u{6642}\u{505C}\u{306E}\u{8B0E}\u{306E}\u{5B58}\u{5728}\u{304C}\u{6392}\u{51FA}\u{3055}\u{308C}\u{307E}\u{3059}\u{3002}",
			RareVariantDescriptionEn = "On rare cycles, time distorts and a mysterious stop-time presence can be rolled.",
		},
	},

	PermanentEvents = {
		{
			Id = "JJKEventShop",
			DisplayName = "JJK\u{30A4}\u{30D9}\u{30F3}\u{30C8}\u{30B7}\u{30E7}\u{30C3}\u{30D7}",
			DisplayNameEn = "JJK Event Shop",
			Description = "\u{30ED}\u{30FC}\u{30EB}\u{3068}\u{30D7}\u{30EC}\u{30A4}\u{6642}\u{9593}\u{3067}JJK\u{30B3}\u{30A4}\u{30F3}\u{3092}\u{7372}\u{5F97}\u{3057}\u{3001}\u{30B7}\u{30E7}\u{30C3}\u{30D7}\u{3067}\u{4EA4}\u{63DB}\u{3067}\u{304D}\u{307E}\u{3059}\u{3002}",
			DescriptionEn = "Earn JJK Coins from rolling and playtime, then exchange them in the event shop.",
		},
	},
}

function EventConfig.GetTimedEvents()
	return EventConfig.TimedEvents
end

function EventConfig.GetPermanentEvents()
	return EventConfig.PermanentEvents
end

return EventConfig

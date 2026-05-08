local RaidConfig = {
	MaxPartySize = 6,
	DefaultMode = "Normal",
	DefaultRaidId = "GojoRaid",

	RaidDefinitions = {
		GojoRaid = {
			Id = "GojoRaid",
			DisplayName = "\u{4E94}\u{6761}\u{30EC}\u{30A4}\u{30C9}",
			DisplayNameEn = "Gojo Raid",
			BossModelName = "Gojo",
			RewardModelName = "Gojo",
			RewardChance = 0.10,
			BaseBossHP = 900,
			BaseBossATK = 92,
			BaseBossSPD = 82,
		},
		KanekiRaid = {
			Id = "KanekiRaid",
			DisplayName = "\u{91D1}\u{6728}\u{30EC}\u{30A4}\u{30C9}",
			DisplayNameEn = "Kaneki Raid",
			BossModelName = "Kaneki",
			RewardModelName = "Kaneki",
			RewardChance = 0.10,
			BaseBossHP = 860,
			BaseBossATK = 88,
			BaseBossSPD = 90,
		},
	},

	Modes = {
		Easy = {
			DisplayName = "Easy",
			HPMultiplier = 0.9,
			ATKMultiplier = 0.82,
			SPDMultiplier = 0.95,
		},
		Normal = {
			DisplayName = "Normal",
			HPMultiplier = 1,
			ATKMultiplier = 1,
			SPDMultiplier = 1,
		},
		Hard = {
			DisplayName = "Hard",
			HPMultiplier = 1.25,
			ATKMultiplier = 1.14,
			SPDMultiplier = 1.05,
		},
	},
}

RaidConfig.BossModelName = RaidConfig.RaidDefinitions[RaidConfig.DefaultRaidId].BossModelName
RaidConfig.BaseBossHP = RaidConfig.RaidDefinitions[RaidConfig.DefaultRaidId].BaseBossHP
RaidConfig.BaseBossATK = RaidConfig.RaidDefinitions[RaidConfig.DefaultRaidId].BaseBossATK
RaidConfig.BaseBossSPD = RaidConfig.RaidDefinitions[RaidConfig.DefaultRaidId].BaseBossSPD

function RaidConfig.GetMode(modeName)
	return RaidConfig.Modes[modeName] or RaidConfig.Modes[RaidConfig.DefaultMode]
end

function RaidConfig.GetRaidDefinition(raidId)
	local normalizedRaidId = RaidConfig.RaidDefinitions[raidId] and raidId or RaidConfig.DefaultRaidId
	return normalizedRaidId, RaidConfig.RaidDefinitions[normalizedRaidId]
end

function RaidConfig.GetRaidDefinitions()
	local entries = {}
	for _, raidDefinition in pairs(RaidConfig.RaidDefinitions) do
		entries[#entries + 1] = raidDefinition
	end
	table.sort(entries, function(left, right)
		return tostring(left.Id) < tostring(right.Id)
	end)
	return entries
end

function RaidConfig.GetPartyHpScale(memberCount)
	return 0.7 + (math.max(memberCount, 1) * 0.45)
end

function RaidConfig.GetPartyAtkScale(memberCount)
	return 0.88 + (math.max(memberCount - 1, 0) * 0.12)
end

function RaidConfig.GetPartySpdScale(memberCount)
	return 0.95 + (math.max(memberCount - 1, 0) * 0.02)
end

return RaidConfig

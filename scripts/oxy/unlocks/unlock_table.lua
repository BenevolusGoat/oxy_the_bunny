local Mod = OxyTheBunny

local function achievement(str)
	return Isaac.GetAchievementIdByName(str)
end

---@alias CompletionTable {[CompletionType]: Achievement}

---@type {[string]: CompletionTable}
OxyTheBunny.CompletionMarkToAchievement = {}

---@type {[PlayerType]: CompletionTable}
OxyTheBunny.PlayerTypeToCompletionTable = {}

--#region Oxy

OxyTheBunny.Character.OXY.ACHIEVEMENT = achievement("Oxy")
OxyTheBunny.Item.LITTLE_OXY.ACHIEVEMENT = achievement("Little Oxy")
OxyTheBunny.Item.NARCOLEPSY.ACHIEVEMENT = achievement("Narcolepsy")
OxyTheBunny.Item.BODYSUIT.ACHIEVEMENT = achievement("Bodysuit")
OxyTheBunny.Item.BUNNY_EARS.ACHIEVEMENT = achievement("Bunny Ears")
OxyTheBunny.Item.OPHANIM.ACHIEVEMENT = achievement("Ophanim")
OxyTheBunny.Trinket.TUFT_OF_FUR.ACHIEVEMENT = achievement("Tuft of Fur")
OxyTheBunny.Card.CASSETTE_TAPE.ACHIEVEMENT = achievement("Cassette Tape")
OxyTheBunny.Character.OXY.ACHIEVEMENT_KEY = achievement('Oxy now holds... "a Key!"')
OxyTheBunny.Item.COUNTERPART.ACHIEVEMENT = achievement("The Counterpart")
OxyTheBunny.Trinket.FOUR_LEAF_CLOVER.ACHIEVEMENT = achievement("Four Leaf Clover")
OxyTheBunny.Item.MUTUS_LIBER.ACHIEVEMENT = achievement("Mutus Liber")
OxyTheBunny.Item.GATEWAY.ACHIEVEMENT = achievement("Gateway")
OxyTheBunny.Item.SANCTUARY.ACHIEVEMENT = achievement("Sanctuary")
OxyTheBunny.Item.CHAINSAW.ACHIEVEMENT = achievement("Chainsaw")
OxyTheBunny.Character.OXY_B.ACHIEVEMENT = achievement("The Inhabited")

OxyTheBunny.CompletionMarkToAchievement.OXY = {
	[CompletionType.MOMS_HEART] = Mod.Item.LITTLE_OXY.ACHIEVEMENT,
	[CompletionType.ISAAC] = Mod.Item.NARCOLEPSY.ACHIEVEMENT,
	[CompletionType.SATAN] = Mod.Item.BODYSUIT.ACHIEVEMENT,
	[CompletionType.BOSS_RUSH] = Mod.Item.BUNNY_EARS.ACHIEVEMENT,
	[CompletionType.BLUE_BABY] = Mod.Item.OPHANIM.ACHIEVEMENT,
	[CompletionType.LAMB] = Mod.Trinket.TUFT_OF_FUR.ACHIEVEMENT,
	[CompletionType.MEGA_SATAN] = Mod.Card.CASSETTE_TAPE.ACHIEVEMENT,
	[CompletionType.ULTRA_GREED] = Mod.Character.OXY.ACHIEVEMENT_KEY,
	[CompletionType.HUSH] = Mod.Item.COUNTERPART.ACHIEVEMENT,
	[CompletionType.ULTRA_GREEDIER] = Mod.Trinket.FOUR_LEAF_CLOVER.ACHIEVEMENT,
	[CompletionType.DELIRIUM] = Mod.Item.MUTUS_LIBER.ACHIEVEMENT,
	[CompletionType.MOTHER] = Mod.Item.GATEWAY.ACHIEVEMENT,
	[CompletionType.BEAST] = Mod.Item.SANCTUARY.ACHIEVEMENT,
	[CompletionType.TAINTED] = Mod.Character.OXY_B.ACHIEVEMENT,
	[CompletionType.HARD_MARKS] = Mod.Item.CHAINSAW.ACHIEVEMENT
}
OxyTheBunny.PlayerTypeToCompletionTable[Mod.PlayerType.OXY] = Mod.CompletionMarkToAchievement.OXY

--#endregion

--#region Tainted Oxy

OxyTheBunny.Card.SOUL_OF_OXY.ACHIEVEMENT = achievement("Soul of Oxy")
OxyTheBunny.Trinket.PASSAGE.ACHIEVEMENT = achievement("Passage")
OxyTheBunny.Slot.VENDING_MACHINE.ACHIEVEMENT = achievement("Vending Machine")
OxyTheBunny.Card.STEEL_CARD.ACHIEVEMENT = achievement("Steel Card")
OxyTheBunny.Item.MANIFEST.ACHIEVEMENT = achievement("Manifest")
OxyTheBunny.Trinket.WHITE_PETAL.ACHIEVEMENT = achievement("White Petal")
OxyTheBunny.Item.RED_KEYCHAIN.ACHIEVEMENT = achievement("Red Keychain")
OxyTheBunny.Card.PINK_STRING.ACHIEVEMENT = achievement("Pink String")

OxyTheBunny.CompletionMarkToAchievement.OXY_B = {
	[CompletionType.MEGA_SATAN] = Mod.Slot.VENDING_MACHINE.ACHIEVEMENT,
	[CompletionType.ULTRA_GREEDIER] = Mod.Card.STEEL_CARD.ACHIEVEMENT,
	[CompletionType.DELIRIUM] = Mod.Item.MANIFEST.ACHIEVEMENT,
	[CompletionType.MOTHER] = Mod.Trinket.WHITE_PETAL.ACHIEVEMENT,
	[CompletionType.BEAST] = Mod.Item.RED_KEYCHAIN.ACHIEVEMENT,
	[CompletionType.TAINTED_GROUP1] = Mod.Card.SOUL_OF_OXY.ACHIEVEMENT,
	[CompletionType.TAINTED_GROUP2] = Mod.Trinket.PASSAGE.ACHIEVEMENT,
	[CompletionType.HARD_MARKS] = Mod.Card.PINK_STRING.ACHIEVEMENT
}
OxyTheBunny.PlayerTypeToCompletionTable[Mod.PlayerType.OXY_B] = Mod.CompletionMarkToAchievement.OXY_B

OxyTheBunny.ACHIEVEMENT_COMPLETION = achievement("Oxy Full Completion")

Mod:RegisterReplacementEntity({
	OldType = {EntityType.ENTITY_SLOT},
	OldVariant = {SlotVariant.SLOT_MACHINE},
	NewType = EntityType.ENTITY_SLOT,
	NewVariant = Mod.Slot.VENDING_MACHINE.ID,
	ReplacementChance = function ()
		if Mod.Room():GetType() == RoomType.ROOM_ARCADE then
			return 0.2
		else
			return 0.05
		end
	end,
	Achievement = Mod.Slot.VENDING_MACHINE.ACHIEVEMENT
})

--#endregion

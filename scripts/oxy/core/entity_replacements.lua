local Mod = OxyTheBunny

OxyTheBunny.table_entity_replacements = {}

---@type EntityReplacement[]
OxyTheBunny.EntityReplacements = {}

local allowedRoomSpawnTypes = {}

---@class EntityReplacement
---@field OldType {[EntityType]: boolean}
---@field OldVariant {[integer]: boolean}
---@field OldSubtype {[integer]: boolean}?
---@field NewType EntityType
---@field NewVariant integer | fun(rng: RNG, variant: integer, gridIndex: integer): integer
---@field NewSubtype integer | nil | fun(rng: RNG, subtype: integer, gridIndex: integer): integer
---@field ReplacementChance number| nil | fun(variant: PickupVariant, subtype: integer): number
---@field Achievement Achievement | nil | fun(): boolean
---@field PostRollReplacement nil | fun(rng: RNG, rollSuccess: boolean, entType: EntityType, variant: PickupVariant, subtype: integer, gridIndex: integer)

---@class EntityReplacementInput: EntityReplacement
---@field OldType EntityType[]
---@field OldVariant integer[]
---@field OldSubtype integer[]?

---@param replacement_info EntityReplacementInput
function OxyTheBunny:RegisterReplacementEntity(replacement_info)
	---@type EntityReplacement
	local replacement_info_copy = Mod:CopyTable(replacement_info)
	replacement_info_copy.OldType = Mod:Set(replacement_info.OldType)
	replacement_info_copy.OldVariant = Mod:Set(replacement_info.OldVariant)
	if replacement_info_copy.OldSubtype and replacement_info.OldSubtype then
		replacement_info_copy.OldSubtype = Mod:Set(replacement_info.OldSubtype)
	end
	Mod.EntityReplacements[#Mod.EntityReplacements + 1] = replacement_info_copy
	for _, entType in ipairs(replacement_info.OldType) do
		allowedRoomSpawnTypes[entType] = true
	end
end

---@param funcOrAchievement Achievement | fun(): boolean
local function isEntityAvailable(funcOrAchievement)
	local isAvailable = true
	if type(funcOrAchievement) == "function" then
		isAvailable = funcOrAchievement()
	elseif type(funcOrAchievement) == "number" then
		isAvailable = Mod.PersistGameData:Unlocked(funcOrAchievement)
	end
	return isAvailable
end

---@param funcOrInit integer | fun(...): any
local function tryGetInt(funcOrInit, ...)
	local int = 0
	if type(funcOrInit) == "function" then
		int = funcOrInit(...)
	elseif type(funcOrInit) == "number" then
		int = funcOrInit
	end
	return int
end

---@param entType EntityType
---@param variant integer
---@param subtype integer
---@param seed integer
local function entityReplacement(_, entType, variant, subtype, gridIndex, seed)
	if not allowedRoomSpawnTypes[entType] then
		return
	end
	for _, replacement_info in pairs(Mod.EntityReplacements) do
		if isEntityAvailable(replacement_info.Achievement)
			and replacement_info.OldType[entType]
			and replacement_info.OldVariant[variant]
			and (not replacement_info.OldSubtype or replacement_info.OldSubtype[subtype])
		then
			local rng = RNG(seed)
			local newVariant = tryGetInt(replacement_info.NewVariant, rng, variant, gridIndex)
			local newSubtype = tryGetInt(replacement_info.NewSubtype, rng, subtype, gridIndex)
			local xmlData = XMLData.GetEntityByTypeVarSub(replacement_info.NewType, newVariant, newSubtype)
			local entName = "No name found"
			if xmlData then
				entName = xmlData.name
			end
			local replacementChance = tryGetInt(replacement_info.ReplacementChance, variant, subtype)
			local roll = rng:RandomFloat()

			Mod:DebugLog("Attempting replacement for", entType .. "." .. variant .. "." .. subtype, "with",
				replacement_info.NewType .. "." .. newVariant .. "." .. newSubtype, "(" .. entName .. ")")
			Mod:DebugLog("Roll:", roll, "Chance:", replacementChance)

			if roll < replacementChance then
				Mod:DebugLog("Replacement successful!")
				if replacement_info.PostRollReplacement then
					replacement_info.PostRollReplacement(rng, true, replacement_info.NewType, newVariant, newSubtype, gridIndex)
				end
				return { replacement_info.NewType, newVariant, newSubtype }
			else
				if replacement_info.PostRollReplacement then
					replacement_info.PostRollReplacement(rng, false, entType, variant, subtype, gridIndex)
				end
				Mod:DebugLog("Roll failed for replacement")
			end
		--Only override if it's tied to an achievement specifically
		elseif type(replacement_info.Achievement) == "number"
			---@diagnostic disable-next-line: param-type-mismatch
			and not Mod.PersistGameData:Unlocked(replacement_info.Achievement)
			and replacement_info.NewType == entType
			and type(replacement_info.NewVariant) == "number" and replacement_info.NewVariant == variant
			and (not replacement_info.NewSubtype or type(replacement_info.NewSubtype) == "number" and replacement_info.NewSubtype == subtype)
		then
			local oldType = Mod:GetKeys(replacement_info.OldType)
			local oldVariant = replacement_info.OldVariant and Mod:GetKeys(replacement_info.OldVariant) or {0}
			local oldSubtype = replacement_info.OldSubtype and Mod:GetKeys(replacement_info.OldSubtype) or {0}
			table.sort(oldType)
			table.sort(oldVariant)
			table.sort(oldSubtype)
			local selType = oldType[1]
			local selVar = oldVariant[1]
			local selSub = oldSubtype[1]
			Mod:DebugLog(entType .. "." .. variant .. "." .. subtype, "not unlocked! Replacing with", selType .. "." .. selVar .. "." .. selSub)
			return { selType, selVar, selSub }
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_PRE_ROOM_ENTITY_SPAWN, entityReplacement)
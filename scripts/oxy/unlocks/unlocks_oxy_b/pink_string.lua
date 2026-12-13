local Mod = OxyTheBunny

local PINK_STRING = {}

OxyTheBunny.Card.PINK_STRING = PINK_STRING

PINK_STRING.ID = Isaac.GetCardIdByName("Pink String")
PINK_STRING.ID2 = Isaac.GetCardIdByName("Infused Pink String")
PINK_STRING.NULL_HAS_PINK_STRING = Isaac.GetNullItemIdByName("has pink string")

---@param player EntityPlayer
---@return Entity?
local function tryGetTarget(player)
	local data = Mod:GetData(player)
	---@type EntityPtr
	local targetItem = data.ManifestCollectibleTarget
	return targetItem and targetItem.Ref
end

function PINK_STRING:OnUse(card, player)
	local targetPedestal = tryGetTarget(player)
	if targetPedestal then
		local pedestal = targetPedestal:ToPickup() ---@cast pedestal EntityPickup
		pedestal:TriggerTheresOptionsPickup()
		local poof = Mod.Spawn.Poof01(0, pedestal.Position)
		poof.Color = Mod.Item.MANIFEST.COLOR_WHITE
		pedestal:Remove()
		player:AddCard(PINK_STRING.ID2)
		Mod.SFXMan:Play(SoundEffect.SOUND_VOID_CONSUME)
	end
end

Mod:AddCallback(ModCallbacks.MC_USE_CARD, PINK_STRING.OnUse, PINK_STRING.ID)

function PINK_STRING:OnUseInfused(card, player)
	local rng = player:GetCardRNG(card)
	local room = Mod.Room()
	local pos = room:FindFreePickupSpawnPosition(player.Position, 40, true, false)
	local poolType = room:GetItemPool(rng:Next())
	if poolType == -1 then
		poolType = ItemPoolType.POOL_TREASURE
	end
	local item = Mod.Item.MANIFEST:GetManifestItem(player, rng, poolType)
	local pedestal = Mod.Spawn.Collectible(item, pos, player)
	pedestal:ClearEntityFlags(EntityFlag.FLAG_ITEM_SHOULD_DUPLICATE)
	pedestal.Touched = true
	--Getting around Damocles API
	Isaac.CreateTimer(function ()
		pedestal.Touched = false
	end, 1, 1, true)
	pedestal:SetColor(Mod.Item.MANIFEST.COLOR_WHITE, 15, 1, true, false)
	EntitySaveStateManager.GetEntityData(OxyTheBunny, pedestal).ManifestPedestal = true
	Mod.SFXMan:Play(SoundEffect.SOUND_PORTAL_SPAWN)
end

Mod:AddCallback(ModCallbacks.MC_USE_CARD, PINK_STRING.OnUseInfused, PINK_STRING.ID2)

function PINK_STRING:OnPinkStringGet()
	Mod.Room():GetEffects():AddNullEffect(PINK_STRING.NULL_HAS_PINK_STRING)
end

Mod:AddCallback(ModCallbacks.MC_POST_PLAYER_ADD_CARD, PINK_STRING.OnPinkStringGet, PINK_STRING.ID)

function PINK_STRING:OnPinkStringRemove()
	local effects = Mod.Room():GetEffects()
	effects:RemoveNullEffect(PINK_STRING.NULL_HAS_PINK_STRING)
end

Mod:AddCallback(ModCallbacks.MC_POST_PLAYER_REMOVE_CARD, PINK_STRING.OnPinkStringRemove, PINK_STRING.ID)
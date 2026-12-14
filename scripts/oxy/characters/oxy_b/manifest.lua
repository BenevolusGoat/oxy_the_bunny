--#region Variables

local Mod = OxyTheBunny

local MANIFEST = {}

OxyTheBunny.Item.MANIFEST = MANIFEST

MANIFEST.ID = Isaac.GetItemIdByName("Manifest")

---@type {[integer]: boolean}
local glowingCollectibles = {}

MANIFEST.COLOR_BLACK = Color(0, 0, 0, 1, 1, 73/255, 179/255)
MANIFEST.COLOR_WHITE = Color(1, 1, 1, 1, 1, 73/255, 179/255)

MANIFEST.QUALITY_UP_CHANCE = {
	[0] = 0.7,
	[1] = 0.5,
	[2] = 0.4,
	[3] = 0.3,
	[4] = 0,
}

local NUM_ATTEMPTS = 50
MANIFEST.ABSORB_DISTANCE = 80
MANIFEST.MAX_ITEMS = 5

--#endregion

--#region Helpers

---@param player EntityPlayer
---@return Entity?
local function tryGetTarget(player)
	local data = Mod:GetData(player)
	---@type EntityPtr
	local targetItem = data.ManifestCollectibleTarget
	return targetItem and targetItem.Ref
end

local function tryRemoveTarget(player)
	local targetitem = tryGetTarget(player)
	if targetitem then
		local data = Mod:GetData(player)
		glowingCollectibles[GetPtrHash(targetitem)] = nil
		data.ManifestCollectibleTarget = nil
	end
end

---@param pos Vector
---@return EntityPickup?
function MANIFEST:FindClosestPedestal(pos)
	local lowestDistance
	local closestPedestal = nil
	Mod.Foreach.PickupInRadius(pos, MANIFEST.ABSORB_DISTANCE, function (pickup, index)
		local pickup_save = EntitySaveStateManager.TryGetEntityData(OxyTheBunny, pickup)
		if --[[ pickup_save and pickup_save.ManifestablePedestal
			and  ]]
			(not pickup_save or not pickup_save.ManifestPedestal)
			and pickup.SubType ~= CollectibleType.COLLECTIBLE_NULL
			and pickup.Timeout == -1
			and not Mod.ItemConfig:GetCollectible(pickup.SubType):HasTags(ItemConfig.TAG_QUEST)
			and not pickup:IsShopItem()
		then
			local dist = pickup.Position:Distance(pos)
			if not closestPedestal or dist < lowestDistance then
				closestPedestal = pickup
				lowestDistance = dist
			end
		end
	end, PickupVariant.PICKUP_COLLECTIBLE)
	return closestPedestal
end

---@param pos Vector
---@param spawner? Entity
function MANIFEST:SpawnManifestParticle(pos, spawner)
	local vel = RandomVector():Resized(2 + Mod:RandomNum())
	local particle = Mod.Spawn.Effect(EffectVariant.EMBER_PARTICLE, 0, pos, vel, spawner)
	particle:GetSprite():SetFrame(0)
	particle:GetSprite():Stop()
	local colorCopy = Color(0,0,0, 0, MANIFEST.COLOR_BLACK.RO, MANIFEST.COLOR_BLACK.GO, MANIFEST.COLOR_BLACK.BO)
	particle.Color = colorCopy
	particle:SetColor(MANIFEST.COLOR_BLACK, 25, 1, true, false)
	particle.Timeout = 25
	particle.State = 25
end

--#endregion

--#region Nearest pedestal

--[[ function MANIFEST:MarkElgiblePedestals()
	if Mod.Room():IsFirstVisit() then
		Mod.Foreach.Pickup(function (pickup, index)
			if pickup:CanReroll()
				and pickup.SubType ~= CollectibleType.COLLECTIBLE_NULL
			then
				Mod:RoomSave(pickup).ManifestablePedestal = true
			end
		end, PickupVariant.PICKUP_COLLECTIBLE)
	end
end

Mod:AddPriorityCallback(ModCallbacks.MC_POST_NEW_ROOM, CallbackPriority.LATE, MANIFEST.MarkElgiblePedestals) ]]

function MANIFEST:SearchForCollectibleTarget(player)
	local slots = Mod:GetActiveItemSlots(player, MANIFEST.ID)
	local fullCharge = false
	local fullManifests = 0
	local pinkString = false
	for i, activeSlot in ipairs(slots) do
		if Mod:CanUseActive(player, activeSlot) then
			fullCharge = true
		end
		if player:GetActiveItemDesc(activeSlot).VarData == MANIFEST.MAX_ITEMS then
			fullManifests = fullManifests + 1
		end
	end
	if Mod.Room():GetEffects():HasNullEffect(Mod.Card.PINK_STRING.NULL_HAS_PINK_STRING) then
		for i = PillCardSlot.PRIMARY, PillCardSlot.QUATERNARY do
			local card = player:GetCard(i)
			if card == Mod.Card.PINK_STRING.ID then
				pinkString = true
				break
			end
		end
	end
	local data = Mod:GetData(player)
	if (not fullCharge or fullManifests == #slots) and not pinkString then
		tryRemoveTarget(player)
		return
	end
	local item = MANIFEST:FindClosestPedestal(player.Position)
	if not item then
		tryRemoveTarget(player)
		return
	end
	local targetItem = tryGetTarget(player)
	if not targetItem then
		data.ManifestCollectibleTarget = EntityPtr(item)
		glowingCollectibles[GetPtrHash(item)] = true
		targetItem = item
	end
	if GetPtrHash(targetItem) ~= GetPtrHash(item) then
		data.ManifestCollectibleTarget:SetReference(item)
		glowingCollectibles[GetPtrHash(item)] = true
		glowingCollectibles[GetPtrHash(targetItem)] = nil
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, MANIFEST.SearchForCollectibleTarget)

function MANIFEST:ResetOnNewRoom()
	Mod:ClearTable(glowingCollectibles)
end

Mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, MANIFEST.ResetOnNewRoom)

--[[ function MANIFEST:ManifestTargetPreRender(pedestal, offset)
	if glowingCollectibles[GetPtrHash(pedestal)]
		and Mod.Room():GetRenderMode() ~= RenderMode.RENDER_WATER_REFLECT
	then
		local renderPos = Mod:GetEntityRenderPos(pedestal, offset)
		local sprite = pedestal:GetSprite()
		local color = pedestal.Color
		pedestal.Color = MANIFEST.COLOR_BLACK
		sprite:RenderLayer(1, renderPos + Vector(1, 1))
		sprite:RenderLayer(1, renderPos + Vector(-1, 1))
		sprite:RenderLayer(1, renderPos + Vector(1, -1))
		sprite:RenderLayer(1, renderPos + Vector(-1, -1))
		pedestal.Color = color
		sprite:RenderLayer(1, renderPos)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PICKUP_RENDER, MANIFEST.ManifestTargetPreRender,	PickupVariant.PICKUP_COLLECTIBLE) ]]

function MANIFEST:EmitParticlesOnUpdate(pedestal)
	if pedestal.FrameCount % 6 == 0
		and (
			PlayerManager.AnyoneHasCollectible(MANIFEST.ID)
			or Mod.Room():GetEffects():HasNullEffect(Mod.Card.PINK_STRING.NULL_HAS_PINK_STRING)
		)
		and pedestal.SubType ~= CollectibleType.COLLECTIBLE_NULL
		and glowingCollectibles[GetPtrHash(pedestal)]
	then
		local itemSpritePos = pedestal:IsShopItem() and Vector(0, -16) or Vector(0, -32)
		local itemOffset = Vector.Zero
		local sprite = pedestal:GetSprite()
		if sprite:IsOverlayPlaying() then
			itemOffset = sprite:GetOverlayNullFrame("ItemOffset"):GetPos()
		end
		local pos = pedestal.Position + pedestal.PositionOffset + itemOffset + itemSpritePos
		for i = 1, 2 do
			MANIFEST:SpawnManifestParticle(pos, pedestal)
	end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, MANIFEST.EmitParticlesOnUpdate, PickupVariant.PICKUP_COLLECTIBLE)

--#endregion

--#region On Use

---@param player EntityPlayer
---@param rng RNG
---@param poolType ItemPoolType
function MANIFEST:GetManifestItem(player, rng, poolType)
	Mod.Character.OXY_B.IgnoreQualityDown = true
	local pool = Mod.Game:GetItemPool()
	local item = pool:GetCollectible(poolType, false, rng:Next(), CollectibleType.COLLECTIBLE_BREAKFAST)
	local itemConfig = Mod.ItemConfig:GetCollectible(item)
	local quality = Mod:Clamp(itemConfig.Quality, 0, 4)
	local chance = MANIFEST.QUALITY_UP_CHANCE[quality]
	local targetQuality = quality
	if player:GetPlayerType() == Mod.PlayerType.OXY_B and rng:RandomFloat() < chance then
		Mod:DebugLog("You got a better quality item! Up from " .. targetQuality .. " to " .. targetQuality + 1)
		Mod:DebugLog("Original item was", itemConfig.Name)
		targetQuality = targetQuality + 1
	end
	local attempts = 0
	while attempts < NUM_ATTEMPTS and Mod.ItemConfig:GetCollectible(item).Quality ~= targetQuality do
		item = pool:GetCollectible(poolType, false, rng:Next(), CollectibleType.COLLECTIBLE_BREAKFAST)
		attempts = attempts + 1
	end

	pool:RemoveCollectible(item)
	Mod.Character.OXY_B.IgnoreQualityDown = false
	return item
end

function MANIFEST:onItem(itemID, rng, player, flags, slot, customVarData)
	if Mod:HasBitFlags(flags, UseFlag.USE_CARBATTERY)
		or not Mod:HasBitFlags(flags, UseFlag.USE_OWNED)
		or player:GetActiveItem(slot) ~= MANIFEST.ID
	then
		return
	end
	local varData = player:GetActiveItemDesc(slot).VarData

	local consumedItem
	local targetPedestal = tryGetTarget(player)
	if targetPedestal and varData < MANIFEST.MAX_ITEMS then
		local pedestal = targetPedestal:ToPickup() ---@cast pedestal EntityPickup
		pedestal:TriggerTheresOptionsPickup()
		local poof = Mod.Spawn.Poof01(0, pedestal.Position)
		poof.Color = MANIFEST.COLOR_WHITE
		consumedItem = true
		pedestal:Remove()
	elseif player.QueuedItem.Item and varData < MANIFEST.MAX_ITEMS then
		local poof = Mod.Spawn.Poof01(0, player.Position)
		poof.Color = MANIFEST.COLOR_WHITE
		consumedItem = true
		player:GetData().ManifestPreventAddItem = true
		player:FlushQueueItem()
		player:GetData().ManifestPreventAddItem = false
	end
	if consumedItem then
		player:SetActiveVarData(varData + 1, slot)
		Mod.SFXMan:Play(SoundEffect.SOUND_VOID_CONSUME)
	elseif varData > 0 then
		local items = varData
		local room = Mod.Room()
		local optionsIndex
		for i = 1, items do
			local pos = room:FindFreePickupSpawnPosition(player.Position, 40, true, false)
			local poolType = room:GetItemPool(rng:Next())
			if poolType == -1 then
				poolType = ItemPoolType.POOL_TREASURE
			end
			local item = MANIFEST:GetManifestItem(player, rng, poolType)
			local pedestal = Mod.Spawn.Collectible(item, pos, player)
			pedestal:ClearEntityFlags(EntityFlag.FLAG_ITEM_SHOULD_DUPLICATE)
			pedestal.Touched = true
			--Getting around Damocles API
			Isaac.CreateTimer(function ()
				pedestal.Touched = false
			end, 1, 1, true)
			optionsIndex = optionsIndex or pedestal:SetNewOptionsPickupIndex()
			pedestal.OptionsPickupIndex = optionsIndex
			pedestal:SetColor(MANIFEST.COLOR_WHITE, 15, 1, true, false)
			EntitySaveStateManager.GetEntityData(OxyTheBunny, pedestal).ManifestPedestal = true
			Mod.SFXMan:Play(SoundEffect.SOUND_PORTAL_SPAWN)
			player:SetActiveVarData(0, slot)
			if Mod.Character.OXY_B:OxyBHasBirthright(player) then
				local didCycleInit = pedestal:TryInitOptionCycle(1)
				if not didCycleInit then
					pedestal:AddCollectibleCycle(MANIFEST:GetManifestItem(player, rng, poolType))
				end
			end
		end
	end
	return true
end

Mod:AddCallback(ModCallbacks.MC_USE_ITEM, MANIFEST.onItem, MANIFEST.ID)

Mod:AddCallback(ModCallbacks.MC_PRE_ADD_COLLECTIBLE, function(_, type, charge, firstTime, slot, varData, player)
	if player:GetData().ManifestPreventAddItem then
		return false
	end
end)

--#endregion

--#region Lose items on damage

function MANIFEST:onEntityTakeDmg(ent, damage, flags, source, damageCountdown, extraSource)
	local player = ent:ToPlayer()
	if not (
		player
		and player:HasCollectible(MANIFEST.ID)
		and not Mod:HasAnyBitFlags(flags, DamageFlag.DAMAGE_FAKE | DamageFlag.DAMAGE_RED_HEARTS | DamageFlag.DAMAGE_NO_PENALTIES)
	) then
		return
	end
	local slots = Mod:GetActiveItemSlots(player, MANIFEST.ID)
	for _, slot in ipairs(slots) do
		local varData = player:GetActiveItemDesc(slot).VarData
		if varData > 0 then
			player:SetActiveVarData(varData - 1, slot)
			break
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_ENTITY_TAKE_DMG, MANIFEST.onEntityTakeDmg, EntityType.ENTITY_PLAYER)

--#endregion

--#region Show count

function MANIFEST:ShowItemCount(player, slot)
	local varData = player:GetActiveItemDesc(slot).VarData
	return {CropOffset = Vector(32 * varData, 0)}
end

Mod:AddPriorityCallback(ModCallbacks.MC_PRE_PLAYERHUD_RENDER_ACTIVE_ITEM, CallbackPriority.LATE, MANIFEST.ShowItemCount, MANIFEST.ID)

--#endregion
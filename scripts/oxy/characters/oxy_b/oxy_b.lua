local Mod = OxyTheBunny

local OXY_B = {}

OxyTheBunny.Character.OXY_B = OXY_B

Mod.Include("scripts.oxy.characters.oxy_b.manifest")

OXY_B.QUALITY_DOWN_CHANCE = {
	[0] = 0.3,
	[1] = 0.35,
	[2] = 0.4,
	[3] = 0.45,
	[4] = 0.3,
}

local NUM_ATTEMPTS = 50

---@param player EntityPlayer
function OXY_B:IsOxyB(player)
	return player:GetPlayerType() == Mod.PlayerType.OXY_B
end

---@param player EntityPlayer
function OXY_B:OxyBHasBirthright(player)
	return OXY_B:IsOxyB(player) and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)
end

---@param player EntityPlayer
---@param tearParams TearParams
function OXY_B:FearEffect(player, tearParams)
	tearParams.TearFlags = Mod:AddBitFlags(tearParams.TearFlags, TearFlags.TEAR_FEAR)
	return tearParams
end

Mod:AddCallback(ModCallbacks.MC_EVALUATE_TEAR_HIT_PARAMS, OXY_B.FearEffect, Mod.PlayerType.OXY_B)

---@param player EntityPlayer
function OXY_B:Specter(player)
	if OXY_B:IsOxyB(player) then
		return "gfx/effects/weapon_specter.png"
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_GET_SKIN, CallbackPriority.IMPORTANT, OXY_B.Specter)

function OXY_B:WorseItems()
	if Mod.Room():IsFirstVisit() and PlayerManager.AnyoneIsPlayerType(Mod.PlayerType.OXY_B) then
		local attempts = 0
		local pool = Mod.Game:GetItemPool()
		Mod.Foreach.Pickup(function (pickup, index)
			if pickup:CanReroll()
				and pickup.SubType ~= CollectibleType.COLLECTIBLE_NULL
			then
				local rng = RNG(pickup.InitSeed)
				local item = pickup.SubType
				local itemConfig = Mod.ItemConfig:GetCollectible(item)
				local targetQuality = Mod:Clamp(itemConfig.Quality, 0, 4)
				local chance = OXY_B.QUALITY_DOWN_CHANCE[targetQuality]
				local poolType = Mod.Room():GetItemPool(rng:Next())
				if poolType == -1 then
					poolType = ItemPoolType.POOL_TREASURE
				end
				if rng:RandomFloat() < chance then
					Mod:DebugLog("You got a worse quality item, bozo! Down from " .. targetQuality .. " to " .. targetQuality - 1)
					Mod:DebugLog("Original item was", itemConfig.Name)
					targetQuality = targetQuality - 1
				end
				while attempts < NUM_ATTEMPTS and Mod.ItemConfig:GetCollectible(item).Quality ~= targetQuality do
					item = pool:GetCollectible(poolType, false, rng:Next(), CollectibleType.COLLECTIBLE_BREAKFAST)
					attempts = attempts + 1
				end
				pool:RemoveCollectible(item)
				pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, item, true)
			end
		end, PickupVariant.PICKUP_COLLECTIBLE)
	end
end

Mod:AddPriorityCallback(ModCallbacks.MC_POST_NEW_ROOM, CallbackPriority.LATE, OXY_B.WorseItems)
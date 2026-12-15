local Mod = OxyTheBunny

---@param player EntityPlayer
---@param data PlayerChainsawData
local function isCursedEyeActive(player, data)
	if data.MaxCharge == 0 then return false end
	return player:HasCollectible(CollectibleType.COLLECTIBLE_CURSED_EYE)
end

local function cursedEyeCanFire(_, player, data, isShooting)
	if isCursedEyeActive(player, data) then
		local chargePercentage = data.Charge / data.MaxCharge
		if not isShooting and chargePercentage < 0.2 then
			data.Charge = 0
		end
		return not isShooting
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, cursedEyeCanFire)

local function cursedEyeOnFire(_, player, data, fireDir, chainsaws)
	local pData = Mod:GetData(player)
	if isCursedEyeActive(player, data) and not pData.CursedEyeShots then
		local chargePercentage = data.Charge / data.MaxCharge
		pData.CursedEyeLastChargePercent = chargePercentage
		pData.CursedEyeShots = (chargePercentage // 0.2) - 1
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, cursedEyeOnFire)

local function cursedEyePeffect(_, player)
	local isShooting = Mod:IsShooting(player)
	local pData = Mod:GetData(player)
	if not isShooting and (pData.CursedEyeShots or 0) > 0 then
		local data = Mod.Item.CHAINSAW:GetPlayerData(player)
		pData.CursedEyeShots = pData.CursedEyeShots - 1
		data.Charge = data.MaxCharge * pData.CursedEyeLastChargePercent
		Mod.Item.CHAINSAW:WeaponFire(player)
	else
		pData.CursedEyeShots = nil
		pData.CursedEyeLastChargePercent = nil
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, cursedEyePeffect, PlayerVariant.PLAYER)

local function cursedEyeDamage(_, ent, amount, flags, source, countdown)
	local player = ent:ToPlayer()
	if player
		and Mod.Item.CHAINSAW:CanUseChainsaw(player)
		and player:HasCollectible(CollectibleType.COLLECTIBLE_CURSED_EYE)
		and not player:HasCollectible(CollectibleType.COLLECTIBLE_BLACK_CANDLE)
	then
		local chainsawData = Mod.Item.CHAINSAW:GetPlayerData(player)
		if chainsawData.Charge > 0 and chainsawData.Charge < chainsawData.MaxCharge then
			local index = Mod.Level:GetRandomRoomIndex(false, player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_CURSED_EYE):Next())
			Mod.Game:StartRoomTransition(index, Direction.NO_DIRECTION, RoomTransitionAnim.TELEPORT, player)
		end
	end
end

Mod:AddPriorityCallback(ModCallbacks.MC_POST_ENTITY_TAKE_DMG, CallbackPriority.EARLY, cursedEyeDamage, EntityType.ENTITY_PLAYER)
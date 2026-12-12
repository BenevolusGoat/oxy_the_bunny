local Mod = OxyTheBunny

---@param player EntityPlayer
local function maxCharge(_, player)
	local weapon = player:GetWeapon(1)
	---@cast weapon Weapon

	if Mod:HasBitFlags(weapon:GetModifiers(), WeaponModifier.CURSED_EYE) then
		return weapon:GetMaxCharge()
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_GET_MAX_CHARGE, maxCharge)

---@param player EntityPlayer
---@param data PlayerChainsawData
---@param isShooting boolean
---@param onCooldown boolean
local function cursedEyePeffectUpdate(_, player, data, isShooting, onCooldown)
	local weapon = player:GetWeapon(1)
	local modifiers = weapon and weapon:GetModifiers()
	if not (weapon
			and modifiers
			and Mod:HasBitFlags(modifiers, WeaponModifier.CURSED_EYE)
			and data.MaxCharge > 0
		)
	then
		return
	end
	local pData = Mod:GetData(player)
	local soyMode = Mod:HasBitFlags(modifiers, WeaponModifier.SOY_MILK)
	local kidneyDuration = player:GetPeeBurstCooldown()
	local kidneyPercentage = kidneyDuration / player:GetMaxPeeBurstCooldown()
	local kidneyMode = kidneyDuration > 0
	if not player:HasEntityFlags(EntityFlag.FLAG_INTERPOLATION_UPDATE) then
		if isShooting then
			if data.Charge < data.MaxCharge then
				data.Charge = data.Charge + 1
			end
			pData.CursedEyeShots = 0
			pData.CursedEyeLastChargePercent = 0
		elseif (pData.CursedEyeShots or 0) > 0 then
			pData.CursedEyeShots = pData.CursedEyeShots - 1
			local damageScale = 1
			local sizeScale = 1
			if player:HasCollectible(CollectibleType.COLLECTIBLE_CHOCOLATE_MILK) and pData.CursedEyeLastChargePercent then
				damageScale, sizeScale = Mod:GetChocolateMilkScale(pData.CursedEyeLastChargePercent)
			end
			local chainsaws = Mod.Item.CHAINSAW:WeaponFire(player, damageScale)
			for i, chainsawData in ipairs(chainsaws) do
				local chainsaw = chainsawData.Pointer.Ref
				---@cast chainsaw Entity
				if soyMode then
					sizeScale = sizeScale / 2
				end
				chainsaw.SpriteScale = chainsaw.SpriteScale * sizeScale
			end
		end
	end
	local chargePercentage = data.Charge / data.MaxCharge
	if (chargePercentage > 0.2 and not isShooting) or (data.Charge >= data.MaxCharge and soyMode) or (chargePercentage > 0.2 and data.Charge >= (data.MaxCharge * kidneyPercentage) and kidneyMode) then
		pData.CursedEyeShots = chargePercentage // 0.2
		pData.CursedEyeLastChargePercent = data.Charge / data.MaxCharge
		player:SetHeadDirection(Mod:VectorToDirection(Mod:GetAttackDirection(player, true, true)), 16, true)
	end
	if isShooting and #data.Weapons > 0 then
		player:SetHeadDirection(Mod:VectorToDirection(Mod:GetAttackDirection(player, true, true)), 2, true)
	end
	if not isShooting then
		data.Charge = 0
	end
	return false
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, CallbackPriority.LATE, cursedEyePeffectUpdate)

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
local Mod = OxyTheBunny

local MIN_DAMAGE_MULTIPLIER = 0.1
local MAX_DAMAGE_MULTIPLIER = 4
local MIN_SCALE_MULTIPLIER = 0.5
local MAX_SCALE_MULTIPLIER = 1.5

--TODO: This needs to increase with firerate
---@param chargePercent number
local function getChocolateMilkScale(chargePercent)
	local minDamageMult = Mod:Clamp(MIN_DAMAGE_MULTIPLIER, MIN_DAMAGE_MULTIPLIER, MAX_DAMAGE_MULTIPLIER)
	local damageScale = Mod:Lerp(minDamageMult,	MAX_DAMAGE_MULTIPLIER, chargePercent)
	local sizeScale = Mod:Lerp(MIN_SCALE_MULTIPLIER, MAX_SCALE_MULTIPLIER, chargePercent)
	return damageScale, sizeScale
end

---@param player EntityPlayer
---@param data PlayerChainsawData
local function isChocolateMilkActive(player, data)
	if data.MaxCharge == 0 then return false end
	return player:HasCollectible(CollectibleType.COLLECTIBLE_CHOCOLATE_MILK)
end

local function chocolateMilkCanFire(_, player, data, isShooting)
	if isChocolateMilkActive(player, data) and not player:HasCollectible(CollectibleType.COLLECTIBLE_CURSED_EYE) then
		return not isShooting
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, chocolateMilkCanFire)

local function chocolateMilkOnFire(_, player, data, fireDir, chainsaws)
	if isChocolateMilkActive(player, data) then
		local damageScale, sizeScale = getChocolateMilkScale(data.Charge / data.MaxCharge)
		for _, chainsawData in ipairs(chainsaws) do
			local chainsaw = chainsawData.Pointer.Ref
			---@cast chainsaw Entity
			chainsaw.SpriteScale = chainsaw.SpriteScale * sizeScale
			chainsawData.Damage = chainsawData.Damage * damageScale
			chainsawData.DamageScale = damageScale
		end
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, chocolateMilkOnFire)
local Mod = OxyTheBunny

--[[ local function momsKnife(_, player)
	if player:HasWeaponType(WeaponType.WEAPON_KNIFE) then
		return "gfx/effects/weapon_chainsaw_momsknife.png"
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_GET_SKIN, CallbackPriority.EARLY, momsKnife) ]]

local function momsKnifeCanFire(_, player, data, isShooting)
	if player:HasWeaponType(WeaponType.WEAPON_KNIFE) then
		if isShooting and #data.Weapons > 0 then
			data.Charge = 0
			return true
		end
		return not isShooting
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, momsKnifeCanFire)

local function momsKnifeFireChainsaw(_, player, data, fireDir, chainsaws)
	if player:HasWeaponType(WeaponType.WEAPON_KNIFE) then
		for _, chainsawData in ipairs(chainsaws) do
			chainsawData.Detatch = true
		end
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, momsKnifeFireChainsaw)

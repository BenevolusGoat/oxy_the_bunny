local Mod = OxyTheBunny

---@param player EntityPlayer
---@param data PlayerChainsawData
local function isBrimstoneActive(player, data)
	if data.MaxCharge == 0 then return false end
	return player:HasWeaponType(WeaponType.WEAPON_BRIMSTONE)
end

local function brimstoneSkin(_, player)
	if player:HasWeaponType(WeaponType.WEAPON_BRIMSTONE) then
		return "gfx/effects/weapon_chainsaw_brimstone.png"
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_GET_SKIN, brimstoneSkin)

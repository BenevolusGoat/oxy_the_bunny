local Mod = OxyTheBunny

local function drFetus(_, chainsaw, tearFlags, pos)
	local player = chainsaw.SpawnerEntity and chainsaw.SpawnerEntity:ToPlayer()
	if player and player:HasWeaponType(WeaponType.WEAPON_BOMBS) then
		local vel = Mod:AddTearVelocity((pos - chainsaw.Position), player.ShotSpeed * 10, player)
		player:FireBomb(pos, vel, player)
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_ON_ARC_PEAK, drFetus)
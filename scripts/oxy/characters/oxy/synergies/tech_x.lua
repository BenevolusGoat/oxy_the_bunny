local Mod = OxyTheBunny

local function techX(_, chainsaw, tearFlags, pos)
	local player = chainsaw.SpawnerEntity and chainsaw.SpawnerEntity:ToPlayer()
	if player and player:HasWeaponType(WeaponType.WEAPON_TECH_X) then
		local vel = Mod:AddTearVelocity((pos - chainsaw.Position), player.ShotSpeed * 10, player)
		player:FireTechXLaser(pos, vel, 25, player, 0.5)
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_ON_ARC_PEAK, techX)
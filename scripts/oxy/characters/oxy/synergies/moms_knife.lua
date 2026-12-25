local abs = math.abs
local Mod = OxyTheBunny
local CHAINSAW = Mod.Item.CHAINSAW
local PROJECTILE_STARTING_DIST = 70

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

---@param t number
---@param center Vector
---@param size Vector
---@param rotation number
local function getEllipsePoint(t, center, size, rotation)
    local sinRotation, cosRotation = math.sin(rotation), math.cos(rotation)
    local x = size.X * math.cos(t)
    local y = size.Y * math.sin(t)
    return Vector(
        center.X + x * cosRotation - y * sinRotation,
        center.Y + x * sinRotation + y * cosRotation
    )
end

local function momsKnifeSpawnProjectile(_, chainsaw)
	local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
	local sprite = chainsaw:GetSprite()
	if player and player:HasWeaponType(WeaponType.WEAPON_KNIFE) and sprite:GetFrame() == 3 then
		local fireDir = Mod:GetAttackDirection(player, true, true)
		local chainsawProjectile = CHAINSAW:SpawnChainsaw(player,
			chainsaw.Rotation,
			chainsaw.Position + fireDir:Resized(PROJECTILE_STARTING_DIST),
			CHAINSAW:GetChainsawData(chainsaw).DamageScale,
			1,
			CHAINSAW.Subtype.PROJECTILE
		)
		local projData = Mod:GetData(chainsawProjectile)
		projData.ChainsawProjectile = {
			StartingDir = fireDir,
			Range = 150,
			RotationIncrement = 0.15
		}
		local data = CHAINSAW:GetPlayerData(player)
		Mod.Insert(data.Weapons, projData)
		chainsawProjectile.Rotation = 3.5
		chainsawProjectile.Parent = chainsaw.Parent
		chainsaw:Remove()
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_CHAINSAW_UPDATE, momsKnifeSpawnProjectile, CHAINSAW.Subtype.SWING)

local function momsKnifeUpdate(_, chainsaw)
	local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
	if player and player:HasWeaponType(WeaponType.WEAPON_KNIFE) then
		if chainsaw.FrameCount % 3 == 0 then
			Mod.SFXMan:Play(CHAINSAW.SFX_SWING)
		end

		local data = Mod:GetData(chainsaw)
		local projData = data.ChainsawProjectile

		chainsaw.Rotation = chainsaw.Rotation + projData.RotationIncrement

		local range = projData.Range + PROJECTILE_STARTING_DIST

		chainsaw.Position = getEllipsePoint(
			chainsaw.Rotation,
			chainsaw.Parent.Position + projData.StartingDir:Resized(range),
			Vector(projData.Range, 80),
			projData.StartingDir:GetAngleDegrees() / 180 * math.pi
		)

		if abs(chainsaw.Rotation) >= 9.5 then
			chainsaw:Remove()
			return
		end
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_CHAINSAW_UPDATE, momsKnifeUpdate, CHAINSAW.Subtype.PROJECTILE)
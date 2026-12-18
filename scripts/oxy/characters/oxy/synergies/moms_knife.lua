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

local function momsKnifeSpawnProjectile(_, chainsaw)
	local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
	local sprite = chainsaw:GetSprite()
	if player and player:HasWeaponType(WeaponType.WEAPON_KNIFE) and sprite:GetFrame() == 3 then
		local fireDir = Vector.FromAngle(chainsaw.Rotation + 90)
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
			Range = 100,
			RotationIncrement = 10
		}
		local data = CHAINSAW:GetPlayerData(player)
		Mod.Insert(data.Weapons, projData)
		chainsawProjectile.Rotation = 0
		chainsawProjectile.Parent = chainsaw.Parent
		Mod.SFXMan:Play(SoundEffect.SOUND_CHAIN_BREAK)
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

		chainsaw.Position = chainsaw.Parent.Position + projData.StartingDir:Resized(range + PROJECTILE_STARTING_DIST) + projData.StartingDir:Resized(-range):Rotated(chainsaw.Rotation)

		if abs(chainsaw.Rotation) >= 360 then
			chainsaw:Remove()
			return
		end
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_CHAINSAW_UPDATE, momsKnifeUpdate, CHAINSAW.Subtype.PROJECTILE)
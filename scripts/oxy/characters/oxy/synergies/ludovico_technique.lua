local Mod = OxyTheBunny
local CHAINSAW = Mod.Item.CHAINSAW

local function tryGetLudoTear(ptr)
	return ptr and ptr.Ref and ptr.Ref:Exists() and ptr.Ref:ToEffect()
end

local function ludoPlayerUpdate(_, player, pData, isShooting)
	if player:HasWeaponType(WeaponType.WEAPON_LUDOVICO_TECHNIQUE) then
		local data = Mod:GetData(player)
		local chainsaw = tryGetLudoTear(data.LudoChainsaw)
		if #pData.Weapons == 0 or not chainsaw then
			chainsaw = CHAINSAW:SpawnChainsaw(player, 0, player.Position, 1, CHAINSAW:GetTearDisplacement(player), CHAINSAW.Subtype.PROJECTILE)
			local chainsawData = CHAINSAW:GetChainsawData(chainsaw)
			Mod.Insert(pData.Weapons, chainsawData)
			data.LudoChainsaw = EntityPtr(chainsaw)
			chainsaw.Parent = player
			chainsaw.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
			Mod.SFXMan:Play(CHAINSAW.SFX_SWING)
			local multiShotParams = player:GetMultiShotParams(WeaponType.WEAPON_LUDOVICO_TECHNIQUE)
			local tears = multiShotParams:GetNumTears()
			for i = 0, tears - 1 do
				--[[ local multiShot = player:GetMultiShotPositionVelocity(i, WeaponType.WEAPON_LUDOVICO_TECHNIQUE, Vector.Zero, player.ShotSpeed * 10,
			multiShotParams)
				local smolChainsawData = CHAINSAW:FireChainsaw(player, multiShot.Velocity, multiShot.Velocity:GetAngleDegrees(), 1, CHAINSAW:GetTearDisplacement(player), chainsaw)
				local smolChainsaw = smolChainsawData.Pointer.Ref ---@cast smolChainsaw Entity
				Mod.Insert(pData.Weapons, smolChainsaw)
				smolChainsaw.SpriteScale = smolChainsaw.SpriteScale / 2
				smolChainsaw:SetSize(smolChainsaw.Size, Vector.One, 16) ]]
			end
		end
		local dir = Mod:GetAttackDirection(player, false, true)
		local targetVec = isShooting and dir:Resized(player.ShotSpeed * 10) or Vector.Zero
		chainsaw.Velocity = chainsaw.Velocity:Lerp(targetVec, 0.1)
		return false
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, ludoPlayerUpdate)

local function chainsawUpdate(_, chainsaw)
	local player = chainsaw.Parent and chainsaw.Parent:ToPlayer()
	local mainChainsaw = chainsaw.Parent and chainsaw.Parent:ToEffect()
	if player then
		local data = Mod:GetData(player)
		local _chainsaw = tryGetLudoTear(data.LudoChainsaw)
		if _chainsaw and GetPtrHash(_chainsaw) ~= GetPtrHash(chainsaw) then
			chainsaw:Remove()
		end
	elseif mainChainsaw then
		--[[ local data = CHAINSAW:GetChainsawData(chainsaw)
		chainsaw.Rotation = chainsaw.Rotation + 20
		chainsaw.Position = chainsaw.Parent.Position + data.RotationOffset ]]
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_CHAINSAW_UPDATE, chainsawUpdate, CHAINSAW.Subtype.PROJECTILE)
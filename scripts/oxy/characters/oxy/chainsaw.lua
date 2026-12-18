--#region Variables

local abs = math.abs
local min = math.min
local Mod = OxyTheBunny

local CHAINSAW = {}

OxyTheBunny.Item.CHAINSAW = CHAINSAW

CHAINSAW.ID = Isaac.GetItemIdByName("Chainsaw")
CHAINSAW.EFFECT = Isaac.GetEntityVariantByName("Oxy's Chainsaw")
CHAINSAW.Subtype = {
	SWING = Isaac.GetEntitySubTypeByName("Oxy's Chainsaw"),
	PROJECTILE = Isaac.GetEntitySubTypeByName("Oxy's Chainsaw Projectile")
}
CHAINSAW.SFX_SWING = Isaac.GetSoundIdByName("Chainsaw Swing")

CHAINSAW.DEFAULT_HIT_COUNTDOWN = 3

local BACKGROUND_BUGS = Mod:Set({
	EffectVariant.BEETLE,
	EffectVariant.WORM,
	EffectVariant.TINY_BUG,
	EffectVariant.TINY_FLY,
	EffectVariant.BUTTERFLY,
	EffectVariant.TADPOLE
})

CHAINSAW.WeaponTypeBlacklist = Mod:Set({
	WeaponType.WEAPON_FETUS
})

local PROJECTILE_STARTING_DIST = 70

---@class ChainsawWeapon
---@field Pointer EntityPtr?
---@field RotationOffset number
---@field Damage number
---@field DamageScale number
---@field TearFlags TearFlags
---@field HitList table
---@field GridList table
---@field MaxSwings integer
---@field Detatch boolean
---@field Projectile ChainsawProjectile?

---@class ChainsawProjectile
---@field StartingDir Vector
---@field Range number
---@field RotationIncrement number

---@class PlayerChainsawData
---@field Weapons ChainsawWeapon[]
---@field LastFrameFired integer
---@field NumFired integer
---@field Blindfold boolean
---@field TearDisplacement integer
---@field Charge number
---@field MaxCharge number
---@field UsesCharge boolean

--#endregion

--#region Helpers

---@param player EntityPlayer
function CHAINSAW:CanUseChainsaw(player)
	local weapon = player:GetWeapon(1)
	if player:IsCoopGhost()
		or player:GetWeapon(0) ~= nil
		or weapon == nil
		or CHAINSAW.WeaponTypeBlacklist[weapon:GetWeaponType()]
	then
		return false
	end
	return player:HasCollectible(CHAINSAW.ID)
end

---@param player EntityPlayer
---@return PlayerChainsawData
function CHAINSAW:GetPlayerData(player)
	local data = Mod:GetData(player)
	if not data.Chainsaw then
		---@diagnostic disable-next-line: inject-field
		data.Chainsaw = {
			Weapons = {},
			LastFrameFired = 0,
			NumFired = 0,
			Blindfold = false,
			TearDisplacement = -1,
			Charge = 0,
			MaxCharge = 0
		}
	end
	return data.Chainsaw
end

---@param chainsaw EntityEffect
---@return ChainsawWeapon
local function initChainsawWeapon(chainsaw)
	return {
		Pointer = EntityPtr(chainsaw),
		RotationOffset = 0,
		Damage = 3.5,
		DamageScale = 1,
		TearFlags = TearFlags.TEAR_NORMAL,
		HitList = {},
		GridList = {},
		MaxSwings = 3,
		Detatch = false,
	}
end

---@param chainsaw EntityEffect
---@return ChainsawWeapon
function CHAINSAW:GetChainsawData(chainsaw)
	local data = Mod:GetData(chainsaw)
	if not data.Chainsaw then
		---@diagnostic disable-next-line: inject-field
		data.Chainsaw = initChainsawWeapon(chainsaw)
	end
	return data.Chainsaw
end

---@param player EntityPlayer
---@return ChainsawWeapon[]
function CHAINSAW:GetChainsaws(player)
	local data = CHAINSAW:GetPlayerData(player)
	data.Weapons = data.Weapons or {}
	return data.Weapons
end

---@param player EntityPlayer
function CHAINSAW:IsActive(player)
	local chainsaws = CHAINSAW:GetChainsaws(player)
	return chainsaws and chainsaws > 0
end

---@param chainsaw EntityEffect
---@param tearFlags TearFlags
function CHAINSAW:HasTearFlags(chainsaw, tearFlags)
	local data = CHAINSAW:GetChainsawData(chainsaw)
	return Mod:HasBitFlags(data.TearFlags, tearFlags)
end

---@param player EntityPlayer
---@param advance? boolean
function CHAINSAW:GetTearDisplacement(player, advance)
	local data = CHAINSAW:GetPlayerData(player)
	if not data.TearDisplacement then
		data.TearDisplacement = -1
	end
	if advance then
		local displacement = data.TearDisplacement
		if displacement == -1 then
			data.TearDisplacement = 1
		else
			data.TearDisplacement = -1
		end
	end
	return data.TearDisplacement
end

---@param player EntityPlayer
function CHAINSAW:GetMaxFireDelay(player)
	local weapon = player:GetWeapon(1)
	local maxFireDelay = weapon and weapon:GetMaxFireDelay() or player.MaxFireDelay
	local tears = 30 / (maxFireDelay + 1)
	local mult = 0.35
	if maxFireDelay >= 30 then
		mult = 0.9
	elseif maxFireDelay >= 20 then
		mult = 0.6
	end
	tears = tears * mult
	local newMaxFireDelay = (30 / tears) - 1
	maxFireDelay = newMaxFireDelay

	return maxFireDelay, tears
end

---@param player EntityPlayer
function CHAINSAW:GetMaxSwings(player)
	local weapon = player:GetWeapon(1)
	local maxFireDelay = weapon and weapon:GetMaxFireDelay() or player.MaxFireDelay
	if maxFireDelay < 20 then
		return 3
	elseif maxFireDelay < 30 then
		return 2
	else
		return 1
	end
end

---@param player EntityPlayer
---@param chainsaw EntityEffect
---@param damageScale integer
---@param displacement integer
local function updateChainsawParams(player, chainsaw, damageScale, displacement)
	local data = CHAINSAW:GetChainsawData(chainsaw)
	local tearParams = player:GetTearHitParams(WeaponType.WEAPON_KNIFE, damageScale, displacement, chainsaw)
	data.Damage = tearParams.TearDamage
	data.DamageScale = damageScale
	data.TearFlags = tearParams.TearFlags
	chainsaw.Color = tearParams.TearColor
	return tearParams
end

OxyTheBunny.BloodTearVariants = Mod:Set({
	TearVariant.BLOOD,
	TearVariant.CUPID_BLOOD,
	TearVariant.PUPULA_BLOOD,
	TearVariant.GODS_FLESH_BLOOD,
	TearVariant.NAIL_BLOOD,
	TearVariant.GLAUCOMA_BLOOD,
	TearVariant.EYE_BLOOD,
	TearVariant.KEY_BLOOD
})

---@param player EntityPlayer
function CHAINSAW:IsSoyMilkActive(player)
	local weapon = player:GetWeapon(1)
	local modifiers = weapon and weapon:GetModifiers()
	local _, tears = Mod.Item.CHAINSAW:GetMaxFireDelay(player)
	return weapon
		and modifiers
		and (
			Mod:HasBitFlags(modifiers, WeaponModifier.SOY_MILK)
			or Mod:HasBitFlags(modifiers, WeaponModifier.ALMOND_MILK)
			or tears >= 30
		)
end

---@param player EntityPlayer
function CHAINSAW:IsNeptunusActive(player)
	local weapon = player:GetWeapon(1)
	return weapon
		and Mod:HasBitFlags(weapon:GetModifiers(), WeaponModifier.NEPTUNUS)
		and (
			player:HasWeaponType(WeaponType.WEAPON_TEARS)
			or player:HasWeaponType(WeaponType.WEAPON_MONSTROS_LUNGS)
		)
end

---@param chainsaw EntityEffect
---@param player EntityPlayer
---@param dmgScale number
function CHAINSAW:SpawnProjectile(chainsaw, player, dmgScale)
	local fireDir = Vector.FromAngle(chainsaw.Rotation + 90)
	local chainsawProjectile = CHAINSAW:SpawnChainsaw(player,
		chainsaw.SpriteRotation,
		chainsaw.Position + fireDir:Resized(PROJECTILE_STARTING_DIST),
		dmgScale,
		1,
		CHAINSAW.Subtype.PROJECTILE
	)
	local projData = CHAINSAW:GetChainsawData(chainsawProjectile)
	projData.Projectile = {
		StartingDir = fireDir,
		Range = 100,
		RotationIncrement = 10
	}
	local data = CHAINSAW:GetPlayerData(player)
	Mod.Insert(data.Weapons, projData)
	chainsawProjectile.Rotation = 0
	chainsawProjectile.Parent = chainsaw.Parent
	return chainsawProjectile
end

--#endregion

--#region Chainsaw Update

---@param npc? EntityNPC
local function canHitEnemy(npc)
	return npc
		and (
			npc:IsVulnerableEnemy()
			or (npc.Type == EntityType.ENTITY_FIREPLACE and npc.Variant <= 1)
			or npc.Type == EntityType.ENTITY_POOP
			or npc.Type == EntityType.ENTITY_MOVABLE_TNT
		)
		and not npc:IsDead()
end

local function runArcPeakCallback(chainsaw, tearFlags, pos)
	local callbacks = Isaac.GetCallbacks(Mod.ModCallbacks.CHAINSAW_ON_ARC_PEAK)
	for _, callback in ipairs(callbacks) do
		local func = callback.Function
		local param = callback.Param
		if not param or Mod:HasBitFlags(tearFlags, param) then
			func(callback.Mod, chainsaw, tearFlags, pos)
		end
	end
end

--#region Swing

---@param chainsaw EntityEffect
---@param capsule Capsule
---@param damage number
---@param source EntityRef
---@param tearFlags TearFlags
---@param hitEnemies table
---@param isTip? boolean
local function damageInCapsule(chainsaw, capsule, damage, source, tearFlags, hitEnemies, isTip)
	if Mod:HasBitFlags(Mod.Game:GetDebugFlags(), DebugFlag.HITSPHERES) then
		local shape = DebugRenderer.Get(-1, true)
		shape:Capsule(capsule)
		shape:SetTimeout(1)
	end
	if isTip then
		runArcPeakCallback(chainsaw, tearFlags, capsule:GetPosition())
	end
	for _, ent in ipairs(Isaac.FindInCapsule(capsule)) do
		local npc = ent:ToNPC()
		if npc and canHitEnemy(npc) and not hitEnemies[ent.Index] then
			npc:TakeDamage(damage, 0, source, 0)
			local pos = npc.Position + (chainsaw.Position - npc.Position):Resized(npc.Size)
			npc:ApplyTearflagEffects(pos, tearFlags, chainsaw, damage)
			if not npc:HasEntityFlags(EntityFlag.FLAG_NO_FLASH_ON_DAMAGE) then
				if isTip then
					local impact = Mod.Spawn.Effect(EffectVariant.IMPACT, 0, npc.Position, nil, chainsaw)
					impact.DepthOffset = 10
					impact.SpriteScale = Vector(1.5, 1.5)
					impact.Color = chainsaw.Color
					Mod.SFXMan:Play(SoundEffect.SOUND_KNIFE_PULL, 1, 2, false, 1.2)
					local player = chainsaw.SpawnerEntity and chainsaw.SpawnerEntity:ToPlayer()
					if player and Mod.Character.OXY:OxyHasBirthright(player) then
						local vel = (npc.Position - player.Position):Resized(20)
						npc:AddVelocity(vel)
					end
				else
					Mod.SFXMan:Play(SoundEffect.SOUND_MEATY_DEATHS, 0.5)
				end
			end
			hitEnemies[ent.Index] = true
		elseif ent:ToEffect() and BACKGROUND_BUGS[ent.Variant] and not ent:IsDead() then
			ent:Die()
		end
	end
end

---@param chainsaw EntityEffect
function CHAINSAW:SwingHitboxUpdate(chainsaw)
	local capsule1 = chainsaw:GetNullCapsule("Hit")
	local capsule2 = chainsaw:GetNullCapsule("Hit2")
	local capsuleTip = chainsaw:GetNullCapsule("tip")
	local data = CHAINSAW:GetChainsawData(chainsaw)
	local hitEnemies = data.HitList
	local hitGrids = data.GridList
	local source = EntityRef(chainsaw)
	local damage = data.Damage
	local sprite = chainsaw:GetSprite()
	local null1 = sprite:GetNullFrame("Hit")
	local null2 = sprite:GetNullFrame("Hit2")
	local nullTip = sprite:GetNullFrame("tip")
	local player = Mod:TryGetPlayer(chainsaw)
	---@type TearFlags
	local tearFlags = data.TearFlags

	if player and sprite:IsEventTriggered("Detatch") and data.Detatch then
		sprite:SetLastFrame()
		chainsaw.Visible = false
		CHAINSAW:SpawnProjectile(chainsaw, player, data.DamageScale)
		Mod.SFXMan:Play(SoundEffect.SOUND_CHAIN_BREAK)
		return
	end

	if player and (sprite:IsEventTriggered("Swing") or sprite:GetFrame() == 0) then
		local displacement = CHAINSAW:GetTearDisplacement(player, true)
		updateChainsawParams(player, chainsaw, data.DamageScale, displacement)
		data.HitList = {}
		data.GridList = {}
		hitEnemies = data.HitList
		hitGrids = data.GridList
		damage = data.Damage
		tearFlags = data.TearFlags
	end

	chainsaw.CollisionDamage = damage

	if nullTip and nullTip:IsVisible() then
		damageInCapsule(chainsaw, capsuleTip, damage * 2, source, tearFlags, hitEnemies, true)
	end
	if null1 and null1:IsVisible() then
		damageInCapsule(chainsaw, capsule1, damage, source, tearFlags, hitEnemies)
		Mod.Foreach.GridInRadius(capsule1:GetPosition(), capsule1:GetF1(), function(gridEnt, gridIndex)
			if hitGrids[gridIndex] then return end
			local result = Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_PRE_HIT_GRID, gridEnt:GetType(),
				gridEnt, gridIndex, chainsaw)
			if (result == true or gridEnt:ToPoop() or gridEnt:ToTNT()) then
				gridEnt:HurtWithSource(1, source)
				Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_POST_HIT_GRID, gridEnt:GetType(), gridEnt, gridIndex,
					chainsaw)
			end
			hitGrids[gridIndex] = true
		end)
	end
	if null2 and null2:IsVisible() then
		damageInCapsule(chainsaw, capsule2, damage, source, tearFlags, hitEnemies)
	end
end

---@param chainsaw EntityEffect
function CHAINSAW:SwingUpdate(chainsaw)
	local sprite = chainsaw:GetSprite()
	chainsaw.Position = chainsaw.Parent.Position
	--Above
	if chainsaw.Position.Y + chainsaw.PositionOffset.Y + 10 < chainsaw.Parent.Position.Y then
		chainsaw.DepthOffset = 0
	else --Below
		chainsaw.DepthOffset = 40 * 7
	end
	if sprite:IsEventTriggered("SwingSound") or sprite:IsEventTriggered("Swing") then
		local sfx = Mod.GENERIC_RNG:RandomInt(0, 2)
		Mod.SFXMan:Play(CHAINSAW.SFX_SWING, 1.25, 2, false, 0.9 + sfx * 0.1)
		local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
		if player then
			local data = CHAINSAW:GetPlayerData(player)
			if (data.LastFrameFired or -1) ~= Mod.Game:GetFrameCount() then
				data.LastFrameFired = data.LastFrameFired
				data.NumFired = (data.NumFired or 0) + 1
			end
			local fireDir = Vector.FromAngle(chainsaw.Rotation + 90)
			local fireAmount = 1
			if player:HasCollectible(CollectibleType.COLLECTIBLE_MONSTROS_LUNG) then
				fireAmount = 12
			end
			Isaac.RunCallback(Mod.ModCallbacks.POST_CHAINSAW_FIRE, fireDir, fireAmount, player, data.NumFired, chainsaw)
		end
	end
end

--#endregion

--#region Projectile

local function damageInProjectile(chainsaw, enemies, damage, source, tearFlags, isTip)
	if isTip then
		runArcPeakCallback(chainsaw, tearFlags, chainsaw.Position)
	end
	for _, npc in ipairs(enemies) do
		npc:TakeDamage(damage, 0, source, 0)
		local pos = npc.Position + (chainsaw.Position - npc.Position):Resized(npc.Size)
		npc:ApplyTearflagEffects(pos, tearFlags, chainsaw, damage)
		if not npc:HasEntityFlags(EntityFlag.FLAG_NO_FLASH_ON_DAMAGE) then
			if isTip then
				local impact = Mod.Spawn.Effect(EffectVariant.IMPACT, 0, npc.Position, nil, chainsaw)
				impact.DepthOffset = 10
				impact.SpriteScale = Vector(1.5, 1.5)
				impact.Color = chainsaw.Color
				Mod.SFXMan:Play(SoundEffect.SOUND_KNIFE_PULL, 1, 2, false, 1.2)
				local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
				if player and Mod.Character.OXY:OxyHasBirthright(player) then
					local vel = (npc.Position - player.Position):Resized(20)
					npc:AddVelocity(vel)
				end
			else
				Mod.SFXMan:Play(SoundEffect.SOUND_MEATY_DEATHS, 0.5)
			end
		end
	end
end

---@param chainsaw EntityEffect
local function getEnemiesInProjectile(chainsaw)
	local capsule1 = chainsaw:GetNullCapsule("Hit")
	local capsuleTip = chainsaw:GetNullCapsule("tip")
	local enemyMap = {}
	local regularEnemies = {}
	local tipEnemies = {}
	for _, ent in ipairs(Isaac.FindInCapsule(capsule1)) do
		enemyMap[GetPtrHash(ent)] = true
	end
	for _, ent in ipairs(Isaac.FindInCapsule(capsuleTip)) do
		local npc = ent:ToNPC()
		if npc and canHitEnemy(npc) then
			--Already found in regular capsule
			if enemyMap[GetPtrHash(npc)] then
				Mod.Insert(regularEnemies, npc)
			else --Only found on the tip capsule
				Mod.Insert(tipEnemies, npc)
			end
		end
	end
	if Mod:HasBitFlags(Mod.Game:GetDebugFlags(), DebugFlag.HITSPHERES) then
		local shape1 = DebugRenderer.Get(-1, true)
		shape1:Capsule(capsule1)
		shape1:SetTimeout(1)
		local shape2 = DebugRenderer.Get(-1, true)
		shape2:Capsule(capsuleTip)
		shape2:SetTimeout(1)
	end
	return regularEnemies, tipEnemies
end

---@param chainsaw EntityEffect
function CHAINSAW:ProjectileHitboxUpdate(chainsaw)
	if chainsaw.FrameCount % 2 == 0 then return end
	--Tip encapsulates the entire saw, while Hit is a little smaller.
	local regularEnemies, tipEnemies = getEnemiesInProjectile(chainsaw)
	local data = CHAINSAW:GetChainsawData(chainsaw)
	local source = EntityRef(chainsaw)
	local damage = data.Damage
	---@type TearFlags
	local tearFlags = data.TearFlags
	local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
	if player then
		local displacement = CHAINSAW:GetTearDisplacement(player, true)
		updateChainsawParams(player, chainsaw, data.DamageScale, displacement)
		damage = data.Damage
		tearFlags = data.TearFlags
	end
	damageInProjectile(chainsaw, regularEnemies, damage, source, tearFlags, false)
	damageInProjectile(chainsaw, tipEnemies, damage, source, tearFlags, true)
--[[ 	Mod.Foreach.GridInRadius(chainsaw.Position, 500, function(gridEnt, gridIndex)
		local result = Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_PRE_HIT_GRID, gridEnt:GetType(),
			gridEnt, gridIndex, chainsaw)
		if (result == true or gridEnt:ToPoop() or gridEnt:ToTNT()) then
			gridEnt:HurtWithSource(1, source)
			Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_POST_HIT_GRID, gridEnt:GetType(), gridEnt, gridIndex,
				chainsaw)
		end
	end) ]]
end

---@param chainsaw EntityEffect
function CHAINSAW:ProjectileUpdate(chainsaw)
	local sprite = chainsaw:GetSprite()
	local data = CHAINSAW:GetChainsawData(chainsaw)
	local projData = data.Projectile ---@cast projData ChainsawProjectile

	sprite.Rotation = sprite.Rotation - 60

	if chainsaw.FrameCount % 3 == 0 then
		Mod.SFXMan:Play(CHAINSAW.SFX_SWING)
	end

	chainsaw.Rotation = chainsaw.Rotation + projData.RotationIncrement

	local range = projData.Range + PROJECTILE_STARTING_DIST

	chainsaw.Position = chainsaw.Parent.Position + projData.StartingDir:Resized(range + PROJECTILE_STARTING_DIST) + projData.StartingDir:Resized(-range):Rotated(chainsaw.Rotation)

	if abs(chainsaw.Rotation) >= 360 then
		chainsaw:Remove()
		return
	end
end

--#endregion

---@param chainsaw EntityEffect
function CHAINSAW:ChainsawUpdate(chainsaw)
	if not chainsaw.Parent then
		return
	end
	local sprite = chainsaw:GetSprite()

	if chainsaw.SubType == CHAINSAW.Subtype.PROJECTILE then
		CHAINSAW:ProjectileUpdate(chainsaw)
		CHAINSAW:ProjectileHitboxUpdate(chainsaw)
	else
		CHAINSAW:SwingUpdate(chainsaw)
		CHAINSAW:SwingHitboxUpdate(chainsaw)
	end

	Isaac.RunCallback(Mod.ModCallbacks.POST_CHAINSAW_UPDATE, chainsaw)

	if sprite:IsFinished() then
		chainsaw:Remove()
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, CHAINSAW.ChainsawUpdate, CHAINSAW.EFFECT)

--#endregion

--#region Fire Chainsaw

---@param player EntityPlayer
function CHAINSAW:SwapOutChainsawPeffectUpdate(player)
	local data = CHAINSAW:GetPlayerData(player)
	local canUseChainsaw = CHAINSAW:CanUseChainsaw(player)
	local canShoot = player:CanShoot()
	local weapon = Isaac.GetPlayer():GetWeapon(1)
	if canUseChainsaw then
		local maxCharge = weapon and weapon:GetMaxCharge()
		data.MaxCharge = Isaac.RunCallback(Mod.ModCallbacks.CHAINSAW_GET_MAX_CHARGE, player,
				weapon and weapon:GetMaxCharge())
			or maxCharge
			or 0
		if data.MaxCharge == 0 then
			data.Charge = 0
		end
		if not weapon or data.Blindfold then return end
		local wType = weapon:GetWeaponType()
		local fireDelay = weapon:GetFireDelay()
		local weaponEnt = player:GetActiveWeaponEntity()
		if weaponEnt then
			weaponEnt:Remove()
		end
		Isaac.DestroyWeapon(weapon)
		if canShoot then
			Mod:SetBlindfold(player, true)
		end
		local newWeapon = Isaac.CreateWeapon(wType, Isaac.GetPlayer())
		newWeapon:SetFireDelay(fireDelay)
		Isaac.GetPlayer():SetWeapon(newWeapon, 1)
		data.Blindfold = true
	elseif not canUseChainsaw and data.Blindfold then
		if not canShoot then
			Mod:SetBlindfold(player, false)
		end
		local weapons = data.Weapons
		for _, weaponData in ipairs(weapons) do
			local chainsaw = weaponData.Pointer and weaponData.Pointer.Ref
			if chainsaw then
				chainsaw:Remove()
			end
		end
		Mod:ClearTable(data.Weapons)
		data.Blindfold = nil
		data.Charge = 0
		data.MaxCharge = 0
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, CHAINSAW.SwapOutChainsawPeffectUpdate)

---@param player EntityPlayer
---@param multiShotParams MultiShotParams
local function runExtraSawsCallback(player, multiShotParams)
	local extraSaws = {}
	local callbacks = Isaac.GetCallbacks(Mod.ModCallbacks.CHAINSAW_GET_EXTRA_SAWS)
	for _, callback in ipairs(callbacks) do
		local func = callback.Function
		local result = func(callback.Mod, player, multiShotParams)
		if type(result) == "table" then
			Mod:AppendTable(extraSaws, result)
		end
	end
	return extraSaws
end

---@param player EntityPlayer
---@param angle number
---@param pos Vector
---@param displacement integer
---@param subtype? integer
function CHAINSAW:SpawnChainsaw(player, angle, pos, damageScale, displacement, subtype)
	local spritesheet = Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_GET_SKIN, subtype, player, subtype)
	subtype = subtype or 0
	local chainsaw = Mod.Spawn.Effect(CHAINSAW.EFFECT, subtype, pos, nil, player)
	local sprite = chainsaw:GetSprite()
	local tearParams = updateChainsawParams(player, chainsaw, damageScale, displacement)
	if subtype == CHAINSAW.Subtype.SWING then
		if not spritesheet then
			if Mod.BloodTearVariants[tearParams.TearVariant] then
				spritesheet = "gfx/effects/weapon_chainsaw_blood.png"
			else
				spritesheet = "gfx/effects/weapon_chainsaw.png"
			end
		end
	else
		spritesheet = "gfx/effects/weapon_chainsaw_spin.png"
	end
	local newSpritesheet = Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_POST_GET_SKIN, subtype, player, subtype, spritesheet)
	if newSpritesheet then
		spritesheet = newSpritesheet
	end
	sprite:ReplaceSpritesheet(0, spritesheet, true)
	chainsaw.Rotation = angle
	sprite.Rotation = angle
	sprite:Play("Swing", true)
	return chainsaw
end

---@param player EntityPlayer
---@param fireDir Vector
---@param angle number
---@param displacement integer
---@param parent? Entity
---@return ChainsawWeapon
function CHAINSAW:FireChainsaw(player, fireDir, angle, damageScale, displacement, parent)
	parent = parent or player
	local chainsaw = CHAINSAW:SpawnChainsaw(player, angle, parent.Position, damageScale, displacement)
	local a1m = fireDir:GetAngleDegrees()
	local a2m = chainsaw.Rotation
	local angleDiff = min(a1m - a2m, 360 - a1m - a2m)
	local chainsawData = CHAINSAW:GetChainsawData(chainsaw)
	chainsawData.MaxSwings = CHAINSAW:GetMaxSwings(player)
	chainsawData.RotationOffset = angleDiff
	chainsaw.Parent = player
	return chainsawData
end

---@param player EntityPlayer
---@return ChainsawWeapon[]
function CHAINSAW:WeaponFire(player)
	local damageScale = 1
	local fireDir = Mod:GetAttackDirection(player, true, true)
	local displacement = CHAINSAW:GetTearDisplacement(player, true)
	local multiShotParams = player:GetMultiShotParams(WeaponType.WEAPON_KNIFE)
	local data = CHAINSAW:GetPlayerData(player)
	local maxFireDelay = CHAINSAW:GetMaxFireDelay(player)
	local weapons = {}
	data.Weapons = data.Weapons or {}
	local tears = multiShotParams:GetNumTears()
	for i = 0, tears - 1 do
		local multiShot = player:GetMultiShotPositionVelocity(i, WeaponType.WEAPON_KNIFE, fireDir, player.ShotSpeed * 10,
			multiShotParams)
		local angle = multiShot.Velocity:GetAngleDegrees()
		local playerChainsawData = CHAINSAW:FireChainsaw(player, fireDir, angle, damageScale, displacement)
		Mod.Insert(weapons, playerChainsawData)
		Mod.Insert(data.Weapons, playerChainsawData)
	end
	local extraSaws = runExtraSawsCallback(player, multiShotParams)
	for _, rotation in ipairs(extraSaws) do
		local angle = fireDir:Rotated(rotation):GetAngleDegrees()
		local playerChainsawData = CHAINSAW:FireChainsaw(player, fireDir, angle, damageScale, displacement)
		Mod.Insert(weapons, playerChainsawData)
		Mod.Insert(data.Weapons, playerChainsawData)
	end
	local weapon = player:GetWeapon(1)
	---@cast weapon Weapon
	weapon:SetFireDelay(maxFireDelay)
	player:SetHeadDirection(Mod:VectorToDirection(fireDir), 16, true)
	Isaac.RunCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, player, data, fireDir, weapons)
	return weapons
end

---@param chainsawWeapon ChainsawWeapon
---@param chainsaw EntityEffect
---@param isShooting boolean
---@param data PlayerChainsawData
local function shouldRetract(chainsawWeapon, chainsaw, isShooting, data)
	local sprite = chainsaw:GetSprite()
	local maxSwings = chainsawWeapon.MaxSwings
	local optionalRetract = not isShooting and data.MaxCharge == 0
		and (sprite:IsEventTriggered("Retract 1")
			or sprite:IsEventTriggered("Retract 2")
			or sprite:IsEventTriggered("Retract 3"))
	local forcedRetract = sprite:IsEventTriggered("Retract " .. maxSwings)
	return optionalRetract
		or forcedRetract
end

---@param player EntityPlayer
function CHAINSAW:PlayerUpdate(player)
	if RoomTransition.GetTransitionMode() ~= 0 then return end
	local isShooting = Mod:IsShooting(player)
	local data = CHAINSAW:GetPlayerData(player)
	local chainsaws = CHAINSAW:GetChainsaws(player)
	local canUseChainsaw = CHAINSAW:CanUseChainsaw(player)
	local weapon = player:GetWeapon(1)
	local onCooldown = weapon and weapon:GetFireDelay() > -1 or player.FireDelay > -1
	local playingAnim = not player:IsExtraAnimationFinished()
	local w = Isaac.GetPlayer():GetWeapon(1)

	if canUseChainsaw and not playingAnim then
		---@cast weapon Weapon
		local canFireChainsaw = Isaac.RunCallbackWithParam(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, weapon:GetWeaponType(),
			player, data, isShooting, onCooldown)
		if data.MaxCharge > 0 and not CHAINSAW:IsNeptunusActive(player) then
			local defaultBehaviour = canFireChainsaw == nil
			if defaultBehaviour then
				canFireChainsaw = not isShooting
			end
			if not canFireChainsaw and player:HasEntityFlags(EntityFlag.FLAG_INTERPOLATION_UPDATE) and data.Charge < data.MaxCharge then
				data.Charge = data.Charge + 1
			end
			if canFireChainsaw
				and (
					defaultBehaviour and data.Charge >= data.MaxCharge
					or not defaultBehaviour and data.Charge > 0
				)
			then
				CHAINSAW:WeaponFire(player)
				data.Charge = 0
			elseif canFireChainsaw then
				data.Charge = 0
			end
		elseif canFireChainsaw ~= false
			and isShooting
			and not onCooldown
		then
			CHAINSAW:WeaponFire(player)
		end
	end

	if isShooting and #chainsaws > 0 then
		player:SetHeadDirection(Mod:VectorToDirection(Mod:GetAttackDirection(player, true, true)), 2, true)
	end

	local fireDir = Mod:GetAttackDirection(player, true, true)
	for i = #chainsaws, 1, -1 do
		local chainsawWeapon = chainsaws[i]
		local chainsaw = chainsawWeapon.Pointer and chainsawWeapon.Pointer.Ref and
			chainsawWeapon.Pointer.Ref:ToEffect()
		if chainsaw and chainsaw.SubType == CHAINSAW.Subtype.SWING then
			local angle = fireDir:Rotated(chainsawWeapon.RotationOffset):GetAngleDegrees() - 90
			local sprite = chainsaw:GetSprite()
			chainsaw.Rotation = angle
			sprite.Rotation = angle
			chainsaw.PositionOffset = fireDir:Resized(10) + Vector(0, -10)
			if shouldRetract(chainsawWeapon, chainsaw, isShooting, data) then
				chainsaw:Remove()
			end
		end
		if not chainsaw or not chainsaw:Exists() then
			table.remove(data.Weapons, i)
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, CHAINSAW.PlayerUpdate, PlayerVariant.PLAYER)

--#endregion

--#region Stats

---@param player EntityPlayer
function CHAINSAW:UpdateDamage(player)
	if CHAINSAW:CanUseChainsaw(player) then
		player.Damage = player:GetTearPoisonDamage()
	end
end

Mod:AddPriorityCallback(ModCallbacks.MC_EVALUATE_CACHE, CallbackPriority.IMPORTANT, CHAINSAW.UpdateDamage,
	CacheFlag.CACHE_DAMAGE)

---@param player EntityPlayer
---@param item CollectibleType
local function updateChainsawStats(_, player, item)
	local effects = player:GetEffects()
	local hasStats = effects:HasCollectibleEffect(CHAINSAW.ID)
	local canUse = Mod.Item.CHAINSAW:CanUseChainsaw(player)
	if canUse and not hasStats then
		player:AddCollectibleEffect(CHAINSAW.ID, false, 0, false)
	elseif not canUse and hasStats then
		player:GetEffects():RemoveCollectibleEffect(CHAINSAW.ID, -1)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_COLLECTIBLE_ADDED, updateChainsawStats, CHAINSAW.ID)
Mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_COLLECTIBLE_REMOVED, updateChainsawStats, CHAINSAW.ID)

--#endregion

--#region Stackable Chainsaws

---@param player EntityPlayer
function CHAINSAW:MultiShot(player, params, weaponType)
	local numChainsaw = player:GetCollectibleNum(CHAINSAW.ID)
	if numChainsaw <= 1 then return end
	local weapon = player:GetWeapon(1)
	if weapon then
		local mult = numChainsaw - 1
		params:SetSpreadAngle(weaponType, params:GetSpreadAngle(weaponType) + 2.167 * mult)
		params:SetNumTears(params:GetNumTears() + mult)
		local expectedAmount = params:GetNumTears() / params:GetNumEyesActive()
		params:SetNumLanesPerEye(expectedAmount)
		return params
	end
end

Mod:AddCallback(ModCallbacks.MC_EVALUATE_MULTI_SHOT_PARAMS, CHAINSAW.MultiShot)

--#endregion

--#region Chargebar

local chargebar = Sprite("gfx/chargebar.anm2", true)

---@param player EntityPlayer
function CHAINSAW:RenderChargebar(player, offset)
	if Mod.Room():GetRenderMode() ~= RenderMode.RENDER_WATER_REFLECT
		and Options.ChargeBars
		and CHAINSAW:CanUseChainsaw(player)
		and not CHAINSAW:IsSoyMilkActive(player)
	then
		local renderPos = Mod:GetEntityRenderPos(player, offset)
		local data = CHAINSAW:GetPlayerData(player)
		if data.MaxCharge > 0 then
			HudHelper.RenderChargeBar(chargebar, data.Charge, data.MaxCharge, renderPos + Vector(12, -35))
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PLAYER_RENDER, CHAINSAW.RenderChargebar, PlayerVariant.PLAYER)

--#endregion

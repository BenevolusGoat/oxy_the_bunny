--#region Variables

local Mod = OxyTheBunny

local OPHANIM = {}

OxyTheBunny.Item.OPHANIM = OPHANIM

OPHANIM.ID = Isaac.GetItemIdByName("Ophanim")
OPHANIM.FAMILIAR = Isaac.GetEntityVariantByName("Ophanim")
OPHANIM.HELPER = Isaac.GetEntitySubTypeByName("Ophanim (Weapon Helper)")

local dirToAnim = {
	[Direction.LEFT] = "Side",
	[Direction.UP] = "Up",
	[Direction.RIGHT] = "Side",
	[Direction.DOWN] = "Down",
}

--#endregion

--#region Helpers

local function isOphanimHelper(familiar)
	return familiar.SubType == OPHANIM.HELPER
end

local function spawnHelper(familiar)
	local helper = Mod.Spawn.Familiar(FamiliarVariant.BLOOD_BABY, OPHANIM.HELPER, familiar.Position, nil, familiar)
	familiar.Child = helper
	helper.Parent = familiar
	return helper
end

--#endregion

--#region The actual familiar

function OPHANIM:FamiliarInit(familiar)
	familiar:AddToOrbit(1)
	local sprite = familiar:GetSprite()
	sprite:Play("FloatDown")
	spawnHelper(familiar)
end

Mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, OPHANIM.FamiliarInit, OPHANIM.FAMILIAR)

function OPHANIM:FamiliarUpdate(familiar, offset)
	local orbitPos = familiar:GetOrbitPosition(familiar.Player.Position)
	familiar.Velocity = orbitPos - familiar.Position
	local helper = familiar.Child and familiar.Child:ToFamiliar()
	if not helper then
		helper = spawnHelper(familiar)
	end

	local dir = helper.ShootDirection
	if dir == Direction.NO_DIRECTION then
		dir = Direction.DOWN
	end
	local dirAnim = dirToAnim[dir]
	local state = "Float"
	familiar.FlipX = dir == Direction.LEFT
	if helper.HeadFrameDelay >= 8 then
		state = "FloatShoot"
	end
	familiar:GetSprite():SetAnimation(state .. dirAnim, false)
end

Mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, OPHANIM.FamiliarUpdate, OPHANIM.FAMILIAR)

--#endregion

--#region The helper Blood Baby

function OPHANIM:HelperInit(familiar)
	if isOphanimHelper(familiar) then
		familiar.Visible = false
		familiar:SetInvincible(true)
		familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_NONE
		familiar.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
		familiar:AddEntityFlags(
			EntityFlag.FLAG_NO_TARGET
			| EntityFlag.FLAG_NO_DEATH_TRIGGER
			| EntityFlag.FLAG_NO_QUERY
		)
		familiar:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
	end
end

Mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, OPHANIM.HelperInit, FamiliarVariant.BLOOD_BABY)

Mod:AddCallback(ModCallbacks.MC_PRE_FAMILIAR_GRID_COLLISION, function(_, familiar, gridIndex, gridEntity)
	if isOphanimHelper(familiar) then
		return true
	end
end, FamiliarVariant.BLOOD_BABY)

function OPHANIM:HelperUpdate(familiar)
	if isOphanimHelper(familiar) then
		local parent = familiar.Parent
		if parent and parent:Exists() then
			familiar.Position = parent.Position
			familiar.Velocity = parent.Velocity
			familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_NONE
			familiar.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
		else
			familiar:Remove()
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, OPHANIM.HelperUpdate, FamiliarVariant.BLOOD_BABY)

function OPHANIM:OverrideTearDamage(player, params, weaponType, scale, tearDisplacement, source)
	if source
		and source.Type == EntityType.ENTITY_FAMILIAR
		and source.Variant == FamiliarVariant.BLOOD_BABY
		and source.SubType == OPHANIM.HELPER
	then
		local dmgMult = 0.25
		if player:GetEternalHearts() > 0 then
			dmgMult = 0.35
			params.TearFlags = Mod:AddBitFlags(params.TearFlags, TearFlags.TEAR_HOMING)
		end
		params.TearScale = params.TearScale * 0.8
		params.TearDamage = player.Damage * dmgMult
		return params
	end
end

Mod:AddCallback(ModCallbacks.MC_EVALUATE_TEAR_HIT_PARAMS, OPHANIM.OverrideTearDamage)

--#endregion

--#region Update with heart containers

function OPHANIM:OnHeartContainerChange(player)
	if player:HasCollectible(OPHANIM.ID) then
		local data = player:GetData()
		local hearts = player:GetMaxHearts()
		if not data.OphanimHeartContainers then
			data.OphanimHeartContainers = hearts
		end
		if data.OphanimHeartContainers ~= hearts then
			data.OphanimHeartContainers = hearts
			player:AddCacheFlags(CacheFlag.CACHE_FAMILIARS, true)
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, OPHANIM.OnHeartContainerChange)

--#endregion

--#region CheckFamiliar

function OPHANIM:FamiliarCache(player)
	local effects = player:GetEffects()
	local numFamiliar = math.max(0, player:GetCollectibleNum(OPHANIM.ID) - 1)
		+ effects:GetCollectibleEffectNum(OPHANIM.ID)
	local healthType = player:GetHealthType()
	local heartBonus = healthType == HealthType.RED
		and (player:GetMaxHearts() // 4)
		or 1
	if player:HasCollectible(OPHANIM.ID) then
		numFamiliar = numFamiliar + heartBonus
	end
	local rng = RNG(Mod:Random())
	player:CheckFamiliar(OPHANIM.FAMILIAR, numFamiliar, rng, Mod.ItemConfig:GetCollectible(OPHANIM.ID))
end

Mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, OPHANIM.FamiliarCache, CacheFlag.CACHE_FAMILIARS)

--#endregion
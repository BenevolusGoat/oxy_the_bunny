local Mod = OxyTheBunny

local OXY_B = {}

OxyTheBunny.Character.OXY_B = OXY_B

OXY_B.SPECTER = Isaac.GetEntityVariantByName("Specter")

OXY_B.INNATE_GROUP = "OxyBChainsaw"

Mod.Include("scripts.oxy.characters.oxy_b.manifest")

OXY_B.QUALITY_DOWN_CHANCE = {
	[0] = 0.3,
	[1] = 0.35,
	[2] = 0.4,
	[3] = 0.45,
	[4] = 0.3,
}

OXY_B.FEAR_COLOR = Color(0.5, 0.1, 0.5, 1.0, 0.0, 0.0, 0.0)

local NUM_ATTEMPTS = 50

---@param player EntityPlayer
function OXY_B:IsOxyB(player)
	return player:GetPlayerType() == Mod.PlayerType.OXY_B
end

---@param player EntityPlayer
function OXY_B:OxyBHasBirthright(player)
	return OXY_B:IsOxyB(player) and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)
end

---@param player EntityPlayer
---@param tearParams TearParams
function OXY_B:FearEffect(player, tearParams)
	if not Mod.Item.CHAINSAW:CanUseChainsaw(player) then
		local luck = Mod:GetTearModifierLuck(player)
		local chance = 1 / math.max(1, 10 - (luck / 3 ) )
		local data = Mod:GetData(player)
		if not data.TearRNG then
			data.TearRNG = RNG(player.InitSeed)
		end
		local roll = data.TearRNG:RandomFloat()
		if roll < chance then
			tearParams.TearFlags = Mod:AddBitFlags(tearParams.TearFlags, TearFlags.TEAR_FEAR)
			tearParams.TearColor = OXY_B.FEAR_COLOR
			return tearParams
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_EVALUATE_TEAR_HIT_PARAMS, OXY_B.FearEffect, Mod.PlayerType.OXY_B)

---@param player EntityPlayer
function OXY_B:Specter(player)
	if OXY_B:IsOxyB(player) and player:GetInnateCollectibleCount(Mod.Item.CHAINSAW.ID, OXY_B.INNATE_GROUP) > 0 then
		return "gfx/effects/weapon_specter.png"
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_GET_SKIN, CallbackPriority.IMPORTANT, OXY_B.Specter)

function OXY_B:WorseItems()
	if Mod.Room():IsFirstVisit() and PlayerManager.AnyoneIsPlayerType(Mod.PlayerType.OXY_B) then
		local attempts = 0
		local pool = Mod.Game:GetItemPool()
		Mod.Foreach.Pickup(function (pickup, index)
			if pickup:CanReroll()
				and pickup.SubType ~= CollectibleType.COLLECTIBLE_NULL
			then
				local rng = RNG(pickup.InitSeed)
				local item = pickup.SubType
				local itemConfig = Mod.ItemConfig:GetCollectible(item)
				local targetQuality = Mod:Clamp(itemConfig.Quality, 0, 4)
				local chance = OXY_B.QUALITY_DOWN_CHANCE[targetQuality]
				local poolType = Mod.Room():GetItemPool(rng:Next())
				if poolType == -1 then
					poolType = ItemPoolType.POOL_TREASURE
				end
				if rng:RandomFloat() < chance then
					Mod:DebugLog("You got a worse quality item, bozo! Down from " .. targetQuality .. " to " .. targetQuality - 1)
					Mod:DebugLog("Original item was", itemConfig.Name)
					targetQuality = targetQuality - 1
				end
				while attempts < NUM_ATTEMPTS and Mod.ItemConfig:GetCollectible(item).Quality ~= targetQuality do
					item = pool:GetCollectible(poolType, false, rng:Next(), CollectibleType.COLLECTIBLE_BREAKFAST)
					attempts = attempts + 1
				end
				pool:RemoveCollectible(item)
				pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, item, true)
			end
		end, PickupVariant.PICKUP_COLLECTIBLE)
	end
end

Mod:AddPriorityCallback(ModCallbacks.MC_POST_NEW_ROOM, CallbackPriority.LATE, OXY_B.WorseItems)

---@param player EntityPlayer
function OXY_B:SpawnSpecter(player)
	local specter = Mod.Spawn.Effect(OXY_B.SPECTER, 0, player.Position, nil, player)
	specter.Parent = player
	specter:AddEntityFlags(EntityFlag.FLAG_PERSISTENT | EntityFlag.FLAG_DONT_OVERWRITE)
	specter.PositionOffset = Vector(0, -50)
	return specter
end

local tailSpr = Sprite("gfx/effect_specter.anm2", true)
tailSpr:Play("Tail")
tailSpr:GetLayer(1):SetWrapTMode(0)
local tailBeam = Beam(tailSpr, "tail", false, false)
tailBeam:GetSprite():GetLayer(1):SetWrapTMode(0)

function OXY_B:SpecterEffect(specter)
	local player = specter.Parent
	if not player then specter:Remove() return end
	local specterPtr = Mod:GetData(player).Specter
	if not (
		specterPtr
		and specterPtr.Ref
		and GetPtrHash(specterPtr.Ref) == GetPtrHash(specter)
	)
	then
		specter:Remove()
		return
	end
	local bounce = math.sin((specter.FrameCount % 60) * 0.1)
	specter.PositionOffset = Vector(0, -50 + bounce * 5)

	if specter.Position:DistanceSquared(player.Position) >= 50 ^ 2 then
		local dir = (player.Position - specter.Position):Normalized()
		specter.Velocity = specter.Velocity:Lerp(dir:Resized(10), 0.1)
	else
		specter.Velocity = specter.Velocity:Lerp(Vector.Zero, 0.1)
	end

	local sprite = specter:GetSprite()
	if specter.FrameCount % 10 == 0
		and specter:GetDropRNG():RandomFloat() < 0.1
	then
		sprite:Play("Blink")
	end

	if sprite:IsFinished("Blink") then
		sprite:Play("Idle")
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, OXY_B.SpecterEffect, OXY_B.SPECTER)

function OXY_B:RenderTail(specter)
	local player = specter.Parent
	if not player or specter.FrameCount == 0 or not specter.Visible then return end
	local origin = Isaac.WorldToScreen(player.Position + Vector(0, -10))
	local target = Isaac.WorldToScreen(specter.Position + specter.PositionOffset)
	local dist = target:Distance(origin)
	tailBeam:Add(origin, 0)
	tailBeam:Add(target, dist)
	tailBeam:Render()
end

Mod:AddPriorityCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, CallbackPriority.LATE, OXY_B.RenderTail, OXY_B.SPECTER)

local TEN_SECONDS = 30 * 10

function OXY_B:PeffectUpdate(player)
	---@type EntityPtr
	local ptr = Mod:GetData(player).Specter
	local specter = ptr and ptr.Ref and ptr.Ref:Exists() and ptr.Ref:ToEffect()
	if not specter then
		specter = OXY_B:SpawnSpecter(player)
		Mod:GetData(player).Specter = EntityPtr(specter)
		player:ClearInnateItemGroup(OXY_B.INNATE_GROUP)
	end
	local frameCount = Mod.Game:GetFrameCount()
	if frameCount > 0 and frameCount % TEN_SECONDS == 0 then
		local hasChainsaw = player:GetInnateCollectibleCount(Mod.Item.CHAINSAW.ID, OXY_B.INNATE_GROUP) > 0
		if not hasChainsaw then
			specter.Visible = false
			player:AddInnateCollectible(Mod.Item.CHAINSAW.ID, 1, OXY_B.INNATE_GROUP)
		else
			specter.Visible = true
			specter:SetColor(Mod.Item.MANIFEST.COLOR_WHITE, 15, 1, true, false)
			player:ClearInnateItemGroup(OXY_B.INNATE_GROUP)
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, OXY_B.PeffectUpdate, Mod.PlayerType.OXY_B)

Mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, function(_)
	Mod.Foreach.Effect(function (effect, index)
		local parent = effect.Parent
		if parent then
			effect.Position = parent.Position
		end
	end, OXY_B.SPECTER)
end)
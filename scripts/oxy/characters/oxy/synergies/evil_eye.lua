local min = math.min
local Mod = OxyTheBunny

local function evilEyeChance(player)
	local rng = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_EVIL_EYE)
	return rng:RandomFloat() <= min(1 / (30 - min(30, player.Luck)), 0.1)
end

local function fireEvilEye(_, chainsaw, tearFlags, pos)
	local player = chainsaw.SpawnerEntity and chainsaw.SpawnerEntity:ToPlayer()
	if player and player:HasCollectible(CollectibleType.COLLECTIBLE_EVIL_EYE) and evilEyeChance(player) then
		local velDir = Mod:GetAttackDirection(player, true, true):Resized(3)
		local evilEye = Mod.Spawn.Effect(EffectVariant.EVIL_EYE, 0, player.Position, velDir, player)
		evilEye.Parent = player
	end
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_ON_ARC_PEAK, fireEvilEye)
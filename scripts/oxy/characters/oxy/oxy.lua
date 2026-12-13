local Mod = OxyTheBunny

local OXY = {}

OxyTheBunny.Character.OXY = OXY

OXY.CHARM_COLOR = Color(1, 0, 1, 1, 0.196078)

Mod.Include("scripts.oxy.characters.oxy.holster")
Mod.Include("scripts.oxy.characters.oxy.chainsaw")
Mod.Include("scripts.oxy.characters.oxy.synergy_loader")

---@param player EntityPlayer
function OXY:IsOxy(player)
	return player:GetPlayerType() == Mod.PlayerType.OXY
end

---@param player EntityPlayer
function OXY:OxyHasBirthright(player)
	return OXY:IsOxy(player) and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)
end

function OXY:OnInit(player)
	if OXY:IsOxy(player) and Mod.PersistGameData:Unlocked(OXY.ACHIEVEMENT_KEY) then
		player:AddKeys(1)
	end
end

Mod:AddCallback(ModCallbacks.MC_PLAYER_INIT_POST_LEVEL_INIT_STATS, OXY.OnInit, Mod.PlayerType.OXY)

---@param player EntityPlayer
---@param tearParams TearParams
function OXY:CharmChance(player, tearParams)
	if not Mod.Item.CHAINSAW:CanUseChainsaw(player) then
		local luck = Mod:GetTearModifierLuck(player)
		local chance = 1 / math.max(1, 10 - (luck / 3 ) )
		local data = Mod:GetData(player)
		if not data.TearRNG then
			data.TearRNG = RNG(player.InitSeed)
		end
		local roll = data.TearRNG:RandomFloat()
		if roll < chance then
			tearParams.TearFlags = Mod:AddBitFlags(tearParams.TearFlags, TearFlags.TEAR_CHARM)
			tearParams.TearColor = OXY.CHARM_COLOR
			return tearParams
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_EVALUATE_TEAR_HIT_PARAMS, OXY.CharmChance, Mod.PlayerType.OXY)

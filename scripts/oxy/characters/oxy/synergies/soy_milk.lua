local Mod = OxyTheBunny
local CHAINSAW = Mod.Item.CHAINSAW

local function canFireSoyMilk(_, player, data, isShooting, onCooldown)
	if CHAINSAW:IsSoyMilkActive(player) and isShooting and data.MaxCharge > 0 then
		return data.Charge >= data.MaxCharge
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, CallbackPriority.EARLY, canFireSoyMilk)

local function smolChainsaw(_, chainsaw)
	local player = Mod:TryGetPlayer(chainsaw.SpawnerEntity)
	if player and CHAINSAW:IsSoyMilkActive(player) then
		chainsaw.SpriteScale = chainsaw.SpriteScale / 2
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, smolChainsaw, CHAINSAW.EFFECT)

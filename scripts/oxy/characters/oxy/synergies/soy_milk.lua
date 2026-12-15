local Mod = OxyTheBunny
local CHAINSAW = Mod.Item.CHAINSAW

local function canFireSoyMilk(_, player, data, isShooting, onCooldown)
	if CHAINSAW:IsSoyMilkActive(player) and isShooting then
		return data.Charge >= data.MaxCharge
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, CallbackPriority.EARLY, canFireSoyMilk)

local function soyMilkOnFire(_, player, data, fireDir, chainsaws)
	if CHAINSAW:IsSoyMilkActive(player) then
		for _, chainsawData in ipairs(chainsaws) do
			local chainsaw = chainsawData.Pointer.Ref
			---@cast chainsaw Entity
			chainsaw.SpriteScale = chainsaw.SpriteScale / 2
		end
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, soyMilkOnFire)

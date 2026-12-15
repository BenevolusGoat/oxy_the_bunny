local Mod = OxyTheBunny

local function canFireKidneyStone(_, player, data, isShooting, onCooldown)
	if data.MaxCharge == 0 then return end
	local kidneyDuration = player:GetPeeBurstCooldown()
	local kidneyPercentage = kidneyDuration / player:GetMaxPeeBurstCooldown()
	local kidneyMode = kidneyDuration > 0

	if kidneyMode then
		return data.Charge >= (data.MaxCharge * kidneyPercentage)
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, CallbackPriority.EARLY, canFireKidneyStone)
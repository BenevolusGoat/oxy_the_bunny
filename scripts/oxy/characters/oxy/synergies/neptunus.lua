local max = math.max
local Mod = OxyTheBunny
local CHAINSAW = Mod.Item.CHAINSAW

local function neptunusCanFire(_, player, data, isShooting)
	if CHAINSAW:IsNeptunusActive(player) then
		if not isShooting and data.Charge < data.MaxCharge then
			data.Charge = data.Charge + 1
		elseif isShooting and data.Charge > 0 then
			local chargePercent = max(0.5, (data.Charge / data.MaxCharge) * 5)
			data.Charge = max(0, data.Charge - chargePercent)
		end
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_CAN_FIRE, CallbackPriority.IMPORTANT, neptunusCanFire)

local function neptunusPostFire(_, player, data)
	if CHAINSAW:IsNeptunusActive(player) then
		local weapon = player:GetWeapon(1) ---@cast weapon Weapon
		local chargePercent = data.Charge / data.MaxCharge
		local maxFireDelay = Mod.Item.CHAINSAW:GetMaxFireDelay(player)
		weapon:SetFireDelay(maxFireDelay - (maxFireDelay * chargePercent))
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, neptunusPostFire)
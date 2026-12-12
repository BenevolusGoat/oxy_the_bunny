local Mod = OxyTheBunny

local VENDING_MACHINE = {}

OxyTheBunny.Slot.VENDING_MACHINE = VENDING_MACHINE

VENDING_MACHINE.ID = Isaac.GetEntityVariantByName("Vending Machine")

VENDING_MACHINE.PrizeType = {
	SPEED = 0,
	TEARS = 1,
	DAMAGE = 2,
	RANGE = 3,
	SHOT_SPEED = 4,
	LUCK = 5,
	NUM_PRIZES = 6
}

VENDING_MACHINE.ConsumableIDs = {
	YUMMERS_1 = Isaac.GetCardIdByName("Yummers 1"),
	YUMMERS_2 = Isaac.GetCardIdByName("Yummers 2"),
	YUMMERS_3 = Isaac.GetCardIdByName("Yummers 3"),
	YUMMERS_4 = Isaac.GetCardIdByName("Yummers 4"),
	YUMMERS_5 = Isaac.GetCardIdByName("Yummers 5"),
	YUMMERS_6 = Isaac.GetCardIdByName("Yummers 6")
}

local vendingMachineColors = {
	"black",
	"blue",
	"red",
}

VENDING_MACHINE.PrizeToConsumable = {
	[VENDING_MACHINE.PrizeType.SPEED]		 = VENDING_MACHINE.ConsumableIDs.YUMMERS_1,
	[VENDING_MACHINE.PrizeType.TEARS]		 = VENDING_MACHINE.ConsumableIDs.YUMMERS_2,
	[VENDING_MACHINE.PrizeType.DAMAGE]		 = VENDING_MACHINE.ConsumableIDs.YUMMERS_3,
	[VENDING_MACHINE.PrizeType.RANGE]		 = VENDING_MACHINE.ConsumableIDs.YUMMERS_4,
	[VENDING_MACHINE.PrizeType.SHOT_SPEED]	 = VENDING_MACHINE.ConsumableIDs.YUMMERS_5,
	[VENDING_MACHINE.PrizeType.LUCK]		 = VENDING_MACHINE.ConsumableIDs.YUMMERS_6,
}

VENDING_MACHINE.ConsumableToNull = {
	[VENDING_MACHINE.ConsumableIDs.YUMMERS_1] = Isaac.GetNullItemIdByName("yummers 1"),
	[VENDING_MACHINE.ConsumableIDs.YUMMERS_2] = Isaac.GetNullItemIdByName("yummers 2"),
	[VENDING_MACHINE.ConsumableIDs.YUMMERS_3] = Isaac.GetNullItemIdByName("yummers 3"),
	[VENDING_MACHINE.ConsumableIDs.YUMMERS_4] = Isaac.GetNullItemIdByName("yummers 4"),
	[VENDING_MACHINE.ConsumableIDs.YUMMERS_5] = Isaac.GetNullItemIdByName("yummers 5"),
	[VENDING_MACHINE.ConsumableIDs.YUMMERS_6] = Isaac.GetNullItemIdByName("yummers 6"),
}

function VENDING_MACHINE:OnCollision(slot, collider)
	local player = collider:ToPlayer()
	if player and player:GetNumCoins() >= 5 and slot:GetState() == SlotState.IDLE then
		player:AddCoins(-5)
		slot:SetState(SlotState.CHOICE)
		slot:GetSprite():Play("Initiate")
		Mod.SFXMan:Play(SoundEffect.SOUND_COIN_SLOT)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_SLOT_COLLISION, VENDING_MACHINE.OnCollision, VENDING_MACHINE.ID)

---@param slot EntitySlot
function VENDING_MACHINE:SpawnPrize(slot)
	local rng = slot:GetDropRNG()
	local prizeType = rng:RandomInt(VENDING_MACHINE.PrizeType.NUM_PRIZES) + 1
	slot:SetPrizeType(prizeType)
	local card = VENDING_MACHINE.PrizeToConsumable[prizeType]
	local vel = EntityPickup.GetRandomPickupVelocity(slot.Position, rng, 1)
	Mod.Spawn.Pickup(PickupVariant.PICKUP_TAROTCARD, card, slot.Position, vel, slot, rng:Next())
end

function VENDING_MACHINE:OnSlotInit(slot)
	local rng = RNG(slot.InitSeed)
	local color = vendingMachineColors[rng:RandomInt(#vendingMachineColors) + 1]
	slot:GetSprite():ReplaceSpritesheet(0, "gfx/items/slots/slot_vendingmachine_" .. color .. ".png", true)
end

Mod:AddCallback(ModCallbacks.MC_POST_SLOT_INIT, VENDING_MACHINE.OnSlotInit, VENDING_MACHINE.ID)

function VENDING_MACHINE:OnSlotUpdate(slot)
	local sprite = slot:GetSprite()
	local state = slot:GetState()
	if slot.FrameCount == 1 then
		slot:SetSize(28, Vector(1, 0.5), 24)
	end
	if state == SlotState.DESTROYED then
		local anim = sprite:GetAnimation()
		if anim ~= "Death" and anim ~= "Broken" then
			sprite:Play("Broken")
		end
		if sprite:IsEventTriggered("Explosion") then
			Mod.Spawn.Effect(EffectVariant.BOMB_EXPLOSION, 0, slot.Position, nil, slot)
			Mod.SFXMan:Play(SoundEffect.SOUND_BOSS1_EXPLOSIONS)
		end
		if sprite:IsFinished("Death") then
			sprite:Play("Broken")
		end
	elseif state == SlotState.CHOICE then
		if sprite:IsFinished("Initiate") then
			sprite:Play("Wiggle")
			slot:SetTimeout( 30)
		elseif sprite:IsPlaying("Wiggle") and slot:GetTimeout() == 0 then
			sprite:Play("WiggleEnd")
		elseif sprite:IsFinished("WiggleEnd") then
			local rng = slot:GetDropRNG()
			if rng:RandomFloat() < 0.1 then
				sprite:Play("Death")
				slot:SetState(SlotState.DESTROYED)
			else
				sprite:Play("Prize")
				Mod.SFXMan:Play(SoundEffect.SOUND_SLOTSPAWN)
			end
		elseif sprite:IsFinished("Prize") then
			slot:SetState(SlotState.IDLE)
		end
		if sprite:IsEventTriggered("Prize") then
			VENDING_MACHINE:SpawnPrize(slot)
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_SLOT_UPDATE, VENDING_MACHINE.OnSlotUpdate, VENDING_MACHINE.ID)

function VENDING_MACHINE:ExplosionDrops(slot)
	local rng = slot:GetDropRNG()
	local vel = EntityPickup.GetRandomPickupVelocity(slot.Position, rng, 0)
	Mod.Spawn.Pickup(PickupVariant.PICKUP_COIN, 0, slot.Position, vel, slot, rng:Next())
	return false
end

Mod:AddCallback(ModCallbacks.MC_PRE_SLOT_CREATE_EXPLOSION_DROPS, VENDING_MACHINE.ExplosionDrops, VENDING_MACHINE.ID)

function VENDING_MACHINE:OnConsumableUse(card, player)
	player:AddNullItemEffect(VENDING_MACHINE.ConsumableToNull[card])
end

for _, card in pairs(VENDING_MACHINE.ConsumableIDs) do
	Mod:AddCallback(ModCallbacks.MC_USE_CARD, VENDING_MACHINE.OnConsumableUse, card)
end
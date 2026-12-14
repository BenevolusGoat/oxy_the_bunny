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

OxyTheBunny.Card.ENERGY_DRINK = {ID = Isaac.GetCardIdByName("Energy Drink")}
OxyTheBunny.Card.WATER_BOTTLE = {ID = Isaac.GetCardIdByName("Water Bottle")}
OxyTheBunny.Card.SNACK_BAG = {ID = Isaac.GetCardIdByName("Snack Bag")}
OxyTheBunny.Card.MILKSHAKE = {ID = Isaac.GetCardIdByName("Milkshake")}
OxyTheBunny.Card.LEMONADE = {ID = Isaac.GetCardIdByName("Lemonade")}
OxyTheBunny.Card.CHOCOLATE = {ID = Isaac.GetCardIdByName("Chocolate")}

VENDING_MACHINE.ConsumableIDs = {
	Mod.Card.ENERGY_DRINK,
	Mod.Card.WATER_BOTTLE,
	Mod.Card.SNACK_BAG,
	Mod.Card.MILKSHAKE,
	Mod.Card.LEMONADE,
	Mod.Card.CHOCOLATE
}

VENDING_MACHINE.DESTROY_CHANCE = 0.1

local vendingMachineColors = {
	"black",
	"blue",
	"red",
}

VENDING_MACHINE.PrizeToConsumable = {
	[VENDING_MACHINE.PrizeType.SPEED]		 = Mod.Card.ENERGY_DRINK.ID,
	[VENDING_MACHINE.PrizeType.TEARS]		 = Mod.Card.WATER_BOTTLE.ID,
	[VENDING_MACHINE.PrizeType.DAMAGE]		 = Mod.Card.SNACK_BAG.ID,
	[VENDING_MACHINE.PrizeType.RANGE]		 = Mod.Card.MILKSHAKE.ID,
	[VENDING_MACHINE.PrizeType.SHOT_SPEED]	 = Mod.Card.LEMONADE.ID,
	[VENDING_MACHINE.PrizeType.LUCK]		 = Mod.Card.CHOCOLATE.ID,
}

VENDING_MACHINE.ConsumableToNull = {
	[Mod.Card.ENERGY_DRINK.ID] = Isaac.GetNullItemIdByName("vending machine speed"),
	[Mod.Card.WATER_BOTTLE.ID] = Isaac.GetNullItemIdByName("vending machine tears"),
	[Mod.Card.SNACK_BAG.ID] = Isaac.GetNullItemIdByName("vending machine damage"),
	[Mod.Card.MILKSHAKE.ID] = Isaac.GetNullItemIdByName("vending machine range"),
	[Mod.Card.LEMONADE.ID] = Isaac.GetNullItemIdByName("vending machine shotspeed"),
	[Mod.Card.CHOCOLATE.ID] = Isaac.GetNullItemIdByName("vending machine luck"),
}

VENDING_MACHINE.SFX_FOOD = Isaac.GetSoundIdByName("Oxy Consume Food")

function VENDING_MACHINE:OnCollision(slot, collider)
	local player = collider:ToPlayer()
	if player and player:GetNumCoins() >= 5 and slot:GetState() == SlotState.IDLE then
		player:AddCoins(-5)
		slot:SetState(SlotState.CHOICE)
		slot:GetSprite():Play("Initiate")
		Mod.SFXMan:Play(SoundEffect.SOUND_COIN_SLOT)
		slot:SetTimeout( 30)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_SLOT_COLLISION, VENDING_MACHINE.OnCollision, VENDING_MACHINE.ID)

---@param slot EntitySlot
---@param velocityType? integer
function VENDING_MACHINE:SpawnPrize(slot, velocityType)
	local rng = slot:GetDropRNG()
	local prizeType = rng:RandomInt(VENDING_MACHINE.PrizeType.NUM_PRIZES)
	slot:SetPrizeType(prizeType)
	local card = VENDING_MACHINE.PrizeToConsumable[prizeType]
	velocityType = velocityType or 1
	local vel = EntityPickup.GetRandomPickupVelocity(slot.Position, rng, velocityType)
	Mod.Spawn.Pickup(PickupVariant.PICKUP_TAROTCARD, card, slot.Position, vel, slot, rng:Next())
end

function VENDING_MACHINE:OnSlotInit(slot)
	local rng = RNG(slot.InitSeed)
	local color = vendingMachineColors[rng:RandomInt(#vendingMachineColors) + 1]
	slot:GetSprite():ReplaceSpritesheet(0, "gfx/items/slots/slot_vendingmachine_" .. color .. ".png", true)
	slot.PositionOffset = Vector(0, -8) --Dunno why slots have this but they do
end

Mod:AddCallback(ModCallbacks.MC_POST_SLOT_INIT, VENDING_MACHINE.OnSlotInit, VENDING_MACHINE.ID)

function VENDING_MACHINE:OnSlotUpdate(slot)
	local sprite = slot:GetSprite()
	local state = slot:GetState()
	if slot.FrameCount == 1 then
		slot:SetSize(16, Vector(1.5, 0.5), 24)
	end
	if state == SlotState.CHOICE then
		if sprite:IsFinished("Initiate") then
			sprite:Play("Wiggle")
		elseif sprite:IsPlaying("Wiggle") and slot:GetTimeout() == 0 then
			sprite:Play("WiggleEnd")
		elseif sprite:IsFinished("WiggleEnd") then
			local rng = slot:GetDropRNG()
			if rng:RandomFloat() < VENDING_MACHINE.DESTROY_CHANCE then
				sprite:Play("Death")
				slot:SetState(SlotState.DESTROYED)
				state = slot:GetState()
			else
				sprite:Play("Prize")
				Mod.SFXMan:Play(SoundEffect.SOUND_SLOTSPAWN)
			end
		elseif sprite:IsFinished("Prize") then
			slot:SetState(SlotState.IDLE)
		elseif sprite:IsEventTriggered("Prize") then
			VENDING_MACHINE:SpawnPrize(slot)
		end
	end
	if state == SlotState.DESTROYED then
		local anim = sprite:GetAnimation()
		if anim ~= "Death" and anim ~= "Broken" then
			sprite:Play("Broken")
		end
		if sprite:IsEventTriggered("Explosion") then
			Mod.Spawn.Effect(EffectVariant.BOMB_EXPLOSION, 0, slot.Position + Vector(0, 5), nil, slot)
			slot:CreateDropsFromExplosion()
			Mod.SFXMan:Play(SoundEffect.SOUND_BOSS1_EXPLOSIONS)
		end
		if sprite:IsFinished("Death") then
			sprite:Play("Broken")
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_SLOT_UPDATE, VENDING_MACHINE.OnSlotUpdate, VENDING_MACHINE.ID)

function VENDING_MACHINE:ExplosionDrops(slot)
	local rng = slot:GetDropRNG()
	for i = 1, rng:RandomInt(5) + 1 do
		local vel = EntityPickup.GetRandomPickupVelocity(slot.Position, rng, 0)
		Mod.Spawn.Pickup(PickupVariant.PICKUP_COIN, CoinSubType.COIN_PENNY, slot.Position, vel, slot, rng:Next())
	end
	VENDING_MACHINE:SpawnPrize(slot, 0)
	return false
end

Mod:AddCallback(ModCallbacks.MC_PRE_SLOT_CREATE_EXPLOSION_DROPS, VENDING_MACHINE.ExplosionDrops, VENDING_MACHINE.ID)

function VENDING_MACHINE:OnNewFloor(player)
	local effects = player:GetEffects()
	for _, null in pairs(VENDING_MACHINE.ConsumableToNull) do
		effects:RemoveNullEffect(null, -1)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PLAYER_NEW_LEVEL, VENDING_MACHINE.OnNewFloor)

function VENDING_MACHINE:OnConsumableUse(card, player)
	player:AddNullItemEffect(VENDING_MACHINE.ConsumableToNull[card])
	if card == Mod.Card.CHOCOLATE.ID or card == Mod.Card.SNACK_BAG.ID then
		Mod.SFXMan:Play(VENDING_MACHINE.SFX_FOOD, 1, 2, false, 1)
	else
		Mod.SFXMan:Play(SoundEffect.SOUND_VAMP_GULP, 1, 2, false, 0.9)
	end
end

for _, card in pairs(VENDING_MACHINE.ConsumableIDs) do
	Mod:AddCallback(ModCallbacks.MC_USE_CARD, VENDING_MACHINE.OnConsumableUse, card)
end
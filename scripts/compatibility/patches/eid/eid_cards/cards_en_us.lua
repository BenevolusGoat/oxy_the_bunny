local Mod = OxyTheBunny
local Card = Mod.Card

return function(modifiers)
	return {
		[Card.SOUL_OF_OXY.ID] = {
			Name = "Soul of Oxy",
			Description = {
				"{{Collectible" .. Mod.Item.CHAINSAW.ID .. "}} Gives the effect of Chainsaw for 30 seconds or until taking damage"
			}
		},
		[Card.STEEL_CARD.ID] = {
			Name = "Steel Card",
			Description = {
				"↑ 1.5x {{Damage}} Damage and {{Tears}} Tears"
			}
		},
		[Card.CASSETTE_TAPE.ID] = {
			Name = "Cassette Tape",
			Description = {
				"{{Collectible" .. CollectibleType.COLLECTIBLE_GLOWING_HOUR_GLASS .. "}} Brings Isaac back to the previous room and reverses all actions done in the room the item was used in."
			}
		},
		[Card.ENERGY_DRINK.ID] = {
			Name = "Energy Drink",
			Description = {
				"{{Timer}} Receive for the floor:",
				"#↑ +0.15 {{Speed}} Speed"
			}
		},
		[Card.WATER_BOTTLE.ID] = {
			Name = "Water Bottle",
			Description = {
				"{{Timer}} Receive for the floor:",
				"#↑ +0.5 {{Tears}} Tears"
			}
		},
		[Card.SNACK_BAG.ID] = {
			Name = "Snack Bag",
			Description = {
				"{{Timer}} Receive for the floor:",
				"#↑ +0.66 {{Damage}} Damage"
			}
		},
		[Card.MILKSHAKE.ID] = {
			Name = "Milkshake",
			Description = {
				"{{Timer}} Receive for the floor:",
				"#↑ +1 {{Range}} Range"
			}
		},
		[Card.LEMONADE.ID] = {
			Name = "Lemonade",
			Description = {
				"{{Timer}} Receive for the floor:",
				"#↑ +0.3 {{Shotspeed}} Shot speed"
			}
		},
		[Card.CHOCOLATE.ID] = {
			Name = "Chocolate",
			Description = {
				"{{Timer}} Receive for the floor:",
				"#↑ +1 {{Luck}} Luck"
			}
		},
		[Card.PINK_STRING.ID] = {
			Name = "Pink String",
			Description = {
				"Consumes the nearest item pedestal",
				"#Transforms into {{Card" .. Card.PINK_STRING.ID2 .. "}} Infused Pink String",
				"#{{Card" .. Card.PINK_STRING.ID2 .. "}} Spawns an item pedestal from the current room's item pool"
			}
		},
		[Card.PINK_STRING.ID2] = {
			Name = "Infused Pink String",
			Description = {
				"Spawns an item pedestal from the current room's item pool"
			}
		},
	}
end

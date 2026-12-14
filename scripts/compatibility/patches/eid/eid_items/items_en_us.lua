local Mod = OxyTheBunny
local OXY_EID = Mod.EID_Support
local Item = Mod.Item

return function(modifiers)
	return {
		[Item.BODYSUIT.ID] = {
			Name = "Bodysuit",
			Description = {
				"↑ {{Speed}} +0.1 Speed",
				"#{{Speed}} Isaac's speed cannot go below 1.2"
			}
		},
		[Item.BUNNY_EARS.ID] = {
			Name = "Bunny Ears",
			Description = {
				"{{Timer}} When taking damage, recieve for the room:",
				"#{{ArrowUp}} {{Tears}} +1 Tears up",
				"#{{Slow}} Slow all enemies in the room"
			}
		},
		[Item.CHAINSAW.ID] = {
			Name = "Chainsaw",
			Description = {
				"{{ArrowDown}} x0.85 Damage multiplier",
				"#Isaac's tears are replaced by a large saw that swings in bursts",
				"#{{Damage}} The saw deals 2x Isaac's damage when hitting enemies at the peak of the arc",
			}
		},
		[Item.COUNTERPART.ID] = {
			Name = "The Counterpart",
			Description = {
				"When dealing damage, spawns homing plus-shaped tears from off screen that fly in towards enemies",
				"#{{Damage}} These tears deal 50% of Isaac's damage"
			}
		},
		[Item.HOLSTER.ID] = {
			Name = "Holster",
			Description = {
				"{{Collectible" .. Item.CHAINSAW.ID .. "}} Toggles usage of Chainsaw, allowing Oxy to swap between regular and Chainsaw attacks",
				"#{{!!!}} Taking damage disables Chainsaw and changes Holster to require 3 charges before it can be used again",
				"#Must be charged by clearing rooms"
			}
		},
		[Item.NARCOLEPSY.ID] = {
			Name = "Narcolepsy",
			Description = {
				"{{CurseDarkness}} Permanent Curse of Darkness",
				"#{{IsaacsRoom}} An unlocked clean bedroom will generate on every floor",
				"#Sleeping in a bedroom clears Curse of Darkness and grants +1 {{Damage}} Damage for the rest of the floor",
				"#{{Warning}} Bedrooms will not spawn in ???, The Void or Home"
			}
		},
		[Item.LITTLE_OXY.ID] = {
			Name = "Little Oxy",
			Description = {
				"{{Charm}} Shoots charm tears",
				"#Deals 3.5 damage per tear"
			}
		},
		[Item.MANIFEST.ID] = {
			Name = "Manifest",
			Description = {
				OXY_EID.GetFallbackDescription,
				function (descObj)
					return modifiers[Item.MANIFEST.ID]._modifier(descObj, "#{{Player" .. Mod.PlayerType.OXY_B .. "}} Items spawned by Manifest are likely to be of higher quality")
				end
			},
			FallbackDescription = {
				"Consumes and stores the nearest item pedestal",
				"#Can store up to 5 items",
				"#Using Manifest again away from other items will spawn items from the current room's item pool, equal to how many items were stored",
				"#Isaac can only choose one pedestal",
			}
		},
		[Item.MUTUS_LIBER.ID] = {
			Name = "Mutus Liber",
			Description = {
				"Transmutes items into their opposite/alternate versions and vice versa:",
				"#{{Card}} Tarot cards <-> Reverse Tarot cards",
				"#{{Pill}} Negative pills <-> Positive pills",
				"#{{Key}} <-> {{Bomb}}",
				"#{{Coin}} Lucky pennies <-> Sticky nickels",
				"#{{Heart}} <-> {{SoulHeart}}",
				"#{{EmptyBoneHeart}} <-> {{RottenHeart}}",
				"#{{BlackHeart}} <-> {{EternalHeart}}"
			}
		},
		[Item.RED_KEYCHAIN.ID] = {
			Name = "Red Keychain",
			Description = {
				"{{Collectible580}} Spawns a keychain familiar that holds up to " .. Item.RED_KEYCHAIN.MAX_KEYS .. " keys",
				"#Holds up to 5 keys starting from Womb I",
				"#{{RedRoom}} Walking into red door outlines expends a key and creates a Red Room in its place",
				"#{{RedRoom}} Red Rooms can be special rooms",
				"#{{ErrorRoom}} Entering a room outside the 13x13 floor map teleports Isaac to the I AM ERROR room",
				"#Entering a new floor replenishes the keys on the keychain"
			}
		},
		[Item.SANCTUARY.ID] = {
			Name = "Sanctuary",
			Description = {
				"{{SecretRoom}} Secret Rooms are special variants that are highly likely to contain item pedestal"
			}
		},
		[Item.OPHANIM.ID] = {
			Name = "Ophanim",
			Description = {
				function (descObj)
					return modifiers[Item.OPHANIM.ID]._modifier(descObj,
						"Grants an orbital for every 2 {{Heart}} heart containers",
						"Grants 2 orbitals"
					)
				end,
				"#Orbitals shoot tears with the same effects as Isaac",
				"#{{Damage}} Deals 25% of Isaac's damage",
				"#{{EternalHeart}} Having an Eternal Heart grants the orbital's tears +10% of Isaac's damage and homing"
			},
			FallbackDescription = {
				"Grants an orbital for every 2 {{Heart}} heart containers",
				"#Orbitals shoot tears with the same effects as Isaac",
				"#{{Damage}} Deals 25% of Isaac's damage",
				"#{{EternalHeart}} Having an Eternal Heart grants the orbital's tears +10% of Isaac's damage and homing"
			}
		},
		[Item.GATEWAY.ID] = {
			Name = "Gateway",
			Description = {
				"Each floor, a portal to an Ancient Vault can be found in a dead-end or special room",
				"#The portal disappears after a period of time that increases with each floor",
				"#Ancient Vaults will always contain two items from any item pool. Only one can be taken",
				"#Exiting the Ancient Vault closes the portal"
			}
		}
	}
end

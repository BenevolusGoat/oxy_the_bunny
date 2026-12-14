local Mod = OxyTheBunny
local OXY_EID = Mod.EID_Support
local Trinket = Mod.Trinket
 --TODO: Golden interactions
return function(modifiers)
	return {
		[Trinket.FOUR_LEAF_CLOVER.ID] = {
			Name = "Four Leaf Clover",
			Description = {
				"{{Timer}} Doubles the time limit to reach the Boss Rush and ??? floor",
				"#{{Blank}} (40:00 and 1:00:00)",
				"#Troll bombs cannot appear",
				function (descObj)
					return modifiers[Trinket.FOUR_LEAF_CLOVER.ID]._modifier(descObj, "#{{Collectible44}} The Teleport! effect can only ever land in a special room")
				end
			},
		},
		[Trinket.PASSAGE.ID] = {
			Name = "Passage",
			Description = {
				"{{Bomb}} +1 Bomb",
				"#{{SecretRoom}} Entering a Secret Room opens entrances to all adjacent rooms"
			}
		},
		[Trinket.TUFT_OF_FUR.ID] = {
			Name = "Tuft of Fur",
			Description = {
				"All status effects have an additional effect of dealing 100% of Isaac's damage over time"
			},
		},
		[Trinket.WHITE_PETAL.ID] = {
			Name = "White Petal",
			Description = {
				"{{AngelChance}} +10% Angel Room chance",
				"#Angel Rooms are special variants that always contain at least 2 pedestals, Soul/Eternal Hearts and enemies"
			},
		},
	}
end

local Mod = OxyTheBunny

return function()
	return {
		[Mod.PlayerType.OXY] = {
			Name = "Oxy",
			Description = {
				"#{{Charm}} Has innate charm tears"
			}
		},
		[Mod.PlayerType.OXY_B] = {
			Name = "Tainted Oxy",
			Description = {
				"{{BlackHeart}} Cannot have Red Hearts",
				"#{{Fear}} Has innate fear tears",
				"#Items have a chance to be lower quality",
				"#A Specter is attached to Oxy that possesses him every 10 seconds",
				"#{{Timer}} While possessed:",
				"#{{ArrowDown}} x0.85 Damage multiplier",
				"#Oxy's tears are replaced by a large string that swings in bursts",
				"#{{Damage}} The string deals 2x Oxy's damage when hitting enemies at the arc of the swing",
			}
		},
	}
end

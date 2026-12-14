local Mod = OxyTheBunny
local Item = Mod.Item

return function(modifiers)
	return {
		[Mod.PlayerType.OXY] = {
			Name = "Oxy",
			Description = {
				"{{Collectible" .. Item.HOLSTER.ID .. "}} Holster no longer disables Chainsaw on hit",
				"#{{Collectible" .. Item.CHAINSAW.ID .. "}} Hitting enemies at the peak of the saw's arc deals a small amount of knockback"
			}
		},
		[Mod.PlayerType.OXY_B] = {
			Name = "Tainted Oxy",
			Description = {
				"{{Collectible" .. Item.MANIFEST.ID .. "}} All item pedestals spawned by Manifest cycle between two different items"
			}
		},
	}
end

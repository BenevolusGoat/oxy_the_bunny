local Mod = OxyTheBunny

local function applySinus(_, npc, pos, tearFlags, source, damage, player)
	local tear = Mod.Spawn.Tear(TearVariant.BLUE, pos, nil, tearFlags, player)
	tear:FireSplitTear(pos, Vector.Zero, 1, 1, TearVariant.BOOGER, SplitTearType.STICKY)
	tear:Remove()
end

Mod:AddCallback(Mod.ModCallbacks.CHAINSAW_APPLY_TEARFLAG_EFFECTS, applySinus, TearFlags.TEAR_BOOGER)
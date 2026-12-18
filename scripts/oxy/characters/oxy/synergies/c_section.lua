local Mod = OxyTheBunny

local function postFireFetus(_, tear)
	local player = tear.SpawnerEntity and tear.SpawnerEntity:ToPlayer()
	if player and player:HasCollectible(Mod.Item.CHAINSAW.ID) then
		Mod:GetData(tear).FetusChainsaw = true
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_FIRE_TEAR, postFireFetus)

local function fetusUpdate(_, tear)
	local data = Mod:TryGetData(tear)
	--[[ if data and data.FetusChainsaw and tear.FrameCount ]]
end

Mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, fetusUpdate, TearVariant.FETUS)
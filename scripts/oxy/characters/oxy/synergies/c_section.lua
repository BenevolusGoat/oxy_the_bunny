local Mod = OxyTheBunny

local function postFireFetus(_, tear)
	local player = tear.SpawnerEntity and tear.SpawnerEntity:ToPlayer()
	if player
		and player:HasCollectible(Mod.Item.CHAINSAW.ID)
		and tear:HasTearFlags(TearFlags.TEAR_FETUS)
		and tear.Variant == TearVariant.FETUS
	then
		Mod:GetData(tear).FetusChainsaw = true
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_FIRE_TEAR, postFireFetus)

local function fetusUpdate(_, tear)
	local data = Mod:TryGetData(tear)
	if data and data.FetusChainsaw and tear.FrameCount % 60 == 0 then
		local player = tear.SpawnerEntity and tear.SpawnerEntity:ToPlayer()
		if not player then return end
		local angle = (tear:GetSprite():GetFrame() / 15 * 360.0)
		local fireDir = Vector.FromAngle(angle)
		local chainsawData = Mod.Item.CHAINSAW:FireChainsaw(player, fireDir, angle, 1, player:GetTearDisplacement(), tear)
		chainsawData.Pointer.Ref.Parent = tear
		chainsawData.Pointer.Ref.SpriteOffset = Vector(0, tear.PositionOffset.Y + 15)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, fetusUpdate, TearVariant.FETUS)

local function fetusChainsawUpdate(_, chainsaw)
	local tear = chainsaw.Parent
	local data = Mod:TryGetData(tear)
	if data and data.FetusChainsaw then
		local angle = (tear:GetSprite():GetFrame() / 15 * 360.0)
		local sprite = chainsaw:GetSprite()
		chainsaw.Rotation = angle
		sprite.Rotation = angle
		chainsaw.SpriteOffset = Vector(0, tear.PositionOffset.Y + 15)
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_CHAINSAW_UPDATE, fetusChainsawUpdate)
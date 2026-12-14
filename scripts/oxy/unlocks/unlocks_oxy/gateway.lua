--#region Variables

local Mod = OxyTheBunny

local GATEWAY = {}

OxyTheBunny.Item.GATEWAY = GATEWAY

GATEWAY.ID = Isaac.GetItemIdByName("Gateway")
GATEWAY.PORTAL_EFFECT = Isaac.GetEntityVariantByName("Gateway Portal")
GATEWAY.BACKDROP = Isaac.GetBackdropIdByName("Ancient Vault")
GATEWAY.PORTAL_SFX = Isaac.GetSoundIdByName("Gateway Portal Loop")
GATEWAY.MUSIC = Isaac.GetMusicIdByName("Ancient Vault")

local font = Font("font/teammeatfont10.fnt")
local fontColor = KColor(1, 0.5, 1, 1)
local keySpr = Sprite("gfx/005.100_collectible.anm2", true)
keySpr:ReplaceSpritesheet(1, "gfx/items/collectibles/gateway.png", true)
keySpr:Play("ShopIdle")

local ANCIENT_VAULT_PORTAL_SPAWN = 37

local TEN_SECONDS = 30 * 10
local ONE_MINUTE = TEN_SECONDS * 6
local lastTimeCounter = 0

--#endregion

--#region Helpers

function GATEWAY:GetTimeToLocate()
	local stage = Mod.Level:GetStage()
	local stageType = Mod.Level:GetStageType()
	if stageType >= StageType.STAGETYPE_REPENTANCE then
		stage = stage + 1
	end
	return ONE_MINUTE + (stage - 1) * TEN_SECONDS
end

function GATEWAY:CanSpawnGateway()
	local stage = Mod.Level:GetStage()
	return PlayerManager.AnyoneHasCollectible(GATEWAY.ID)
		and not Mod.Level:IsAscent()
		and stage ~= LevelStage.STAGE8
end

function GATEWAY:InAncientVault()
	local level = Mod.Level
	local roomDesc = level:GetCurrentRoomDesc()
	return roomDesc.Data.Type == RoomType.ROOM_DICE
		and roomDesc.Data.Subtype == 3786
end

---@param rng RNG
function GATEWAY:PickAncientVault(rng)
	return RoomConfig.GetRandomRoom(
		rng:Next(),
		false,
		StbType.SPECIAL_ROOMS,
		RoomType.ROOM_DICE,
		RoomShape.ROOMSHAPE_1x1,
		nil,
		nil,
		0,
		0,
		nil,
		3786
	)
end

--#endregion

--#region Spawning Portal

function GATEWAY:OnNewFloor()
	if GATEWAY:CanSpawnGateway() then
		local floor_save = Mod:FloorSave()
		floor_save.GatewayTimer = GATEWAY:GetTimeToLocate()
		local rooms = Mod.Level:GetRooms()
		local dead_ends = {}
		local dead_ends_special = {}
		for i = 0, #rooms - 1 do
			local roomDesc = rooms:Get(i)
			local neighbors = roomDesc:GetNeighboringRooms()
			local numNeighbors = 0
			for _, _ in pairs(neighbors) do
				numNeighbors = numNeighbors + 1
				if numNeighbors > 1 then
					goto skipRoom
				end
			end
			if roomDesc.Data.Type ~= RoomType.ROOM_SUPERSECRET
				and roomDesc.Data.Type ~= RoomType.ROOM_BOSS
			then
				if roomDesc.Data.Type == RoomType.ROOM_DEFAULT then
					dead_ends[#dead_ends+1] = roomDesc.ListIndex
				else
					dead_ends_special[#dead_ends_special+1] = roomDesc.ListIndex
				end
			end
			::skipRoom::
		end
		local listIndex
		local rng = Isaac.GetPlayer():GetCollectibleRNG(GATEWAY.ID)
		if #dead_ends == 0 then
			dead_ends = dead_ends_special
		end
		if #dead_ends == 0 or Mod.Level:GetStage() == LevelStage.STAGE7 then
			listIndex = Mod.Level:GetRandomRoomIndex(false, rng:Next())
		else
			Mod:ShuffleTable(dead_ends, rng)
			listIndex = dead_ends[1]
		end
		floor_save.GatewayListIndex = listIndex
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, GATEWAY.OnNewFloor)

function GATEWAY:TickDownTimer()
	local floor_save = Mod.SaveManager.TryGetFloorSave()
	if floor_save and floor_save.GatewayTimer and PlayerManager.AnyoneHasCollectible(GATEWAY.ID) then
		if floor_save.GatewayTimer > 0 then
			floor_save.GatewayTimer = floor_save.GatewayTimer - 1
		else
			Mod.SFXMan:Play(SoundEffect.SOUND_FART)
			floor_save.GatewayTimer = nil
			floor_save.GatewayListIndex = nil
		end
	end
	if #Isaac.FindByType(EntityType.ENTITY_EFFECT, GATEWAY.PORTAL_EFFECT) == 0
		and Mod.SFXMan:IsPlaying(GATEWAY.PORTAL_SFX)
	then
		Mod.SFXMan:Stop(GATEWAY.PORTAL_SFX)
	end
	if GATEWAY:InAncientVault() then
		Mod.Game.TimeCounter = lastTimeCounter
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_UPDATE, GATEWAY.TickDownTimer)

--[[ function GATEWAY:ShowTimer()
	if PlayerManager.AnyoneHasCollectible(GATEWAY.ID) then
		local curTime = Mod:FloorSave().GatewayTimer
		if not curTime then return end
		local centerX = Isaac.GetScreenWidth() / 2
		local totalSeconds = curTime // 30
		local minutes = totalSeconds // 60
		local seconds = totalSeconds % 60
		local minuteStr = "0" .. tostring(minutes)
		local secondsStr = tostring(seconds)
		if seconds < 10 then
			secondsStr = "0" .. seconds
		end
		keySpr:Render(Vector(centerX - 21,  84))
		font:DrawString(": " .. minuteStr .. ":" .. secondsStr, centerX - 5, 70, fontColor)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_RENDER, GATEWAY.ShowTimer) ]]


function GATEWAY:EnterPortalRoom()
	local floor_save = Mod.SaveManager.TryGetFloorSave()
	if floor_save
		and floor_save.GatewayListIndex
		and Mod.Level:GetCurrentRoomDesc().ListIndex == floor_save.GatewayListIndex
		and PlayerManager.AnyoneHasCollectible(GATEWAY.ID)
		and not floor_save.GatewayEntered
	then
		local room_save = Mod:RoomSave()
		local room = Mod.Room()
		if not room_save.PortalIndex then
			local attempts = 50
			local pos
			repeat
				pos = room:GetGridIndex(room:FindFreePickupSpawnPosition(room:GetRandomPosition(40)))
				attempts = attempts + 1
			until room:CanSpawnObstacleAtPosition(pos, false) or attempts == 50
			room_save.PortalIndex = pos
		end
		local pos = room:GetGridPosition(room_save.PortalIndex)
		Mod.Spawn.Effect(GATEWAY.PORTAL_EFFECT, 0, pos)
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, GATEWAY.EnterPortalRoom)

--#endregion

--#region Portal

function GATEWAY:OnPortalUpdate(portal)
	local floor_save = Mod:FloorSave()
	local teleport = Mod.Foreach.PlayerInRadius(portal.Position, portal.Size, function (player)
		return true
	end)
	if not Mod.SFXMan:IsPlaying(GATEWAY.PORTAL_SFX) then
		Mod.SFXMan:Play(GATEWAY.PORTAL_SFX, 0.25, 2, true)
	end
	if teleport then
		local level = Mod.Level
		local roomIdx = level:GetCurrentRoomIndex()
		if level:GetCurrentRoomIndex() > 0 then
			floor_save.GatewayEntered = true
			local vault = GATEWAY:PickAncientVault(portal:GetDropRNG())
			level.DungeonReturnPosition = portal.Position
			level.DungeonReturnRoomIndex = roomIdx
			floor_save.GatewayTimer = nil
			floor_save.GatewayListIndex = nil
			Isaac.ExecuteCommand("goto s.dice." .. vault.Variant)
		else
			Mod.Game:StartRoomTransition(level.DungeonReturnRoomIndex, Direction.NO_DIRECTION, RoomTransitionAnim.FADE)
			Isaac.CreateTimer(function ()
				Mod.Foreach.Player(function (player, index)
					player.Position = level.DungeonReturnPosition
				end)
			end, 1, 1, true)
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, GATEWAY.OnPortalUpdate, GATEWAY.PORTAL_EFFECT)

--#endregion

--#region Ancient Vault

function GATEWAY:HandleGrids()
	local room = Mod.Room()
	Mod.Foreach.Door(function (door, doorSlot)
		room:RemoveDoor(doorSlot)
	end)
	Mod.Foreach.Grid(function (gridEnt, gridIndex)
		local gridType = gridEnt:GetType()
		if gridType == GridEntityType.GRID_DECORATION then
			room:RemoveGridEntity(gridIndex, 0, false)
			return
		end
		local sprite = gridEnt:GetSprite()
		if gridType == GridEntityType.GRID_PILLAR then
			local rng = Mod.GENERIC_RNG
			sprite:Load("gfx/grid/grid_ancient_vault_pillar.anm2", true)
			sprite:SetFrame("pillar", rng:RandomInt(3))
			--25% chance to lose its glow
			local glowRoll = rng:RandomInt(4)
			if glowRoll == 0 then
				sprite:GetLayer("glow"):SetVisible(false)
			else
				local glow = Mod.Spawn.Effect(EffectVariant.LIGHT, 0, gridEnt.Position)
				glow:GetSprite().Color = Color(206 / 255, 61 / 255, 1, 1, 206 / 255, 61 / 255, 1)
				glow.PositionOffset = sprite:GetNullFrame("*0"):GetPos()
			end
		elseif gridType == GridEntityType.GRID_PIT then
			sprite:ReplaceSpritesheet(0, "gfx/grid/grid_pit_ancient_vault.png", true)
		elseif gridEnt:IsBreakableRock() then
			sprite:ReplaceSpritesheet(0, "gfx/grid/rocks_ancient_vault.png", true)
		end
	end)
end

function GATEWAY:EnterAncientVault()
	if GATEWAY:InAncientVault() then
		lastTimeCounter = Mod.Game.TimeCounter
		Mod.Room():SetBackdropType(GATEWAY.BACKDROP, 1)
		local room = Mod.Room()
		local pos = room:GetGridPosition(ANCIENT_VAULT_PORTAL_SPAWN)
		Mod.Spawn.Effect(GATEWAY.PORTAL_EFFECT, 0, pos)
		local optionsIndex
		Mod.Foreach.Pickup(function (pickup, index)
			if not optionsIndex then
				optionsIndex = pickup:SetNewOptionsPickupIndex()
			end
			pickup.OptionsPickupIndex = optionsIndex
		end, PickupVariant.PICKUP_COLLECTIBLE)
		GATEWAY:HandleGrids()
		Mod.MusicMan:Play(GATEWAY.MUSIC, 1)
		Mod.MusicMan:UpdateVolume()
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, GATEWAY.EnterAncientVault)

function GATEWAY:OverrideMusic()
	if Isaac.IsInGame() and GATEWAY:InAncientVault() then
		return GATEWAY.MUSIC
	end
end

Mod:AddCallback(ModCallbacks.MC_PRE_MUSIC_PLAY, GATEWAY.OverrideMusic)

local stopLoop = false

function GATEWAY:GetCollectible()
	if GATEWAY:InAncientVault() and Mod.Room():IsFirstVisit() and not stopLoop then
		local rng = Isaac.GetPlayer():GetCollectibleRNG(GATEWAY.ID)
		local itemPool = Mod.Game:GetItemPool()
		local pool = itemPool:GetRandomPool(rng)
		stopLoop = true
		local item = itemPool:GetCollectible(pool, true, rng:Next(), CollectibleType.COLLECTIBLE_BREAKFAST)
		stopLoop = false
		return item
	end
end

Mod:AddCallback(ModCallbacks.MC_PRE_GET_COLLECTIBLE, GATEWAY.GetCollectible)

local wall = "gfx/backdrop/gateway_bg_details"
local floor = "gfx/backdrop/gateway_details"
local allowBackdrop = false

function GATEWAY:SpawnBackdrop(effect)
	if GATEWAY:InAncientVault() then
		local room = Mod.Room()
		local topLeft = room:GetTopLeftPos()
		local bottomRight = room:GetBottomRightPos()
		local positions = {
			Vector(topLeft.X, topLeft.Y) + Vector(-40, -40),
			Vector(bottomRight.X, topLeft.Y) + Vector(40, -40),
			Vector(topLeft.X, bottomRight.Y) + Vector(-40, 40),
			Vector(bottomRight.X, bottomRight.Y) + Vector(40, 40),
		}
		local rng = Mod.GENERIC_RNG
		for i = 1, 2 do
			for j = 1, 4 do
				allowBackdrop = true
				local detail = Mod.Spawn.Effect(EffectVariant.BACKDROP_DECORATION, 0, positions[j])
				allowBackdrop = false
				local sprite = detail:GetSprite()
				if j % 2 == 0 then
					sprite.FlipX = true
				end
				if j > 2 then
					sprite.FlipY = true
				end
				local suffix = ".anm2"
				--1/4 chance to stay glowing
				local glowing = true
				if rng:RandomInt(4) > 0 then
					suffix = "_dark.anm2"
					glowing = false
				end
				local spritesheet = i == 1 and wall or floor
				spritesheet = spritesheet .. suffix
				sprite:Load(spritesheet, true)
				sprite:Play(tostring(rng:RandomInt(4)))
				if glowing then
					sprite:SetRenderFlags(AnimRenderFlags.ENABLE_NULL_LAYER_LIGHTING)
				end
				if i == 2 then
					detail.SortingLayer = SortingLayer.SORTING_BACKGROUND
				end
			end
		end
		effect:Remove()
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, GATEWAY.SpawnBackdrop, EffectVariant.DICE_FLOOR)

function GATEWAY:StopNormalBackdrop(effect)
	if GATEWAY:InAncientVault() and not allowBackdrop then
		effect:Remove()
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, GATEWAY.StopNormalBackdrop, EffectVariant.BACKDROP_DECORATION)

--#endregion
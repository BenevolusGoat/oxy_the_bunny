local Mod = OxyTheBunny

local GATEWAY = {}

OxyTheBunny.Item.GATEWAY = GATEWAY

GATEWAY.ID = Isaac.GetItemIdByName("Gateway")
GATEWAY.EFFECT = Isaac.GetEntityVariantByName("Gateway Portal")

local font = Font("font/teammeatfont10.fnt")
local fontColor = KColor(1, 0.5, 1, 1)
local keySpr = Sprite("gfx/005.100_collectible.anm2", true)
keySpr:ReplaceSpritesheet(1, "gfx/items/collectibles/gateway.png", true)
keySpr:Play("ShopIdle")

local TEN_SECONDS = 30 * 10
local ONE_MINUTE = TEN_SECONDS * 6
local dead_ends = {}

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

function GATEWAY:OnNewFloor()
	--print("NEW_LEVEL")
	if GATEWAY:CanSpawnGateway() then
		local floor_save = Mod:FloorSave()
		floor_save.GatewayTimer = GATEWAY:GetTimeToLocate()
		local rooms = Mod.Level:GetRooms()
		for i = 0, #rooms - 1 do
			local roomDesc = rooms:Get(i)
			--print("ListIndex:", roomDesc.ListIndex, "Neighbors:", #roomDesc:GetNeighboringRooms())
		end
		--[[ for _, listIndex in ipairs(dead_ends) do
			local roomDesc = rooms:Get(listIndex)
			print(roomDesc.Data.Type, roomDesc.GridIndex, roomDesc.ListIndex)
		end ]]
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, GATEWAY.OnNewFloor)

function GATEWAY:ChooseDeadEnd(levelGen)
	--print("LAYOUT_GENERATED")
	Mod:ClearTable(dead_ends)
	for _, levelGenRoom in ipairs(levelGen:GetAllRooms()) do
		--print("ListIndex:", levelGenRoom:GenerationIndex(), "Neighbors:", #levelGenRoom:Neighbors())
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_LEVEL_LAYOUT_GENERATED, GATEWAY.ChooseDeadEnd)

function GATEWAY:TickDownTimer()
	local floor_save = Mod.SaveManager.TryGetFloorSave()
	if floor_save and floor_save.GatewayTimer and PlayerManager.AnyoneHasCollectible(GATEWAY.ID) then
		if floor_save.GatewayTimer > 0 then
			floor_save.GatewayTimer = floor_save.GatewayTimer - 1
		else
			Mod.SFXMan:Play(SoundEffect.SOUND_FART)
			floor_save.GatewayTimer = nil
		end
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_UPDATE, GATEWAY.TickDownTimer)

function GATEWAY:ShowTimer()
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

Mod:AddCallback(ModCallbacks.MC_POST_RENDER, GATEWAY.ShowTimer)

function GATEWAY:EnterPortalRoom()
	local floor_save = Mod.SaveManager.TryGetFloorSave()
	if floor_save and floor_save.GatewayTimer and PlayerManager.AnyoneHasCollectible(GATEWAY.ID) then

	end
end

Mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, GATEWAY.EnterPortalRoom)
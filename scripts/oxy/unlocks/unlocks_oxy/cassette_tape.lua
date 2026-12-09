local Mod = OxyTheBunny
local CASSETTE_TAPE = {}

OxyTheBunny.Card.CASSETTE_TAPE = CASSETTE_TAPE

CASSETTE_TAPE.ID = Isaac.GetCardIdByName("Cassette Tape")

---@type nil|{Player: EntityPtr, UseFlags: UseFlag}
local playerQueued

function CASSETTE_TAPE:OnUse(card, player, flags)
	player:UseActiveItem(CollectibleType.COLLECTIBLE_GLOWING_HOUR_GLASS, UseFlag.USE_NOANIM, -1)
	playerQueued = {
		Player = EntityPtr(player),
		UseFlags =  flags
	}
end

Mod:AddCallback(ModCallbacks.MC_USE_CARD, CASSETTE_TAPE.OnUse, CASSETTE_TAPE.ID)

function CASSETTE_TAPE:RemoveTapePostHourglassLoad()
	if playerQueued then
		local ptr = playerQueued.Player
		local player = ptr and ptr.Ref and ptr.Ref:Exists() and ptr.Ref:ToPlayer()
		if not player then
			playerQueued = nil
			return
		end
		if Mod:HasBitFlags(playerQueued.UseFlags, UseFlag.USE_OWNED) then
			player:RemovePocketItem(PillCardSlot.PRIMARY)
		end
		player:GetData().QueueCassetteTape = true
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_GLOWING_HOURGLASS_LOAD, CASSETTE_TAPE.RemoveTapePostHourglassLoad)

function CASSETTE_TAPE:PlayCassetteTapeAnimation(player)
	local data = player:GetData()
	if data.QueueCassetteTape and not player:IsExtraAnimationFinished() then
		player:StopExtraAnimation()
		player:AnimateCard(CASSETTE_TAPE.ID)
		data.QueueCassetteTape = nil
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, CASSETTE_TAPE.PlayCassetteTapeAnimation)
local Mod = OxyTheBunny
local CHAINSAW = Mod.Item.CHAINSAW

local BRIMSTONE_ARC = {}

OxyTheBunny.Item.CHAINSAW.BRIMSTONE_ARC = BRIMSTONE_ARC

BRIMSTONE_ARC.EFFECT = Isaac.GetEntityVariantByName("Brimstone Arc")

---@param player EntityPlayer
---@param data PlayerChainsawData
local function isBrimstoneActive(player, data)
	if data.MaxCharge == 0 then return false end
	return player:HasWeaponType(WeaponType.WEAPON_BRIMSTONE)
end

local function brimstoneSkin(_, player)
	if player:HasWeaponType(WeaponType.WEAPON_BRIMSTONE) then
		return "gfx/effects/weapon_chainsaw_brimstone.png"
	end
end

Mod:AddPriorityCallback(Mod.ModCallbacks.CHAINSAW_GET_SKIN, CallbackPriority.EARLY, brimstoneSkin)

--[[
 * Credit to emmanuel
 * Converts an HSV color value to COLOR_CYCLE. Conversion formula
 * adapted from http://en.wikipedia.org/wiki/HSV_color_space.
 * Assumes h, s, and v are contained in the set [0, 1] and
 * returns r, g, and b in the set [0, 255].
 *
 ]]
---@param h number	#Hue
---@param s number	#Saturation
---@param v number	#Value
local function hsvToRgb(h, s, v, a)
	local r, g, b

	local i = math.floor(h * 6);
	local f = h * 6 - i;
	local p = v * (1 - s);
	local q = v * (1 - f * s);
	local t = v * (1 - (1 - f) * s);

	i = i % 6

	if i == 0 then r, g, b = v, t, p
	elseif i == 1 then r, g, b = q, v, p
	elseif i == 2 then r, g, b = p, v, t
	elseif i == 3 then r, g, b = p, q, v
	elseif i == 4 then r, g, b = t, p, v
	elseif i == 5 then r, g, b = v, p, q
	end

	return r * 255, g * 255, b * 255, a * 255
end

--How the game makes rainbow for the Playdough lasers
function BRIMSTONE_ARC:GetRainbowColor()
	local hue = (Game():GetFrameCount() % 30) / 30
	local r, g, b = hsvToRgb(hue, 0.9, 1.0, 1.0)

	return { r / 255 * 4, g / 255 * 4, b / 255 * 4, 1.0 }
end

---@param effect EntityEffect
---@param player EntityPlayer
local function updateTearHitParams(effect, player)
	local data = Mod:GetData(effect)
	local tearParams = player:GetTearHitParams(WeaponType.WEAPON_BRIMSTONE, 1, 1, effect)
	data.TearFlags = tearParams.TearFlags
	effect.CollisionDamage = tearParams.TearDamage
	if Mod:HasBitFlags(data.TearFlags, TearFlags.TEAR_RAINBOW) then
		effect:GetSprite().Color:SetColorize(table.unpack(BRIMSTONE_ARC:GetRainbowColor()))
	else
		effect:GetSprite().Color = player.LaserColor
	end
end

local function onChainsawFire(_, player, data, fireDir, chainsaws)
	if isBrimstoneActive(player, CHAINSAW:GetPlayerData(player)) then
		for _, chainsawData in ipairs(chainsaws) do
			local chainsaw = chainsawData.Pointer.Ref:ToEffect() ---@cast chainsaw EntityEffect
			local effect = Mod.Spawn.Effect(BRIMSTONE_ARC.EFFECT, 0, chainsaw.Position, Vector.Zero, player)
			effect.SpriteRotation = fireDir:GetAngleDegrees() - 90
			effect.SpriteScale = chainsaw.SpriteScale
			updateTearHitParams(effect, player)
		end
		Mod.SFXMan:Play(SoundEffect.SOUND_BLOOD_LASER_LARGE)
	end
end

Mod:AddCallback(Mod.ModCallbacks.POST_TRIGGER_CHAINSAW_FIRED, onChainsawFire)

---@param effect EntityEffect
---@param data table
function BRIMSTONE_ARC:HitEnemiesInCapsule(effect, data)
	local source = EntityRef(effect)
	local sprite = effect:GetSprite()
	for i = 1, 4 do
		if sprite:GetNullFrame("Hit" .. i):IsVisible() then
			local capsule = effect:GetNullCapsule("Hit" .. i)
			for _, ent in ipairs(Isaac.FindInCapsule(capsule)) do
				local npc = ent:ToNPC()
				local index = ent.Index
				if npc
					and CHAINSAW:CanHitEnemy(npc)
					and not data.HitList[index]
				then
					npc:TakeDamage(effect.CollisionDamage, 0, source, 0)
					local pos = npc.Position
					npc:ApplyTearflagEffects(pos, data.TearFlags, effect, effect.CollisionDamage)
					data.HitList[index] = 1
				end
			end
		end
	end
end

function BRIMSTONE_ARC:OnEffectUpdate(effect)
	local player = effect.SpawnerEntity and effect.SpawnerEntity:ToPlayer()
	local sprite = effect:GetSprite()
	local data = Mod:GetData(effect)
	if not data.HitList then
		data.HitList = {}
	end
	for i, _ in pairs(data.HitList) do
		if data.HitList[i] > 0 then
			data.HitList[i] = data.HitList[i] - 1
		else
			data.HitList[i] = nil
		end
	end
	if effect.Velocity:Length() > 0 then
		effect.Velocity = effect.Velocity:Lerp(Vector.Zero, 0.1)
	end

	if player then
		updateTearHitParams(effect, player)
		BRIMSTONE_ARC:HitEnemiesInCapsule(effect, data)
	end

	if sprite:IsFinished("Appear") then
		sprite:Play("Idle")
		effect:SetTimeout(30)
	elseif sprite:IsPlaying("Idle") and effect.Timeout == 0 then
		sprite:Play("Disappear")
	elseif sprite:IsFinished("Disappear") then
		effect:Remove()
	end
end

Mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, BRIMSTONE_ARC.OnEffectUpdate, BRIMSTONE_ARC.EFFECT)
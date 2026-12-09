local Mod = OxyTheBunny

---@param player EntityPlayer
---@param blindfoldOn boolean
function OxyTheBunny:SetBlindfold(player, blindfoldOn)
	if player:GetEntityConfigPlayer():CanShoot() then
		player:SetCanShoot(not blindfoldOn)
	end
end

---Will attempt to find the player using the attached Entity, EntityRef, or EntityPtr.
---Will return if its a player, the player's familiar, or loop again if it has a SpawnerEntity
---@param ent Entity | EntityRef | EntityPtr
---@param directOnly? boolean @Will not re-call the function if the player can be found through another entity
---@return EntityPlayer?
function OxyTheBunny:TryGetPlayer(ent, directOnly)
	if not ent then return end
	if string.find(getmetatable(ent).__type, "EntityPtr") then
		if ent.Ref then
			return OxyTheBunny:TryGetPlayer(ent.Ref)
		end
	elseif string.find(getmetatable(ent).__type, "EntityRef") then
		if ent.Entity then
			return OxyTheBunny:TryGetPlayer(ent.Entity)
		end
	elseif ent:ToPlayer() then
		return ent:ToPlayer()
	elseif ent:ToFamiliar() and ent:ToFamiliar().Player and not directOnly then
		return ent:ToFamiliar().Player
	elseif ent.SpawnerEntity and not directOnly then
		return OxyTheBunny:TryGetPlayer(ent.SpawnerEntity)
	end
end

---@param player EntityPlayer
---@param item CollectibleType
---@param includePocket2? boolean
---@return ActiveSlot[]
---Returns a list of all active slots that contain given item.
---@function
function OxyTheBunny:GetActiveItemSlots(player, item, includePocket2)
	local out = {}
	for slot = ActiveSlot.SLOT_PRIMARY, ActiveSlot.SLOT_POCKET2 do
		if player:GetActiveItem(slot) == item then
			if slot ~= ActiveSlot.SLOT_POCKET2 or includePocket2 then
				table.insert(out, slot)
			end
		end
	end
	return out
end

---@param player EntityPlayer
---@return boolean
function OxyTheBunny:IsJudasBirthrightActive(player)
	local playerType = player:GetPlayerType()
	return (playerType == PlayerType.PLAYER_JUDAS or playerType == PlayerType.PLAYER_BLACKJUDAS) and
		player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)
end

--- Gives the player's luck accounting for teardrop charm
---@param player EntityPlayer
---@return integer
function OxyTheBunny:GetTearModifierLuck(player)
	local luck = player.Luck
	if player:HasTrinket(TrinketType.TRINKET_TEARDROP_CHARM) then
		luck = luck + (player:GetTrinketMultiplier(TrinketType.TRINKET_TEARDROP_CHARM) * 4)
	end
	return luck
end

--[[ ---@param player EntityPlayer
---@param filterFunc fun(val: any, key?: integer): boolean @Filters what collectibles are removed
function OxyTheBunny:EmptyInventory(player, filterFunc)
	local itemlist = Mod:FilterList(OxyTheBunny:GetChronologicalInventory(player), filterFunc)
	inverseiforeach(itemlist, function(itemID)
		player:RemoveCollectible(itemID)
	end)

	player:AddKeys(-player:GetNumKeys())
	player:AddBombs(-player:GetNumBombs())
	player:AddCoins(-player:GetNumCoins())
	player:RemoveGoldenBomb()
	player:RemoveGoldenKey()
	for i = 1, player:GetMaxTrinkets() do
		if player:GetTrinket(i - 1) ~= 0 then
			player:TryRemoveTrinket(player:GetTrinket(i - 1))
		end
	end
	for i = 0, 3 do
		player:DropPocketItem(i, Vector.Zero)
	end
end ]]

---Returns true if the player has enough charge to use the active item in the specified slot
---@param player EntityPlayer
---@param slot ActiveSlot
function OxyTheBunny:CanUseActive(player, slot)
	return player:GetActiveCharge(slot) + player:GetBloodCharge() + player:GetSoulCharge() >=
	player:GetActiveMinUsableCharge(slot)
end

--[[ ---Returns true if given active is in player's "main" slot (SLOT_PRIMARY or SLOT_POCKET for pocket actives)
---Accounts for player having pills/cards in pocket slots
---@param player EntityPlayer
---@param item CollectibleType
---@param isPocketSlot boolean
function OxyTheBunny:IsActiveInMainSlot(player, item, isPocketSlot)
	if isPocketSlot then
		local pocketItem = player:GetPocketItem(PillCardSlot.PRIMARY)
		return player:GetActiveItem(ActiveSlot.SLOT_POCKET) == item
			and pocketItem:GetType() == PocketItemType.ACTIVE_ITEM
			and (pocketItem:GetSlot() - 1) == ActiveSlot.SLOT_POCKET
	else
		return player:GetActiveItem(ActiveSlot.SLOT_PRIMARY) == item
	end
end

---@param player EntityPlayer
---@param flags UseFlag
---@param slot ActiveSlot
function OxyTheBunny:DropCollectibleFromButter(player, flags, slot)
	if player:HasTrinket(TrinketType.TRINKET_BUTTER)
		and Mod:HasBitFlags(flags, UseFlag.USE_OWNED)
		and not Mod:HasBitFlags(flags, UseFlag.USE_MIMIC)
		and (slot == ActiveSlot.SLOT_PRIMARY or slot == ActiveSlot.SLOT_SECONDARY)
	then
		Scheduler.Schedule(1, function()
			local activeItem = player:GetActiveItem(slot)
			local isGolden = Mod:HasGoldenItem(activeItem, player, slot)
			player:DropCollectible(activeItem)
			Mod.Foreach.Pickup(function (pickup, index)
				if pickup.FrameCount == 0
					and pickup.SubType == activeItem
					and isGolden
				then
					Mod.Pickup.GOLDEN_ITEM:TurnPedestalGold(pickup)
					return true
				end
			end, PickupVariant.PICKUP_COLLECTIBLE, nil, {Inverse = true})
		end)
	end
end ]]

local colorToSuffix = {
	[SkinColor.SKIN_PINK] = "",
	[SkinColor.SKIN_WHITE] = "_white",
	[SkinColor.SKIN_BLACK] = "_black",
	[SkinColor.SKIN_BLUE] = "_blue",
	[SkinColor.SKIN_RED] = "_red",
	[SkinColor.SKIN_GREEN] = "_green",
	[SkinColor.SKIN_GREY] = "_grey",
	[SkinColor.SKIN_SHADOW] = "_shadow",
}

---@param player EntityPlayer
---@param isBody? boolean @default: `false`.
function OxyTheBunny:GetPlayerSkinColorSuffix(player, isBody)
	local color
	if isBody then
		color = player:GetBodyColor()
	else
		color = player:GetHeadColor()
	end
	if color == player:GetEntityConfigPlayer():GetSkinColor() then
		return ""
	else
		return Mod:GetSkinColorSuffix(color)
	end
end

---@param color SkinColor
function OxyTheBunny:GetSkinColorSuffix(color)
	return colorToSuffix[color]
end

---@param player EntityPlayer
---@param spriteLayer PlayerSpriteLayer
function OxyTheBunny:TryGetCostumeDesc(player, spriteLayer)
	local costumeSpriteDescs = player:GetCostumeSpriteDescs()
	local costumeLayerMap = player:GetCostumeLayerMap()
	local costumeSpriteDescIndex = costumeLayerMap[spriteLayer + 1].costumeIndex
	return costumeSpriteDescs[costumeSpriteDescIndex + 1]
end

---@param player EntityPlayer
---@param flags UseFlag
function OxyTheBunny:CanSpawnWisp(player, flags)
	return player:HasCollectible(CollectibleType.COLLECTIBLE_BOOK_OF_VIRTUES)
		and (not Mod:HasBitFlags(flags, UseFlag.USE_NOANIM) or Mod:HasBitFlags(flags, UseFlag.USE_ALLOWWISPSPAWN))
end

---@param player EntityPlayer
---@param item CollectibleType
function OxyTheBunny:HasBlockedCollectible(player, item)
	return player:HasCollectible(item, true) and not player:HasCurseMistEffect()
end

---@param player EntityPlayer
---@param item CollectibleType
function OxyTheBunny:GetBlockedCollectibleNum(player, item)
	if player:HasCurseMistEffect() then
		return 0
	end
	return player:GetCollectibleNum(item, true)
end

---@param player EntityPlayer
---@param trinket TrinketType
function OxyTheBunny:HasBlockedTrinket(player, trinket)
	return player:HasTrinket(trinket, true) and not player:HasCurseMistEffect()
end

---@param direction Vector
---@param shotSpeed number
---@param player? EntityPlayer
function OxyTheBunny:AddTearVelocity(direction, shotSpeed, player)
	local newDirection = direction:Resized(shotSpeed)

	if player then
		newDirection = newDirection + player:GetTearMovementInheritance(newDirection)
	end
	return newDirection
end

---@param player EntityPlayer
---@param direction Vector
---@return Vector[]
function OxyTheBunny:GetExtraFireDirections(player, weaponType, direction)
	local weapon = player:GetWeapon(1)
	local multiShotParams = player:GetMultiShotParams(weaponType)
	local directions = {}
	if not weapon then return directions end

	--[[ if Mod:HasBitFlags(weapon:GetModifiers(), WeaponModifier.MONSTROS_LUNG) then
		local weaponTypeShotDegrees = {
			[WeaponType.WEAPON_BRIMSTONE] = 360,
			[WeaponType.WEAPON_KNIFE] = 360,
			[WeaponType.WEAPON_TECH_X] = 180,
			[WeaponType.WEAPON_LASER] = 60,
			[WeaponType.WEAPON_BOMBS] = 30,
		}
		local degrees = weaponTypeShotDegrees[weaponType]
		if degrees then
			for _ = 1, Mod:RandomNum(3, 5) do
				local rotationOffset = Mod:RandomNum(math.floor(degrees / -2), math.floor(degrees / 2))
				local newDirection = direction:Rotated(rotationOffset)
				Mod.Insert(directions, newDirection)
			end
		end
	end ]]
	return directions
end

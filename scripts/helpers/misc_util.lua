local Mod = OxyTheBunny

---@param ent Entity | Vector
---@param offset Vector
---@param ignoreShake? boolean
function OxyTheBunny:GetEntityRenderPos(ent, offset, ignoreShake)
	local pos
	if getmetatable(ent).__type == "Vector" then
		---@cast ent Vector
		pos = ent
	else
		---@cast ent Entity
		pos = ent.Position + ent.PositionOffset
		if ent:ToPlayer() and Mod.Room():GetRenderMode() ~= RenderMode.RENDER_WATER_REFLECT then
			---@cast ent EntityPlayer
			pos = pos + ent:GetFlyingOffset()
		end
	end
	local renderPos = Isaac.WorldToRenderPosition(pos) + offset
	if ignoreShake then
		renderPos = renderPos - Mod.Game.ScreenShakeOffset
	end
	return renderPos
end

function OxyTheBunny:ShouldSpriteUpdate()
	return Isaac.GetFrameCount() % 2 == 0
		and not Mod.Game:IsPaused()
		and	Mod.Room():GetRenderMode() ~= RenderMode.RENDER_WATER_REFLECT
end
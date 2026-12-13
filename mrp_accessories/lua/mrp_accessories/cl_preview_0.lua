-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/cl_preview.lua



















local A = MRP_Accessories

 
 
 

local PREVIEW = {}

local REST_YAW = 25    

function PREVIEW:Init()
	self:SetFOV(30)
	self:SetAnimated(true)
	self:SetCursor("sizewe")

	self.m_set = { entries = {} }
	self.m_yaw = REST_YAW
	self.m_zoom = 1
	self.m_focus = A.FullBody
	self.m_look = Vector(0, 0, 36)
	self.m_dist = 118
end









function PREVIEW:CopyPlayer(ply)
	if not IsValid(ply) then return end

	local look = MRP.Look and MRP.Look.Of(ply)
	if not look then return end

	self:SetLook(look.model, look.skin, function(ent) MRP.Look.Dress(ent, look) end, look.color)
end

function PREVIEW:SetLook(model, skin, bodygroups, color)
	if not isstring(model) or model == "" then return end

	if self.m_model ~= model then
		self:SetModel(model)
		self.m_model = model

		local ent = self.Entity
		if not IsValid(ent) then return end

		local seq = ent:LookupSequence("idle_all_01")
		if not seq or seq < 0 then seq = ent:LookupSequence("idle_subtle") end
		if seq and seq >= 0 then ent:ResetSequence(seq) end

		self.m_set.model = nil    
	end

	local ent = self.Entity
	if not IsValid(ent) then return end

	ent:SetSkin(skin or 0)
	if bodygroups then bodygroups(ent) end

	local col = color or Vector(0.24, 0.34, 0.41)
	ent.GetPlayerColor = function() return col end
end

function PREVIEW:ModelPath() return self.m_model end

 
function PREVIEW:SetEntries(entries)
	A.RemoveMerged(self.m_set)
	self.m_set = { entries = entries or {} }
end

function PREVIEW:Entries() return self.m_set.entries end

 
function PREVIEW:Invalidate() self.m_set.model = nil end







function PREVIEW:Focus(focus, instant)
	self.m_focus = focus or A.FullBody

	if focus and focus.yaw then self.m_yaw = REST_YAW + focus.yaw end
	if instant then self.m_snap = true end
end

function PREVIEW:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	self.m_grab = gui.MouseX()
	self:MouseCapture(true)
end

function PREVIEW:OnMouseReleased()
	self.m_grab = nil
	self:MouseCapture(false)
end

function PREVIEW:OnMouseWheeled(delta)
	self.m_zoom = math.Clamp(self.m_zoom - delta * 0.1, 0.45, 2.4)
	return true
end

function PREVIEW:LayoutEntity(ent)
	if self.m_grab then
		local x = gui.MouseX()
		self.m_yaw = self.m_yaw + (x - self.m_grab) / math.max(1, self:GetWide()) * 300
		self.m_grab = x
	end

	ent:SetAngles(Angle(0, self.m_yaw, 0))
	self:RunAnimation()

	 
	local f = self.m_focus or A.FullBody
	local target = Vector(0, 0, 36)

	if f.bone then
		local b = ent:LookupBone(f.bone)
		local p = b and ent:GetBonePosition(b)

		if p then
			 
			target = Vector(0, 0, p.z + (f.up or 0))
		end
	else
		local mins, maxs = ent:GetRenderBounds()
		target = Vector(0, 0, (mins.z + maxs.z) / 2)
	end

	local dist = (f.dist or 118) * self.m_zoom
	local k = self.m_snap and 1 or math.min(1, FrameTime() * 8)
	self.m_snap = nil

	self.m_look = LerpVector(k, self.m_look, target)
	self.m_dist = Lerp(k, self.m_dist, dist)

	self:SetLookAt(self.m_look)
	self:SetCamPos(self.m_look + Vector(self.m_dist, 0, self.m_dist * 0.08))

	ent:SetEyeTarget(self:GetCamPos())
end

function PREVIEW:PostDrawModel(ent)
	A.DrawSet(ent, self.m_set, true)
end

function PREVIEW:OnRemove()
	A.RemoveMerged(self.m_set)
	if IsValid(self.Entity) then self.Entity:Remove() end
end

vgui.Register("MRPAccPreview", PREVIEW, "DModelPanel")

 
 
 

local ICON = {}

function ICON:Init()
	self:SetFOV(28)
	self:SetMouseInputEnabled(false)
	self.m_spin = 0
end







function ICON:SetItem(item, skin)
	if not item or not item.model then return end

	if self.m_modelPath ~= item.model then
		self:SetModel(item.model)
		self.m_modelPath = item.model
	end

	self.m_item = item

	local ent = self.Entity
	if not IsValid(ent) then return end

	ent:SetSkin(skin or 0)
	ent:SetAngles(item.icon or Angle())
end

function ICON:SetSkin(skin)
	if IsValid(self.Entity) then self.Entity:SetSkin(skin or 0) end
end

function ICON:SetSpinning(state) self.m_spinning = state end

 
 
function ICON:IsMoving()
	return self.m_spinning and true or math.abs(self.m_spin or 0) > 0.05
end

 
 
function A.PhotoIcon(icon)
	if MRP.Photo and IsValid(icon) then
		MRP.Photo.Wrap(icon, { live = function(self) return self:IsMoving() end })
	end

	return icon
end

function ICON:LayoutEntity(ent)
	local item = self.m_item
	if not item then return end

	 
	local target = self.m_spinning and (self.m_spin + FrameTime() * 60) or 0
	self.m_spin = self.m_spinning and target or Lerp(math.min(1, FrameTime() * 6), self.m_spin, 0)

	local ang = Angle(item.icon.p, item.icon.y, item.icon.r)
	ang:RotateAroundAxis(Vector(0, 0, 1), self.m_spin)
	ent:SetAngles(ang)

	local m = Matrix()
	m:SetAngles(ang)

	local center = item.bonemerge and Vector(0, 0, 44) or (m * (item.pivot or Vector()))
	local dist = math.max(item.size or 14, 4) * 1.9
	local dir = Angle(8, 205, 0):Forward()    

	self:SetLookAt(center)
	self:SetCamPos(center - dir * dist)
end

vgui.Register("MRPAccIcon", ICON, "DModelPanel")


-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/cl_preview.lua










local PANEL = {}

 
 
 
local FRAMES = {
	corps  = { part = "body", margin = 1.12, fov = 30 },
	buste  = { part = "chest", height = 42, fov = 30 },
	visage = { part = "head", height = 17, fov = 30 },
	jambes = { part = "legs", fov = 30 },
	pieds  = { part = "feet", fov = 30 },
}

 
 
 
 
local function halfTanV(fov, w, h)
	local t = math.tan(math.rad(fov / 2))
	if not w or not h or w <= 0 or h <= 0 then return t * 0.75 end
	return t * h / w
end

local function target(ent, fr, w, h)
	 
	 
	local mins, maxs = ent:GetRenderBounds()
	local sc = math.max(ent:GetModelScale(), 0.01)
	mins, maxs = mins / sc, maxs / sc
	local tall = math.max(maxs.z - mins.z, 60)
	local look, height
	if fr.part == "body" then
		look, height = Vector(0, 0, (mins.z + maxs.z) / 2), tall * fr.margin
	elseif fr.part == "legs" then
		 
		look, height = Vector(0, 0, mins.z + tall * 0.29), tall * 0.62
	elseif fr.part == "feet" then
		look, height = Vector(0, 0, mins.z + tall * 0.07), tall * 0.22
	else
		local bone = ent:LookupBone(fr.part == "head" and "ValveBiped.Bip01_Head1" or "ValveBiped.Bip01_Spine2")
		local z = bone and ent:GetBonePosition(bone)
		z = z and z.z or (fr.part == "head" and tall * 0.9 or tall * 0.7)
		look, height = Vector(0, 0, z + (fr.part == "head" and 2 or 0)), fr.height
	end
	return look, (height / 2) / halfTanV(fr.fov, w, h)
end

function PANEL:Init()
	self.m_face, self.m_outfit = nil, {}
	self.m_yaw = 20
	self.m_frame = FRAMES.corps
	self:SetFOV(FRAMES.corps.fov)
	self:SetAmbientLight(Color(70, 74, 86))
	self:SetDirectionalLight(BOX_TOP, Color(255, 250, 240))
	self:SetDirectionalLight(BOX_FRONT, Color(170, 180, 200))
	self:SetCursor("sizewe")
	self:SetAnimated(true)
end

 
function PANEL:SetFraming(name)
	self.m_frame = FRAMES[name] or FRAMES.corps
	self:SetFOV(self.m_frame.fov)
end

 
function PANEL:SetShowHidden(state) self.m_all = state and true or nil end

 
function PANEL:SetCharacter(face, outfit, tints)
	local f = MRP_Char.Faces[face]
	if not f then return end
	if face ~= self.m_face then
		self.m_face = face
		self:SetModel(f.model)
		local ent = self.Entity
		if IsValid(ent) then
			local seq = ent:LookupSequence("idle_all_01")
			if seq and seq >= 0 then ent:ResetSequence(seq) end
		end
	end
	self.m_outfit = table.Copy(outfit or {})
	if IsValid(self.Entity) then
		MRP_Char.Apply(self.Entity, face, self.m_outfit, self.m_all, tints)
		self.Entity:SetModelScale(self.m_scale or 1, 0)
	end
end

 
function PANEL:SetHeight(cm)
	local f = MRP_Char.Faces[self.m_face or ""]
	self.m_scale = cm and MRP_Char.HeightScale(f and f.sex or "m", cm) or 1
	if IsValid(self.Entity) then self.Entity:SetModelScale(self.m_scale, 0) end
end

function PANEL:OnMousePressed(code)
	if code == MOUSE_LEFT then
		self.m_drag = gui.MouseX()
		self:MouseCapture(true)
	end
end

function PANEL:OnMouseReleased()
	self.m_drag = nil
	self:MouseCapture(false)
end

function PANEL:OnMouseWheeled(delta)
	 
	self.m_zoom = math.Clamp((self.m_zoom or 1) - delta * 0.08, 0.55, 1.25)
end

function PANEL:LayoutEntity(ent)
	if self.m_drag then
		local x = gui.MouseX()
		self.m_yaw = self.m_yaw + (x - self.m_drag) * 0.5
		self.m_drag = x
	end
	ent:SetAngles(Angle(0, self.m_yaw, 0))

	 
	local look, dist = target(ent, self.m_frame, self:GetWide(), self:GetTall())
	dist = dist * (self.m_zoom or 1)
	if not self.m_cur then self.m_cur = { look = look, dist = dist } end
	local k = 1 - math.exp(-FrameTime() * 9)
	self.m_cur.look = LerpVector(k, self.m_cur.look, look)
	self.m_cur.dist = Lerp(k, self.m_cur.dist, dist)
	self:SetLookAt(self.m_cur.look)
	self:SetCamPos(self.m_cur.look + Vector(self.m_cur.dist, 0, 0))

	if self.bAnimated then self:RunAnimation() end
end

vgui.Register("MRPCharPreview", PANEL, "DModelPanel")


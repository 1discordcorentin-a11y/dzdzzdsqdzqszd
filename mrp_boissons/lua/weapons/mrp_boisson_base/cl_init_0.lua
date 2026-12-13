-- oink.industries
-- lua source: addons/mrp_boissons/lua/weapons/mrp_boisson_base/cl_init.lua
include("shared.lua")







local models = {}














local function pinBones(m)
	if m:GetBoneCount() < 2 then return end
	m:SetupBones()
	local root = m:GetBoneMatrix(0)
	if not root then return end
	local inv, rest = root:GetInverseTR(), {}
	for i = 1, m:GetBoneCount() - 1 do
		local mi = m:GetBoneMatrix(i)
		if mi then rest[i] = inv * mi end
	end
	local sv = Vector(1, 1, 1)
	m:AddCallback("BuildBonePositions", function(ent, count)
		local r = ent:GetBoneMatrix(0)
		if not r then return end
		local s = ent.MRP_Scale or 1
		sv.x, sv.y, sv.z = s, s, s
		r:Scale(sv)
		ent:SetBoneMatrix(0, r)
		for i, off in pairs(rest) do
			if i < count then ent:SetBoneMatrix(i, r * off) end
		end
	end)
	m.MRP_BoneScale = true
end

local scaleMat = Matrix()
local scaleVec = Vector(1, 1, 1)

 
 
 
 
 
local function drinkModel(self, extra)
	local def = self:DrinkDef()
	local path = def and def.model
	if not path then return end
	local m = models[path]
	if not IsValid(m) then
		m = ClientsideModel(path, RENDERGROUP_TRANSLUCENT)
		if not IsValid(m) then return end
		m:SetNoDraw(true)
		local mins, maxs = m:GetModelBounds()
		m.MRP_Grip = def.gripAt or (mins.z + (maxs.z - mins.z) * (def.grip or 0.38))
		pinBones(m)
		models[path] = m
	end
	local s = (def.scale or 1) * (extra or 1)
	if m.MRP_BoneScale then
		m.MRP_Scale = s
	else
		scaleVec.x, scaleVec.y, scaleVec.z = s, s, s
		scaleMat:Identity()
		scaleMat:Scale(scaleVec)
		m:EnableMatrix("RenderMultiply", scaleMat)
	end
	return m, (m.MRP_Grip or 0) * s
end

 
 
local function turned(def, ang)
	if not def.rotate then return ang end
	local _, a = LocalToWorld(vector_origin, def.rotate, vector_origin, ang)
	return a
end

 
local function bump(self)
	local now = CurTime()
	local s = (now - self:GetSipAt()) / self:SipTime()
	if s >= 0 and s <= 1 then return math.sin(s * math.pi), "sip" end
	local c = (now - self:GetCheersAt()) / self:CheersTime()
	if c >= 0 and c <= 1 then return math.sin(c * math.pi), "cheers" end
	return 0
end

 
function SWEP:Bump() return bump(self) end

local HIDE = { "ValveBiped.Grenade_body", "ValveBiped.Pin" }

 
 
local FIST = { 1.62, -0.87, -1.0 }
local TILT = Vector(-0.11, -0.24, 0.96):GetNormalized()

local function showGrenade(vm, scale)
	if not IsValid(vm) then return end
	for _, name in ipairs(HIDE) do
		local id = vm:LookupBone(name)
		if id then vm:ManipulateBoneScale(id, scale) end
	end
end

function SWEP:PreDrawViewModel(vm)
	 
	 
	showGrenade(vm, Vector(0, 0, 0))
end

function SWEP:Holster()
	local owner = self:GetOwner()
	if IsValid(owner) and owner.GetViewModel then showGrenade(owner:GetViewModel(), Vector(1, 1, 1)) end
	return true
end

function SWEP:OnRemove()
	local owner = self:GetOwner()
	if IsValid(owner) and owner.GetViewModel then showGrenade(owner:GetViewModel(), Vector(1, 1, 1)) end
end

 
function SWEP:GetViewModelPosition(pos, ang)
	local b, kind = bump(self)
	if b <= 0 then return pos, ang end
	if kind == "sip" then
		pos = pos + ang:Up() * (5.5 * b) + ang:Right() * (-4.5 * b) + ang:Forward() * (-1.5 * b)
		ang:RotateAroundAxis(ang:Forward(), -18 * b)
	else
		pos = pos + ang:Forward() * (5 * b) + ang:Up() * (2.5 * b) + ang:Right() * (-2 * b)
	end
	return pos, ang
end

function SWEP:PostDrawViewModel(vm)
	local m, grip = drinkModel(self)
	local bone = vm:LookupBone("ValveBiped.Grenade_body")
	local mat = bone and vm:GetBoneMatrix(bone)
	if not m or not mat then return end
	local va = vm:GetAngles()
	local hand = mat:GetTranslation() + va:Up() * FIST[1] + va:Right() * FIST[2] + va:Forward() * FIST[3]
	local axis = va:Forward() * TILT.x + va:Right() * TILT.y + va:Up() * TILT.z
	local ang = va:Forward():AngleEx(axis)
	local b, kind = bump(self)
	 
	ang:RotateAroundAxis(ang:Up(), 160)
	 
	if kind == "sip" then ang:RotateAroundAxis(EyeAngles():Right(), 55 * b) end
	m:SetPos(hand - ang:Up() * grip)
	m:SetAngles(turned(self:DrinkDef(), ang))
	m:SetupBones()
	m:DrawModel()
end

 
 
 
 
SWEP.RenderGroup = RENDERGROUP_TRANSLUCENT











local HAND_FWD = 1.1

local function drawWorld(self)
	local owner = self:GetOwner()
	local m, grip = drinkModel(self, IsValid(owner) and owner:GetModelScale() or 1)
	if not m then return end
	if not IsValid(owner) then
		m:SetPos(self:GetPos())
		m:SetAngles(self:GetAngles())
		m:SetupBones()
		m:DrawModel()
		return
	end
	local pos, ang
	local att = owner:LookupAttachment("anim_attachment_RH")
	local at = att and att > 0 and owner:GetAttachment(att)
	if at then
		pos, ang = at.Pos, Angle(at.Ang.p, at.Ang.y, at.Ang.r)
	else
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = bone and owner:GetBoneMatrix(bone)
		if not mat then return end
		 
		pos = mat:GetTranslation() + mat:GetForward() * 2.7 + mat:GetRight() * 1.7
		ang = mat:GetForward():AngleEx(-mat:GetUp())
	end
	 
	 
	local b, kind = bump(self)
	if kind == "sip" then
		local P = MRP_Boissons and MRP_Boissons.SipPose
		ang:RotateAroundAxis(ang:Right(), (P and P.tilt or 45) * b)
	end
	m:SetPos(pos + ang:Forward() * HAND_FWD - ang:Up() * grip)
	m:SetAngles(turned(self:DrinkDef(), ang))
	m:SetupBones()
	m:DrawModel()
end

function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() drawWorld(self) end

function SWEP:DrawHUD()
	local def = self:DrinkDef()
	if not def or not MRP or not MRP.Draw then return end
	local sips = self:GetSips()
	 
	local x, y = ScrW() / 2, ScrH() - MRP.SH(111)
	local text = ("%s : %d gorgée%s"):format(def.name, sips, sips > 1 and "s" or "")
	local hint = "Clic gauche : boire   Clic droit : trinquer"
	MRP.Draw.TextShadow(text, MRP.Font.HudTitle, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	MRP.Draw.TextShadow(hint, MRP.Font.HudText, x, y + MRP.LineHeight("HudTitle"), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end


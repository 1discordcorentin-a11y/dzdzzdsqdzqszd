-- oink.industries
-- lua source: addons/mrp_accessories/lua/weapons/mrp_masque_gaz/cl_init.lua
include("shared.lua")












local PIVOT_DEFAULT = Vector(1.785, -0.01, 28.565)

local model
local scaleMat, scaleVec = Matrix(), Vector(1, 1, 1)

local function pivotOf(self)
	local A = MRP_Accessories
	local item = A and A.Get and A.Get(self.MaskId)
	return item and item.pivot or PIVOT_DEFAULT
end

local function maskModel(self)
	if not IsValid(model) then
		model = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
		if not IsValid(model) then return end
		model:SetNoDraw(true)
	end
	return model
end

 
 
local function drawMask(self, at, ang, s, anchor)
	local m = maskModel(self)
	if not m then return end
	scaleVec.x, scaleVec.y, scaleVec.z = s, s, s
	scaleMat:Identity()
	scaleMat:Scale(scaleVec)
	m:EnableMatrix("RenderMultiply", scaleMat)
	local pos = LocalToWorld(-(anchor or pivotOf(self)) * s, angle_zero, at, ang)
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel()
end

local function ease(t) return t * t * (3 - 2 * t) end

 
function SWEP:MaskTravel()
	local p = self:GestureProgress()
	if p then
		if self:GetGestureOn() then
			local t = p / self.ON_AT
			return t < 1 and ease(t) or nil
		end
		return 1 - ease(p)
	end
	if self:IsWorn() then return nil end
	return 0
end

 
 
 

local HIDE = { "ValveBiped.Grenade_body", "ValveBiped.Pin" }

 
local FIST = { 1.62, -0.87, -1.0 }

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
	local t = self:MaskTravel()
	if t == nil then
		return pos - ang:Up() * 30, ang
	end
	return pos + ang:Up() * (3 * t) + ang:Right() * (-3 * t) + ang:Forward() * (-2 * t), ang
end









 
 
 
SWEP.HandGrip = {
	anchor = Vector(6.3, 0, 26.7),
	ang = Angle(0, -130, 0),
	off = Vector(0, 0, 1),
	scale = 0.85,
}

function SWEP:PostDrawViewModel(vm)
	local t = self:MaskTravel()
	if t == nil then return end

	local bone = vm:LookupBone("ValveBiped.Grenade_body")
	local mat = bone and vm:GetBoneMatrix(bone)
	if not mat then return end

	local G = self.HandGrip
	local va = vm:GetAngles()
	local fist = mat:GetTranslation() + va:Up() * FIST[1] + va:Right() * FIST[2] + va:Forward() * FIST[3]
	fist = fist + va:Forward() * G.off.x + va:Right() * G.off.y + va:Up() * G.off.z

	local _, rest = LocalToWorld(vector_origin, G.ang, vector_origin, va)

	local eye = EyeAngles()
	local face = EyePos() + eye:Forward() * 5 - eye:Up() * 1.5

	 
	 
	 
	 
	local turn = ease(math.min(1, t / 0.45))
	local lift = ease(math.Clamp((t - 0.3) / 0.7, 0, 1))

	local at = LerpVector(lift, fist, face)
	local ang = LerpAngle(turn, rest, eye)
	local anchor = LerpVector(lift, G.anchor, pivotOf(self))

	drawMask(self, at, ang, Lerp(lift, G.scale, 0.8), anchor)
end

 
 
 

 
local HAND_FWD = 1.1

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()

	if not IsValid(owner) then
		self:DrawModel()
		return
	end

	 
	if self:MaskTravel() == nil then return end

	local att = owner:LookupAttachment("anim_attachment_RH")
	local at = att and att > 0 and owner:GetAttachment(att)
	local pos, ang

	if at then
		pos, ang = at.Pos, Angle(at.Ang.p, at.Ang.y, at.Ang.r)
	else
		local b = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local mat = b and owner:GetBoneMatrix(b)
		if not mat then return end
		pos = mat:GetTranslation() + mat:GetForward() * 2.7 + mat:GetRight() * 1.7
		ang = mat:GetForward():AngleEx(-mat:GetUp())
	end

	 
	local s = owner:GetModelScale()
	drawMask(self, pos + ang:Forward() * (HAND_FWD + 3 * s) + ang:Up() * (2 * s), ang, s)
end

 
 
 

function SWEP:DrawHUD()
	if not MRP or not MRP.Draw then return end

	local x, y = ScrW() / 2, ScrH() - MRP.SH(111)
	local hint = self:IsWorn() and "Clic gauche : retirer le masque" or "Clic gauche : mettre le masque"

	MRP.Draw.TextShadow(self.PrintName, MRP.Font.HudTitle, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	MRP.Draw.TextShadow(hint, MRP.Font.HudText, x, y + MRP.LineHeight("HudTitle"), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end


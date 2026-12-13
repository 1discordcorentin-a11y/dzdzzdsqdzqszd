-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_wear.lua

















local B = MRP_Bodycam

local WEAR = {
	model   = B.Model,
	scale   = 1,
	bone    = B.ChestBone,
	led     = Vector(0.9, 0, 2.1),   
	ledSize = 2.2,
	turn    = 180,     
}

local GLOW = Material("sprites/light_glow02_add")

local cam_

local function camModel()
	if IsValid(cam_) then return cam_ end

	cam_ = ClientsideModel(WEAR.model, RENDERGROUP_OPAQUE)
	if not IsValid(cam_) then return nil end

	cam_:SetNoDraw(true)
	cam_:SetModelScale(WEAR.scale)

	return cam_
end

local function wearing(ply)
	return B.OnDuty(ply) and B.JobEquipped(ply)
end

 
 
 
 
 
function B.ChestFrame(ply, forView, leftShift, facing)
	local bone = ply:LookupBone(WEAR.bone)
	local mat = bone and ply:GetBoneMatrix(bone)
	if not mat then return nil end

	local pos, ang = LocalToWorld(B.ChestLocalPos, B.ChestLocalAng, mat:GetTranslation(), mat:GetAngles())
	local up = ang:Up()

	if forView then
		pos = pos + up * B.ViewUp + ang:Right() * (B.ChestRight - (leftShift or 0))
		ang:RotateAroundAxis(up, B.ChestYaw)

		 
		 
		 
		ang.r = 0
		ang.p = ang.p - B.ViewPitchUp   

		 
		 
		if facing and facing > 0 then
			ang.y = ang.y + math.AngleDifference(ply:EyeAngles().y + B.ChestYaw, ang.y) * facing
			ang.p = ang.p - B.LongGunPitchUp * facing
		end
	end

	return pos, ang, up
end

 
 
local wearCache = setmetatable({}, { __mode = "k" })

local function wearingNow(ply)
	local now = RealTime()
	local c = wearCache[ply]

	if c and now < c.t then return c.v end

	local v = wearing(ply)

	if c then
		c.v, c.t = v, now + 0.5
	else
		wearCache[ply] = { v = v, t = now + 0.5 }
	end

	return v
end

hook.Add("PostPlayerDraw", "MRP_Bodycam.Wear", function(ply)
	if not IsValid(ply) or not ply:Alive() or not wearingNow(ply) then return end

	 
	if B.FilmingSelf and ply == LocalPlayer() then return end
	 
	if B.LiveRendering == ply then return end

	local pos, ang, up = B.ChestFrame(ply)
	if not pos then return end

	local m = camModel()
	if not m then return end

	local model = Angle(ang.p, ang.y, ang.r)
	model:RotateAroundAxis(up, WEAR.turn)

	m:SetRenderOrigin(pos)
	m:SetRenderAngles(model)
	m:SetupBones()
	m:DrawModel()

	if ply:GetNWBool(B.NW_ON, false) and math.floor(RealTime() / (MRP.Feed.RecBlink / 2)) % 2 == 0 then
		local led = pos + ang:Forward() * WEAR.led.x - ang:Right() * WEAR.led.y + ang:Up() * WEAR.led.z
		render.SetMaterial(GLOW)
		render.DrawSprite(led, WEAR.ledSize, WEAR.ledSize, MRP.Color.Danger)
	end
end)


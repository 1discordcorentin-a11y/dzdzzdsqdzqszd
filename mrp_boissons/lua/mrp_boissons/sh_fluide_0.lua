-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/sh_fluide.lua












local B = MRP_Boissons

 
local function bodyHeight(ply)
	local _, maxs = ply:GetHull()
	return (maxs and maxs.z or 72) * ply:GetModelScale()
end

 
function B.JetOrigin(ply, kind)
	local h = bodyHeight(ply)
	local fwd = Angle(0, ply:EyeAngles().y, 0):Forward()
	if kind == "vomit" then
		return ply:EyePos() + fwd * 6 - Vector(0, 0, 4)
	end
	return ply:GetPos() + Vector(0, 0, h * 0.47) + fwd * 7
end

 
 
 
function B.IsLeaking(ply) return IsValid(ply) and ply:GetNW2Bool(B.NW_LEAK, false) end

 
function B.JetVelocity(ply, kind, t)
	local eye = ply:EyeAngles()
	local k = B.DrunkFactor(ply)
	local idx = ply:EntIndex()

	 
	local wob = 0.3 + k
	local yaw = eye.y + math.sin(t * 1.7 + idx) * 7 * wob + math.sin(t * 4.1) * 2 * wob
	local pitch

	if kind == "vomit" then
		pitch = math.Clamp(eye.p, -10, 70) * 0.5 + 28 + math.sin(t * 3) * 4
		local speed = B.VomitSpeed * (0.85 + 0.25 * math.abs(math.sin(t * 5.3)))
		return Angle(pitch, yaw, 0):Forward() * speed
	end

	 
	 
	 
	pitch = math.Clamp(eye.p, -45, 70) * 0.3 - 8 + math.sin(t * 2.3 + idx) * 3 * wob
	 
	local pressure = 0.88 + 0.12 * math.sin(t * 7.3) + 0.04 * math.sin(t * 17)
	local left = math.Clamp(B.Bladder(ply) / 15, 0.3, 1)
	return Angle(pitch, yaw, 0):Forward() * (B.PeeSpeed * pressure * left)
end

local GRAV = Vector(0, 0, 0)

 
function B.JetPoint(o, v, a)
	GRAV.z = -0.5 * B.Gravity * a * a
	return o + v * a + GRAV
end

 
 
function B.TraceJet(o, v, filter, maxAge, step)
	maxAge, step = maxAge or 1.2, step or 0.05
	local prev = o
	local tr = {}
	local data = { start = prev, endpos = prev, filter = filter, mask = MASK_SHOT_HULL, output = tr }
	for a = step, maxAge, step do
		local p = B.JetPoint(o, v, a)
		data.start, data.endpos = prev, p
		util.TraceLine(data)
		if tr.Hit then return tr, (a - step) + step * tr.Fraction end
		prev = p
	end
end


-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/cl_demarche.lua



























local B = MRP_Boissons

local RANGE = 1800

local mats = {}

local function mapFor(ent) return B.PoseMap(ent) end
local function turn(map, name, axis, deg) B.PoseTurn(mats, map, name, axis, deg) end

 
local function drinkGesture(ply)
	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep.Bump then return wep:Bump() end
	return 0
end

 
local state = {}

local function approach(cur, target, dt, speed)
	if target > cur then return math.min(target, cur + dt * speed) end
	return math.max(target, cur - dt * speed)
end

local function build(ply, count)
	local st = state[ply]
	if not st then return end
	local map = mapFor(ply)
	if not map then return end

	local now = RealTime()
	local dt = math.Clamp(now - (st.last or now), 0, 0.1)
	st.last = now

	local k = B.DrunkFactor(ply)
	local walking = B.On("walk") and k > 0 and ply:Alive() and not ply:InVehicle()
	st.drunk = approach(st.drunk or 0, walking and k or 0, dt, 1.5)
	st.pee = approach(st.pee or 0, B.IsPeeing(ply) and 1 or 0, dt, 4)
	st.vomit = approach(st.vomit or 0, B.IsVomiting(ply) and 1 or 0, dt, 5)
	local gesture, gestureKind = drinkGesture(ply)
	if st.drunk <= 0 and st.pee <= 0 and st.vomit <= 0 and gesture <= 0 then return end

	for i = 0, map.n - 1 do mats[i] = ply:GetBoneMatrix(i) end

	local yaw = ply:GetRenderAngles().y
	local fwd = Angle(0, yaw, 0):Forward()
	local right = Angle(0, yaw, 0):Right()
	local up = vector_up
	local t = now + ply:EntIndex() * 3.1
	local speed = math.Clamp(ply:GetVelocity():Length2D() / 120, 0.35, 1.2)

	 
	local spin = 0
	if st.drunk > 0.3 then
		local period = 18
		local phase = (t % period) / 1.6
		if phase < 1 then spin = math.sin(phase * math.pi * 0.5) end
		if phase < 1 then st.spinning = phase else st.spinning = nil end
	end

	local d = st.drunk
	if d > 0 then
		 
		 
		 
		 
		 
		if st.spinning then
			local ph = st.spinning
			turn(map, "ValveBiped.Bip01_Spine1", up, math.sin(ph * math.pi) * (40 + math.sin(ph * math.pi * 3) * 8) * d)
		end
		 
		local sway = (math.sin(t * 1.25 * speed) * 14 + math.sin(t * 3.1) * 4) * d
		turn(map, "ValveBiped.Bip01_Spine1", fwd, sway)
		turn(map, "ValveBiped.Bip01_Spine2", right, (8 + math.sin(t * 0.9) * 5) * d)
		turn(map, "ValveBiped.Bip01_Head1", fwd, -sway * 0.6 + math.sin(t * 1.7) * 6 * d)
		 
		local arms = st.spinning and -40 * math.sin(st.spinning * math.pi) or 0
		local swingL = math.sin(t * 2.2 * speed) * 22 * d
		local swingR = math.sin(t * 2.2 * speed + 1.4) * 22 * d
		turn(map, "ValveBiped.Bip01_L_UpperArm", right, swingL + arms * d)
		turn(map, "ValveBiped.Bip01_R_UpperArm", right, swingR + arms * d)
		turn(map, "ValveBiped.Bip01_L_UpperArm", fwd, (-12 + math.sin(t * 1.3) * 6) * d)
		turn(map, "ValveBiped.Bip01_R_UpperArm", fwd, (12 + math.sin(t * 1.5) * 6) * d)
		turn(map, "ValveBiped.Bip01_L_Forearm", right, (18 + math.sin(t * 2.9) * 10) * d)
		turn(map, "ValveBiped.Bip01_R_Forearm", right, (18 + math.sin(t * 2.6) * 10) * d)
	end

	 
	if st.pee > 0 then
		local p = st.pee
		turn(map, "ValveBiped.Bip01_Spine1", right, -10 * p)
		turn(map, "ValveBiped.Bip01_Head1", right, 18 * p)
		turn(map, "ValveBiped.Bip01_L_UpperArm", right, 25 * p)
		turn(map, "ValveBiped.Bip01_R_UpperArm", right, 25 * p)
		turn(map, "ValveBiped.Bip01_L_UpperArm", fwd, 18 * p)
		turn(map, "ValveBiped.Bip01_R_UpperArm", fwd, -18 * p)
		turn(map, "ValveBiped.Bip01_L_Forearm", up, -35 * p)
		turn(map, "ValveBiped.Bip01_R_Forearm", up, 35 * p)
	end

	 
	if st.vomit > 0 then
		local v = st.vomit
		turn(map, "ValveBiped.Bip01_Spine1", right, 32 * v)
		turn(map, "ValveBiped.Bip01_Spine2", right, 14 * v)
		turn(map, "ValveBiped.Bip01_Head1", right, 22 * v)
		turn(map, "ValveBiped.Bip01_L_UpperArm", right, 30 * v)
		turn(map, "ValveBiped.Bip01_R_UpperArm", right, 30 * v)
	end

	 
	if gesture > 0 then B.PoseDrink(mats, map, yaw, gesture, gestureKind) end

	for i = 0, map.n - 1 do
		if mats[i] then ply:SetBoneMatrix(i, mats[i]) end
		mats[i] = nil
	end
end

 
local function holdsDrink(ply)
	local wep = ply:GetActiveWeapon()
	return IsValid(wep) and wep.Bump ~= nil
end

local function wants(ply)
	return ply:Alive() and (B.DrunkFactor(ply) > 0 or B.IsPeeing(ply) or B.IsVomiting(ply) or holdsDrink(ply))
end

local nextScan = 0
hook.Add("Think", "MRP_Boissons.Demarche", function()
	for ply, st in pairs(state) do
		if not IsValid(ply) then state[ply] = nil end
	end
	local now = RealTime()
	if now < nextScan then return end
	nextScan = now + 0.25

	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local origin = lp:GetPos()
	for _, ply in player.Iterator() do
		local want = not ply:IsDormant() and wants(ply) and ply:GetPos():DistToSqr(origin) < RANGE * RANGE
		local st = state[ply]
		if want and not st then
			state[ply] = { cb = ply:AddCallback("BuildBonePositions", build) }
		elseif st and not want and (st.drunk or 0) <= 0 and (st.pee or 0) <= 0 and (st.vomit or 0) <= 0 then
			ply:RemoveCallback("BuildBonePositions", st.cb)
			state[ply] = nil
		end
	end
end)

 
for ply, st in pairs(B.DemarcheState or {}) do
	if IsValid(ply) and st.cb then ply:RemoveCallback("BuildBonePositions", st.cb) end
end
B.DemarcheState = state


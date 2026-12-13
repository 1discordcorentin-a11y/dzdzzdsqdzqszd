-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/cl_ivresse.lua




















local B = MRP_Boissons

 

local tint = Vector(1, 0.82, 0.45)   

hook.Add("RenderScreenspaceEffects", "MRP_Boissons.Ecran", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local down = B.IsDown(ply)
	local level = B.Level(ply)
	if level <= 0 and not down then return end

	local _, _, sick = B.Thresholds()
	local k = math.Clamp(level / sick, 0, 1)
	local stage = B.Stage(ply, level)
	local now = CurTime()
	local wave = 0.5 + 0.5 * math.sin(now * 0.9)

	DrawColorModify({
		["$pp_colour_addr"] = tint.x * 0.04 * k,
		["$pp_colour_addg"] = tint.y * 0.04 * k,
		["$pp_colour_addb"] = tint.z * 0.04 * k,
		["$pp_colour_brightness"] = down and -0.25 or 0,
		["$pp_colour_contrast"] = 1 + 0.06 * k,
		["$pp_colour_colour"] = 1 + 0.3 * k,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})

	if down then
		DrawMotionBlur(0.12, 0.9, 0.01)
	elseif stage >= 2 then
		DrawMotionBlur(0.18 + 0.1 * wave, 0.55 + 0.25 * k, 0.01)
	elseif stage >= 1 then
		DrawMotionBlur(0.3 + 0.1 * wave, 0.3 * k, 0.01)
	end
end)

 

 
 
local lastSway = Angle(0, 0, 0)

local function sway(t, amp)
	return Angle(
		(math.sin(t * 0.7) * 0.6 + math.sin(t * 1.9) * 0.4) * amp * 0.6,
		(math.sin(t * 0.5 + 1.3) * 0.7 + math.sin(t * 1.3) * 0.3) * amp,
		0)
end

hook.Add("CreateMove", "MRP_Boissons.Jambes", function(cmd)
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or B.IsDown(ply) then
		lastSway = Angle(0, 0, 0)
		return
	end

	local level = B.Level(ply)
	local stage = level > 0 and B.Stage(ply, level) or 0
	if stage <= 0 or not B.On("walk") then
		lastSway = Angle(0, 0, 0)
		return
	end

	local k = B.DrunkFactor(ply, level)
	local t = RealTime()

	 
	local amp = stage >= 2 and (2 + 2 * k) or 1
	local s = sway(t, amp)
	local ang = cmd:GetViewAngles()
	ang.p = math.Clamp(ang.p + (s.p - lastSway.p), -89, 89)
	ang.y = ang.y + (s.y - lastSway.y)
	cmd:SetViewAngles(ang)
	lastSway = s

	if stage < 2 then return end

	 
	 
	local fwd = cmd:GetForwardMove()
	local side = cmd:GetSideMove()
	local speed = math.max(math.abs(fwd), math.abs(side))
	if speed <= 0 then return end

	local drift = (math.sin(t * 1.1) * 0.7 + math.sin(t * 2.7 + 0.5) * 0.3) * 0.45 * k
	cmd:SetSideMove(math.Clamp(side + speed * drift, -10000, 10000))

	 
	local stumble = math.sin(t * 0.37) > 0.985 - 0.02 * k
	if stumble then
		cmd:SetForwardMove(fwd * 0.4)
		cmd:SetSideMove(cmd:GetSideMove() + speed * 0.5 * (math.sin(t * 5) > 0 and 1 or -1))
		cmd:RemoveKey(IN_SPEED)
	end
end)

 

 
hook.Add("RenderScreenspaceEffects", "MRP_Boissons.GueuleBois", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not B.InHangover(ply) or not B.On("hangover") then return end
	local left = ply:GetNW2Float(B.NW_HANGOVER, 0) - CurTime()
	local k = math.Clamp(left / 30, 0, 1)   
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 1.3)
	DrawBloom(0.55, 1.6 * k, 9, 9, 1, 1, 1, 1, 1)
	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = (0.06 + 0.03 * pulse) * k,
		["$pp_colour_contrast"] = 1 - 0.08 * k,
		["$pp_colour_colour"] = 1 - 0.25 * k,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
end)

 

 
 
 
local sleepers, nextSleepScan = {}, 0

hook.Add("PostDrawTranslucentRenderables", "MRP_Boissons.Zzz", function(depth, sky)
	if depth or sky or not MRP or not MRP.Font then return end

	local rt = RealTime()
	if rt >= nextSleepScan then
		nextSleepScan = rt + 0.25
		for ply in pairs(sleepers) do sleepers[ply] = nil end
		for _, ply in player.Iterator() do
			if B.IsAsleep(ply) then sleepers[ply] = true end
		end
	end
	if next(sleepers) == nil then return end

	local eye = EyePos()
	local now = CurTime()
	for ply in pairs(sleepers) do
		if B.IsAsleep(ply) then
			local pos = ply:GetPos()
			if pos:DistToSqr(eye) < 900 * 900 then
				local ang = (eye - pos):Angle()
				ang = Angle(0, ang.y - 90, 90)
				for i = 0, 2 do
					local ph = ((now * 0.45) + i / 3) % 1
					local p = pos + Vector(math.sin(ph * 6 + i) * 4, 0, 18 + ph * 26)
					local c = MRP.Color.OverlayText
					cam.Start3D2D(p, ang, 0.1 + ph * 0.08)
						draw.SimpleText(i == 0 and "Z" or "z", MRP.Font.HudTitle, 0, 0, Color(c.r, c.g, c.b, 255 * (1 - ph)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					cam.End3D2D()
				end
			end
		end
	end
end)


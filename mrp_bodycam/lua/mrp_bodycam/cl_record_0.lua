-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_record.lua



















local B = MRP_Bodycam

local quality = CreateClientConVar("mrp_bodycam_qualite", "2", true, false,
	"Bodycam : qualité de l'enregistrement (rang dans la liste de mrp_config, 1 la plus légère). Plus haute, plus de FPS perdus.", 1, B.MAX_QUALITIES or 6)

B.Rec = B.Rec or { segments = {} }
local R = B.Rec

 
 
 

 
 
 
local function askClock()
	R.clockAsked = SysTime()
	net.Start(B.Net.Clock)
	net.SendToServer()
end

net.Receive(B.Net.Clock, function()
	local wall = net.ReadDouble()
	local now = SysTime()

	if R.clockAsked then
		local rtt = now - R.clockAsked
		R.clockAsked = nil
		 
		if not R.clockRtt or rtt <= R.clockRtt * 1.5 then
			R.clockRtt = math.min(R.clockRtt or rtt, rtt)
			R.clockOffset = wall + rtt * 500 - now * 1000
		end
	elseif not R.clockOffset then
		R.clockOffset = wall - now * 1000
	end
end)

timer.Create("MRP_Bodycam.Clock", 30, 0, function()
	if R.on then askClock() end
end)

 
function B.ServerWallMs()
	return SysTime() * 1000 + (R.clockOffset or (os.time() * 1000 - SysTime() * 1000))
end

 
 
 

local function slots()
	return math.ceil(B.BufferSeconds() / B.SegmentSeconds) + 1
end

local function segmentName(slot)
	return "mrp_bodycam_" .. slot
end

local stampFonts = {}

local function stampFont(h)
	local size = math.Round(MRP.FontSize.Mono * B.StampScale * h / 1080)
	local name = "MRPBodycamStamp" .. size
	if not stampFonts[name] then
		surface.CreateFont(name, { font = B.StampFamily, size = size, weight = 500, antialias = true, extended = true })
		stampFonts[name] = true
	end
	return name
end

local function openSegment()
	local q = B.Quality(quality:GetInt())
	R.slot = (R.slot or 0) % slots() + 1

	local name = segmentName(R.slot)
	local writer, err = video.Record({
		container = "webm", video = "vp8", audio = "vorbis",
		quality = q.quality, bitrate = q.bitrate, fps = q.fps, lockfps = false,
		name = name, width = q.w, height = q.h,
	})

	if not writer then
		MRP.Notify("Bodycam : enregistrement impossible (" .. tostring(err) .. ")", "danger")
		return false
	end

	writer:SetRecordSound(true)

	 
	for i = #R.segments, 1, -1 do
		if R.segments[i].slot == R.slot then table.remove(R.segments, i) end
	end

	R.writer = writer
	R.q = q
	R.current = { slot = R.slot, name = name, wallStart = B.ServerWallMs(), frames = 0 }
	R.segments[#R.segments + 1] = R.current
	R.segStart = RealTime()
	R.lastFrame = RealTime()
	R.nextFrame = RealTime()

	if not R.rt or R.rtW ~= q.w or R.rtH ~= q.h then
		R.rt = GetRenderTargetEx("mrp_bodycam_rec_" .. q.w .. "x" .. q.h, q.w, q.h, RT_SIZE_NO_CHANGE,
			MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
		R.rtW, R.rtH = q.w, q.h
	end

	return true
end

 
local function flushFrame()
	if not R.pendingDt or not R.writer then return end

	render.PushRenderTarget(R.rt)
	R.writer:AddFrame(R.pendingDt, false)
	render.PopRenderTarget()
	R.pendingDt = nil
end

hook.Add("PreRender", "MRP_Bodycam.Record", flushFrame)

local function closeSegment()
	if not R.writer then return end

	flushFrame()

	R.writer:Finish()
	R.writer = nil
	R.current.wallEnd = B.ServerWallMs()
	R.current.duration = (R.current.wallEnd - R.current.wallStart) / 1000
	R.current = nil
end

 
function B.RecordedSegments()
	local out = {}
	local oldest = B.ServerWallMs() - B.BufferSeconds() * 1000
	for _, seg in ipairs(R.segments) do
		if seg.wallEnd and seg.wallEnd >= oldest then out[#out + 1] = seg end
	end
	table.sort(out, function(a, b) return a.wallStart < b.wallStart end)
	return out
end

 
 
 
local function beep(name)
	surface.PlaySound(B.Sounds[name])
end

local function start()
	 
	 
	 
	 
	if R.failUntil and RealTime() < R.failUntil then return end

	askClock()
	R.segments = {}
	R.slot = 0
	R.on = true
	R.stopping = false
	if not openSegment() then
		R.on = false
		R.failUntil = RealTime() + 30
		return
	end
	R.failUntil = nil
	R.nextReminder = RealTime() + B.ReminderSeconds
	beep("on")
end

local function finish()
	R.on = false
	R.stopping = false
	closeSegment()
	R.stoppedAt = B.ServerWallMs()
	hook.Run("MRP.Bodycam.ClientStopped", B.RecordedSegments())
end

 
local function stop()
	if R.stopping then return end
	R.stopping = true
	beep("off")
	timer.Create("MRP_Bodycam.StopTail", B.StopTail, 1, finish)
end

 
 
 

 
function B.SerialOf(ply)
	return string.format("X%08d", (tonumber(util.CRC(ply:SteamID64() or "")) or 0) % 100000000)
end

 
 
 
 
function B.StampText(wall)
	local T = MRP.Time
	local ago = B.ServerWallMs() / 1000 - wall
	local hours = T and T.HoursAgo and T.HoursAgo(math.max(ago, 0))
	local clock = hours and T.Clock(hours, true) or os.date("%H:%M:%S", wall)

	return os.date("%Y-%m-%d", wall) .. " T" .. clock
end

 
function B.DrawStamp(w, h, serial)
	local font = stampFont(h)
	local col = MRP.Color.OverlayText
	local pad = math.Round(h * 0.04)
	local line = draw.GetFontHeight(font)
	local wall = math.floor(B.ServerWallMs() / 1000)

	 
	 
	draw.SimpleText(B.StampText(wall), font, w - pad, pad, col, TEXT_ALIGN_RIGHT)
	draw.SimpleText("AXON BODY 3 " .. (serial or "X00000000"), font, w - pad, pad + line, col, TEXT_ALIGN_RIGHT)
end

hook.Add("ShouldDrawLocalPlayer", "MRP_Bodycam.Record", function()
	if B.FilmingSelf then return true end
end)

local SLOW_FRAME = 1 / 40    
local MAX_GAP = 0.25         

hook.Add("PostRender", "MRP_Bodycam.Record", function()
	if not R.on or not R.writer then return end

	local now = RealTime()
	if now < R.nextFrame then return end

	 
	 
	 
	 
	if now - R.lastFrame < MAX_GAP
		and (FrameTime() > SLOW_FRAME or (MRP.SecondViewFree and not MRP.SecondViewFree())) then
		return
	end

	 
	R.nextFrame = math.max(R.nextFrame + 1 / R.q.fps, now - 1 / R.q.fps)
	local dt = now - R.lastFrame
	R.lastFrame = now

	local me = LocalPlayer()
	













	local eyePos, eyeAng = EyePos(), EyeAngles()

	me:SetupBones()
	local shift, long, aimed = B.LeftShift(me)
	local pos, ang = B.ChestFrame(me, true, shift, B.LongGunFacing * long)
	if not pos then return end

	local w, h = R.rtW, R.rtH
	local vmfov = GetConVar("viewmodel_fov")

	render.PushRenderTarget(R.rt)
	render.RenderView({
		origin = pos, angles = ang, x = 0, y = 0, w = w, h = h,
		fov = B.CameraFOV, znear = 2, drawviewmodel = false, drawhud = false,
		dopostprocess = false, drawmonitors = false,
	})

	local vm = me:GetViewModel()
	if IsValid(vm) and me:Alive() and not me:InVehicle() and not vm:GetNoDraw() then
		 
		 
		local aim = WorldToLocal(eyePos + eyeAng:Forward() * 4096, Angle(), pos, ang)
		local dx, dy = 0, 0
		if aim.x > 1 then
			local tanH = math.tan(math.rad(B.CameraFOV / 2)) * (w / h) / (4 / 3)
			local focal = (w / 2) / tanH
			dx = math.Clamp(-aim.y / aim.x * focal, -w, w)
			dy = math.Clamp(-aim.z / aim.x * focal, -h, h) - h * B.ViewModelLift

			 
			dx = dx + w * (B.LongGunRight * long + B.AimRight * aimed)
			dy = dy - h * (B.LongGunUp * long + B.AimUp * aimed)
		end

		render.ClearDepth()
		 
		 
		 
		 
		local turn = long * aimed
		local vmAng = Angle(eyeAng.p, eyeAng.y, eyeAng.r)
		if turn > 0 then
			vmAng:RotateAroundAxis(vmAng:Up(), -B.AimVMYaw * turn)
			dx = dx + w * B.AimVMRight * turn
		end

		cam.Start({
			 
			 
			type = "3D", angles = vmAng,
			origin = eyePos - eyeAng:Up() * B.ViewModelBelow
				- eyeAng:Forward() * Lerp(turn, B.ViewModelForward, B.AimVMForward),
			fov = vmfov and vmfov:GetFloat() or 54, x = 0, y = 0, w = w, h = h, zfar = 200,
			znear = Lerp(turn, 1, B.AimVMZnear),
			 
			offcenter = { left = -dx, right = w - dx, top = dy, bottom = h + dy },
		})
		 
		local alpha = 1 - math.Clamp(B.AimFade * aimed * long, 0, 1)
		if alpha > 0.02 then
			render.SetBlend(alpha)
			vm:DrawModel()
			local hands = me:GetHands()
			if IsValid(hands) then hands:DrawModel() end
			render.SetBlend(1)
		end
		cam.End3D()
	end

	cam.Start2D()
	B.DrawStamp(w, h, R.serial)
	cam.End2D()

	render.PopRenderTarget()
	if MRP.SecondViewTake then MRP.SecondViewTake() end

	 
	 
	 
	R.pendingDt = dt

	R.current.frames = R.current.frames + 1

	if not R.stopping and now >= R.nextReminder then
		R.nextReminder = now + B.ReminderSeconds
		beep("rappel")
	end

	if now - R.segStart >= B.SegmentSeconds then
		closeSegment()
		openSegment()
	end
end)







local function aimFraction(me, wep)
	if wep.GetIronSightsProgress then
		local ok, v = pcall(wep.GetIronSightsProgress, wep)
		if ok and isnumber(v) then return math.Clamp(v, 0, 1) end
	end
	if wep.GetIronSights then
		local ok, v = pcall(wep.GetIronSights, wep)
		if ok then return v and 1 or 0 end
	end
	return me:KeyDown(IN_ATTACK2) and 1 or 0
end

function B.LeftShift(me)
	 
	 
	local long, aimed = 0, 0
	local wep = me:GetActiveWeapon()

	if IsValid(wep) and B.LongGunHoldTypes[string.lower(wep:GetHoldType() or "")] then
		long = 1
		aimed = aimFraction(me, wep)
	end

	local now = RealTime()
	local k = math.min(1, math.min(now - (R.yawAt or now), 0.25) * B.ShiftSmoothing)
	R.yawAt = now
	R.long = Lerp(k, R.long or long, long)
	R.aimed = Lerp(k, R.aimed or aimed, aimed)

	return B.LongGunShift * R.long + B.AimShift * R.aimed, R.long, R.aimed
end

 
 
hook.Add("Think", "MRP_Bodycam.Record", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local on = me:GetNWBool(B.NW_ON, false)
	if on and not R.on then
		R.serial = R.serial or B.SerialOf(me)
		start()
	elseif not on and R.on and not R.stopping then
		stop()
	end
end)

hook.Add("ShutDown", "MRP_Bodycam.Record", function()
	if R.on then finish() end
end)

 
 
 
 
 
 
 
 
 

local silence = CreateClientConVar("mrp_bodycam_silence_interface", "1", true, false,
	"Bodycam : tait les sons d'interface (sélecteur d'armes, menus) pendant l'enregistrement, pour qu'ils ne soient pas dans la vidéo.", 0, 1)

local function silencing()
	return R.on and silence:GetBool()
end

 
local UI_SCRIPTS = {
	["Player.WeaponSelectionMoveSlot"] = true,
	["Player.WeaponSelected"] = true,
	["Player.DenyWeaponSelection"] = true,
	["Player.WeaponSelectionClose"] = true,
	["Player.WeaponSelectionOpen"] = true,
}

hook.Add("EntityEmitSound", "MRP_Bodycam.SilenceUI", function(data)
	if not silencing() or data.Entity ~= LocalPlayer() then return end

	local script = data.OriginalSoundName or data.SoundName
	if UI_SCRIPTS[script] then return false end
end)

 
 
if MRP.Play and not B.PlayOriginal then
	B.PlayOriginal = MRP.Play
	MRP.Play = function(...)
		if silencing() then return end
		return B.PlayOriginal(...)
	end
end


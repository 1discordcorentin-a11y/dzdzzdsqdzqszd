-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_roulette.lua






























local C = MRP_Casino
local R = C.Roul
local D = C.Draw3D
local V = C.View
local CC = C.CroupierCl

C.RoulStates = C.RoulStates or {}
C.RoulLocal = C.RoulLocal or {}
local L = C.RoulLocal

local OP = { ADD = 1, UNDO = 2, CLEAR = 3, REBET = 4 }
local GESTURE = { CLOSE = 1, LAUNCH = 2 }

local TOP = 36.0    

 
 
local RL = MRP.CasinoStyle.Roulette    
local INK = {
	rouge = RL.rouge, noir = RL.noir, vert = RL.vert,
	line = RL.line, text = RL.text, soft = RL.soft,
	last = MRP.Color.Rarity[5],
}
local BALL = RL.Ball

 
 
 

net.Receive(C.NET.RoulState, function()
	local ent = net.ReadEntity()
	local snap = MRP.Net.ReadTable(60000)
	if not IsValid(ent) or not istable(snap) then return end

	local prev = C.RoulStates[ent]
	C.RoulStates[ent] = snap

	 
	if snap.l and (not prev or not prev.l or prev.l.t ~= snap.l.t) then
		ent.mrpBallFx = { dropped = false, lastBounce = 0, settled = false }
	end

	 
	local me = LocalPlayer()
	if IsValid(me) then
		local function mine(s)
			for _, b in ipairs(s and s.b or {}) do if b.u == me:UserID() then
				local t = 0
				for _, v in pairs(b.s or {}) do t = t + v end
				return t
			end end
			return 0
		end
		if mine(snap) ~= mine(prev) then C.Sound("Chip", ent, 60, math.random(98, 112)) end
	end
end)

hook.Add("EntityRemoved", "MRP_Casino.RoulState", function(ent) C.RoulStates[ent] = nil end)

 
 
 

local REV = 8           
local DROP = 0.55       
local SETTLE = 0.82     

 
local function ballState(ent, snap, t)
	local l = snap and snap.l
	if not l then return nil end

	local u = math.Clamp((t - l.t) / R.SPIN_TIME, 0, 1)
	local w, wspeed = R.WheelAngle(snap, t)
	local target = R.PocketAngle(l.k, w)

	 
	local lag = 360 * REV * (1 - u) ^ 2
	local phi = target + lag

	local r, hop = R.TRACK_R, 0
	if u > DROP then
		local k = math.Clamp((u - DROP) / (SETTLE - DROP), 0, 1)
		r = Lerp(1 - (1 - k) ^ 2, R.TRACK_R, R.POCKET_R + 0.2)
		 
		hop = math.abs(math.sin(k * math.pi * 5)) * 1.1 * (1 - k)
		if u > SETTLE then
			local s = (u - SETTLE) / (1 - SETTLE)
			r = R.POCKET_R + 0.2 * (1 - s)
			hop = math.abs(math.sin(s * math.pi * 3)) * 0.35 * (1 - s)
		end
	end

	local a = math.rad(phi)
	local z = R.BowlZ(r) + R.BALL_R + hop
	local pos = Vector(R.WHEEL.x + math.cos(a) * r, R.WHEEL.y + math.sin(a) * r, z)

	 
	local speed = math.abs(wspeed - 720 * REV * (1 - u) / R.SPIN_TIME)

	return pos, u, speed, hop
end

 
local function ballSounds(ent, snap, u, speed, hop)
	local fx = ent.mrpBallFx
	if not fx or not snap.l then return end

	if u < 1 then
		if not ent.mrpRollLoop then
			ent.mrpRollLoop = CreateSound(ent, C.SoundLoop.BallRoll)
			ent.mrpRollLoop:SetSoundLevel(68)
			ent.mrpRollLoop:PlayEx(0.2, 100)
		end
		local onTrack = u < DROP
		ent.mrpRollLoop:ChangePitch(math.Clamp(60 + speed / 18, 60, 160), 0.05)
		ent.mrpRollLoop:ChangeVolume(onTrack and math.Clamp(speed / 900, 0.15, 0.9) or 0, 0.15)

		if not fx.dropped and u >= DROP then
			fx.dropped = true
			C.Sound("BallDrop", ent, 72)
		end

		 
		if u > DROP and hop < 0.05 and RealTime() - fx.lastBounce > 0.18 and not fx.settled then
			fx.lastBounce = RealTime()
			C.Sound("BallBounce", ent, 66, math.random(95, 115), 0.8)
		end
	else
		if ent.mrpRollLoop then ent.mrpRollLoop:Stop() ent.mrpRollLoop = nil end
		fx.settled = true
	end
end

 
 
 

 
 
 
local LAYOUT_S = 0.02

local function layoutXY(cx, cy)
	local lx, ly = R.FromCanvas(cx, cy)
	return (ly - R.ORIGIN.y) / LAYOUT_S, (lx - R.ORIGIN.x) / LAYOUT_S
end

 
local function spotRect(s, inset)
	local x0, y0 = layoutXY(s.x - s.w / 2, s.y - s.h / 2)
	local x1, y1 = layoutXY(s.x + s.w / 2, s.y + s.h / 2)
	inset = inset or 0
	return x0 + inset, y0 + inset, x1 - x0 - inset * 2, y1 - y0 - inset * 2
end

local function drawLayout(ent, snap, hover)
	local last = snap and snap.h and snap.h[1]
	if not hover and not last then return end

	local o = ent:LocalToWorld(Vector(R.ORIGIN.x, R.ORIGIN.y, TOP + 0.04))
	local ang = ent:LocalToWorldAngles(Angle(0, 90, 0))

	cam.Start3D2D(o, ang, LAYOUT_S)
		 
		 
		if hover then
			local s = R.Spots[hover]
			if s and s.w then
				local x, y, w, h = spotRect(s, 3)
				C.UI.Box(x, y, w, h, 8, ColorAlpha(C.UI.Pal.neon, 60))
				C.UI.Ring(x, y, w, h, 8, 5, C.UI.Pal.neon)
			elseif s then
				local x, y = layoutXY(s.x, s.y)
				C.UI.Circle(x, y, 16, C.UI.Pal.neon)
				C.UI.CircleRing(x, y, 16, 3, C.UI.Pal.cream)
			end
		end

		 
		if last then
			local s = R.Spots["n" .. last]
			if s then
				local x, y, w, h = spotRect(s, 2)
				C.UI.Ring(x, y, w, h, 10, 6, C.UI.Pal.gold)
			end
		end
	cam.End3D2D()
end

 
 
 

local ringMesh
local RING_MAT = CreateMaterial("mrp_casino_rl_ring", "VertexLitGeneric", {
	["$basetexture"] = "models/modernlyrp/casino/rl_wheel",
	["$model"] = 1,
	["$nocull"] = 1,
})

 
 
 
local function buildRing()
	local g = R.RING
	local seg = R.POCKETS * 4
	local k = 1 / R.RING_UV
	local tris = {}

	local function vert(r, a, z, nx, ny, nz)
		local x, y = math.cos(a) * r, math.sin(a) * r
		return { pos = Vector(x, y, z), normal = Vector(nx, ny, nz), u = 0.5 + x * k, v = 0.5 - y * k }
	end

	for i = 0, seg - 1 do
		local a0, a1 = 2 * math.pi * i / seg, 2 * math.pi * (i + 1) / seg
		local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
		local function quad(p1, p2, p3, p4)
			tris[#tris + 1] = p1 tris[#tris + 1] = p2 tris[#tris + 1] = p3
			tris[#tris + 1] = p1 tris[#tris + 1] = p3 tris[#tris + 1] = p4
		end
		 
		quad(vert(g.inner, a0, g.floor, 0, 0, 1), vert(g.step, a0, g.floor, 0, 0, 1),
			vert(g.step, a1, g.floor, 0, 0, 1), vert(g.inner, a1, g.floor, 0, 0, 1))
		 
		quad(vert(g.step, a0, g.floor, -c0, -s0, 0), vert(g.step, a0, g.lip, -c0, -s0, 0),
			vert(g.step, a1, g.lip, -c1, -s1, 0), vert(g.step, a1, g.floor, -c1, -s1, 0))
		 
		quad(vert(g.step, a0, g.lip, -0.12 * c0, -0.12 * s0, 0.99), vert(g.outer, a0, g.rim, -0.12 * c0, -0.12 * s0, 0.99),
			vert(g.outer, a1, g.rim, -0.12 * c1, -0.12 * s1, 0.99), vert(g.step, a1, g.lip, -0.12 * c1, -0.12 * s1, 0.99))
	end

	local m = Mesh()
	m:BuildFromTriangles(tris)
	return m
end

local function drawRing(ent, w)
	ringMesh = ringMesh or buildRing()

	local center = ent:LocalToWorld(Vector(R.WHEEL.x, R.WHEEL.y, R.RING.rim))
	local light = render.GetLightColor(center)
	local mtx = Matrix()
	mtx:SetTranslation(ent:LocalToWorld(Vector(R.WHEEL.x, R.WHEEL.y, 0)))
	mtx:SetAngles(ent:LocalToWorldAngles(Angle(0, w, 0)))

	 
	 
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(light.x, light.y, light.z)
	render.SetModelLighting(BOX_TOP, math.min(light.x * 1.3, 1), math.min(light.y * 1.3, 1), math.min(light.z * 1.3, 1))
	render.SetMaterial(RING_MAT)
	cam.PushModelMatrix(mtx)
		ringMesh:Draw()
	cam.PopModelMatrix()
	render.SuppressEngineLighting(false)
end

 
 
 

 
 
local BOARD = {
	origin = Vector(-22.244, -53.91, 75.8),
	right = Vector(-0.4694, 0.8829, 0), down = Vector(0, 0, -1),
	width = 10.0, height = 19.6,
	bg = RL.BoardBg, gold = RL.BoardGold,
}

local function drawBoard(ent, snap)
	local UI, PAL = C.UI, C.UI.Pal
	local right = LocalToWorld(BOARD.right, angle_zero, vector_origin, ent:GetAngles())
	local down = LocalToWorld(BOARD.down, angle_zero, vector_origin, ent:GetAngles())
	local normal = down:Cross(right)
	normal:Normalize()
	local origin = ent:LocalToWorld(BOARD.origin)
	if (EyePos() - origin):Dot(normal) <= 0 then return end

	 
	 
	local k = MRP.S(100) / 100
	local s = BOARD.width / 256 / k
	local W, H = 256 * k, 512 * k

	cam.Start3D2D(origin + normal * 0.03, right:AngleEx(normal), s)
		 
		local x0, x1 = W * 0.07, W * 0.93
		local y0, y1 = H * 0.172, H * 0.975
		UI.Panel(x0, y0, x1 - x0, y1 - y0, 14 * k, k, { top = PAL.plumDeep, bottom = PAL.ink })

		local h = snap and snap.h or {}
		local function tone(n)
			local c = R.Color(n)
			return c == "rouge" and PAL.red or c == "vert" and PAL.green or PAL.black
		end
		 
		 
		local function column(n)
			local c = R.Color(n)
			if c == "rouge" then return x1 - 52 * k end
			if c == "vert" then return W / 2 end
			return x0 + 52 * k
		end

		local top = y0 + 22 * k
		if h[1] then
			 
			local cx, cy, r = column(h[1]), top + 40 * k, 38 * k
			UI.Circle(cx, cy, r + 4 * k, PAL.gold)
			UI.Circle(cx, cy, r, tone(h[1]))
			UI.CircleRing(cx, cy, r - 6 * k, 2 * k, ColorAlpha(PAL.cream, 120))
			UI.Text(R.Label(h[1]), MRP.Font.H1, cx, cy, PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)
		else
			UI.Text("Faites vos jeux", MRP.Font.BodyStrong, W / 2, top + 40 * k, PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)
		end

		local y = top + 98 * k
		local listBottom = H * 0.8
		for i = 2, #h do
			if y > listBottom then break end
			local cx, r = column(h[i]), 19 * k
			UI.Circle(cx, y, r, tone(h[i]))
			UI.CircleRing(cx, y, r, 2 * k, PAL.goldDeep)
			draw.SimpleText(R.Label(h[i]), MRP.Font.BodyStrong, cx, y, PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			y = y + 44 * k
		end

		 
		local py = H * 0.83
		UI.Box(x0 + 14 * k, py, x1 - x0 - 28 * k, 2 * k, 0, PAL.goldDeep)
		local mn, mc = snap and snap.mn, snap and snap.mc
		UI.Text(mn and ("NUMÉRO " .. MRP.Number(mn)) or "ROULETTE", MRP.Font.BodyStrong, W / 2, H * 0.875, PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)
		UI.Text(mc and ("CHANCES " .. MRP.Number(mc)) or "EUROPÉENNE", MRP.Font.BodyStrong, W / 2, H * 0.925, PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)
	cam.End3D2D()
end

local function drawChips(ent, snap)
	if not snap or not snap.b then return end
	local me = LocalPlayer()

	for i, b in ipairs(snap.b) do
		 
		local off = Vector(((i - 1) % 3 - 1) * 0.9, (math.floor((i - 1) / 3) % 3 - 1) * 0.9, 0)
		for id, amount in pairs(b.s or {}) do
			local s = R.Spots[id]
			if s then
				local lx, ly = R.FromCanvas(s.x, s.y)
				C.Chip.DrawStacks(ent, Vector(lx, ly, TOP) + off, amount, Vector(0, 1, 0))
			end
		end
	end
end

 
 
 
 
 
 
 
 
 
 

local TABLE_V2 = "models/modernlyrp/casino/royalace_roulette_table_v2.mdl"
local ROTOR = "models/modernlyrp/casino/royalace_roulette_rotor.mdl"
local splitReady

local function piece(ent, key, path)
	local m = ent[key]
	if IsValid(m) then return m end
	m = ClientsideModel(path, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return end
	m:SetNoDraw(true)
	ent[key] = m
	return m
end

local function dropPieces(ent)
	for _, key in ipairs({ "mrpRlTable", "mrpRlRotor" }) do
		if IsValid(ent[key]) then ent[key]:Remove() end
		ent[key] = nil
	end
end

 
local function drawSplit(ent, w)
	if splitReady == nil then
		splitReady = file.Exists(TABLE_V2, "GAME") and file.Exists(ROTOR, "GAME")
	end
	if not splitReady then return false end

	local tbl, rotor = piece(ent, "mrpRlTable", TABLE_V2), piece(ent, "mrpRlRotor", ROTOR)
	if not (tbl and rotor) then return false end

	tbl:SetPos(ent:GetPos())
	tbl:SetAngles(ent:GetAngles())
	tbl:SetupBones()
	tbl:DrawModel()

	if EyePos():DistToSqr(ent:GetPos()) < 1300 * 1300 then
		rotor:SetPos(ent:LocalToWorld(Vector(R.WHEEL.x, R.WHEEL.y, 0)))
		rotor:SetAngles(ent:LocalToWorldAngles(Angle(0, w, 0)))
		rotor:SetupBones()
		rotor:DrawModel()
	end
	return true
end

function C.RoulDraw(ent)
	local snap = C.RoulStates[ent]
	local t = CurTime()
	local w = (R.WheelAngle(snap, t))

	if not drawSplit(ent, w) then ent:DrawModel() end

	if EyePos():DistToSqr(ent:GetPos()) > 1300 * 1300 then return end

	 
	 
	local ok, err = pcall(drawRing, ent, w)
	if not ok then
		render.SuppressEngineLighting(false)
		ErrorNoHalt("[mrp_casino] cylindre : " .. tostring(err) .. "\n")
	end

	drawLayout(ent, snap, L.ent == ent and L.hover or nil)
	drawChips(ent, snap)
	drawBoard(ent, snap)

	local pos, u, speed, hop = ballState(ent, snap, t)
	if pos then
		D.Draw(D.Sphere(R.BALL_R, 10), ent, pos, nil, BALL)
		ballSounds(ent, snap, u, speed, hop)
	end
end

function C.RoulRemove(ent)
	if ent.mrpRollLoop then ent.mrpRollLoop:Stop() ent.mrpRollLoop = nil end
	dropPieces(ent)
	MRP.World.Detach(ent)
	if L.ent == ent then V.Close() end
end

 
 
 

local PHASE = {
	betting = "Faites vos jeux", closed = "Rien ne va plus", spinning = "La bille tourne", result = "Résultat",
}

local openPlayer, openCroupier

function C.RoulInit(ent)
	local actions = {
		{ label = "Jouer", icon = "star", onUse = function(e) openPlayer(e) end,
		  visible = function(e) return not CC.Holding(e) end },
	}
	for _, a in ipairs(C.CroupierActions(function(e) openCroupier(e) end)) do actions[#actions + 1] = a end

	MRP.World.Attach(ent, {
		icon = "refresh",
		title = "Roulette",
		offset = 26,
		maxDist = 280,
		speed = 3,
		select = true,    
		actions = actions,
		update = function(plate, e)
			local snap = C.RoulStates[e]
			if not snap then
				plate.subtitle = "Approchez-vous pour jouer"
				return
			end
			local parts = { PHASE[snap.p] or "" }
			if snap.h and snap.h[1] then parts[#parts + 1] = "dernier : " .. R.Label(snap.h[1]) end
			if snap.cn then parts[#parts + 1] = "croupier " .. snap.cn end
			plate.subtitle = table.concat(parts, ", ")
			if snap.dl and snap.p == "betting" then
				local left = math.max(0, snap.dl - CurTime())
				plate.progressLabel = math.ceil(left) .. " s"
				plate.progress = math.Clamp(left / C.RoulBetTime(), 0, 1)
			else
				plate.progress = nil
			end
		end,
	})
end

 
 
 

local function send(ent, op, spot, value)
	net.Start(C.NET.Roul)
		net.WriteEntity(ent)
		net.WriteUInt(op, 3)
		MRP.Net.WriteString(spot or "", 12)
		net.WriteUInt(value or 0, 16)
	net.SendToServer()
end

 
local function spotUnderCursor(ent, x, y)
	local cur = V.current
	if not cur or not cur.pos then return nil end
	 
	 
	 
	 
	local w, h = ScrW(), ScrH()
	local half = math.rad(cur.fov or 60) / 2
	local fov = math.deg(2 * math.atan(math.tan(half) * (w / h) / (4 / 3)))
	local dir = util.AimVector(cur.ang, fov, x, y, w, h)
	local planeO = ent:LocalToWorld(Vector(0, 0, TOP))
	local hit = util.IntersectRayWithPlane(cur.pos, dir, planeO, ent:GetUp())
	if not hit then return nil end
	local lp = ent:WorldToLocal(hit)
	local cx, cy = R.ToCanvas(lp.x, lp.y)
	if cx < 0 or cy < 0 or cx > R.CANVAS_W or cy > R.CANVAS_H then return nil end
	local s = R.SpotAt(cx, cy)
	return s and s.id or nil
end

local function rackRects()
	local out = {}
	local r, gap = MRP.S(26), MRP.S(12)
	local x, y0 = MRP.S(36) + r, MRP.S(170) + r
	local i = 0
	 
	local max = C.RoulMaxSpot and C.RoulMaxSpot() or math.huge
	for k = #C.Chips, 1, -1 do
		if C.Chips[k].value <= max or k == #C.Chips then
			i = i + 1
			out[#out + 1] = { x = x, y = y0 + (i - 1) * (r * 2 + gap), r = r, chip = C.Chips[k] }
		end
	end
	return out
end

local function tipRect(w, h)
	local bw, bh = MRP.S(190), MRP.S(64)
	return w - bw - MRP.S(36), h - bh - MRP.S(150), bw, bh
end

local function myBets(snap)
	local me = LocalPlayer()
	for _, b in ipairs(snap and snap.b or {}) do
		if b.u == me:UserID() then
			local t = 0
			for _, v in pairs(b.s or {}) do t = t + v end
			return t
		end
	end
	return 0
end

 
local function drawHistory(snap, w)
	local h = snap and snap.h or {}
	local r = MRP.SH(13)
	local x = w - MRP.SH(27) - r
	local y = MRP.SH(44)
	C.UI.Text("Derniers numéros", MRP.Font.HudText, w - MRP.SH(27), MRP.SH(21), C.UI.Pal.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	for i = 1, math.min(#h, 10) do
		local n = h[i]
		local col = INK[R.Color(n)]
		C.UI.Circle(x, y, r, col)
		C.UI.CircleRing(x, y, r, MRP.SH(i == 1 and 2 or 1), i == 1 and C.UI.Pal.gold or C.UI.Pal.goldDeep)
		draw.SimpleText(R.Label(n), MRP.Font.HudMicro, x, y, INK.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		x = x - r * 2 - MRP.SH(4)
	end
end

local function drawCountdown(snap, w)
	if not snap or not snap.dl then return end
	local total = snap.p == "betting" and C.RoulBetTime() or (snap.p == "spinning" and R.SPIN_TIME or 6)
	local left = math.max(0, snap.dl - CurTime())
	V.Countdown(w, left / total, left < 5, (PHASE[snap.p] or "") .. (snap.p == "betting" and (" : " .. math.ceil(left) .. " s") or ""))
end

 
 
local function betButtons(ent, snap)
	if snap and snap.p ~= "betting" then return {} end
	local list = {}
	if myBets(snap) > 0 then
		list[#list + 1] = { label = "Annuler", sub = "Le dernier jeton", act = function() send(ent, OP.UNDO) end }
		list[#list + 1] = { label = "Tout reprendre", act = function() send(ent, OP.CLEAR) end }
	elseif L.lastAt == ent then
		list[#list + 1] = { label = "Remiser", sub = "Le tour précédent", primary = true, act = function() send(ent, OP.REBET) end }
	end
	return list
end

openPlayer = function(ent)
	if V.Active() then return end
	L.ent, L.croupier = ent, false
	L.drag, L.hover, L.armed, L.btns = nil, nil, nil, nil
	L.mx, L.my = ScrW() / 2, ScrH() / 2

	 
	local eye = ent:LocalToWorld(Vector(56, -4, 98))
	local look = ent:LocalToWorld(Vector(0, -4, TOP))

	V.Open({
		kind = "roulette",
		ent = ent,
		pos = eye, ang = (look - eye):Angle(), fov = 64,

		alive = function()
			local me = LocalPlayer()
			return me:EyePos():DistToSqr(ent:WorldSpaceCenter()) <= (C.Reach.Roulette + 30) ^ 2
		end,

		onClose = function() L.ent, L.drag, L.hover, L.armed, L.btns = nil, nil, nil, nil, nil end,

		move = function(x, y)
			L.mx, L.my = x, y
			if L.drag or L.armed then L.hover = spotUnderCursor(ent, x, y) end
		end,

		press = function(code, x, y)
			local snap = C.RoulStates[ent]
			local betting = not snap or snap.p == "betting"
			if code == MOUSE_RIGHT then
				 
				if L.armed then L.armed, L.hover = nil, nil return end
				if betting and myBets(snap) > 0 then send(ent, OP.UNDO) end
				return
			end
			if code ~= MOUSE_LEFT then return end

			local btn = V.ButtonAt(L.btns, x, y)
			if btn then
				C.Sound("Chip", ent, 50, 120)
				btn.act()
				return
			end

			for _, rc in ipairs(rackRects()) do
				if (x - rc.x) ^ 2 + (y - rc.y) ^ 2 <= rc.r ^ 2 then
					L.drag = rc.chip
					L.dragAt = { x = x, y = y }
					C.Sound("Chip", ent, 55, math.random(105, 118))
					return
				end
			end

			 
			if L.armed and betting then
				local spot = spotUnderCursor(ent, x, y)
				if spot then send(ent, OP.ADD, spot, L.armed.value) end
			end
		end,

		release = function(code, x, y)
			if code ~= MOUSE_LEFT or not L.drag then return end
			local chip, at = L.drag, L.dragAt
			L.drag, L.dragAt = nil, nil
			local hover = L.hover
			L.hover = L.armed and hover or nil

			 
			if at and (x - at.x) ^ 2 + (y - at.y) ^ 2 <= MRP.S(12) ^ 2 then
				L.armed = L.armed ~= chip and chip or nil
				return
			end

			local tx, ty, tw, th = tipRect(ScrW(), ScrH())
			if CC.Of(ent) and x >= tx and x <= tx + tw and y >= ty and y <= ty + th then
				return CC.Tip(ent, chip.value)
			end

			if hover then send(ent, OP.ADD, hover, chip.value) end
		end,

		paint = function(w, h)
			local snap = C.RoulStates[ent]
			local pal = C.UI.Pal
			 
			if snap and snap.p ~= "betting" and myBets(snap) > 0 then L.lastAt = ent end

			V.Balance(w, h, "Sur le tapis : " .. C.Format(myBets(snap)))
			drawCountdown(snap, w)
			drawHistory(snap, w)

			for _, rc in ipairs(rackRects()) do
				C.Chip.Draw2D(rc.x, rc.y, rc.r, rc.chip, L.drag == rc.chip and 90 or 255)
				if L.armed == rc.chip then C.UI.CircleRing(rc.x, rc.y, rc.r + MRP.S(6), MRP.S(3), pal.neon) end
				draw.SimpleText(MRP.Number(rc.chip.value), MRP.Font.HudStrong, rc.x + rc.r + MRP.S(12), rc.y, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			 
			if CC.Of(ent) then
				local tx, ty, tw, th = tipRect(w, h)
				local over = L.drag and L.mx >= tx and L.mx <= tx + tw and L.my >= ty and L.my <= ty + th
				V.TipBox(tx, ty, tw, th, over, snap and snap.cn)
			end

			L.btns = V.LayoutButtons(w, h, betButtons(ent, snap), MRP.S(150) + MRP.S(64) + MRP.S(4))
			V.DrawButtons(L.btns, L.mx, L.my)

			if L.drag then
				C.Chip.Draw2D(L.mx, L.my, MRP.S(26), L.drag, 255)
			elseif L.armed and (not snap or snap.p == "betting") then
				C.Chip.Draw2D(L.mx + MRP.S(26), L.my + MRP.S(26), MRP.S(20), L.armed, 230)
			end

			local items
			if not snap or snap.p == "betting" then
				if L.armed then
					items = { { "Clic", "Poser " .. C.Format(L.armed.value) .. " sur une case" }, { "Clic droit", "Reposer le jeton" } }
				else
					items = { { "Clic", "Prendre un jeton" }, { "Glisser", "Un jeton sur une case, un bord ou un coin" } }
				end
				if snap and snap.mn then items[#items + 1] = { "Max", C.Format(snap.mn) .. " numéro, " .. C.Format(snap.mc or snap.mn) .. " chances" } end
			else
				items = { { "…", PHASE[snap.p] or "" } }
			end
			items[#items + 1] = { MRP.Keys.Bind("+jump"), "Quitter" }
			V.Hints(w, h, items)

			V.Pointer(L.mx, L.my, L.drag ~= nil)
		end,
	})
end

 
 
 

openCroupier = function(ent)
	if V.Active() then V.Close(true) end
	L.ent, L.croupier = ent, true
	L.press = nil
	L.mx, L.my = ScrW() / 2, ScrH() / 2

	 
	local eye = ent:LocalToWorld(Vector(-52, -20, 92))
	local look = ent:LocalToWorld(Vector(4, -12, TOP))

	V.Open({
		kind = "roulette_croupier",
		ent = ent,
		pos = eye, ang = (look - eye):Angle(), fov = 64,

		alive = function() return CC.Holding(ent) end,
		onClose = function() L.ent, L.press = nil, nil end,

		move = function(x, y) L.mx, L.my = x, y end,

		press = function(code, x, y)
			if code ~= MOUSE_LEFT then return end
			L.press = { x = x, y = y, t = RealTime() }
		end,

		release = function(code, x, y)
			if code ~= MOUSE_LEFT or not L.press then return end
			local p = L.press
			L.press = nil
			local snap = C.RoulStates[ent]
			if not snap then return end

			local dx, dy, dt = x - p.x, y - p.y, RealTime() - p.t
			local wheel = ent:LocalToWorld(Vector(R.WHEEL.x, R.WHEEL.y, R.RING.rim)):ToScreen()
			local onWheel = (p.x - wheel.x) ^ 2 + (p.y - wheel.y) ^ 2 <= MRP.S(170) ^ 2

			if snap.p == "closed" and onWheel and math.sqrt(dx * dx + dy * dy) > MRP.S(120) and dt < 0.8 then
				CC.Gesture(ent, GESTURE.LAUNCH)
			elseif snap.p == "betting" and math.abs(dx) > ScrW() * 0.25 and math.abs(dx) > math.abs(dy) * 2 and dt < 0.7 then
				CC.Gesture(ent, GESTURE.CLOSE)
			end
		end,

		paint = function(w, h)
			local snap = C.RoulStates[ent]
			drawCountdown(snap, w)
			drawHistory(snap, w)

			local total, n = 0, 0
			for _, b in ipairs(snap and snap.b or {}) do
				n = n + 1
				for _, v in pairs(b.s or {}) do total = total + v end
			end
			V.Balance(w, h, ("%d joueur(s), %s sur le tapis"):format(n, C.Format(total)))

			 
			if L.press then V.Trace(L.press.x, L.mx, L.my) end

			local items
			if not snap or snap.p == "betting" then
				items = { { "Balayer", n > 0 and "Rien ne va plus" or "Attendez les mises" } }
			elseif snap.p == "closed" then
				items = { { "Lancer", "Attrapez la roue et lancez d'un geste tournant" } }
			else
				items = { { "…", PHASE[snap.p] or "" } }
			end
			items[#items + 1] = { MRP.Keys.Bind("+jump"), "Quitter le poste" }
			V.Hints(w, h, items, "Croupier")
			V.Pointer(L.mx, L.my, L.press ~= nil)
		end,
	})
end

C.RoulOpenPlayer = function(ent) openPlayer(ent) end
C.RoulOpenCroupier = function(ent) openCroupier(ent) end

 
for _, ent in ipairs(ents.FindByClass(C.Class.Roulette)) do C.RoulInit(ent) end


-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_decor.lua




















local C = MRP_Casino
local GD = C.Geo.Decor
local GI = C.Geo.Island

local UI = C.UI
local PAL = UI.Pal
local GOLD = PAL.gold

 
 
 

local info, infoAt = {}, 0

local function money(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or (MRP.Number(n) .. " $") end

local function gather()
	if RealTime() - infoAt < 2 then return info end
	infoAt = RealTime()
	info = { bj = {}, roul = nil, poker = {}, holdem = {}, wheel = nil }

	for _, e in ipairs(ents.FindByClass(C.Class.Blackjack)) do
		local snap = C.Tables[e]
		local seated = 0
		for _, s in pairs(snap and snap.s or {}) do if (s.u or 0) > 0 then seated = seated + 1 end end
		info.bj[#info.bj + 1] = { seated = seated, seats = C.Geo.BJ.SEATS }
	end
	for _, e in ipairs(ents.FindByClass(C.Class.Roulette)) do
		local snap = C.RoulStates and C.RoulStates[e]
		if snap and snap.h and #snap.h > 0 then info.roul = snap.h break end
	end
	for _, class in ipairs({ C.Class.Poker, C.Class.Holdem }) do
		for _, e in ipairs(ents.FindByClass(class)) do
			local snap = class == C.Class.Poker and C.PokerStates[e] or C.HoldemStates[e]
			local seated = 0
			for _, s in pairs(snap and snap.s or {}) do if (s.u or 0) > 0 then seated = seated + 1 end end
			local list = class == C.Class.Poker and info.poker or info.holdem
			list[#list + 1] = { seated = seated, snap = snap }
		end
	end
	local w = ents.FindByClass(C.Class.Wheel)[1]
	if IsValid(w) then info.wheel = { prize = w:GetPrize(), name = w:GetLastName() } end

	return info
end

 
 
 
 
 
 
 
 

 
 
 
local CELL = 1.540 / 1.652

local function F(role, px)
	px = math.max(8, math.floor(px / 8 + 0.5) * 8)
	local base = (MRP.FontSize[role] or 20) * MRP.S(100) / 100 * CELL
	return MRP.FontAt(role, math.max(1.01, px / base))
end

 
 
 
 
 
local fitCache, fitCount = {}, 0

hook.Add("MRP.ScreenChanged", "MRP_Casino.DecorFit", function() fitCache, fitCount = {}, 0 end)

local function fit(text, role, px, maxW)
	local a = fitCache[role]
	if not a then a = {} fitCache[role] = a end
	local b = a[px]
	if not b then b = {} a[px] = b end
	local c = b[maxW]
	if not c then c = {} b[maxW] = c end

	local f = c[text]
	if f then return f end

	local size = px
	for _ = 1, 12 do
		local try = F(role, size)
		if MRP.TextSize(text, try) <= maxW then f = try break end
		size = size * 0.88
	end
	f = f or F(role, size)

	if fitCount >= 2000 then fitCache, fitCount = {}, 0 end
	fitCount = fitCount + 1
	c[text] = f

	return f
end







local work = Color(0, 0, 0, 0)

local function scratch(col, a)
	work.r, work.g, work.b, work.a = col.r, col.g, col.b, a
	return work
end

 
local function outlined(text, font, x, y, col, t, ax, ay)
	t = math.max(1, t)
	for dx = -1, 1 do
		for dy = -1, 1 do
			if dx ~= 0 or dy ~= 0 then draw.SimpleText(text, font, x + dx * t, y + dy * t, PAL.ink, ax or TEXT_ALIGN_CENTER, ay or TEXT_ALIGN_CENTER) end
		end
	end
	draw.SimpleText(text, font, x, y, col, ax or TEXT_ALIGN_CENTER, ay or TEXT_ALIGN_CENTER)
end

 
local function hero(text, w, cy, maxW, px)
	local font = fit(text, "Hero", px, maxW)
	local tw, th = MRP.TextSize(text, font)
	local x, y = (w - tw) / 2, cy - th / 2
	local glow = 70 + 50 * math.sin(RealTime() * 3)
	local g = math.max(2, th * 0.05)
	 
	local halo = scratch(PAL.neon, glow / 4)
	for dx = -2, 2 do
		for dy = -2, 2 do
			if math.abs(dx) + math.abs(dy) >= 2 then
				draw.SimpleText(text, font, x + dx * g, y + dy * g, halo, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end
		end
	end
	local t = math.max(2, th * 0.03)
	for dx = -1, 1 do
		for dy = -1, 1 do
			if dx ~= 0 or dy ~= 0 then draw.SimpleText(text, font, x + dx * t, y + dy * t, PAL.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
		end
	end
	MRP.Draw.TextGradient(text, font, x, y, MRP.Grad.Brand)
end

 
local function edgeHit(cx, cy, a, w, h)
	local dx, dy = math.cos(a), math.sin(a)
	local t = math.huge
	if dx > 0 then t = math.min(t, (w - cx) / dx) elseif dx < 0 then t = math.min(t, -cx / dx) end
	if dy > 0 then t = math.min(t, (h - cy) / dy) elseif dy < 0 then t = math.min(t, -cy / dy) end
	return cx + dx * t, cy + dy * t
end

local function side(x, y, w, h)
	if y <= 0.5 then return 1 elseif x >= w - 0.5 then return 2 elseif y >= h - 0.5 then return 3 end
	return 4
end

 
local function cornerBetween(x0, y0, x1, y1, w, h)
	local s0 = side(x0, y0, w, h)
	if s0 == side(x1, y1, w, h) then return nil end
	if s0 == 1 then return w, 0 elseif s0 == 2 then return w, h elseif s0 == 3 then return 0, h end
	return 0, 0
end

 
local rayTri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local rayQuad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local VIGNETTE_TOP, VIGNETTE_BOTTOM = MRP.CasinoStyle.Vignette.top, MRP.CasinoStyle.Vignette.bottom

 
local function backdrop(w, h)
	UI.Grad(0, 0, w, h, 0, PAL.plum, PAL.ink, true)
	local cx, cy = w / 2, h * 0.56
	local n = 18
	local spin = math.rad(RealTime() * 5)
	draw.NoTexture()
	surface.SetDrawColor(PAL.plumHi.r, PAL.plumHi.g, PAL.plumHi.b, 110)
	for i = 0, n - 1, 2 do
		local a0 = spin + i / n * math.pi * 2
		local a1 = spin + (i + 1) / n * math.pi * 2
		local x0, y0 = edgeHit(cx, cy, a0, w, h)
		local x1, y1 = edgeHit(cx, cy, a1, w, h)
		local kx, ky = cornerBetween(x0, y0, x1, y1, w, h)
		local poly = kx and rayQuad or rayTri
		poly[1].x, poly[1].y = cx, cy
		poly[2].x, poly[2].y = x0, y0
		if kx then
			poly[3].x, poly[3].y = kx, ky
			poly[4].x, poly[4].y = x1, y1
		else
			poly[3].x, poly[3].y = x1, y1
		end
		surface.DrawPoly(poly)
	end
	 
	UI.Fade(0, 0, w, h * 0.22, VIGNETTE_TOP, true)
	UI.Fade(0, h * 0.78, w, h * 0.22, VIGNETTE_BOTTOM, false)
end

 
 
 
local bulbCache = {}

local function bulbs(w, h)
	local byW = bulbCache[w]
	if not byW then byW = {} bulbCache[w] = byW end
	local pts = byW[h]
	if pts then return pts end

	local r = math.max(3, h * 0.011)
	local inset = h * 0.035
	local step = r * 5
	pts = {}
	local function run(x0, y0, x1, y1)
		local len = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
		local n = math.max(1, math.floor(len / step))
		for i = 0, n - 1 do pts[#pts + 1] = { x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n } end
	end
	run(inset, inset, w - inset, inset)
	run(w - inset, inset, w - inset, h - inset)
	run(w - inset, h - inset, inset, h - inset)
	run(inset, h - inset, inset, inset)

	byW[h] = pts
	return pts
end

local function marquee(w, h)
	local r = math.max(3, h * 0.011)
	local pts = bulbs(w, h)

	local t = math.floor(RealTime() * 9)
	for i, p in ipairs(pts) do
		local phase = (i + t) % 3
		local col = phase == 0 and PAL.cream or (i % 6 == 0 and PAL.neon or PAL.gold)
		local a = phase == 0 and 255 or 110
		UI.Circle(p[1], p[2], r * 1.6, scratch(col, a * 0.25))
		UI.Circle(p[1], p[2], r, scratch(col, a))
	end
end

local sparkV = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local sparkH = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

 
local function sparkles(w, h, count)
	local now = RealTime()
	draw.NoTexture()
	for i = 1, count do
		local cycle = 2.2 + (i % 5) * 0.35
		local k = math.floor((now + i * 0.37) / cycle)
		local life = ((now + i * 0.37) % cycle) / cycle
		 
		local rx = (math.sin(i * 12.9898 + k * 78.233) * 43758.5453) % 1
		local ry = (math.sin(i * 39.3467 + k * 11.135) * 24634.6345) % 1
		local x, y = w * (0.08 + rx * 0.84), h * (0.12 + ry * 0.76)
		local s = h * 0.022 * math.sin(life * math.pi)
		if s > 0.5 then
			local col = i % 3 == 0 and PAL.neon or PAL.cream
			surface.SetDrawColor(col.r, col.g, col.b, 220 * math.sin(life * math.pi))
			local v, hz = sparkV, sparkH
			v[1].x, v[1].y, v[2].x, v[2].y = x, y - s, x + s * 0.22, y
			v[3].x, v[3].y, v[4].x, v[4].y = x, y + s, x - s * 0.22, y
			surface.DrawPoly(v)
			hz[1].x, hz[1].y, hz[2].x, hz[2].y = x - s, y, x, y - s * 0.22
			hz[3].x, hz[3].y, hz[4].x, hz[4].y = x + s, y, x, y + s * 0.22
			surface.DrawPoly(hz)
		end
	end
end

 
local function frame(w, h)
	backdrop(w, h)
	sparkles(w, h, 14)
	marquee(w, h)
	outlined("THE ROYAL ACE", F("Label", h * 0.06), w / 2, h * 0.115, PAL.gold, h * 0.004)
end

local function titleText(text, w, y, h)
	local font = fit(text, "H1", h * 0.15, w * 0.8)
	outlined(text, font, w / 2, y, PAL.gold, h * 0.006)
	local tw = MRP.TextSize(text, font)
	UI.Box((w - tw) / 2, y + h * 0.085, tw, math.max(2, h * 0.008), h * 0.004, PAL.neon)
end

local function row(text, w, y, h, col, px)
	outlined(text, fit(text, "H2", px or h * 0.075, w * 0.84), w / 2, y, col or PAL.cream, h * 0.003)
end

local CHANNEL = {}

CHANNEL.jackpot = function(w, h)
	local font = fit("JACKPOT", "Hero", h * 0.2, w * 0.7)
	outlined("JACKPOT", font, w / 2, h * 0.29, PAL.gold, h * 0.007)
	row("PROGRESSIF", w, h * 0.42, h, PAL.neon, h * 0.065)
	hero(MRP.Number(C.Pot()), w, h * 0.64, w * 0.84, h * 0.3)
	row("Trois diamants sur la ligne du milieu", w, h * 0.86, h, PAL.soft, h * 0.05)
end

CHANNEL.poker = function(w, h)
	local I = gather()
	titleText("POKER", w, h * 0.26, h)
	local y = h * 0.47
	for _, t in ipairs(I.poker) do
		local snap = t.snap
		local blinds = snap and snap.bb and ("  -  blindes " .. MRP.Number(snap.sb) .. " / " .. MRP.Number(snap.bb)) or ""
		row(("Texas Hold'em : %d / %d%s"):format(t.seated, C.Geo.Poker.SEATS, blinds), w, y, h)
		y = y + h * 0.12
	end
	for _, t in ipairs(I.holdem) do
		row(("Casino Hold'em : %d / %d joueurs"):format(t.seated, C.Geo.Poker.SEATS), w, y, h)
		y = y + h * 0.12
	end
	if #I.poker + #I.holdem == 0 then row("Les tables ouvrent bientôt", w, y, h, PAL.soft) end
end

CHANNEL.tables = function(w, h)
	local I = gather()
	titleText("LES TABLES", w, h * 0.26, h)
	local y = h * 0.47
	for i, t in ipairs(I.bj) do
		row(("Blackjack %s: %d / %d places"):format(#I.bj > 1 and (i .. " ") or "", t.seated, t.seats), w, y, h)
		y = y + h * 0.12
	end
	if I.roul then
		row("Roulette, derniers numéros", w, y, h, PAL.gold, h * 0.06)
		local n = math.min(8, #I.roul)
		local r = h * 0.05
		local gap = r * 0.6
		local x = (w - (n * r * 2 + (n - 1) * gap)) / 2 + r
		local cy = y + h * 0.12
		for i = 1, n do
			local v = I.roul[i]
			local c = C.Roul.Color(v)
			UI.Circle(x, cy, r + h * 0.006, i == 1 and PAL.gold or PAL.goldDeep)
			UI.Circle(x, cy, r, c == "rouge" and PAL.red or c == "vert" and PAL.green or PAL.black)
			draw.SimpleText(C.Roul.Label(v), F("BodyStrong", r * 1.1), x, cy, PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			x = x + r * 2 + gap
		end
	end
end

CHANNEL.roue = function(w, h)
	local I = gather()
	titleText("ROUE DE LA FORTUNE", w, h * 0.26, h)
	row("Un tour gratuit par jour", w, h * 0.42, h, PAL.neon, h * 0.065)
	if I.wheel and I.wheel.name ~= "" and I.wheel.prize > 0 then
		hero(money(I.wheel.prize), w, h * 0.64, w * 0.8, h * 0.24)
		row("Dernier gagnant : " .. I.wheel.name, w, h * 0.86, h, PAL.soft, h * 0.05)
	else
		hero("ACE", w, h * 0.64, w * 0.6, h * 0.24)
		row("le gros lot, et une part du jackpot des machines", w, h * 0.86, h, PAL.soft, h * 0.05)
	end
end

local ROTATION = { "jackpot", "tables", "poker", "roue" }

CHANNEL.accueil = function(w, h)
	 
	local t = RealTime() / 8
	local page = ROTATION[math.floor(t) % #ROTATION + 1]
	local f = t % 1
	local a = math.Clamp(math.min(f / 0.08, (1 - f) / 0.08), 0, 1)
	surface.SetAlphaMultiplier(a)
	CHANNEL[page](w, h)
	surface.SetAlphaMultiplier(1)
end

 
 
 













local TV_RATE = 1 / 30
local tvCvar = CreateClientConVar("mrp_casino_tv_rt", "1", true, false,
	"TV et tableau du casino peints dans une texture partagee a 30 Hz (1) ou a chaque image (0)")

 
C.DecorRT = C.DecorRT or {}

local function channelTarget(name, w, h)
	local W, H = math.ceil(w), math.ceil(h)
	local key = name .. "_" .. W .. "x" .. H
	local t = C.DecorRT[key]
	if t then return t end

	local rtName = "mrp_casino_tv_" .. key
	local rt = GetRenderTargetEx(rtName, W, H, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE,
		bit.bor(4, 8), 0, IMAGE_FORMAT_RGBA8888)
	 
	local mat = CreateMaterial(rtName .. "_mat", "UnlitGeneric", { ["$basetexture"] = rtName })
	mat:SetTexture("$basetexture", rt)

	t = { rt = rt, mat = mat, W = W, H = H, at = 0 }
	C.DecorRT[key] = t
	return t
end

local function paintBoth(fn, w, h)
	frame(w, h)
	fn(w, h)
end

local function paintChannel(t, fn, w, h)
	render.PushRenderTarget(t.rt)
	 
	 
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
		local ok, err = pcall(paintBoth, fn, w, h)
		surface.SetAlphaMultiplier(1)
	cam.End2D()
	render.PopRenderTarget()

	if not ok then ErrorNoHalt("[mrp_casino] chaine du decor : " .. tostring(err) .. "\n") end
end

 
 
local quadTV = { { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 },
	{ x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 } }

local function blit(t, w, h)
	local u1, v1 = w / t.W, h / t.H
	local q = quadTV
	q[1].x, q[1].y, q[1].u, q[1].v = 0, 0, 0, 0
	q[2].x, q[2].y, q[2].u, q[2].v = w, 0, u1, 0
	q[3].x, q[3].y, q[3].u, q[3].v = w, h, u1, v1
	q[4].x, q[4].y, q[4].u, q[4].v = 0, h, 0, v1

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(t.mat)
	surface.DrawPoly(q)
end

 
local function drawSurface(ent, surf, name, fn)
	local right = LocalToWorld(surf.right, angle_zero, vector_origin, ent:GetAngles())
	local down = -ent:GetUp()
	local normal = down:Cross(right)
	normal:Normalize()
	local origin = ent:LocalToWorld(surf.origin)

	local toEye = EyePos() - origin
	if toEye:Dot(normal) <= 0 or toEye:LengthSqr() > 800 * 800 then return end

	 
	 
	local s = 0.1
	local w, h = surf.width / s, surf.height / s

	if tvCvar:GetBool() then
		local t = channelTarget(name, w, h)
		if RealTime() - t.at >= TV_RATE then
			t.at = RealTime()
			paintChannel(t, fn, w, h)
		end

		cam.Start3D2D(origin + normal * 0.03, right:AngleEx(normal), s)
			blit(t, w, h)
		cam.End3D2D()
		return
	end

	cam.Start3D2D(origin + normal * 0.03, right:AngleEx(normal), s)
		frame(w, h)
		fn(w, h)
	cam.End3D2D()
end

function C.DecorDraw(ent)
	ent:DrawModel()

	local screens = GD.screens[string.lower(ent:GetModel() or "")]
	if not screens then return end

	local name = GD.channels[(ent:GetSkin() or 0) + 1] or "accueil"
	if not CHANNEL[name] then name = "accueil" end

	local channel = CHANNEL[name]
	for _, surf in ipairs(screens) do drawSurface(ent, surf, name, channel) end
end

 
local BOARDS = {}
for k = 0, 3 do
	local a = math.rad(k * 90)
	local dir = Vector(math.cos(a), math.sin(a), 0)
	local right = Vector(-dir.y, dir.x, 0)
	BOARDS[k + 1] = {
		origin = dir * (GI.board.dist + 0.02) - right * (GI.board.width / 2) + Vector(0, 0, GI.board.z1),
		right = right, width = GI.board.width, height = GI.board.z1 - GI.board.z0,
	}
end

function C.IslandDraw(ent)
	ent:DrawModel()
	for _, surf in ipairs(BOARDS) do drawSurface(ent, surf, "jackpot", CHANNEL.jackpot) end
end

 
 
 

local LIGHTS = {
	{ path = "models/modernlyrp/casino/bulb_gold", pulse = true },
	{ path = "models/modernlyrp/casino/bulb_magenta", pulse = true, phase = math.pi },
	{ path = "models/modernlyrp/casino/led_magenta", pulse = true, phase = math.pi / 2 },
	{ path = "models/modernlyrp/casino/pl_marquee" },
	{ path = "models/modernlyrp/casino/royalace_letter" },
	{ path = "models/modernlyrp/casino/royalace_board" },
}

for _, l in ipairs(LIGHTS) do
	l.mat = Material(l.path)
	if l.mat and not l.mat:IsError() and l.mat.GetVector then
		 
		C.LightBase = C.LightBase or {}
		C.LightBase[l.path] = C.LightBase[l.path] or l.mat:GetVector("$selfillumtint") or Vector(1, 1, 1)
		l.base = C.LightBase[l.path]
	end
end

local nextLight, level = 0, 1

hook.Add("Think", "MRP_Casino.Lights", function()
	local now = RealTime()
	if now < nextLight then return end
	nextLight = now + 0.05

	 
	local target = C.Enabled() and 1 or 0.08
	level = level + (target - level) * 0.12

	for _, l in ipairs(LIGHTS) do
		if l.base then
			local f = level
			if l.pulse and level > 0.5 then f = level * (0.78 + 0.22 * math.sin(now * 2.2 + (l.phase or 0))) end
			l.mat:SetVector("$selfillumtint", l.base * f)
		end
	end
end)


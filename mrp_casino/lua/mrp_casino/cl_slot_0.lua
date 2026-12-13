-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_slot.lua

































local C = MRP_Casino
local S = C.Slot
local V = C.View
local G = C.Geo.Slot

local SPIN_BASE, SPIN_STEP = 1.25, 0.45    

C.SlotLocal = C.SlotLocal or { betIndex = 1 }
local L = C.SlotLocal

 
local UI = C.UI
local PAL = UI.Pal
local GOLD = PAL.gold

 
 
 

local function easeReel(x)
	 
	if x >= 1 then return 1 end
	local c1 = 1.1
	local c3 = c1 + 1
	return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

 
local function reelPositions(ent)
	local spin = C.Spins[ent]
	local n = S.StripSize
	local out = {}

	for r = 1, S.REELS do
		if not spin then
			out[r] = ent.mrpIdle and ent.mrpIdle[r] or r * 7
		else
			local t = RealTime() - spin.start
			local dur = SPIN_BASE + SPIN_STEP * (r - 1)
			local from = spin.fromPos and spin.fromPos[r] or spin.stops[r]
			local total = ((spin.stops[r] - from) % n) + n * (2 + r)
			out[r] = from + total * easeReel(math.Clamp(t / dur, 0, 1))
		end
	end

	return out
end

local function spinDone(spin)
	return RealTime() - spin.start >= SPIN_BASE + SPIN_STEP * (S.REELS - 1)
end

function C.SlotSpinning(ent)
	local spin = C.Spins[ent]
	return spin ~= nil and not spinDone(spin)
end

 
local function flashKey(ent, id)
	ent.mrpKeyFlash = { id = id, t = RealTime() }
end

 
hook.Add("MRP_Casino.Spin", "MRP_Casino.SlotFx", function(ent, spin)
	spin.stopped = {}
	spin.fromPos = ent.mrpReelPos or { spin.stops[1], spin.stops[2], spin.stops[3] }
	 
	if ent:GetGambler() ~= LocalPlayer() then
		flashKey(ent, "spin")
		C.Sound("SpinPress", ent, 72)
	end
end)

 
 
 
 
local function spinLoop(ent, spin)
	local pos = reelPositions(ent)
	local now = RealTime()
	local speed = 0

	if spin.lastPos and spin.lastT and now > spin.lastT then
		for r = 1, S.REELS do speed = speed + math.abs(pos[r] - spin.lastPos[r]) end
		speed = speed * 60 / S.REELS / (now - spin.lastT)
	end
	spin.lastPos, spin.lastT = pos, now

	if not ent.mrpSpinLoop then
		ent.mrpSpinLoop = CreateSound(ent, C.SoundLoop.ReelSpin)
		ent.mrpSpinLoop:SetSoundLevel(70)
		ent.mrpSpinLoop:PlayEx(0.1, 80)
	end

	ent.mrpSpinLoop:ChangePitch(math.Clamp(55 + speed / 14, 55, 150), 0.05)
	ent.mrpSpinLoop:ChangeVolume(math.Clamp(speed / 500, 0, 0.9), 0.05)
end

local function stopLoop(ent)
	if ent.mrpSpinLoop then
		ent.mrpSpinLoop:Stop()
		ent.mrpSpinLoop = nil
	end
end

hook.Add("Think", "MRP_Casino.SlotFx", function()
	for ent, spin in pairs(C.Spins) do
		if IsValid(ent) and spin.stopped then
			local t = RealTime() - spin.start

			if not spin.announced then spinLoop(ent, spin) end

			for r = 1, S.REELS do
				if not spin.stopped[r] and t >= SPIN_BASE + SPIN_STEP * (r - 1) then
					spin.stopped[r] = true
					C.Sound("ReelStop", ent, 72, 92 + r * 6)
				end
			end

			if not spin.announced and spinDone(spin) then
				spin.announced = true
				spin.doneAt = RealTime()
				stopLoop(ent)

				 
				local mult = spin.bet > 0 and spin.win / spin.bet or 0
				if spin.jackpot then
					C.Sound("Jackpot", ent, 90)
					C.MusicDuckUntil = RealTime() + 9
				elseif mult >= 15 then
					C.Sound("BigWin", ent, 80)
					C.MusicDuckUntil = RealTime() + 5
				elseif mult >= 1 then
					C.Sound("Win", ent, 72, math.Clamp(92 + mult * 2, 92, 115))
				end
			end
		elseif not IsValid(ent) then
			C.Spins[ent] = nil
		end
	end
end)

 
 
 

local RT_SIZE = 1024

 
C.SlotRT = C.SlotRT or {}

local function screenTarget(name)
	local s = C.SlotRT[name]
	if s then
		s.matName = s.matName or (name .. "_mat")    
		return s
	end

	local rt = GetRenderTargetEx(name, RT_SIZE, RT_SIZE, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE,
		bit.bor(4, 8), 0, IMAGE_FORMAT_RGBA8888)
	 
	local mat = CreateMaterial(name .. "_mat", "UnlitGeneric", { ["$basetexture"] = name, ["$nocull"] = 1 })
	mat:SetTexture("$basetexture", rt)

	s = { rt = rt, mat = mat, matName = name .. "_mat", at = 0 }
	C.SlotRT[name] = s
	return s
end








local function paint(target, aspect, fn)
	local k = MRP.S(100) / 100
	local ch = RT_SIZE / aspect

	render.PushRenderTarget(target.rt)
	render.Clear(0, 0, 0, 255, true, true)
	cam.Start2D()
		local m = Matrix()
		m:Scale(Vector(1 / k, (RT_SIZE / ch) / k, 1))
		cam.PushModelMatrix(m, true)
			local ok, err = pcall(fn, RT_SIZE * k, ch * k, k)
		cam.PopModelMatrix()
	cam.End2D()
	render.PopRenderTarget()

	if not ok then ErrorNoHalt("[mrp_casino] ecran de la machine : " .. tostring(err) .. "\n") end
end

 
 
 
local FONT_BOOST = 1.45

local function font(role, size)
	 
	return MRP.FontAt(role, size * FONT_BOOST / (MRP.FontSize[role] or 20))
end

 
local function fitFont(text, maxW, sizes, role)
	for _, size in ipairs(sizes) do
		local f = font(role, size)
		if MRP.TextSize(text, f) <= maxW then return f end
	end
	return font(role, sizes[#sizes])
end

 
local function blink(rate, phase) return math.floor(RealTime() * rate + (phase or 0)) % 2 == 0 end

 
local function freshWin(spin, within)
	if not spin or not spin.doneAt then return false end
	if RealTime() - spin.doneAt > (within or 6) then return false end
	return spin.win > 0 or spin.jackpot
end

 
 
local SYMBOLS = Material(C.Mat.Symbols, "smooth mips")

 
local function drawSymbol(idx, x, y, size, alpha, top, bottom)
	local sym = S.Symbols[idx]
	if not sym then return end

	top, bottom = top or y, bottom or (y + size)
	local y0, y1 = math.max(y, top), math.min(y + size, bottom)
	if y1 <= y0 then return end

	if SYMBOLS:IsError() then
		UI.Box(x, y0, size, y1 - y0, 0, PAL.plumHi)
		if y0 == y and y1 == y + size then
			draw.SimpleText(sym.name:sub(1, 1):upper(), MRP.Font.BodyStrong, x + size / 2, y + size / 2, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		return
	end

	local i = idx - 1
	local u, v = (i % 4) * 0.25, math.floor(i / 4) * 0.5
	local v0 = v + (y0 - y) / size * 0.5
	local v1 = v + (y1 - y) / size * 0.5
	surface.SetMaterial(SYMBOLS)
	surface.SetDrawColor(255, 255, 255, alpha or 255)
	surface.DrawTexturedRectUV(x, y0, size, y1 - y0, u, v0, u + 0.25, v1)
end

 
 
 

 
 
local PAYTABLE = {
	{ icons = { 6, 6, 6 }, reason = "Jackpot", jackpot = true },
	{ icons = { 5, 5, 5 }, reason = "Trois Sept" },
	{ icons = { 4, 4, 4 }, reason = "Trois BAR" },
	{ icons = { 3, 3, 3 }, reason = "Trois Cloche" },
	{ icons = { 2, 2, 2 }, reason = "Trois Citron" },
	{ text = "BAR et 7 mêlés", reason = "BAR et Sept", mult = S.Pay.mixedHigh },
	{ icons = { 1, 1, 1 }, reason = "Trois Cerise" },
	{ icons = { 1, 1 }, reason = "Deux cerises", mult = S.Pay.twoCherries },
	{ icons = { 1 }, reason = "Cerise", mult = S.Pay.firstCherry },
}

local function payMult(row)
	if row.mult then return row.mult end
	local sym = S.Symbols[row.icons[1]]
	return sym and sym.three or 0
end

local function drawCounter(x, y, w, h, k, label, value, lit)
	UI.Panel(x, y, w, h, 14 * k, k, lit and { edge = PAL.neon } or nil)
	draw.SimpleText(label, font("Label", 24), x + w / 2, y + 30 * k, PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local f = fitFont(value, w - 30 * k, { 62, 54, 46, 38 }, "MoneyLarge")
	UI.Text(value, f, x + w / 2, y + h * 0.63, lit and PAL.neon or PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)
end

local function winReason(spin)
	return select(2, S.Evaluate(S.SymbolAt(1, spin.stops[1]), S.SymbolAt(2, spin.stops[2]), S.SymbolAt(3, spin.stops[3])))
end

 
local function drawReels(ent, pos, x, y, w, h, k, won)
	local gap = 16 * k
	local cw = (w - gap * 2) / 3
	local cell = h / 3
	local size = math.min(cw, cell) * 0.86
	local lineY = y + h / 2

	for r = 1, S.REELS do
		local rx = x + (r - 1) * (cw + gap)
		 
		UI.Grad(rx, y, cw, h, 8 * k, MRP.CasinoStyle.Slot.ReelTop, MRP.CasinoStyle.Slot.ReelBottom, true)

		local p = pos[r]
		local base = math.floor(p)
		for j = base - 2, base + 2 do
			local idx = S.SymbolAt(r, j)
			local cy = lineY - (j - p) * cell
			drawSymbol(idx, rx + (cw - size) / 2, cy - size / 2, size, 255, y, y + h)
		end

		 
		UI.Fade(rx, y, cw, 30 * k, MRP.CasinoStyle.Slot.ReelShade, true)
		UI.Fade(rx, y + h - 30 * k, cw, 30 * k, MRP.CasinoStyle.Slot.ReelShade, false)
		UI.Ring(rx, y, cw, h, 8 * k, 3 * k, PAL.goldDeep)

		 
		if won and blink(4) then
			UI.Ring(rx + 6 * k, lineY - cell / 2 + 4 * k, cw - 12 * k, cell - 8 * k, 10 * k, 6 * k, PAL.neon)
		end
	end

	 
	local lineCol = won and PAL.neon or ColorAlpha(PAL.red, 210)
	UI.Box(x - 6 * k, lineY - 2 * k, w + 12 * k, 4 * k, 2 * k, lineCol)
	 
	draw.NoTexture()
	surface.SetDrawColor(PAL.gold)
	surface.DrawPoly({ { x = x - 30 * k, y = lineY - 14 * k }, { x = x - 8 * k, y = lineY }, { x = x - 30 * k, y = lineY + 14 * k } })
	surface.DrawPoly({ { x = x + w + 30 * k, y = lineY + 14 * k }, { x = x + w + 8 * k, y = lineY }, { x = x + w + 30 * k, y = lineY - 14 * k } })
end

local function drawPaytable(x, y, w, h, k, hotReason)
	local rows = 5
	local gap = 14 * k
	local colW = (w - gap) / 2
	local rh = h / rows
	local icon = math.min(rh - 16 * k, 64 * k)
	local multFont = font("H1", 38)

	for i, row in ipairs(PAYTABLE) do
		local col = i <= rows and 0 or 1
		local rx = x + col * (colW + gap)
		local ry = y + ((i - 1) % rows) * rh
		local hot = hotReason == row.reason

		if hot then
			if blink(5) then UI.Box(rx, ry + 3 * k, colW, rh - 6 * k, 10 * k, ColorAlpha(PAL.neon, 90)) end
		elseif i % 2 == 1 then
			UI.Box(rx, ry + 3 * k, colW, rh - 6 * k, 10 * k, ColorAlpha(PAL.plumHi, 160))
		end

		local cy = ry + rh / 2
		if row.icons then
			for n = 1, 3 do
				local ix = rx + 14 * k + (n - 1) * (icon + 8 * k)
				if row.icons[n] then
					drawSymbol(row.icons[n], ix, cy - icon / 2, icon)
				else
					 
					draw.SimpleText("-", multFont, ix + icon / 2, cy, PAL.soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		else
			draw.SimpleText(row.text, font("BodyStrong", 28), rx + 18 * k, cy, PAL.cream, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local tx = rx + colW - 18 * k
		if row.jackpot then
			local jf = font("H1", 34)
			local jw, jh = MRP.TextSize("JACKPOT", jf)
			UI.Text("JACKPOT", jf, tx, cy, PAL.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, k)
		else
			draw.SimpleText("×" .. payMult(row), multFont, tx, cy, PAL.cream, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	 
	local rx, ry = x + colW + gap, y + (rows - 1) * rh
	draw.SimpleText("Une ligne : celle du milieu", font("Small", 22), rx + colW / 2, ry + rh / 2, PAL.soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintMain(ent, pos)
	local spin = C.Spins[ent]
	local gambler = ent:GetGambler()
	local mine = gambler == LocalPlayer()
	local won = freshWin(spin)
	local help = mine and L.ent == ent and L.help

	local theme = G.themes[(ent:GetSkin() or 0) + 1] or G.themes[1]

	return function(w, h, k)
		UI.Grad(0, 0, w, h, 0, PAL.plum, PAL.ink, true)

		 
		 
		local pad = 34 * k
		local head = 92 * k
		UI.Grad(0, 0, w, head, 0, PAL.plumHi, PAL.plum, true)
		UI.Box(0, head - 4 * k, w, 3 * k, 0, PAL.gold)
		UI.Box(0, head + 3 * k, w, 1 * k, 0, PAL.goldDeep)
		UI.Text(help and "TABLE DES GAINS" or string.upper(theme), font("H1", 46), w / 2, head / 2 - 2 * k, PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)

		 
		local bets = C.SlotBets()
		local bet = mine and (bets[L.betIndex] or bets[1]) or (spin and spin.bet or bets[1])
		local credits = mine and MRP.Number(C.Me.chips) or (IsValid(gambler) and "OCCUPÉE" or "LIBRE")
		local gain = spin and spin.doneAt and (spin.jackpot and "JACKPOT" or MRP.Number(spin.win)) or "0"

		local foot = 84 * k
		local ch = 160 * k
		local cy = h - foot - ch - 14 * k
		local cgap = 14 * k
		local cw = (w - 2 * pad - 2 * cgap) / 3
		drawCounter(pad, cy, cw, ch, k, mine and "CRÉDITS" or "MACHINE", credits, false)
		drawCounter(pad + cw + cgap, cy, cw, ch, k, "MISE", MRP.Number(bet), false)
		drawCounter(pad + (cw + cgap) * 2, cy, cw, ch, k, "GAIN", gain, won and blink(5))

		 
		local top = head + 22 * k
		local bottom = cy - 22 * k
		if help then
			drawPaytable(pad, top, w - 2 * pad, bottom - top, k, won and winReason(spin) or nil)
		else
			drawReels(ent, pos, pad + 30 * k, top, w - 2 * pad - 60 * k, bottom - top, k, won)
		end

		 
		 
		local hint
		if mine then
			if help then hint = "HELP : retour aux rouleaux"
			elseif C.SlotSpinning(ent) then hint = "Bonne chance"
			else hint = "Appuyez sur SPIN" end
		elseif IsValid(gambler) then
			hint = "Machine occupée"
		else
			hint = "Touche Utiliser : jouer"
		end
		 
		 
		UI.Action(0, h - foot, w, foot, 0, k)
		draw.SimpleText(hint, font("BodyStrong", 38), w / 2, h - foot / 2, PAL.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 

 
local THEME_KEYS = { "royal7", "pharaoh", "dragon", "ocean", "goldrush" }
local posters = {}

local function poster(skin)
	if posters[skin] ~= nil then return posters[skin] or nil end

	local key = THEME_KEYS[skin + 1]
	local src = key and Material("models/modernlyrp/casino/slot_" .. key .. "_top")
	local tex = src and not src:IsError() and src.GetTexture and src:GetTexture("$basetexture")
	if not tex or not tex.IsError or tex:IsError() then
		posters[skin] = false
		return nil
	end

	local mat = CreateMaterial("mrp_casino_slottop_src_" .. skin, "UnlitGeneric", { ["$basetexture"] = tex:GetName() })
	mat:SetTexture("$basetexture", tex)
	posters[skin] = mat
	return mat
end

local function paintTop(skin)
	return function(w, h, k)
		local src = poster(skin)
		if src then
			surface.SetMaterial(src)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(0, 0, w, h)
		else
			UI.Grad(0, 0, w, h, 0, PAL.plum, PAL.ink, true)
		end

		 
		 
		local y0, y1 = G.topJackpotV[1] * h, G.topJackpotV[2] * h
		local x0, x1 = 36 * k, w - 36 * k
		UI.Panel(x0, y0, x1 - x0, y1 - y0, 18 * k, 1.6 * k, { top = PAL.plumDeep, bottom = PAL.ink, edge = PAL.neon })

		local lf = font("H1", 36)
		UI.Text("JACKPOT PROGRESSIF", lf, w / 2, y0 + 40 * k, PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, k)

		 
		local pot = MRP.Number(C.Pot())
		local pf = fitFont(pot, x1 - x0 - 60 * k, { 92, 80, 70, 60 }, "Hero")
		local aw, ah = MRP.TextSize(pot, pf)
		MRP.Draw.TextGradient(pot, pf, (w - aw) / 2, (y0 + 80 * k + y1) / 2 - ah / 2, MRP.Grad.Brand)
	end
end

 
 
 








local screenMeshes = {}

local function screenMesh(name, profile)
	if screenMeshes[name] then return screenMeshes[name] end

	local half = G.screenWidth / 2
	local lift = G.screenLift
	local rows = {}

	for i, row in ipairs(profile) do
		 
		local prev, nxt = profile[math.max(1, i - 1)], profile[math.min(#profile, i + 1)]
		local tx, tz = nxt[1] - prev[1], nxt[2] - prev[2]
		local len = math.sqrt(tx * tx + tz * tz)
		local nx, nz = -tz / len, tx / len
		if nx < 0 then nx, nz = -nx, -nz end
		rows[i] = { x = row[1] + nx * lift, z = row[2] + nz * lift, v = row[3], n = Vector(nx, 0, nz) }
	end

	local tris = {}
	local function vert(r, y, u) return { pos = Vector(r.x, y, r.z), normal = r.n, u = u, v = r.v } end
	for i = 1, #rows - 1 do
		local a, b = rows[i], rows[i + 1]
		tris[#tris + 1] = vert(a, -half, 0) tris[#tris + 1] = vert(a, half, 1) tris[#tris + 1] = vert(b, half, 1)
		tris[#tris + 1] = vert(a, -half, 0) tris[#tris + 1] = vert(b, half, 1) tris[#tris + 1] = vert(b, -half, 0)
	end

	local m = Mesh()
	m:BuildFromTriangles(tris)
	screenMeshes[name] = m
	return m
end

local mtx = Matrix()

local function drawScreen(ent, name, profile, target)
	mtx:Identity()
	mtx:SetTranslation(ent:GetPos())
	mtx:SetAngles(ent:GetAngles())

	render.SetMaterial(target.mat)
	cam.PushModelMatrix(mtx)
		screenMesh(name, profile):Draw()
	cam.PopModelMatrix()
end

local MAIN_RATE, TOP_RATE = 1 / 30, 0.5









local IDLE_RATE = 0.5

local function slotBusy(ent)
	return C.SlotSpinning(ent) or freshWin(C.Spins[ent]) or IsValid(ent:GetGambler())
end

local function topTarget(skin)
	local t = screenTarget("mrp_casino_slottop_" .. skin)
	if RealTime() - t.at >= TOP_RATE then
		t.at = RealTime()
		paint(t, G.topAspect, paintTop(skin))
	end
	return t
end

 
local DECK_S = 0.02

local function keyRect(key)
	return key.y0, G.keysX[1], key.y1 - key.y0, G.keysX[2] - G.keysX[1]
end

local function drawDeck(ent)
	local mine = ent:GetGambler() == LocalPlayer() and L.ent == ent
	local flash = ent.mrpKeyFlash
	local hot = flash and RealTime() - flash.t < 0.25 and flash.id or nil

	if not mine and not hot then return end

	local function at(ly, lx) return ly / DECK_S, lx / DECK_S end

	cam.Start3D2D(ent:LocalToWorld(Vector(0, 0, G.deckZ + 0.03)), ent:LocalToWorldAngles(Angle(0, 90, 0)), DECK_S)
		for _, key in ipairs(G.keys) do
			local y, x, w, h = keyRect(key)
			local px, py = at(y, x)
			local pw, ph = w / DECK_S, h / DECK_S
			if hot == key.id then
				UI.Box(px, py, pw, ph, 12, MRP.CasinoStyle.Slot.Hot)
			elseif mine and L.hoverKey == key.id then
				UI.Ring(px - 4, py - 4, pw + 8, ph + 8, 14, 6, PAL.gold)
			end
		end
	cam.End3D2D()

	cam.Start3D2D(ent:LocalToWorld(Vector(0, 0, G.spin.z + 0.03)), ent:LocalToWorldAngles(Angle(0, 90, 0)), DECK_S)
		local cx, cy = at(G.spin.y, G.spin.x)
		local r = G.spinRadius / DECK_S
		if hot == "spin" then
			UI.Circle(cx, cy, r, MRP.CasinoStyle.Slot.Hot)
		elseif mine and not C.SlotSpinning(ent) then
			 
			local pulse = r + 10 + math.sin(RealTime() * 4) * 8
			local hover = L.hoverKey == "spin"
			UI.CircleRing(cx, cy, pulse, hover and 10 or 6, hover and PAL.neon or PAL.gold)
		end
	cam.End3D2D()
end

function C.SlotDraw(ent)
	local pos = reelPositions(ent)
	ent.mrpReelPos = pos

	 
	local toEye = EyePos() - ent:LocalToWorld(G.reelCenter)
	local near = toEye:Dot(ent:GetForward()) > 0 and toEye:LengthSqr() < 900 * 900

	local main = ent.mrpMainRT
	if near then
		main = main or screenTarget("mrp_casino_slot_" .. ent:EntIndex())
		ent.mrpMainRT = main
		if RealTime() - main.at >= (slotBusy(ent) and MAIN_RATE or IDLE_RATE) then
			main.at = RealTime()
			paint(main, G.mainAspect, paintMain(ent, pos))
		end
	end

	 
	if not ent:GetNW2Bool("mrp_casino.embedded") then ent:DrawModel() end

	 
	if main then
		drawScreen(ent, "main", G.mainProfile, main)
		local top = near and topTarget(ent:GetSkin() or 0) or C.SlotRT["mrp_casino_slottop_" .. (ent:GetSkin() or 0)]
		if top then drawScreen(ent, "top", G.topProfile, top) end
	end

	if near then drawDeck(ent) end
end

 
 
 

local function sendSeat(ent, take)
	net.Start(C.NET.SlotSeat)
		net.WriteEntity(ent)
		net.WriteBool(take)
	net.SendToServer()
end

 
 
C.SlotEnts = C.SlotEnts or {}

function C.SlotInit(ent)
	C.SlotEnts[ent] = true
	ent.mrpIdle = { math.random(1, S.StripSize), math.random(1, S.StripSize), math.random(1, S.StripSize) }
	 
	 
	MRP.World.Detach(ent)
end

function C.SlotRemove(ent)
	C.SlotEnts[ent] = nil
	stopLoop(ent)
	MRP.World.Detach(ent)
	if L.ent == ent then V.Close() end
end

 
 
 

local function currentBet()
	local bets = C.SlotBets()
	L.betIndex = math.Clamp(L.betIndex or 1, 1, #bets)
	return bets[L.betIndex], bets
end

 
local function chipRects()
	local _, bets = currentBet()
	local r = MRP.S(26)
	local gap = MRP.S(12)
	local x = MRP.S(36) + r
	local y0 = MRP.S(170) + r
	local out = {}
	for i, v in ipairs(bets) do
		out[i] = { x = x, y = y0 + (i - 1) * (r * 2 + gap), r = r, value = v }
	end
	return out
end

local function chipFor(value)
	local best = C.Chips[#C.Chips]
	for _, chip in ipairs(C.Chips) do
		if value >= chip.value then return chip end
	end
	return best
end

 
local function aimRay(x, y)
	local cur = V.current
	if not cur or not cur.pos then return nil end
	 
	 
	local w, h = ScrW(), ScrH()
	local half = math.rad(cur.fov or 60) / 2
	local fov = math.deg(2 * math.atan(math.tan(half) * (w / h) / (4 / 3)))
	return cur.pos, util.AimVector(cur.ang, fov, x, y, w, h)
end

 
local function keyAt(ent, x, y)
	local from, dir = aimRay(x, y)
	if not from then return nil end
	local up = ent:GetUp()

	local hit = util.IntersectRayWithPlane(from, dir, ent:LocalToWorld(G.spin), up)
	if hit then
		local lp = ent:WorldToLocal(hit)
		if (lp.x - G.spin.x) ^ 2 + (lp.y - G.spin.y) ^ 2 <= (G.spinRadius + 0.4) ^ 2 then return "spin" end
	end

	hit = util.IntersectRayWithPlane(from, dir, ent:LocalToWorld(Vector(0, 0, G.deckZ)), up)
	if not hit then return nil end
	local lp = ent:WorldToLocal(hit)
	if lp.x < G.keysX[1] - 0.3 or lp.x > G.keysX[2] + 0.3 then return nil end
	for _, key in ipairs(G.keys) do
		if lp.y >= key.y0 - 0.3 and lp.y <= key.y1 + 0.3 then return key.id end
	end
end

local function setBet(ent, i)
	local _, bets = currentBet()
	i = math.Clamp(i, 1, #bets)
	if i ~= L.betIndex then C.Sound("Chip", ent, 55, math.random(100, 112)) end
	L.betIndex = i
end

local function spin(ent)
	if C.SlotSpinning(ent) then return end
	L.help = false
	flashKey(ent, "spin")
	C.Sound("SpinPress", ent, 72)
	net.Start(C.NET.SlotSpin)
		net.WriteEntity(ent)
		net.WriteUInt(L.betIndex, 4)
	net.SendToServer()
end

local function press(ent, id)
	if not id then return end

	if id == "spin" then return spin(ent) end

	flashKey(ent, id)
	C.Sound("Button", ent, 60, math.random(132, 142))

	if id == "cashout" then
		sendSeat(ent, false)
		return V.Close()
	end

	if id == "help" or id == "lines" then
		L.help = not L.help
		return
	end

	 
	if C.SlotSpinning(ent) then return end
	local _, bets = currentBet()
	if id == "betdown" then setBet(ent, L.betIndex - 1)
	elseif id == "betup" then setBet(ent, L.betIndex + 1)
	elseif id == "maxbet" then setBet(ent, #bets) end
end

local function openView(ent)
	L.ent = ent
	L.help = false
	L.hoverKey = nil
	L.mx, L.my = ScrW() / 2, ScrH() / 2

	local eye = ent:LocalToWorld(G.eye)
	local look = ent:LocalToWorld(G.look)

	V.Open({
		kind = "slot",
		ent = ent,
		pos = eye, ang = (look - eye):Angle(), fov = G.fov,

		alive = function() return ent:GetGambler() == LocalPlayer() end,

		quit = function()
			sendSeat(ent, false)
			V.Close()
		end,

		onClose = function()
			if IsValid(ent) and ent:GetGambler() == LocalPlayer() then sendSeat(ent, false) end
			L.ent, L.help, L.hoverKey = nil, false, nil
		end,

		move = function(x, y)
			L.mx, L.my = x, y
			L.hoverKey = keyAt(ent, x, y)
		end,

		wheel = function(d)
			if C.SlotSpinning(ent) then return end
			setBet(ent, L.betIndex + (d > 0 and 1 or -1))
		end,

		press = function(code, x, y)
			if code ~= MOUSE_LEFT then return end

			for i, c in ipairs(chipRects()) do
				if (x - c.x) ^ 2 + (y - c.y) ^ 2 <= c.r ^ 2 then
					if not C.SlotSpinning(ent) then setBet(ent, i) end
					return
				end
			end

			press(ent, keyAt(ent, x, y))
		end,

		paint = function(w, h)
			V.Balance(w, h, "Jackpot : " .. C.Format(C.Pot()))

			 
			local cur = currentBet()
			for i, c in ipairs(chipRects()) do
				local sel = i == L.betIndex
				if sel then
					 
					local rr = c.r + MRP.S(5)
					UI.CircleRing(c.x, c.y, rr, MRP.S(2), PAL.gold)
				end
				C.Chip.Draw2D(c.x, c.y, c.r, chipFor(c.value), sel and 255 or 170)
				UI.Text(C.Format(c.value), MRP.Font.HudStrong, c.x + c.r + MRP.S(14), c.y, sel and PAL.gold or PAL.soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			 
			local sp = C.Spins[ent]
			if sp and sp.doneAt and sp.win > 0 then
				local t = RealTime() - sp.doneAt
				if t < 3.5 then
					local a = math.Clamp(3.5 - t, 0, 1)
					local rise = MRP.S(30) * math.min(t, 1)
					local text = sp.jackpot and ("JACKPOT  +" .. MRP.Number(sp.win)) or ("+" .. MRP.Number(sp.win))
					local f = sp.jackpot and MRP.Font.Display or MRP.Font.HudNumber
					local tw, th = MRP.TextSize(text, f)
					surface.SetAlphaMultiplier(a)
					 
					MRP.Draw.TextGradient(text, f, (w - tw) / 2, h * 0.2 - rise - th / 2, MRP.Grad.Brand)
					surface.SetAlphaMultiplier(1)
				end
			end

			 
			local items
			if C.SlotSpinning(ent) then
				items = { { "…", "Les rouleaux tournent" } }
			else
				items = {
					{ "SPIN", "Jouer " .. C.Format(cur) },
					{ "BET", "Mise : molette ou touches" },
					{ "HELP", L.help and "Retour aux rouleaux" or "Table des gains" },
					{ MRP.Keys.Bind("+jump"), "Se lever" },
				}
			end
			V.Hints(w, h, items)

			V.Pointer(L.mx, L.my, L.hoverKey ~= nil)
		end,
	})
end

 
 
hook.Add("Think", "MRP_Casino.SlotView", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	if L.ent then
		if not IsValid(L.ent) or L.ent:GetGambler() ~= me then V.Close() end
		return
	end

	if V.Active() then return end

	for ent in pairs(C.SlotEnts) do
		if not IsValid(ent) then
			C.SlotEnts[ent] = nil
		elseif ent:GetGambler() == me then
			openView(ent)
			return
		end
	end
end)

 
for _, ent in ipairs(ents.FindByClass(C.Class.Slot)) do C.SlotInit(ent) end


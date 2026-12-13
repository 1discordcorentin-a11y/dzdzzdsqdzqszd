-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_blackjack.lua




































local C = MRP_Casino
local K = C.Cards
local D = C.Draw3D
local V = C.View
local G = C.Geo.BJ

local OP = { ADD = 1, CLEAR = 2, HIT = 3, STAND = 4, DOUBLE = 5, SPLIT = 6, LEAVE = 7, SIDE = 8, SIDECLEAR = 9, INSURE = 10, NOINSURE = 11, REBET = 12 }

local CARD_TIME = 0.28    
local FLY = 0.24          

C.BJLocal = C.BJLocal or {}
local L = C.BJLocal

 
 
 

 
local anim = {}

local function A(ent)
	anim[ent] = anim[ent] or { cards = {}, leaving = {} }
	return anim[ent]
end

 
local function listCards(snap)
	local out = {}
	for k, c in ipairs(snap.d or {}) do
		out[#out + 1] = { seq = snap.dq[k], card = c, dealer = true, k = k }
	end
	for i, seat in pairs(snap.s or {}) do
		for h, hand in ipairs(seat.hs or {}) do
			for k, c in ipairs(hand.c or {}) do
				out[#out + 1] = { seq = hand.q[k], card = c, i = tonumber(i), h = h, k = k, nh = #seat.hs }
			end
		end
	end
	return out
end

hook.Add("MRP_Casino.BJState", "MRP_Casino.BJAnim", function(ent, snap, prev)
	local a = A(ent)
	local now = RealTime()
	local cards = listCards(snap)

	 
	if prev and prev.p == "betting" and snap.p ~= "betting" and IsValid(LocalPlayer()) then
		local me, total = LocalPlayer():UserID(), 0
		for _, seat in pairs(prev.s or {}) do
			if (seat.u or 0) == me then total = total + (seat.b or 0) + (seat.sd or 0) end
		end
		if total > 0 then
			L.lastBet = L.lastBet or {}
			L.lastBet[ent] = total
		end
	end

	 
	if prev and #cards == 0 and #listCards(prev) > 0 then
		a.leaving = { start = now, cards = listCards(prev) }
		a.cards = {}
		C.Sound("Card", ent, 62, 85)
	end

	 
	local fresh = {}
	for _, c in ipairs(cards) do
		if c.seq and not a.cards[c.seq] then fresh[#fresh + 1] = c end
	end
	table.sort(fresh, function(x, y) return x.seq < y.seq end)

	local t = now
	for _, c in ipairs(fresh) do
		a.cards[c.seq] = { start = t }
		 
		 
		timer.Simple(t - now, function()
			if IsValid(ent) then C.Sound("Card", ent, 65, math.random(95, 110)) end
		end)
		if c.card ~= K.HIDDEN then
			timer.Simple(t - now + FLY * 0.95, function()
				if IsValid(ent) then C.Sound("CardFlip", ent, 62, math.random(96, 108)) end
			end)
		end
		t = t + CARD_TIME
	end

	 
	local hole = snap.d and snap.d[2]
	if a.lastHole == 0 and hole and hole ~= 0 and snap.dq and snap.dq[2] and a.cards[snap.dq[2]] then
		a.cards[snap.dq[2]].reveal = now
		C.Sound("CardFlip", ent, 68, 92)
	end
	a.lastHole = hole

	 
	 
	if snap.s then
		for i, seat in pairs(snap.s) do
			local old = prev and prev.s and prev.s[i]
			local before = old and ((old.b or 0) + (old.sd or 0)) or 0
			local diff = (seat.b or 0) + (seat.sd or 0) - before
			if diff ~= 0 then
				local n = math.Clamp(#C.Breakdown(math.abs(diff)), 1, 4)
				for k = 0, n - 1 do
					timer.Simple(k * 0.07, function()
						if IsValid(ent) then C.Sound("Chip", ent, 60, math.random(98, 112) + (diff < 0 and -8 or 0)) end
					end)
				end
			end
		end
	end

	 
	if snap.p == "payout" and not (prev and prev.p == "payout") then
		for _, seat in pairs(snap.s or {}) do
			for _, hand in ipairs(seat.hs or {}) do
				if hand.r == "win" or hand.r == "blackjack" then
					timer.Simple(0.4, function()
						if IsValid(ent) then C.Sound("Payout", ent, 68) end
					end)
					return
				end
			end
		end
	end
end)

 
 
 

local TOP = G.top + 0.06

 
 
 
local CARD_STEP = 0.08

local function tangent(i)
	local a = math.rad(G.seatAngles[i] or 0)
	return Vector(-math.sin(a), math.cos(a), 0)
end

local function radial(i)
	local a = math.rad(G.seatAngles[i] or 0)
	return Vector(math.cos(a), math.sin(a), 0)
end

 
local SPLIT_STEP = K.W + 0.6

 
 
local function splitOffset(h, nh) return ((nh + 1) / 2 - h) * SPLIT_STEP end

 
local function cardPlace(c)
	if c.dealer then
		 
		 
		return Vector(G.dealer.x, G.dealer.y + (c.k - 2.5) * (K.W + 0.5), TOP + c.k * CARD_STEP), 180
	end

	local nh = c.nh or 1
	if nh > 1 then
		 
		 
		 
		 
		 
		local base = c.i == 1 and G.OnArcAt(G.seatAngles[1] + G.splitShift1, G.cardRadius - 2.6, TOP) or G.OnArc(c.i, G.cardRadius - 2.6, TOP)
		local p = base + tangent(c.i) * splitOffset(c.h, nh)
			+ radial(c.i) * ((c.k - 1) * 0.7) + tangent(c.i) * ((c.k - 1) * 0.08)
		p.z = TOP + c.k * CARD_STEP
		return p, (G.seatAngles[c.i] or 0) + 180
	end

	 
	 
	 
	local p = G.OnArc(c.i, G.cardRadius, TOP) - tangent(c.i) * ((c.k - 1) * 0.85) - radial(c.i) * ((c.k - 1) * 0.8)
	p.z = TOP + c.k * CARD_STEP

	return p, (G.seatAngles[c.i] or 0) + 180
end

local function betPlace(i, h, nh)
	local p = G.OnArc(i, G.betRadius, G.top)
	if nh and nh > 1 then p = p + tangent(i) * splitOffset(h, nh) end
	return p
end

local function sidePlace(i)
	return G.OnArc(i, G.sideRadius, G.top)
end

 
local function insurePlace(i)
	return G.OnArc(i, G.betRadius - 1.6, G.top) - tangent(i) * (G.betCircle + 2.4)
end

 
 
 
local function sideReady()
	return G.sideRadius ~= nil and G.sideCircle ~= nil and K.SIDE_PAYS ~= nil and K.SIDE_BY_ID ~= nil
end

 
 
local SIDE_CHIP = 0.68

 
local function readYaw(i) return (G.seatAngles[i] or 0) + 90 end

 
local function stacksAt(ent, pos, amount, dir, scale, yaw)
	if not amount or amount <= 0 then return end
	 
	 
	if C.Chip.DrawPile then return C.Chip.DrawPile(ent, pos, amount, scale, yaw) end
	local n = math.min(#C.Breakdown(amount), 4)
	C.Chip.DrawStacks(ent, pos - dir * ((n - 1) / 2 * C.Chip.RADIUS * 2.15), amount, dir)
end

 
 
 

local PHASE_TEXT = {
	betting = "Faites vos jeux",
	dealing = "Distribution",
	players = "Au tour des joueurs",
	dealer = "La banque joue",
	payout = "Paiement",
	dealerwait = "La banque va jouer",
	insurance = "Assurance ?",
}

local RESULT = {
	blackjack = { "Blackjack !", "success" },
	win = { "Gagné", "success" },
	push = { "Égalité", "info" },
	lose = { "Perdu", "danger" },
	bust = { "Sauté", "danger" },
}

C.BJResult = RESULT

 
 
local FELT_S = 0.05

 
local PRINT = {
	name = MRP.CasinoStyle.Print.bj,    
}

 
 
local RACETRACK_Z = 36.3
local NAME_RADIUS = 36.7

local function feltXY(v) return (v.y - G.arcCenter.y) / FELT_S, (v.x - G.arcCenter.x) / FELT_S end

local function drawFelt(ent, snap)
	local ang = ent:LocalToWorldAngles(Angle(0, 90, 0))

	 
	 
	if snap and snap.p == "players" and snap.t and G.seatAngles[snap.t] then
		local seat = snap.s and snap.s[snap.t]
		local nh = seat and #(seat.hs or {}) or 1
		cam.Start3D2D(ent:LocalToWorld(Vector(G.arcCenter.x, G.arcCenter.y, TOP)), ang, FELT_S)
			if nh > 1 then
				 
				local x, y = feltXY(betPlace(snap.t, snap.h or 1, nh))
				local rr = (SPLIT_STEP / 2 - 0.1) / FELT_S
				C.UI.CircleRing(x, y, rr + 4 + math.sin(RealTime() * 5) * 3, 6, C.UI.Pal.neon)
			else
				local x, y = feltXY(G.OnArc(snap.t, G.betRadius))
				local rr = G.betCircle / FELT_S
				local pulse = rr + 10 + math.sin(RealTime() * 5) * 4
				C.UI.CircleRing(x, y, pulse, 7, C.UI.Pal.neon)
				C.UI.CircleRing(x, y, rr, 4, C.UI.Pal.gold)
			end
		cam.End3D2D()
	end

	 
	if not (snap and snap.s) then return end
	for i = 1, G.SEATS do
		local seat = snap.s[i]
		if seat and seat.n and seat.n ~= "" then
			local p = G.OnArc(i, NAME_RADIUS, RACETRACK_Z + 0.03)
			 
			local a = ent:LocalToWorldAngles(Angle(0, G.seatAngles[i] + 90, 0))
			cam.Start3D2D(ent:LocalToWorld(p), a, 0.03)
				draw.SimpleText(MRP.Cut(seat.n, 18), MRP.Font.SmallStrong, 0, 0, PRINT.name, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end

 
 
local SIGN_BG = MRP.CasinoStyle.Sign.bg
local SIGN_INK = MRP.CasinoStyle.Sign.ink

local function drawSign(ent)
	local sg = G.sign
	local right = LocalToWorld(sg.right, angle_zero, vector_origin, ent:GetAngles())
	local down = LocalToWorld(sg.down, angle_zero, vector_origin, ent:GetAngles())
	local normal = down:Cross(right)
	normal:Normalize()
	if (EyePos() - ent:LocalToWorld(sg.origin)):Dot(normal) <= 0 then return end

	 
	local s = 0.01 / (MRP.S(100) / 100)
	local w, h = sg.width / s, sg.height / s
	cam.Start3D2D(ent:LocalToWorld(sg.origin) + normal * 0.03, right:AngleEx(normal), s)
		local y0, y1 = h * 0.585, h * 0.86
		C.UI.Box(w * 0.07, y0, w * 0.86, y1 - y0, 10, SIGN_BG)
		local text = ("MISE %s À %s"):format(MRP.Number(C.BJMin()), MRP.Number(C.BJMax()))
		local f = MRP.Font.H1
		if MRP.TextSize(text, f) > w * 0.84 then f = MRP.Font.H2 end
		C.UI.Text(text, f, w / 2, (y0 + y1) / 2, SIGN_INK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.5)
	cam.End3D2D()
end

 
local function totalText(cards)
	local v, soft = K.HandValue(cards)
	if v == 0 then return nil end
	if soft and v < 21 then return (v - 10) .. " / " .. v end
	return tostring(v)
end

 
 
 
 
local function bubble(pos, text, tone, scale)
	local look = (EyePos() - pos):Angle()
	cam.Start3D2D(pos, Angle(0, look.y + 90, 90), scale or 0.05)
		C.UI.Bubble(text, MRP.Font.HudValue, tone)
	cam.End3D2D()
end

local function drawCards(ent, snap)
	local a = A(ent)
	local now = RealTime()
	local shoe = G.shoe
	local playing = snap.p == "players" and snap.t

	for _, c in ipairs(listCards(snap)) do
		local st = a.cards[c.seq]
		local place, yaw = cardPlace(c)
		local t = st and math.Clamp((now - st.start) / FLY, 0, 1) or 1

		if not st or now >= st.start then
			local ease = 1 - (1 - t) ^ 3
			local p = LerpVector(ease, shoe, place)
			p.z = p.z + math.sin(t * math.pi) * 2.5

			local flip = 1
			if c.card == K.HIDDEN then
				flip = 0
			elseif st and st.reveal then
				flip = math.Clamp((now - st.reveal) / 0.4, 0, 1)
			elseif t < 1 then
				flip = t
			end

			 
			local shade = (playing and c.i == playing and (c.nh or 1) > 1 and c.h ~= snap.h) and 0.55 or nil

			local ang = ent:LocalToWorldAngles(Angle(0, Lerp(ease, 90, yaw), 0))
			K.DrawWorld(ent:LocalToWorld(p), ang, c.card, flip, nil, shade)
		end
	end

	 
	local lv = a.leaving
	if lv and lv.cards then
		local t = math.Clamp((now - lv.start) / 0.4, 0, 1)
		if t >= 1 then
			a.leaving = {}
		else
			for _, c in ipairs(lv.cards) do
				local place, yaw = cardPlace(c)
				local p = LerpVector(t * t, place, G.discard + Vector(0, 0, TOP - G.top + 0.3))
				p.z = p.z + math.sin(t * math.pi) * 0.6    
				K.DrawWorld(ent:LocalToWorld(p), ent:LocalToWorldAngles(Angle(0, yaw, 0)), c.card, 1 - t, 255 * (1 - t))
			end
		end
	end
end

local function drawChips(ent, snap)
	for i, seat in pairs(snap.s or {}) do
		i = tonumber(i)
		if #(seat.hs or {}) > 0 then
			for h, hand in ipairs(seat.hs) do
				local amount = hand.b
				if snap.p == "payout" and hand.r then amount = hand.p or 0 end
				stacksAt(ent, betPlace(i, h, #seat.hs), amount, tangent(i), 1, readYaw(i))
			end
		elseif (seat.b or 0) > 0 then
			stacksAt(ent, betPlace(i), seat.b, tangent(i), 1, readYaw(i))
		end

		 
		if (seat.ia or 0) > 0 and seat.ir ~= "lose" then
			stacksAt(ent, insurePlace(i), seat.ir == "win" and seat.ia * 3 or seat.ia, tangent(i), SIDE_CHIP, readYaw(i))
		end

		 
		if sideReady() and (seat.sd or 0) > 0 and seat.sr ~= "lose" then
			stacksAt(ent, sidePlace(i), seat.sr and seat.sp or seat.sd, tangent(i), SIDE_CHIP, readYaw(i))
		end
	end
end

local function drawTotals(ent, snap)
	local near = EyePos():DistToSqr(ent:GetPos()) < 260 * 260
	if not near then return end

	for i, seat in pairs(snap.s or {}) do
		i = tonumber(i)
		for h, hand in ipairs(seat.hs or {}) do
			local text = totalText(hand.c or {})
			local tone
			if hand.r and RESULT[hand.r] then
				text = RESULT[hand.r][1]
				tone = RESULT[hand.r][2]
			end
			if text then
				local nh = #seat.hs
				local p = cardPlace({ i = i, h = h, k = 1, nh = nh })
				local scale
				if nh > 1 then
					 
					 
					p = p + tangent(i) * (((nh + 1) / 2 - h) * 3)
					scale = 0.04
					if not tone and snap.p == "players" and snap.t == i then
						tone = snap.h == h and "brand" or "info"
					end
				end
				bubble(ent:LocalToWorld(p + Vector(0, 0, 5)), text, tone, scale)
			end
		end
	end

	for i, seat in pairs(snap.s or {}) do
		i = tonumber(i)
		if sideReady() and seat.sr and (seat.sd or 0) > 0 then
			local row = K.SIDE_BY_ID[seat.sr]
			local text = row and ("21+3 " .. row.label) or "21+3 perdu"
			bubble(ent:LocalToWorld(sidePlace(i) + Vector(0, 0, 3)), text, row and "success" or "danger")
		end
	end

	local dt = totalText(snap.d or {})
	if dt then
		bubble(ent:LocalToWorld(Vector(G.dealer.x, G.dealer.y, TOP + 6)), "Banque " .. dt)
	end
end








local HIDE = "mrp_casino_bj_hidden"
CreateMaterial(HIDE, "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$alpha"] = "0",
	["$translucent"] = "1",
})
local HIDDEN_MATS = {
	["models/modernlyrp/casino/bj_cardback"] = true,
	["models/modernlyrp/casino/bj_cardedge"] = true,
}

local function dressModel(ent)
	if ent.mrpDressed == 2 then return end
	ent.mrpDressed = 2
	for i, name in ipairs(ent:GetMaterials() or {}) do
		if HIDDEN_MATS[string.lower(name)] then ent:SetSubMaterial(i - 1, "!" .. HIDE) end
	end
end

 
local PILE = { x0 = -0.7, x1 = 1.9, y0 = -22.8, y1 = -19.2, z0 = 36.45, z1 = 38.3 }
local SHOE_CARD = { pos = Vector(2.4 + G.shoeShift, 18.545, 39.1), pitch = -27.96, scale = 0.78 }
local PAPER = { 238, 235, 228 }

 
local function quad(a, b, c, d, col)
	local r, g, bl = math.floor(col[1]), math.floor(col[2]), math.floor(col[3])
	for _, v in ipairs({ a, b, c, d, d, c, b, a }) do
		mesh.Position(v) mesh.Color(r, g, bl, 255) mesh.AdvanceVertex()
	end
end

local function drawStacks(ent)
	 
	 
	local P = PILE
	local function W(x, y, z) return ent:LocalToWorld(Vector(x, y, z)) end
	local light = render.ComputeLighting(W((P.x0 + P.x1) / 2, (P.y0 + P.y1) / 2, P.z1), ent:GetUp())
	local l = math.Clamp((light.x + light.y + light.z) / 3 * 1.6 + 0.35, 0.45, 1)
	local function tone(k) return { PAPER[1] * l * k, PAPER[2] * l * k, PAPER[3] * l * k } end

	render.SetColorMaterial()
	mesh.Begin(MATERIAL_QUADS, 8)
		quad(W(P.x1, P.y0, P.z1), W(P.x1, P.y1, P.z1), W(P.x1, P.y1, P.z0), W(P.x1, P.y0, P.z0), tone(0.92))
		quad(W(P.x0, P.y1, P.z1), W(P.x0, P.y0, P.z1), W(P.x0, P.y0, P.z0), W(P.x0, P.y1, P.z0), tone(0.78))
		quad(W(P.x1, P.y1, P.z1), W(P.x0, P.y1, P.z1), W(P.x0, P.y1, P.z0), W(P.x1, P.y1, P.z0), tone(0.85))
		quad(W(P.x0, P.y0, P.z1), W(P.x1, P.y0, P.z1), W(P.x1, P.y0, P.z0), W(P.x0, P.y0, P.z0), tone(0.85))
	mesh.End()

	local top = Vector((P.x0 + P.x1) / 2, (P.y0 + P.y1) / 2, P.z1 - 0.04)
	K.DrawWorld(ent:LocalToWorld(top), ent:LocalToWorldAngles(Angle(0, 90, 0)), K.HIDDEN, 0, nil, nil, 0.8)

	 
	local sc = SHOE_CARD
	K.DrawWorld(ent:LocalToWorld(sc.pos), ent:LocalToWorldAngles(Angle(sc.pitch, 90, 0)), K.HIDDEN, 0, nil, nil, sc.scale)
end

 
 
 
local v2Ready

local function drawTable(ent)
	if v2Ready == nil then v2Ready = file.Exists(G.modelV2, "GAME") end
	local m = v2Ready and ent.mrpBjTable
	if v2Ready and not IsValid(m) then
		m = ClientsideModel(G.modelV2, RENDERGROUP_OPAQUE)
		if IsValid(m) then m:SetNoDraw(true) end
		ent.mrpBjTable = m
	end
	if not IsValid(m) then
		dressModel(ent)
		ent:DrawModel()
		return
	end
	dressModel(m)
	m:SetPos(ent:GetPos())
	m:SetAngles(ent:GetAngles())
	m:SetupBones()
	m:DrawModel()
end

function C.BJDraw(ent)
	drawTable(ent)

	if EyePos():DistToSqr(ent:GetPos()) > 1400 * 1400 then return end
	drawStacks(ent)

	local snap = C.Tables[ent]
	drawFelt(ent, snap)
	drawSign(ent)

	if snap then
		drawChips(ent, snap)
		drawCards(ent, snap)
		drawTotals(ent, snap)
	end
end

function C.BJRemove(ent)
	anim[ent] = nil
	if IsValid(ent.mrpBjTable) then ent.mrpBjTable:Remove() end
	ent.mrpBjTable = nil
	MRP.World.Detach(ent)
	if L.ent == ent then V.Close() end
end

 
 
 

local openCroupier

local function attach(ent)
	MRP.World.Attach(ent, {
		icon = "users",
		title = "Blackjack",
		offset = 30,
		maxDist = 260,
		speed = 3,
		select = true,    
		actions = C.CroupierActions(function(e) openCroupier(e) end),
		update = function(plate, e)
			local snap = C.Tables[e]
			if not snap then
				plate.subtitle = "Asseyez-vous sur un tabouret libre"
				plate.progress = nil
				return
			end

			local seated = 0
			for _, s in pairs(snap.s or {}) do if (s.u or 0) > 0 then seated = seated + 1 end end

			plate.subtitle = ("%s, %d / %d places"):format(PHASE_TEXT[snap.p] or "", seated, G.SEATS)
			if snap.cn then plate.subtitle = plate.subtitle .. ", croupier " .. snap.cn end
			if snap.dl and snap.p == "betting" then
				local left = math.max(0, snap.dl - CurTime())
				plate.progress = math.Clamp(left / C.BJBetTime(), 0, 1)
				plate.progressLabel = math.ceil(left) .. " s"
			else
				plate.progress = nil
			end
		end,
	})
end

hook.Add("OnEntityCreated", "MRP_Casino.BJPlate", function(ent)
	timer.Simple(0, function()
		if IsValid(ent) and ent:GetClass() == C.Class.Blackjack then attach(ent) end
	end)
end)

for _, ent in ipairs(ents.FindByClass(C.Class.Blackjack)) do attach(ent) end

 
 
 

 
local NET_SEAT = C.NET.BJSeat or "mrp_casino.BJSeat"

local function send(op, value, seat)
	net.Start(NET_SEAT)
		net.WriteUInt(op, 4)
		net.WriteUInt(seat or 0, 3)
		net.WriteUInt(value or 0, 16)
	net.SendToServer()
end

 
 
local function sendEach(list)
	for k, g in ipairs(list) do
		timer.Simple((k - 1) * 0.15, function() send(g[1], g[2], g[3]) end)
	end
end

local function mySeat()
	local me = LocalPlayer()
	local veh = IsValid(me) and me:GetVehicle()
	if not IsValid(veh) then return end
	local ent = veh:GetNW2Entity("mrp_casino.table")
	 
	if not IsValid(ent) or ent:GetClass() ~= C.Class.Blackjack then return end
	return ent, veh:GetNW2Int("mrp_casino.seat", 0)
end

local function snapSeat(snap, i)
	return snap and snap.s and snap.s[i]
end

 
local function mine(snap, i)
	local s = snapSeat(snap, i)
	local me = LocalPlayer()
	return s ~= nil and IsValid(me) and (s.u or 0) == me:UserID()
end

local function freeSeat(snap, i)
	local s = snapSeat(snap, i)
	return not s or ((s.u or 0) == 0 and #(s.hs or {}) == 0)
end

local function myCount(snap)
	local n = 0
	for i = 1, G.SEATS do if mine(snap, i) then n = n + 1 end end
	return n
end

local function myTurn(snap)
	return snap and snap.p == "players" and snap.t and mine(snap, snap.t)
end

local function rackChips()
	local out = {}
	local max = C.BJMax()
	for k = #C.Chips, 1, -1 do
		local chip = C.Chips[k]
		if chip.value <= max then out[#out + 1] = chip end
	end
	return out
end

 
local function rackRects(w, h)
	local chips = rackChips()
	local r = MRP.S(30)
	local gap = MRP.S(12)
	local total = #chips * r * 2 + (#chips - 1) * gap
	local x = MRP.S(36) + r
	local y0 = (h - total) / 2 + r
	local out = {}
	for i, chip in ipairs(chips) do
		out[i] = { x = x, y = y0 + (i - 1) * (r * 2 + gap), r = r, chip = chip }
	end
	return out
end

local function sideOpen(snap)
	if not sideReady() then return false end
	local max = snap and snap.sx
	if not max and C.BJSideMax then max = C.BJSideMax() end
	return (max or 0) > 0
end

 
 
local function ringScreen(ent, center, radius)
	local pts = {}
	for k = 0, 31 do
		local a = k / 32 * math.pi * 2
		local s = ent:LocalToWorld(center + Vector(math.cos(a) * radius, math.sin(a) * radius, 0)):ToScreen()
		pts[#pts + 1] = { x = s.x, y = s.y }
	end
	local c = ent:LocalToWorld(center):ToScreen()
	return pts, c.x, c.y, c.visible
end

 
local function inRing(pts, cx, cy, x, y, grow)
	x, y = cx + (x - cx) / grow, cy + (y - cy) / grow
	local inside = false
	local j = #pts
	for i = 1, #pts do
		local a, b = pts[i], pts[j]
		if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then inside = not inside end
		j = i
	end
	return inside
end

local function drawRing(pts, thick, col)
	surface.SetDrawColor(col)
	draw.NoTexture()
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		local dx, dy = b.x - a.x, b.y - a.y
		local len = math.sqrt(dx * dx + dy * dy)
		surface.DrawTexturedRectRotated((a.x + b.x) / 2, (a.y + b.y) / 2, len + thick * 0.6, thick, -math.deg(math.atan2(dy, dx)))
	end
end

 
 
 
 
local function dropCandidates(ent, snap)
	local out = {}
	local betting = not snap or snap.p == "betting"

	for i = 1, G.SEATS do
		local own = mine(snap, i)
		local claimable = betting and not own and freeSeat(snap, i) and myCount(snap) < 3

		if betting and (own or claimable) then
			local pts, cx, cy, vis = ringScreen(ent, betPlace(i), G.betCircle)
			if vis then out[#out + 1] = { kind = "bet", seat = i, pts = pts, cx = cx, cy = cy, grow = 1.15, free = claimable } end
		end
		if betting and own and sideOpen(snap) then
			local pts, cx, cy, vis = ringScreen(ent, sidePlace(i), G.sideCircle)
			if vis then out[#out + 1] = { kind = "side", seat = i, pts = pts, cx = cx, cy = cy, grow = 1.35 } end
		end
	end

	return out
end

 
local function dropTarget(ent, snap, x, y)
	local cands = dropCandidates(ent, snap)
	for _, kind in ipairs({ "side", "bet" }) do
		for _, c in ipairs(cands) do
			if c.kind == kind and inRing(c.pts, c.cx, c.cy, x, y, c.grow) then return c, cands end
		end
	end
	return nil, cands
end

 
local function drawSidePays(w, h)
	local pal = C.UI.Pal
	local rows = K.SIDE_PAYS
	local lh = MRP.S(30)
	local bw = MRP.S(300)
	local bh = MRP.S(58) + #rows * lh + MRP.S(14)
	local x, y = w - bw - MRP.S(36), h / 2 - bh / 2

	C.UI.Panel(x, y, bw, bh, MRP.S(14), MRP.S(1))
	C.UI.Text("21+3", MRP.Font.HudStrong, x + MRP.S(20), y + MRP.S(30), pal.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("petit cercle", MRP.Font.HudText, x + bw - MRP.S(20), y + MRP.S(30), pal.soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	for k, row in ipairs(rows) do
		local cy = y + MRP.S(58) + (k - 0.5) * lh
		draw.SimpleText(row.label, MRP.Font.HudText, x + MRP.S(20), cy, pal.cream, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(row.pays .. " contre 1", MRP.Font.HudText, x + bw - MRP.S(20), cy, pal.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function currentHand(snap)
	local seat = snapSeat(snap, snap.t)
	return seat and seat.hs and seat.hs[snap.h or 1]
end

 
 
local function maxHands() return C.BJMaxHands and C.BJMaxHands() or 2 end

local function canSplit(snap)
	if not myTurn(snap) then return false end
	local hand, seat = currentHand(snap), snapSeat(snap, snap.t)
	return hand ~= nil and seat ~= nil and #(hand.c or {}) == 2 and #(seat.hs or {}) < maxHands() and K.CanSplitPair(hand.c)
end

 
local function insurable(snap)
	local out, cost = {}, 0
	if not (snap and snap.p == "insurance") then return out, cost end
	for i = 1, G.SEATS do
		local s = snapSeat(snap, i)
		if mine(snap, i) and #(s.hs or {}) > 0 and not s.id then
			out[#out + 1] = i
			cost = cost + math.floor(((s.hs[1] and s.hs[1].b) or 0) / 2)
		end
	end
	return out, cost
end

 
 
 
local function actionButtons(ent, snap)
	local out = {}
	if not snap or snap.p == "betting" then
		local any = false
		for i = 1, G.SEATS do
			local s = snapSeat(snap, i)
			if mine(snap, i) and ((s.b or 0) > 0 or (s.sd or 0) > 0) then any = true end
		end
		local last = L.lastBet and L.lastBet[ent]
		if last and not any then
			out[#out + 1] = { label = "Remiser", sub = C.Format(last), primary = true, act = function() send(OP.REBET) end }
		end
		if any then
			out[#out + 1] = { label = "Tout reprendre", act = function()
				local list = {}
				for i = 1, G.SEATS do
					local s = snapSeat(snap, i)
					if mine(snap, i) then
						if (s.sd or 0) > 0 then list[#list + 1] = { OP.SIDECLEAR, 0, i } end
						if (s.b or 0) > 0 then list[#list + 1] = { OP.CLEAR, 0, i } end
					end
				end
				sendEach(list)
			end }
		end
	elseif snap.p == "insurance" then
		local seats, cost = insurable(snap)
		if #seats > 0 then
			out[#out + 1] = { label = "Assurance", sub = C.Format(cost), primary = true, act = function()
				local list = {}
				for _, i in ipairs(seats) do list[#list + 1] = { OP.INSURE, 0, i } end
				sendEach(list)
			end }
			out[#out + 1] = { label = "Non merci", act = function()
				local list = {}
				for _, i in ipairs(seats) do list[#list + 1] = { OP.NOINSURE, 0, i } end
				sendEach(list)
			end }
		end
	elseif myTurn(snap) then
		local hand = currentHand(snap)
		out[#out + 1] = { label = "Carte", primary = true, act = function() send(OP.HIT) end }
		out[#out + 1] = { label = "Rester", act = function() send(OP.STAND) end }
		if hand and #(hand.c or {}) == 2 then
			out[#out + 1] = { label = "Doubler", sub = C.Format(hand.b or 0), act = function() send(OP.DOUBLE) end }
		end
		if canSplit(snap) then
			out[#out + 1] = { label = "Séparer", sub = C.Format(hand.b or 0), act = function() send(OP.SPLIT) end }
		end
	end
	return out
end

local function tipRect(w, h)
	local bw, bh = MRP.S(190), MRP.S(64)
	return w - bw - MRP.S(36), MRP.S(130), bw, bh
end

local function openView(ent, seat)
	L.ent, L.seat = ent, seat
	L.drag, L.press, L.btns = nil, nil, nil
	L.mx, L.my = ScrW() / 2, ScrH() / 2

	 
	 
	 
	local eye = ent:LocalToWorld(G.OnArc(seat, G.seatRadius + 2, G.top + 38))
	local target = ent:LocalToWorld(G.OnArc(seat, 20.5, G.top))

	V.Open({
		kind = "bj",
		ent = ent,
		pos = eye, ang = (target - eye):Angle(), fov = 62,

		alive = function()
			local e, i = mySeat()
			return e == ent and i == seat
		end,

		quit = function()
			send(OP.LEAVE)
			V.Close()
		end,

		onClose = function() L.ent, L.drag, L.press = nil, nil, nil end,

		move = function(x, y) L.mx, L.my = x, y end,

		press = function(code, x, y)
			local snap = C.Tables[ent]

			if code == MOUSE_RIGHT then
				if not (snap and snap.p == "betting") then L.armed = nil return end
				local t = dropTarget(ent, snap, x, y)
				if t and mine(snap, t.seat) then
					send(t.kind == "side" and OP.SIDECLEAR or OP.CLEAR, 0, t.seat)
				elseif L.armed then
					L.armed = nil    
				end
				return
			end

			if code ~= MOUSE_LEFT then return end

			 
			for _, b in ipairs(L.btns or {}) do
				if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
					C.Sound("Chip", ent, 50, 120)
					b.act()
					return
				end
			end

			for _, rc in ipairs(rackRects(ScrW(), ScrH())) do
				if (x - rc.x) ^ 2 + (y - rc.y) ^ 2 <= rc.r ^ 2 then
					L.drag = rc.chip
					L.dragAt = { x = x, y = y }
					C.Sound("Chip", ent, 55, math.random(105, 118))
					return
				end
			end

			 
			if L.armed and (not snap or snap.p == "betting") then
				local t = dropTarget(ent, snap, x, y)
				if t then
					send(t.kind == "side" and OP.SIDE or OP.ADD, L.armed.value, t.seat)
					return
				end
			end

		end,

		release = function(code, x, y)
			if code ~= MOUSE_LEFT then return end
			local snap = C.Tables[ent]

			if L.drag then
				local chip = L.drag
				local at = L.dragAt
				L.drag, L.dragAt = nil, nil

				 
				 
				if at and (x - at.x) ^ 2 + (y - at.y) ^ 2 <= MRP.S(12) ^ 2 then
					L.armed = L.armed ~= chip and chip or nil
					return
				end

				 
				local tx, ty, tw, th = tipRect(ScrW(), ScrH())
				if C.CroupierCl.Of(ent) and x >= tx and x <= tx + tw and y >= ty and y <= ty + th then
					return C.CroupierCl.Tip(ent, chip.value)
				end

				local t = dropTarget(ent, snap, x, y)
				if not t then return end
				if not snap or snap.p == "betting" then
					send(t.kind == "side" and OP.SIDE or OP.ADD, chip.value, t.seat)
				end
			end
		end,

		paint = function(w, h)
			local snap = C.Tables[ent]
			local pal = C.UI.Pal
			V.Balance(w, h)

			 
			for _, rc in ipairs(rackRects(w, h)) do
				local held = L.drag == rc.chip
				C.Chip.Draw2D(rc.x, rc.y, rc.r, rc.chip, held and 90 or 255)
				if L.armed == rc.chip then C.UI.CircleRing(rc.x, rc.y, rc.r + MRP.S(6), MRP.S(3), pal.neon) end
			end

			 
			if C.CroupierCl.Of(ent) then
				local tx, ty, tw, th = tipRect(w, h)
				local over = L.drag and L.mx >= tx and L.mx <= tx + tw and L.my >= ty and L.my <= ty + th
				V.TipBox(tx, ty, tw, th, over, snap and snap.cn)
			end

			 
			 
			if L.drag then
				local t, cands = dropTarget(ent, snap, L.mx, L.my)
				for _, c in ipairs(cands) do
					local over = t == c
					drawRing(c.pts, MRP.S(over and 5 or 2), over and pal.neon or (c.free and pal.goldDeep or pal.gold))
				end
				C.Chip.Draw2D(L.mx, L.my, MRP.S(30), L.drag, 255)
			elseif L.armed and (not snap or snap.p == "betting") then
				 
				local t, cands = dropTarget(ent, snap, L.mx, L.my)
				for _, c in ipairs(cands) do
					local over = t == c
					drawRing(c.pts, MRP.S(over and 5 or 2), over and pal.neon or (c.free and pal.goldDeep or pal.gold))
				end
				C.Chip.Draw2D(L.mx + MRP.S(26), L.my + MRP.S(26), MRP.S(20), L.armed, 230)
			end

			if (not snap or snap.p == "betting") and sideOpen(snap) then drawSidePays(w, h) end

			 
			local insuring = #(insurable(snap)) > 0
			if snap and snap.dl and (snap.p == "betting" or myTurn(snap) or insuring) then
				local total = snap.p == "betting" and C.BJBetTime() or (insuring and C.BJInsuranceTime and C.BJInsuranceTime()) or C.BJTurnTime()
				local left = math.max(0, snap.dl - CurTime())
				local label = snap.p == "betting" and "Mises : " or (insuring and "Assurance : " or "À vous : ")
				local seat = myTurn(snap) and snapSeat(snap, snap.t)
				if seat and #(seat.hs or {}) > 1 then
					label = ("Main %d sur %d : "):format(snap.h or 1, #seat.hs)
				end
				V.Countdown(w, left / math.max(1, total), left < 5, label .. math.ceil(left) .. " s")
			end

			 
			L.btns = V.LayoutButtons(w, h, actionButtons(ent, snap))
			V.DrawButtons(L.btns, L.mx, L.my)

			 
			local items
			if not snap or snap.p == "betting" then
				 
				 
				items = { L.armed and { "Clic", "Poser " .. C.Format(L.armed.value) .. " sur un cercle" }
					or { "Glisser ou clic", "Un jeton, puis le cercle" } }
				if sideOpen(snap) then items[#items + 1] = { "Petit cercle", "21+3" } end
				if myCount(snap) < 3 then items[#items + 1] = { "Place libre", "Jouer une main de plus" } end
				local any = false
				for i = 1, G.SEATS do
					local s = snapSeat(snap, i)
					if mine(snap, i) and ((s.b or 0) > 0 or (s.sd or 0) > 0) then any = true end
				end
				if any then items[#items + 1] = { "Clic droit", "Reprendre une mise" } end
			elseif myTurn(snap) then
				local seat = snapSeat(snap, snap.t)
				local nh = seat and #(seat.hs or {}) or 1
				items = nh > 1 and { { ("Main %d sur %d"):format(snap.h or 1, nh), "Entourée sur le tapis" } } or {}
			elseif insuring then
				items = { { "As", "La banque montre un As : assurance payée 2 contre 1 si elle a blackjack" } }
			else
				items = { { "…", PHASE_TEXT[snap.p] or "" } }
			end
			items[#items + 1] = { MRP.Keys.Bind("+jump"), "Se lever" }
			V.Hints(w, h, items)

			V.Pointer(L.mx, L.my, L.drag ~= nil or L.press ~= nil)
		end,
	})
end

hook.Add("Think", "MRP_Casino.BJView", function()
	local ent, seat = mySeat()

	if L.ent then
		if ent ~= L.ent or seat ~= L.seat then V.Close() end
		return
	end

	if ent and seat > 0 and not V.Active() then openView(ent, seat) end
end)

 
 
 
 
 
 
 
 
 

local CC = C.CroupierCl
local GESTURE = { DEAL = 1, REVEAL = 2 }

openCroupier = function(ent)
	if V.Active() then V.Close(true) end
	L.cent = ent
	L.press = nil
	L.mx, L.my = ScrW() / 2, ScrH() / 2

	local eye = ent:LocalToWorld(Vector(-44, 0, 86))
	local look = ent:LocalToWorld(Vector(4, 0, G.top))

	V.Open({
		kind = "bj_croupier",
		ent = ent,
		pos = eye, ang = (look - eye):Angle(), fov = 66,

		alive = function() return CC.Holding(ent) end,
		onClose = function() L.cent, L.press = nil, nil end,
		move = function(x, y) L.mx, L.my = x, y end,

		press = function(code, x, y)
			if code ~= MOUSE_LEFT then return end
			L.press = { x = x, y = y, t = RealTime() }
		end,

		release = function(code, x, y)
			if code ~= MOUSE_LEFT or not L.press then return end
			local p = L.press
			L.press = nil
			local snap = C.Tables[ent]
			if not snap then return end

			local shoe = ent:LocalToWorld(G.shoe):ToScreen()
			local hole = ent:LocalToWorld(Vector(G.dealer.x, G.dealer.y - 0.5 * (K.W + 0.5), G.top)):ToScreen()
			local fromShoe = (p.x - shoe.x) ^ 2 + (p.y - shoe.y) ^ 2 <= MRP.S(110) ^ 2
			local onHole = (x - hole.x) ^ 2 + (y - hole.y) ^ 2 <= MRP.S(70) ^ 2
			local dist = math.sqrt((x - p.x) ^ 2 + (y - p.y) ^ 2)

			if snap.p == "betting" and fromShoe and dist > MRP.S(140) then
				CC.Gesture(ent, GESTURE.DEAL)
			elseif snap.p == "dealerwait" and onHole and dist < MRP.S(20) then
				CC.Gesture(ent, GESTURE.REVEAL)
			end
		end,

		paint = function(w, h)
			local snap = C.Tables[ent]
			local bets, players = 0, 0
			for _, s in pairs(snap and snap.s or {}) do
				if (s.b or 0) > 0 or #(s.hs or {}) > 0 then players = players + 1 end
				bets = bets + (s.b or 0) + (s.sd or 0)
			end
			V.Balance(w, h, ("%d joueur(s) en jeu, mise max %s"):format(players, C.Format(snap and snap.mx or C.BJMax())))

			if L.press then V.Trace(L.press.x, L.mx, L.my) end

			local items
			if not snap or snap.p == "betting" then
				items = { { "Glisser", bets > 0 and "Tirez les cartes du sabot vers la table" or "Attendez les mises" } }
			elseif snap.p == "dealerwait" then
				items = { { "Clic", "Retournez la carte cachée de la banque" } }
			else
				items = { { "…", PHASE_TEXT[snap.p] or "" } }
			end
			items[#items + 1] = { MRP.Keys.Bind("+jump"), "Quitter le poste" }
			V.Hints(w, h, items, "Croupier")
			V.Pointer(L.mx, L.my, L.press ~= nil)
		end,
	})
end

C.BJOpenCroupier = function(ent) openCroupier(ent) end


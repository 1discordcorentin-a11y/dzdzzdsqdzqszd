-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_poker.lua
















local C = MRP_Casino
local K = C.Cards
local D = C.Draw3D
local V = C.View
local PK = C.Poker
local G = C.Geo.Poker

C.PokerStates = C.PokerStates or {}
C.HoldemStates = C.HoldemStates or {}
C.PokerLocal = C.PokerLocal or {}
local L = C.PokerLocal

local OPP = { FOLD = 1, CHECK = 2, CALL = 3, RAISE = 4, ALLIN = 5, BUYIN = 6, LEAVE = 7 }
local OPH = { ADD = 1, CLEAR = 2, CALL = 3, FOLD = 4, LEAVE = 5 }

local TOP = G.top + 0.06
local GOLD = C.UI.Pal.gold
local FLY = 0.35

local function isHoldem(ent) return IsValid(ent) and ent:GetClass() == C.Class.Holdem end
local function stateOf(ent) return isHoldem(ent) and C.HoldemStates[ent] or C.PokerStates[ent] end

 
 
 

 
 
local anim = {}

local function A(ent)
	anim[ent] = anim[ent] or { seen = {}, next = 0 }
	return anim[ent]
end

local function firstSeen(ent, key)
	local a = A(ent)
	local t = a.seen[key]
	if t then return t end
	t = math.max(RealTime(), a.next)
	a.next = t + 0.12
	a.seen[key] = t
	timer.Simple(t - RealTime(), function() if IsValid(ent) then C.Sound("Card", ent, 62, math.random(95, 110)) end end)
	return t
end

 
 
 
 
local function onFelt(s)
	return (s.b or 0) + (tonumber(s.a) or 0) + (s.c or 0)
end

local function receive(store, ent, snap)
	local prev = store[ent]
	store[ent] = snap

	 
	if prev and ((snap.hn and prev.hn ~= snap.hn) or (not snap.hn and prev.p == "payout" and snap.p == "betting")) then
		anim[ent] = nil
	end

	 
	for i, s in pairs(snap.s or {}) do
		local before = prev and prev.s and prev.s[i]
		if onFelt(s) > (before and onFelt(before) or 0) then C.Sound("Chip", ent, 60, math.random(98, 112)) end
	end

	if snap.p == "showdown" or snap.p == "payout" then
		if not (prev and prev.p == snap.p) then
			for _, s in pairs(snap.s or {}) do
				if (s.w or 0) > 0 or (s.p or 0) > 0 then C.Sound("Payout", ent, 68) break end
			end
		end
	end
end

net.Receive(C.NET.PokerState, function()
	local ent = net.ReadEntity()
	local snap = MRP.Net.ReadTable(32000)
	if IsValid(ent) and istable(snap) then receive(C.PokerStates, ent, snap) end
end)

net.Receive(C.NET.HoldemState, function()
	local ent = net.ReadEntity()
	local snap = MRP.Net.ReadTable(32000)
	if IsValid(ent) and istable(snap) then receive(C.HoldemStates, ent, snap) end
end)

hook.Add("EntityRemoved", "MRP_Casino.PokerState", function(ent)
	C.PokerStates[ent] = nil
	C.HoldemStates[ent] = nil
	anim[ent] = nil
end)

 
 
 

local function dirAngle(i)
	local c = G.cushions[i]
	return math.deg(math.atan2(c.y, c.x))
end

local function tangent(i)
	local a = math.rad(dirAngle(i))
	return Vector(-math.sin(a), math.cos(a), 0)
end

 
local function holePlace(i, k)
	local p = G.FeltPoint(i, 4.6, TOP) + tangent(i) * ((k - 1.5) * (K.W + 0.3))
	p.z = TOP + k * 0.08
	return p, G.SeatYaw(i)
end

local function betPlace(i) return G.FeltPoint(i, 10.5, G.top) end
local function callPlace(i) return G.FeltPoint(i, 10.5, G.top) + tangent(i) * 4 end

local function boardPlace(k)
	local p = Vector(G.board[k].x, G.board[k].y, TOP + 0.02)
	return p, 180
end

local function dealerPlace(k)
	return Vector(-12.5, (k - 1.5) * (K.W + 0.4), TOP + k * 0.08), 180
end

local function drawCard(ent, key, place, yaw, card)
	local t0 = firstSeen(ent, key)
	local now = RealTime()
	if now < t0 then return end

	local t = math.Clamp((now - t0) / FLY, 0, 1)
	local ease = 1 - (1 - t) ^ 3
	local from = G.dealer
	local p = LerpVector(ease, from, place)
	p.z = p.z + math.sin(t * math.pi) * 2
	local flip = (card and card ~= K.HIDDEN) and t or 0
	K.DrawWorld(ent:LocalToWorld(p), ent:LocalToWorldAngles(Angle(0, Lerp(ease, 0, yaw), 0)), card, flip)
end

 
 
 

 
local PRINT = MRP.CasinoStyle.Print    

local function bubble(pos, text, tone)
	local look = (EyePos() - pos):Angle()
	cam.Start3D2D(pos, Angle(0, look.y + 90, 90), 0.05)
		C.UI.Bubble(text, MRP.Font.HudValue, tone)
	cam.End3D2D()
end

 
local function drawPlates(ent, snap)
	for i = 1, G.SEATS do
		local s = snap.s and snap.s[i]
		if s and s.n and s.n ~= "" then
			local p = G.FeltPoint(i, -2.6, 36.33)
			local a = ent:LocalToWorldAngles(Angle(0, dirAngle(i) + 90, 0))
			local active = snap.t == i
			cam.Start3D2D(ent:LocalToWorld(p), a, 0.03)
				local col = s.f and PRINT.soft or (active and GOLD or PRINT.name)
				draw.SimpleText(MRP.Cut(s.n, 16), MRP.Font.SmallStrong, 0, -9, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				 
				local sub
				if s.st ~= nil then
					sub = (s.st > 0 or s.ih) and C.Format(s.st) or "sans jetons"
				else
					sub = (s.a or 0) > 0 and ("ante " .. C.Format(s.a)) or ""
				end
				draw.SimpleText(sub, MRP.Font.Small, 0, 12, PRINT.soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()

			 
			if active then
				local cp = G.FeltPoint(i, 4.6, TOP + 0.02)
				cam.Start3D2D(ent:LocalToWorld(cp), ent:LocalToWorldAngles(Angle(0, 90, 0)), 0.05)
					local r = 80 + math.sin(RealTime() * 5) * 6
					C.UI.CircleRing(0, 0, r, 7, C.UI.Pal.neon)
				cam.End3D2D()
			end
		end
	end
end

local BUTTON_MESH, BUTTON_TOP

local function drawButton(ent, i)
	BUTTON_MESH = BUTTON_MESH or D.Cylinder(1.15, 0.32, 24)
	local p = G.FeltPoint(i, 10.5, G.top) - tangent(i) * 4.5
	D.Draw(BUTTON_MESH, ent, p, nil, MRP.CasinoStyle.Dealer.disc)
	cam.Start3D2D(ent:LocalToWorld(p + Vector(0, 0, 0.34)), ent:LocalToWorldAngles(Angle(0, dirAngle(i) + 90, 0)), 0.03)
		draw.SimpleText("D", MRP.Font.H2, 0, 0, MRP.CasinoStyle.Dealer.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local function drawPoker(ent, snap)
	local hn = snap.hn or 0
	local pot = snap.pot or 0

	for i = 1, G.SEATS do
		local s = snap.s and snap.s[i]
		if s then
			if s.ih and not (s.f and snap.p ~= "showdown") then
				for k, c in ipairs(s.k or {}) do
					local place, yaw = holePlace(i, k)
					drawCard(ent, ("%d.%d.%d"):format(hn, i, k), place, yaw, c)
				end
			end
			if (s.b or 0) > 0 then
				C.Chip.DrawStacks(ent, betPlace(i), s.b, tangent(i))
				pot = pot - s.b
			end
			if (s.w or 0) > 0 and snap.p == "showdown" then
				local place = holePlace(i, 1)
				bubble(ent:LocalToWorld(place + Vector(0, 0, 6)), (s.hl and (s.hl .. " : ") or "") .. "+" .. MRP.Number(s.w), "success")
			elseif s.hl and snap.p == "showdown" then
				bubble(ent:LocalToWorld(holePlace(i, 1) + Vector(0, 0, 6)), s.hl)
			end
		end
	end

	for k, c in ipairs(snap.bd or {}) do
		local place, yaw = boardPlace(k)
		drawCard(ent, ("%d.b.%d"):format(hn, k), place, yaw, c)
	end

	if pot > 0 and snap.p ~= "showdown" then C.Chip.DrawStacks(ent, Vector(G.pot.x, G.pot.y, G.top), pot, Vector(0, 1, 0)) end
	if (snap.bt or 0) > 0 and snap.p ~= "waiting" then drawButton(ent, snap.bt) end
end

local RESULT = {
	win = { "Gagné", "success" }, push = { "Égalité", "info" }, lose = { "Perdu", "danger" },
	fold = { "Couché", "danger" }, noqual = { "Banque ne joue pas", "success" },
}

local function drawHoldem(ent, snap)
	for i = 1, G.SEATS do
		local s = snap.s and snap.s[i]
		if s then
			if (s.a or 0) > 0 then C.Chip.DrawStacks(ent, betPlace(i), s.a, tangent(i)) end
			if (s.c or 0) > 0 then C.Chip.DrawStacks(ent, callPlace(i), s.c, tangent(i)) end
			if not s.f or snap.p == "payout" then
				for k, c in ipairs(s.k or {}) do
					local place, yaw = holePlace(i, k)
					drawCard(ent, ("h.%d.%d"):format(i, k), place, yaw, c)
				end
			end
			if snap.p == "payout" and s.r and RESULT[s.r] then
				local text = RESULT[s.r][1]
				if (s.p or 0) > 0 and s.r ~= "push" then text = text .. "  +" .. MRP.Number(s.p) end
				if s.hl and not s.f then text = s.hl .. " : " .. text end
				bubble(ent:LocalToWorld(holePlace(i, 1) + Vector(0, 0, 6)), text, RESULT[s.r][2])
			end
		end
	end

	for k, c in ipairs(snap.b or {}) do
		local place, yaw = boardPlace(k)
		drawCard(ent, "h.b." .. k, place, yaw, c)
	end
	for k, c in ipairs(snap.d or {}) do
		local place, yaw = dealerPlace(k)
		drawCard(ent, "h.d." .. k, place, yaw, c)
	end

	if snap.p == "payout" and snap.dh then
		bubble(ent:LocalToWorld(dealerPlace(1) + Vector(0, 2, 6)), "Banque : " .. snap.dh .. (snap.dq and "" or " (ne joue pas)"))
	end
end

function C.PokerDraw(ent)
	ent:DrawModel()
	if EyePos():DistToSqr(ent:GetPos()) > 1400 * 1400 then return end

	local snap = stateOf(ent)
	if not snap then return end

	 
	if isHoldem(ent) and snap.p == "betting" and anim[ent] and next(anim[ent].seen) then anim[ent] = nil end

	drawPlates(ent, snap)
	if isHoldem(ent) then drawHoldem(ent, snap) else drawPoker(ent, snap) end
end

 
 
 

local PHASE = {
	waiting = "En attente de joueurs", preflop = "Avant le flop", flop = "Flop", turn = "Turn", river = "River",
	showdown = "Abattage", betting = "Faites vos jeux", decide = "Suivre ou se coucher", payout = "Paiement",
}

function C.PokerInit(ent)
	local holdem = isHoldem(ent)
	MRP.World.Attach(ent, {
		icon = "users",
		title = holdem and "Casino Hold'em" or "Texas Hold'em",
		offset = 30,
		maxDist = 260,
		speed = 3,
		actions = {},
		update = function(plate, e)
			local snap = stateOf(e)
			if not snap then
				plate.subtitle = "Asseyez-vous sur un tabouret libre"
				plate.progress = nil
				return
			end
			local seated = 0
			for _, s in pairs(snap.s or {}) do if (s.u or 0) > 0 then seated = seated + 1 end end
			local parts = { PHASE[snap.p] or "", ("%d / %d places"):format(seated, G.SEATS) }
			if holdem then
				parts[#parts + 1] = ("ante %s à %s"):format(MRP.Number(snap.mn or 0), MRP.Number(snap.mx or 0))
			elseif snap.bb then
				parts[#parts + 1] = ("blindes %s / %s"):format(MRP.Number(snap.sb), MRP.Number(snap.bb))
			end
			plate.subtitle = table.concat(parts, ", ")
			plate.progress = nil
		end,
	})
end

function C.PokerRemove(ent)
	anim[ent] = nil
	MRP.World.Detach(ent)
	if L.ent == ent then V.Close() end
end

 
 
 

local function mySeat()
	local me = LocalPlayer()
	local veh = IsValid(me) and me:GetVehicle()
	if not IsValid(veh) then return end
	local ent = veh:GetNW2Entity("mrp_casino.table")
	if not IsValid(ent) then return end
	local class = ent:GetClass()
	if class ~= C.Class.Poker and class ~= C.Class.Holdem then return end
	return ent, veh:GetNW2Int("mrp_casino.seat", 0)
end

local function sendPoker(op, value)
	net.Start(C.NET.Poker)
		net.WriteUInt(op, 3)
		net.WriteUInt(math.max(0, math.floor(value or 0)), 32)
	net.SendToServer()
end

local function sendHoldem(op, value)
	net.Start(C.NET.Holdem)
		net.WriteUInt(op, 3)
		net.WriteUInt(value or 0, 16)
	net.SendToServer()
end

 
local function buttonRects(w, h, list)
	local bh = MRP.S(54)
	local gap = MRP.S(12)
	local font = MRP.Font.BodyStrong
	local widths, total = {}, 0
	for i, b in ipairs(list) do
		widths[i] = MRP.TextSize(b.label, font) + MRP.S(44)
		total = total + widths[i] + (i > 1 and gap or 0)
	end
	local x = (w - total) / 2
	local y = h - MRP.S(140) - bh
	local out = {}
	for i, b in ipairs(list) do
		out[i] = { x = x, y = y, w = widths[i], h = bh, id = b.id, label = b.label, primary = b.primary, value = b.value }
		x = x + widths[i] + gap
	end
	return out
end

local function drawButtons(rects, mx, my)
	local UI, PAL = C.UI, C.UI.Pal
	for _, r in ipairs(rects) do
		local over = mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h
		local rad = r.h / 2
		if r.primary then
			 
			UI.Action(r.x, r.y, r.w, r.h, rad, MRP.S(1))
			if over then UI.Ring(r.x, r.y, r.w, r.h, rad, MRP.S(2), PAL.cream) end
			draw.SimpleText(r.label, MRP.Font.BodyStrong, r.x + r.w / 2, r.y + r.h / 2, PAL.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			UI.Panel(r.x, r.y, r.w, r.h, rad, MRP.S(1), { single = true, edge = over and PAL.neon or PAL.gold,
				top = over and PAL.plumHi or PAL.plum })
			UI.Text(r.label, MRP.Font.BodyStrong, r.x + r.w / 2, r.y + r.h / 2, PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local function hit(rects, x, y)
	for _, r in ipairs(rects) do
		if x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h then return r end
	end
end

 
local function pokerButtons(snap, seat)
	local s = snap and snap.s and snap.s[seat]
	if not s then return {} end

	local list = {}
	local bb = snap.bb or 20

	 
	local canBuy = (not s.ih or s.f) and (s.st or 0) < (snap.bmax or 0)
	if canBuy then
		local room = (snap.bmax or 0) - (s.st or 0)
		local lo = math.max((snap.bmin or 0) - (s.st or 0), bb)
		L.buyin = math.Clamp(L.buyin or (snap.bmin or bb), math.min(lo, room), room)
		list[#list + 1] = { id = "buyin", label = "Se caver de " .. C.Format(L.buyin), primary = (s.st or 0) == 0, value = L.buyin }
	end

	if snap.t == seat and s.ih and not s.f then
		local toCall = (snap.hi or 0) - (s.b or 0)
		local maxTo = (s.b or 0) + (s.st or 0)
		local minTo = math.min(maxTo, (snap.hi or 0) + math.max(snap.mr or bb, bb))
		L.raise = math.Clamp(L.raise or minTo, minTo, maxTo)

		list[#list + 1] = { id = "fold", label = "Se coucher" }
		if toCall <= 0 then
			list[#list + 1] = { id = "check", label = "Parole", primary = true }
		else
			list[#list + 1] = { id = "call", label = "Suivre " .. C.Format(math.min(toCall, s.st or 0)), primary = true }
		end
		if maxTo > (snap.hi or 0) and (s.st or 0) > toCall then
			if L.raise < maxTo then
				list[#list + 1] = { id = "raise", label = ((snap.hi or 0) > 0 and "Relancer à " or "Miser ") .. C.Format(L.raise), value = L.raise }
			end
			list[#list + 1] = { id = "allin", label = "Tapis " .. C.Format(maxTo) }
		end
	end

	return list
end

local function holdemButtons(snap, seat)
	local s = snap and snap.s and snap.s[seat]
	if not s or snap.p ~= "decide" or s.d or #(s.k or {}) == 0 then return {} end
	return {
		{ id = "hfold", label = "Se coucher" },
		{ id = "hcall", label = "Suivre " .. C.Format((s.a or 0) * 2), primary = true },
	}
end

local function rackChips()
	local out = {}
	local max = C.HoldemMax()
	for k = #C.Chips, 1, -1 do
		local chip = C.Chips[k]
		if chip.value <= max then out[#out + 1] = chip end
	end
	return out
end

local function rackRects(w, h)
	local chips = rackChips()
	local r, gap = MRP.S(30), MRP.S(14)
	local total = #chips * r * 2 + (#chips - 1) * gap
	local x0 = (w - total) / 2 + r
	local y = h - MRP.S(150)
	local out = {}
	for i, chip in ipairs(chips) do out[i] = { x = x0 + (i - 1) * (r * 2 + gap), y = y, r = r, chip = chip } end
	return out
end

local function openView(ent, seat)
	local holdem = isHoldem(ent)
	L.ent, L.seat = ent, seat
	L.mx, L.my = ScrW() / 2, ScrH() / 2
	L.buyin, L.raise = nil, nil

	local back = G.SeatPos(seat)
	local toCenter = Vector(-back.x, -back.y, 0)
	toCenter:Normalize()
	local eye = ent:LocalToWorld(back + toCenter * 6 + Vector(0, 0, G.top + 30))
	local target = ent:LocalToWorld(LerpVector(0.6, G.FeltPoint(seat, 6, G.top), Vector(0, 0, G.top)))

	local function buttons(w, h)
		local snap = stateOf(ent)
		return buttonRects(w, h, holdem and holdemButtons(snap, seat) or pokerButtons(snap, seat))
	end

	V.Open({
		kind = holdem and "holdem" or "poker",
		ent = ent,
		pos = eye, ang = (target - eye):Angle(), fov = 64,

		alive = function()
			local e, i = mySeat()
			return e == ent and i == seat
		end,

		quit = function()
			if holdem then sendHoldem(OPH.LEAVE) else sendPoker(OPP.LEAVE) end
			V.Close()
		end,

		onClose = function() L.ent = nil end,

		move = function(x, y) L.mx, L.my = x, y end,

		wheel = function(d)
			local snap = stateOf(ent)
			if holdem or not snap then return end
			local bb = snap.bb or 20
			local s = snap.s and snap.s[seat]
			if snap.t == seat and s and s.ih then
				L.raise = (L.raise or 0) + (d > 0 and bb or -bb)
			else
				L.buyin = (L.buyin or 0) + (d > 0 and bb * 5 or -bb * 5)
			end
			C.Sound("Chip", ent, 50, math.random(100, 115))
		end,

		press = function(code, x, y)
			local snap = stateOf(ent)
			if holdem and code == MOUSE_RIGHT then
				if snap and snap.p == "betting" then sendHoldem(OPH.CLEAR) end
				return
			end
			if code ~= MOUSE_LEFT then return end

			if holdem and snap and snap.p == "betting" then
				for _, rc in ipairs(rackRects(ScrW(), ScrH())) do
					if (x - rc.x) ^ 2 + (y - rc.y) ^ 2 <= rc.r ^ 2 then
						sendHoldem(OPH.ADD, rc.chip.value)
						return
					end
				end
			end

			local b = hit(buttons(ScrW(), ScrH()), x, y)
			if not b then return end
			C.Sound("Button", ent, 55, math.random(130, 140))

			if b.id == "buyin" then sendPoker(OPP.BUYIN, b.value)
			elseif b.id == "fold" then sendPoker(OPP.FOLD)
			elseif b.id == "check" then sendPoker(OPP.CHECK)
			elseif b.id == "call" then sendPoker(OPP.CALL)
			elseif b.id == "raise" then sendPoker(OPP.RAISE, b.value)
			elseif b.id == "allin" then sendPoker(OPP.ALLIN)
			elseif b.id == "hcall" then sendHoldem(OPH.CALL)
			elseif b.id == "hfold" then sendHoldem(OPH.FOLD) end
		end,

		paint = function(w, h)
			local snap = stateOf(ent)
			local s = snap and snap.s and snap.s[seat]

			if holdem then
				V.Balance(w, h, s and (s.a or 0) > 0 and ("Ante : " .. C.Format(s.a)) or nil)
			else
				V.Balance(w, h, s and ("Sur la table : " .. C.Format(s.st or 0)) or nil)
			end

			 
			if snap and snap.dl then
				local mine = (not holdem and snap.t == seat) or (holdem and (snap.p == "betting" or (snap.p == "decide" and s and not s.d)))
				if mine then
					local total = (holdem and snap.p == "betting") and C.BJBetTime() or C.PokerTurnTime()
					local left = math.max(0, snap.dl - CurTime())
					V.Countdown(w, math.Clamp(left / total, 0, 1), left < 5, (holdem and snap.p == "betting" and "Antes : " or "À vous : ") .. math.ceil(left) .. " s")
				end
			end

			 
			if holdem and snap and snap.p == "betting" then
				for _, rc in ipairs(rackRects(w, h)) do C.Chip.Draw2D(rc.x, rc.y, rc.r, rc.chip, 255) end
			end

			drawButtons(buttons(w, h), L.mx, L.my)

			 
			if snap and snap.la and not holdem then
				draw.SimpleText(snap.la, MRP.Font.HudText, w / 2, MRP.SH(62), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			local items = {}
			if holdem then
				if not snap or snap.p == "betting" then
					items = { { "Clic", "Un jeton : l'ante" }, { "Clic droit", "Reprendre l'ante" } }
				elseif snap.p == "decide" and s and not s.d and #(s.k or {}) > 0 then
					items = { { "Suivre", "Deux antes de plus" }, { "Se coucher", "Perdre l'ante" } }
				else
					items = { { "…", PHASE[snap.p] or "" } }
				end
			else
				if snap and snap.t == seat then
					items = { { "Molette", "Montant de la relance" } }
				else
					items = { { "Molette", "Montant de la cave" }, { "…", PHASE[snap and snap.p or "waiting"] or "" } }
				end
			end
			items[#items + 1] = { MRP.Keys.Bind("+jump"), "Se lever" }
			V.Hints(w, h, items)

			V.Pointer(L.mx, L.my, false)
		end,
	})
end

hook.Add("Think", "MRP_Casino.PokerView", function()
	local ent, seat = mySeat()

	if L.ent then
		if ent ~= L.ent or seat ~= L.seat then V.Close() end
		return
	end

	if ent and seat > 0 and not V.Active() then openView(ent, seat) end
end)

 
for _, class in ipairs({ C.Class.Poker, C.Class.Holdem }) do
	for _, ent in ipairs(ents.FindByClass(class)) do C.PokerInit(ent) end
end


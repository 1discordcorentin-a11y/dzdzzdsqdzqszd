-- oink.industries
-- lua source: addons/mrp_basket/lua/mrp_basket/cl_jeu.lua





















local B = MRP_Basket
local C, G, Rg = B.Config, B.Geo, B.Regles
local E = B.E

local function me() return LocalPlayer() end

local function etatDe(ent) return IsValid(ent) and B.Cl[ent:EntIndex()] or nil end

local function monTour(s)
	if not s then return false end
	if s.etat == E.ATTENTE then return s.joueurs[1] == me() end
	return s.etat == E.TIR and s.joueurs[s.tour] == me()
end

local function joue(s)
	return s and (s.joueurs[1] == me() or s.joueurs[2] == me())
end

local function nomDe(p) return IsValid(p) and p:Nick() or "?" end

local function cle(bind, defaut)
	return (MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind(bind, defaut)) or defaut
end

local function avertir(texte)
	if MRP.Notify then MRP.Notify(texte, "warning") end
end

 
local function panierEnMain()
	local ent = me().mrpBskEnt
	if not IsValid(ent) then return nil end
	local s = etatDe(ent)
	if not monTour(s) or not me():Alive() or me():InVehicle() then return nil end
	return ent, s
end

 
function B.Vise(ent)
	local lp = ent:WorldToLocal(me():GetPos())
	return math.sqrt((lp.x - G.RIM_X) ^ 2 + lp.y ^ 2) < C.TirMax + 120 and math.abs(lp.z) < 80
end

 
local function peutTirer(ent)
	local lp = ent:WorldToLocal(me():GetPos())
	if math.abs(lp.z) > 40 then return false, "Tirez depuis le terrain." end
	if lp.x < G.BX + 6 then return false, "Placez-vous devant le panneau." end
	local d = math.sqrt((lp.x - G.RIM_X) ^ 2 + lp.y ^ 2)
	if d < C.TirMin then return false, "Trop près du cercle : reculez un peu." end
	if d > C.TirMax then return false, "Trop loin du panier : rapprochez-vous." end
	return true
end

 
hook.Add("MRP_Basket.Etat", "MRP_Basket.MonPanier", function(idx, s)
	local ent = Entity(idx)
	if joue(s) and s.etat ~= E.FIN then
		me().mrpBskEnt = ent
	elseif me().mrpBskEnt == ent then
		me().mrpBskEnt = nil
	end
end)

 
 
 

B.Arme = nil          

 
function B.Leve()
	local A = B.Arme
	if not A then return 0 end
	return math.min(1, (RealTime() - A.t0) / 0.25)
end

local function tirer(ent, tenu)
	local a = me():EyeAngles()
	net.Start("mrp_basket.Tir")
		net.WriteEntity(ent)
		net.WriteFloat(a.p)
		net.WriteFloat(a.y)
		net.WriteFloat(tenu)
	net.SendToServer()
	B.Attente = RealTime()
end

local function quitter(ent)
	if not IsValid(ent) then return end
	MRP.Confirm("Quitter le concours ?", "À deux, l'adversaire gagne le concours.", function()
		net.Start("mrp_basket.Action")
			net.WriteEntity(ent)
			MRP.Net.WriteString("quitter", 12)
		net.SendToServer()
	end, { confirmLabel = "Quitter", variant = "danger" })
end

local btn = {}
local function front(key, now)
	local was = btn[key]
	btn[key] = now
	return now and not was, (not now) and was
end

hook.Add("CreateMove", "MRP_Basket.Tir", function(cmd)
	local ent = panierEnMain()
	if not ent or not B.Vise(ent) then
		B.Arme = nil
		btn = {}
		return
	end
	local pAtt, rAtt = front("att", cmd:KeyDown(IN_ATTACK))
	local pAtt2 = front("att2", cmd:KeyDown(IN_ATTACK2))
	local pReload = front("reload", cmd:KeyDown(IN_RELOAD))
	local enAttente = B.Attente and RealTime() - B.Attente < 1.5

	if pReload then
		B.Arme = nil
		quitter(ent)
	elseif pAtt and not enAttente and not vgui.CursorVisible() then
		local ok, pourquoi = peutTirer(ent)
		if ok then B.Arme = { t0 = RealTime() } else avertir(pourquoi) end
	elseif rAtt and B.Arme then
		local tenu = RealTime() - B.Arme.t0
		B.Arme = nil
		if tenu > 0.08 then tirer(ent, tenu) end
	elseif pAtt2 and B.Arme then
		B.Arme = nil
	end

	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)
	cmd:RemoveKey(IN_RELOAD)
	if B.Arme then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_JUMP)
		cmd:RemoveKey(IN_DUCK)
	end
end)

 
 
 
 
local ARC_PAS, ARC_MAX = 0.02, 2.5

hook.Add("PostDrawTranslucentRenderables", "MRP_Basket.Arc", function(depth, sky)
	if depth or sky or not B.Arme then return end
	local ent = panierEnMain()
	if not ent or not B.Vise(ent) then return end
	local ply = me()
	local a = ply:EyeAngles()
	local ang = Angle(a.p, a.y, 0)
	local p0w = ply:EyePos() + ang:Forward() * 10 + Vector(0, 0, 2)
	local p0 = ent:WorldToLocal(p0w)
	local la = ent:WorldToLocalAngles(ang)
	local vx, vy, vz = B.VitesseDepart(la.y, B.Elevation(-la.p), B.Vitesse(B.Puissance(RealTime() - B.Arme.t0)))
	local aide
	vx, vy, vz, aide = B.Aide(p0.x, p0.y, p0.z, vx, vy, vz)
	local g = C.Gravite
	local pts = {}
	local t = 0
	while t <= ARC_MAX do
		local z = p0.z + vz * t - 0.5 * g * t * t
		local p = Vector(p0.x + vx * t, p0.y + vy * t, z)
		 
		if t > 0 and ((vz - g * t < 0 and z <= G.RIM_Z) or z < 0) then
			pts[#pts + 1] = ent:LocalToWorld(p)
			break
		end
		pts[#pts + 1] = ent:LocalToWorld(p)
		t = t + ARC_PAS
	end
	local n = #pts
	if n < 2 then return end
	local col = aide and MRP.Color and MRP.Color.Success or (MRP.Brand and MRP.Brand.Peach) or color_white
	render.SetColorMaterial()
	render.StartBeam(n)
	for i, p in ipairs(pts) do
		local u = (i - 1) / (n - 1)
		render.AddBeam(p, 0.7, u, Color(col.r, col.g, col.b, (aide and 235 or 200) * (0.35 + 0.65 * math.min(1, u * 4))))
	end
	render.EndBeam()
end)

 
hook.Add("PreDrawViewModel", "MRP_Basket.Tir", function()
	local ent = panierEnMain()
	if ent and B.Vise(ent) then return true end
end)

hook.Add("HUDShouldDraw", "MRP_Basket.Tir", function(name)
	if name ~= "CHudWeaponSelection" and name ~= "CHudAmmo" and name ~= "CHudSecondaryAmmo" then return end
	local ent = panierEnMain()
	if ent and B.Vise(ent) then return false end
end)

 
 
 

local function action(ent, quoi)
	net.Start("mrp_basket.Action")
		net.WriteEntity(ent)
		MRP.Net.WriteString(quoi, 12)
	net.SendToServer()
end

local A_OUVRIR = { label = "Concours de tirs", icon = "play", onUse = function(ent) action(ent, "ouvrir") end }
local A_REJOINDRE = { label = "Rejoindre le concours", icon = "users", onUse = function(ent) action(ent, "rejoindre") end }
local A_QUITTER = { label = "Quitter le concours", icon = "users", onUse = function(ent) quitter(ent) end }
local L_LIBRE, L_REJOINDRE, L_QUITTER, L_RIEN = { A_OUVRIR }, { A_REJOINDRE }, { A_QUITTER }, {}

B.Plaques = B.Plaques or {}

function B.Plaque(ent)
	if not (MRP.World and MRP.World.Attach) then return end
	local opts = B.Plaques[ent:EntIndex()]
	if not opts or opts.ent ~= ent then
		opts = {
			ent = ent, icon = "target", title = "Basket", subtitle = "Panier libre", center = true, select = true, speed = 6,
			maxDist = 220, actions = L_LIBRE,
			update = function(plate, e)
				local s = etatDe(e)
				if not s then return end
				local p1, p2 = s.joueurs[1], s.joueurs[2]
				if s.etat == E.LIBRE then
					plate.subtitle, plate.tone = "Panier libre : dix tirs, le plus de paniers", "default"
				elseif s.etat == E.ATTENTE then
					plate.subtitle, plate.tone = nomDe(p1) .. " attend un adversaire", "info"
				elseif s.etat == E.FIN then
					plate.subtitle, plate.tone = s.message ~= "" and s.message or "Concours terminé", "success"
				elseif s.solo then
					plate.subtitle, plate.tone = nomDe(p1) .. " tire seul", "default"
				else
					plate.subtitle, plate.tone = nomDe(p1) .. " contre " .. nomDe(p2), "default"
				end
				local list
				if joue(s) and s.etat ~= E.FIN then
					list = L_QUITTER
				elseif s.etat == E.LIBRE then
					list = L_LIBRE
				elseif s.etat == E.ATTENTE and p1 ~= me() then
					list = L_REJOINDRE
				else
					list = L_RIEN
				end
				if plate.actions ~= list then plate.actions = list end
			end,
		}
		B.Plaques[ent:EntIndex()] = opts
	end
	MRP.World.Attach(ent, opts)
end

 
for _, ent in ipairs(ents.FindByClass(C.Class)) do B.Plaque(ent) end

 
 
 
 
 
 
 
 

local function court(texte, font, maxW)
	if MRP.TextWidth(texte, font) <= maxW then return texte end
	local n = utf8 and utf8.len(texte) or #texte
	while n > 1 do
		n = n - 1
		local t = (utf8 and utf8.offset and string.sub(texte, 1, (utf8.offset(texte, n + 1) or (#texte + 1)) - 1) or string.sub(texte, 1, n)) .. "…"
		if MRP.TextWidth(t, font) <= maxW then return t end
	end
	return texte
end

local function lignes(texte, font, maxW)
	local out, cur = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = cur == "" and mot or (cur .. " " .. mot)
		if cur ~= "" and MRP.TextWidth(essai, font) > maxW then
			out[#out + 1] = cur
			cur = mot
			if #out >= 3 then return out end
		else
			cur = essai
		end
	end
	if cur ~= "" and #out < 3 then out[#out + 1] = cur end
	return out
end

B.HUDRect = B.HUDRect or {}

local function hudPartie(s)
	local St = MRP.Sticker
	local rect = B.HUDRect
	rect.visible = false                                

	local margin = MRP_HUD and MRP_HUD.Config and MRP.SH(MRP_HUD.Config.MarginX) or MRP.SH(MRP.Space.MD)
	local dessous = MRP_HUD and MRP_HUD.TopLeftBottom and MRP_HUD.TopLeftBottom()
	local x = margin
	local y = dessous and (dessous + MRP.SH(MRP.Space.MD))
		or (MRP_HUD and MRP_HUD.TopLeftY and MRP_HUD.TopLeftY()) or MRP.SH(MRP.Space.MD)
	local w = MRP.SH(267)
	local iconD, gap = MRP.SH(34), MRP.SH(10)
	local textX = x + iconD + gap
	local droite = x + w
	local innerW = droite - textX
	local headH = MRP.SH(19)
	local enJeu = s.etat == E.TIR or s.etat == E.ATTENTE or s.etat == E.VOL

	 
	local age = s.msgT and (RealTime() - s.msgT) or 10
	local pushed = St.Push(x + iconD / 2, y + iconD / 2, 1 + 0.3 * St.Bounce(age, 0.35))
	St.Icon("target", x + iconD / 2, y + iconD / 2, iconD, MRP.Brand.Peach)
	St.Pop(pushed)

	 
	St.Text("Basket - Concours de tirs", MRP.Font.HudMicro, textX, y + headH / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if s.etat == E.TIR and s.echeance and not s.solo then
		local left = math.max(0, math.ceil(s.echeance - CurTime()))
		if left <= 10 then
			local txt = left .. " s"
			local pw = MRP.TextWidth(txt, MRP.Font.HudStrong) + MRP.SH(10) + MRP.SH(4.5) + MRP.SH(8) * 2
			local fill = left <= 5 and MRP.Color.Danger or MRP.Color.OverlayBg
			local fg = left <= 5 and St.InkOn(fill) or MRP.Color.OverlayText
			St.Pill(droite - pw, y, pw, headH, fill)
			MRP.Icon("clock", droite - pw + MRP.SH(8), y + (headH - MRP.SH(10)) / 2, MRP.SH(10), fg)
			MRP.Draw.Text(txt, MRP.Font.HudStrong, math.Round(droite - MRP.SH(8)), math.Round(y + headH / 2), fg,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
	local ry = y + headH + MRP.SH(4)

	 
	local rowH = MRP.SH(24)
	local cols = (s.solo or not s.joueurs[2]) and { 1 } or { 1, 2 }
	for _, j in ipairs(cols) do
		local cy = ry + rowH / 2
		local actif = enJeu and (s.etat == E.ATTENTE and j == 1 or s.tour == j)
		local score = tostring(s.paniers[j] or 0)
		local sw = MRP.TextWidth(score, MRP.Font.HudValue)
		local name = court(nomDe(s.joueurs[j]), MRP.Font.HudStrong, droite - textX - sw - MRP.SH(22))
		local tw = MRP.TextWidth(name, MRP.Font.HudStrong)
		local nx = textX + MRP.SH(7)
		if actif then St.Pill(textX, cy - MRP.SH(10), tw + MRP.SH(14), MRP.SH(20), MRP.Brand.Coral) end
		St.Text(name, MRP.Font.HudStrong, nx, cy, actif and St.InkOn(MRP.Brand.Coral) or MRP.Color.OverlayText,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		St.Text(score, MRP.Font.HudValue, droite, cy, MRP.Color.OverlayText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		ry = ry + rowH + MRP.SH(2)
		 
		local r = MRP.SH(5)
		local pas = (innerW - r * 2) / (Rg.TIRS - 1)
		for k = 1, Rg.TIRS do
			local cx = textX + r + (k - 1) * pas
			local h = s.hist[j] and s.hist[j][k]
			if k > (s.tirs[j] or 0) then
				St.Circle(cx, ry + r, r, MRP.Color.OverlayBg, 0.45)
			elseif h then
				St.Circle(cx, ry + r, r, MRP.Brand.Peach)
			else
				St.Circle(cx, ry + r, r, MRP.Color.OverlaySoft, 0.35)
			end
		end
		ry = ry + r * 2 + MRP.SH(8)
	end

	 
	if s.message ~= "" and s.msgT and age < 5 then
		local a = math.Clamp(5 - age, 0, 1)
		local lineH = MRP.LineHeight and MRP.LineHeight("HudText", 1.25) or MRP.SH(17)
		for i, l in ipairs(lignes(s.message, MRP.Font.HudText, innerW)) do
			St.Text(l, MRP.Font.HudText, textX, ry + (i - 1) * lineH + lineH / 2, MRP.Fade(MRP.Color.OverlaySoft, a),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			ry = ry + lineH
		end
	end

	 
	rect.x, rect.y, rect.w = x, y, w
	rect.h = math.max(iconD, ry - y)
	rect.visible, rect.frame = true, FrameNumber()
	if MRP_HUD and MRP_HUD.TopLeftColumn then MRP_HUD.TopLeftColumn.basket = rect end
end

local function rangeeTouches(items, y)
	local St = MRP.Sticker
	local w = ScrW()
	local font = MRP.Font.HudText
	local gap, sep = MRP.SH(6), MRP.SH(16)
	local total = 0
	for _, it in ipairs(items) do
		it.kw = MRP.TextWidth(it[1], MRP.Font.HudStrong) + MRP.SH(6) * 2
		it.tw = MRP.TextWidth(it[2], font)
		total = total + it.kw + gap + it.tw + sep
	end
	local x = (w - total + sep) / 2
	for _, it in ipairs(items) do
		St.Key(it[1], x, y, false)
		St.Text(it[2], font, x + it.kw + gap, y, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + it.kw + gap + it.tw + sep
	end
end

local function hudTir(ent)
	local St = MRP.Sticker
	local w, h = ScrW(), ScrH()
	local y = h - MRP.SH(70)
	if not B.Vise(ent) then
		St.Text("À vous de tirer : revenez au panier", MRP.Font.HudText, w / 2, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end
	if B.Arme then
		rangeeTouches({ { cle("+attack", "Clic gauche"), "Relâcher : tirer" }, { cle("+attack2", "Clic droit"), "Baisser les bras" } }, y)
		 
		local f = B.Puissance(RealTime() - B.Arme.t0)
		local bw, bh = MRP.SH(260), MRP.SH(14)
		local bx, by = (w - bw) / 2, y - MRP.SH(40)
		St.Pill(bx, by, bw, bh, MRP.Color.OverlayBg)
		if f > 0.003 then
			local inset = bh * 0.18
			local ih = bh - inset * 2
			MRP.Draw.GradientRounded(bx + inset, by + inset, math.max((bw - inset * 2) * f, ih), ih, ih / 2, MRP.Grad.Ruban, 0)
		end
		St.Text("Force", MRP.Font.HudStrong, w / 2, by - MRP.SH(12), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		local ok, pourquoi = peutTirer(ent)
		if ok then
			rangeeTouches({
				{ cle("+attack", "Clic gauche"), "Regardez le cercle, tenez puis relâchez" },
				{ cle("+reload", "R"), "Quitter" },
			}, y)
		else
			St.Text(pourquoi, MRP.Font.HudText, w / 2, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

local function panierProche()
	local mien = me().mrpBskEnt
	if IsValid(mien) and etatDe(mien) then return mien end
	local best, bd
	local it, st, i0
	if MRP.EachOfClass then it, st, i0 = MRP.EachOfClass(C.Class) else it, st, i0 = ipairs(ents.FindByClass(C.Class)) end
	for _, ent in it, st, i0 do
		local s = etatDe(ent)
		if s and s.etat ~= E.LIBRE then
			local d = EyePos():DistToSqr(ent:LocalToWorld(Vector(G.RIM_X + 120, 0, 60)))
			if d < 420 * 420 and (not bd or d < bd) then best, bd = ent, d end
		end
	end
	return best
end

local function hud()
	local ent = panierProche()
	if not IsValid(ent) then return end
	local s = etatDe(ent)
	if not s or s.etat == E.LIBRE then return end
	hudPartie(s)
	if monTour(s) and ent == me().mrpBskEnt then hudTir(ent) end
end

hook.Add("HUDPaint", "MRP_Basket.Hud", function()
	if not (MRP.Sticker and MRP.Draw and MRP.Draw.Screen) then return end
	MRP.Draw.Screen(hud)
end)


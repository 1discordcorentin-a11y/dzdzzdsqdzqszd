-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_zones.lua



























local C = MRP_Chasse
local Ed = C.Trace or {}
C.Trace = Ed

local UP = Vector(0, 0, 1)
local OUTIL = "mrp_chasse_trace"
local AIMANT = 64
local SAISIE = 96          
local DESSIN = 14000       
local ETIQUETTE = 9000

local VOIR = CreateClientConVar("mrp_chasse_zones_voir", "0", false, false,
	"Voir les zones de chasse sans tenir l'outil de tracé (staff)")

local function S(v) return MRP.S and MRP.S(v) or v end

 
 
 

local attente, numero = {}, 0

 
local function demander(action, data, rappel)
	numero = numero % 65535 + 1
	local req = numero
	attente[req] = rappel or false
	timer.Simple(6, function()
		local cb = attente[req]
		if cb ~= nil then
			attente[req] = nil
			if cb then cb(false, "timeout") end
		end
	end)
	net.Start("mrp_chasse.Zone")
		net.WriteUInt(req, 16)
		net.WriteUInt(action, 3)
		MRP.Net.WriteTable(data)
	net.SendToServer()
end

net.Receive("mrp_chasse.ZoneAck", function()
	local req = net.ReadUInt(16)
	local ok = net.ReadBool()
	local msg = MRP.Net.ReadString(160)
	local uid = MRP.Net.ReadString(40)
	local t = MRP.Net.ReadTable(4096)
	local cb = attente[req]
	attente[req] = nil
	if cb then cb(ok, msg ~= "" and msg or nil, uid ~= "" and uid or nil, istable(t) and t.v or nil) end
end)

local function refus(ok, msg)
	if not ok then MRP.Notify(msg == "timeout" and "Le serveur n'a pas répondu." or (msg or "Refusé."), "warning") end
end

local function zoneParUid(uid)
	for _, z in ipairs(C.ZonesClient or {}) do
		if z.uid == uid then return z end
	end
end

 
 
 

function Ed.Holding()
	local me = LocalPlayer()
	if not IsValid(me) then return false end
	local w = me:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == OUTIL
end

local function copie(pts)
	local out = {}
	for i, p in ipairs(pts or {}) do out[i] = { p[1], p[2], p[3] } end
	return out
end

 
local function verifier()
	local d = Ed.Draft
	Ed.Probleme = nil
	if not d or #d.pts < 3 then return end
	if C.Geo.SeCroise(d.pts) then Ed.Probleme = "Le contour se croise lui-même." end
end

function Ed.Changed()
	if Ed.Draft then Ed.Draft.modifie = true end
	verifier()
end

function Ed.Nouveau()
	Ed.Draft = { pts = {} }
	Ed.Grab = nil
	verifier()
end

function Ed.Charger(z)
	Ed.Draft = { uid = z.uid, nom = z.nom, pts = copie(z.pts) }
	Ed.Grab = nil
	verifier()
end

function Ed.Abandonner()
	Ed.Draft, Ed.Grab, Ed.Probleme = nil, nil, nil
end

 
local function sommetProche(pos, dist, saufUid)
	local best, bestZ, bestD = nil, nil, dist * dist
	for _, z in ipairs(C.ZonesClient or {}) do
		if z.uid ~= saufUid then
			for _, p in ipairs(z.pts) do
				local v = Vector(p[1], p[2], p[3])
				local d = v:DistToSqr(pos)
				if d < bestD then best, bestZ, bestD = v, z, d end
			end
		end
	end
	return best, bestZ
end

local function viser()
	local me = LocalPlayer()
	local start = me:EyePos()
	local tr = util.TraceLine({ start = start, endpos = start + me:GetAimVector() * 30000,
		filter = me, mask = MASK_PLAYERSOLID_BRUSHONLY })
	if not tr.Hit or tr.HitSky then return nil end
	return tr.HitPos
end

 
function Ed.Aim()
	local pos = viser()
	if not pos then return nil end
	if not LocalPlayer():KeyDown(IN_SPEED) then
		local v = sommetProche(pos, AIMANT, Ed.Draft and Ed.Draft.uid)
		if v then return v, true end
	end
	return pos, false
end

local function point(v) return { math.Round(v.x), math.Round(v.y), math.Round(v.z) } end

 
 
 

function Ed.Primary()
	local pos = Ed.Aim()
	if not pos then return end
	if not Ed.Draft then Ed.Nouveau() end
	local d = Ed.Draft

	if Ed.Grab and d.pts[Ed.Grab] then
		d.pts[Ed.Grab] = point(pos)
		Ed.Grab = nil
		MRP.Play("Select")
		return Ed.Changed()
	end

	if #d.pts >= C.ZonePointsMax then
		return MRP.Notify(("%d points au plus."):format(C.ZonePointsMax), "warning")
	end
	d.pts[#d.pts + 1] = point(pos)
	MRP.Play("Click")
	Ed.Changed()
end

function Ed.Secondary()
	local d = Ed.Draft
	if not d then return end
	if Ed.Grab then
		Ed.Grab = nil
		MRP.Play("ToggleOff")
		return
	end
	if #d.pts == 0 then return end
	d.pts[#d.pts] = nil
	MRP.Play("ToggleOff")
	Ed.Changed()
end

function Ed.Use()
	local pos = viser()
	if not pos then return end
	local d = Ed.Draft

	if Ed.Grab then Ed.Grab = nil return end

	if d and #d.pts > 0 then
		 
		local bestI, bestD = nil, SAISIE * SAISIE
		for i, p in ipairs(d.pts) do
			local dist = Vector(p[1], p[2], p[3]):DistToSqr(pos)
			if dist < bestD then bestI, bestD = i, dist end
		end
		if bestI then
			Ed.Grab = bestI
			MRP.Play("Select")
			return
		end

		 
		local n = #d.pts
		for i = 1, n do
			local a, b = d.pts[i], d.pts[i % n + 1]
			local mid = Vector((a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2)
			if mid:DistToSqr(pos) < SAISIE * SAISIE then
				if n >= C.ZonePointsMax then return end
				table.insert(d.pts, i + 1, point(mid))
				Ed.Grab = i + 1
				MRP.Play("Select")
				return Ed.Changed()
			end
		end
		return
	end

	 
	local _, z = sommetProche(pos, SAISIE)
	if z then
		Ed.Charger(z)
		MRP.Play("Select")
		MRP.Notify(("« %s » reprise dans l'outil."):format(z.nom), "info")
	end
end

 
local function enregistrer(nom, rappel)
	local d = Ed.Draft
	demander(1, { uid = d.uid, nom = nom, pts = d.pts }, function(ok, msg, uid)
		if not ok then return refus(ok, msg) end
		if msg then MRP.Notify(msg, "success") end
		Ed.Abandonner()
		if rappel then rappel(uid) end
	end)
end

 
function Ed.Panneau()
	local d = Ed.Draft

	if not d or #d.pts == 0 then
		local pos = LocalPlayer():GetPos()
		local ici = C.ClientZoneAt(pos)
		return C.OuvrirZones(ici and ici.uid)
	end

	local choix = {}
	if #d.pts >= 3 and not Ed.Probleme then
		choix[#choix + 1] = { label = d.uid and "Enregistrer le tracé" or "Enregistrer la nouvelle zone", data = "save" }
	end
	if d.uid then choix[#choix + 1] = { label = "Réglages de la zone", data = "regler" } end
	choix[#choix + 1] = { label = d.uid and "Annuler les changements du tracé" or "Effacer le brouillon", data = "jeter" }

	local sous = Ed.Probleme or (#d.pts < 3 and "3 points au moins pour fermer une zone.")
		or ("%d points ; le contour se ferme seul entre le dernier et le premier."):format(#d.pts)

	MRP.Choose(d.uid and ("« %s »"):format(d.nom or "Zone") or "Nouvelle zone", choix, function(_, _, quoi)
		if quoi == "save" then
			if d.uid then return enregistrer(nil) end
			MRP.Prompt("Nouvelle zone de chasse", "Son nom (l'encyclopédie le montre aux chasseurs)", function(nom)
				enregistrer(nom or "", function(uid) C.OuvrirZones(uid) end)
			end, { placeholder = "Forêt des Sables, Bois du lac..." })
		elseif quoi == "regler" then
			C.OuvrirZones(d.uid)
		elseif quoi == "jeter" then
			Ed.Abandonner()
			MRP.Play("ToggleOff")
		end
	end, { subtitle = sous })
end

hook.Add("PlayerBindPress", "MRP_Chasse.Trace", function(_, bind, pressed)
	if not pressed or not Ed.Holding() then return end
	if bind:find("+reload", 1, true) then Ed.Panneau() return true end
	if bind:find("+use", 1, true) then Ed.Use() return true end
end)

 
 
 

local trait = Material("sprites/physbeam")

local function couleur(nom, defaut)
	return (MRP.Color and MRP.Color[nom]) or defaut
end

 
 
local function voir()
	if Ed.Holding() then return true end
	return VOIR:GetBool() and MRP.HasAccess(LocalPlayer(), C.Privilege)
end

local function dessinerContour(pts, col, ferme, largeur)
	local n = #pts
	render.SetMaterial(trait)
	for i = 1, (ferme and n or n - 1) do
		local a, b = pts[i], pts[i % n + 1]
		render.DrawBeam(Vector(a[1], a[2], a[3] + 6), Vector(b[1], b[2], b[3] + 6), largeur, 0, 1, col)
	end
	render.SetColorMaterial()
	for _, p in ipairs(pts) do
		render.DrawSphere(Vector(p[1], p[2], p[3] + 6), largeur * 0.9, 8, 8, col)
	end
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Chasse.Trace", function(depth, sky)
	if depth or sky or not voir() then return end
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local eye = me:EyePos()

	cam.IgnoreZ(true)

	local d = Ed.Draft
	for _, z in ipairs(C.ZonesClient or {}) do
		if not (d and d.uid == z.uid) and Vector(z.cx, z.cy, z.pos.z):DistToSqr(eye) < (DESSIN + math.sqrt(z.aire)) ^ 2 then
			dessinerContour(z.pts, ColorAlpha(couleur("TextMuted", Color(160, 160, 170)), 170), true, 8)
		end
	end

	if d then
		local pts = copie(d.pts)
		local aim = Ed.Aim()
		if Ed.Grab and pts[Ed.Grab] and aim then pts[Ed.Grab] = point(aim) end
		local col = Ed.Probleme and couleur("Danger", Color(220, 70, 60)) or couleur("Accent", Color(237, 107, 82))
		if #pts > 0 then dessinerContour(pts, col, #pts >= 3, 12) end

		 
		if aim and not Ed.Grab and #pts > 0 then
			local a, b = pts[#pts], pts[1]
			render.SetMaterial(trait)
			render.DrawBeam(Vector(a[1], a[2], a[3] + 6), aim + UP * 6, 6, 0, 1, ColorAlpha(col, 120))
			if #pts >= 2 then render.DrawBeam(aim + UP * 6, Vector(b[1], b[2], b[3] + 6), 4, 0, 1, ColorAlpha(col, 60)) end
		end
	end

	if Ed.Holding() then
		local aim, aimante = Ed.Aim()
		if aim then
			render.SetColorMaterial()
			render.DrawSphere(aim + UP * 6, aimante and 14 or 9, 10, 10,
				aimante and couleur("Success", Color(90, 190, 120)) or couleur("Text", color_white))
		end
	end

	cam.IgnoreZ(false)
end)

hook.Add("HUDPaint", "MRP_Chasse.Trace", function()
	if not voir() then return end
	local me = LocalPlayer()
	local eye = me:EyePos()

	 
	for _, z in ipairs(C.ZonesClient or {}) do
		local c = Vector(z.cx, z.cy, z.zmax + 120)
		if c:DistToSqr(eye) < ETIQUETTE * ETIQUETTE then
			local sc = c:ToScreen()
			if sc.visible then
				local n = table.Count(z.especes or {})
				draw.SimpleText(z.nom, MRP.Font.HudText or MRP.Font.Small, sc.x, sc.y, couleur("Text", color_white), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				draw.SimpleText(n == 0 and "aucune espèce" or (n .. (n > 1 and " espèces" or " espèce")), MRP.Font.Small, sc.x, sc.y,
					n == 0 and couleur("Warning", Color(230, 180, 60)) or couleur("TextMuted", Color(170, 170, 180)), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end
		end
	end

	if not Ed.Holding() then return end

	 
	local d = Ed.Draft
	local key = MRP.Keys and MRP.Keys.Bind or function(b) return b end
	local titre
	if d then
		titre = (d.uid and ("« " .. (d.nom or "Zone") .. " »") or "Nouvelle zone") .. " : " .. #d.pts .. " point" .. (#d.pts > 1 and "s" or "")
		if Ed.Probleme then titre = titre .. " - " .. Ed.Probleme end
	else
		titre = "Outil de tracé : visez le sol et posez le premier point"
	end
	local lignes = {
		"Clic gauche : un point   Clic droit : retirer le dernier",
		key("+use") .. " : saisir un point, en ajouter un sur un côté" .. (d and "" or ", reprendre une zone"),
		key("+reload") .. " : " .. (d and "enregistrer" or "réglages de la zone") .. "   Sprint : sans aimant",
	}

	local font, petite = MRP.Font.HudText or MRP.Font.Small, MRP.Font.Small
	surface.SetFont(font)
	local w = surface.GetTextSize(titre)
	surface.SetFont(petite)
	for _, l in ipairs(lignes) do w = math.max(w, (surface.GetTextSize(l))) end
	local pad, lh = S(14), S(22)
	local W, H = w + pad * 2, pad * 2 + S(28) + #lignes * lh
	local x, y = ScrW() / 2 - W / 2, ScrH() - H - S(120)
	MRP.Draw.RoundedBox(x, y, W, H, S(MRP.Radius and MRP.Radius.MD or 8), couleur("OverlayBg", Color(15, 15, 20, 220)))
	draw.SimpleText(titre, font, x + pad, y + pad, Ed.Probleme and couleur("Danger", Color(220, 70, 60)) or couleur("Text", color_white))
	for i, l in ipairs(lignes) do
		draw.SimpleText(l, petite, x + pad, y + pad + S(28) + (i - 1) * lh, couleur("TextMuted", Color(170, 170, 180)))
	end
end)

 
 
 

local RARETES = { { value = 1, label = "Commun" }, { value = 2, label = "Peu commun" }, { value = 3, label = "Rare" } }
local RARETE_NOM = { "Commun", "Peu commun", "Rare" }

local fen

local function especesTriees()
	local out = {}
	for _, e in ipairs(C.Especes or {}) do out[#out + 1] = e end
	table.sort(out, function(a, b) return a.nom < b.nom end)
	return out
end

local function reglageDe(uid, id)
	local z = zoneParUid(uid)
	return z and z.especes and z.especes[id]
end

local function tousMoments()
	local m = {}
	for _, x in ipairs(C.Moments) do m[#m + 1] = x.id end
	return m
end

function C.OuvrirZones(uidChoisi)
	if IsValid(fen) then fen:Remove() end

	local f = vgui.Create("MRPFrame")
	fen = f
	f:SetTitle("Zones de chasse")
	if f.SetSubtitle then f:SetSubtitle("Chaque zone tracée et les bêtes qui y vivent") end
	if f.SetResponsiveSize then f:SetResponsiveSize(0.78, 0.82, 1100, 680, 1600, 960) else f:SetSize(1300, 860) f:Center() end
	if f.Open then f:Open() else f:MakePopup() end

	local body = f.Body or f
	local gap = S(MRP.Space and MRP.Space.MD or 12)
	local choisie = uidChoisi or (C.ZonesClient[1] and C.ZonesClient[1].uid)
	local espece = nil    
	local poignees = {}

	local function bouton(parent, label, icone, variant)
		local b = vgui.Create("MRPButton", parent)
		b:SetButtonSize("sm")
		b:SetLabel(label)
		if icone then b:SetIcon(icone) end
		b:SetVariant(variant or "secondary")
		return b
	end

	 
	local colZones = vgui.Create("Panel", body)
	colZones:Dock(LEFT)
	colZones:DockMargin(0, 0, gap, 0)
	local colEspeces = vgui.Create("Panel", body)
	colEspeces:Dock(LEFT)
	colEspeces:DockMargin(0, 0, gap, 0)
	local colReglages = vgui.Create("Panel", body)
	colReglages:Dock(FILL)

	function body:PerformLayout(w)
		colZones:SetWide(math.floor(w * 0.24))
		colEspeces:SetWide(math.floor(w * 0.28))
	end

	local bOutil = bouton(colZones, "Tracer une zone", "edit", "primary")
	bOutil:Dock(TOP)
	bOutil:DockMargin(0, 0, 0, S(10))
	bOutil.DoClick = function()
		RunConsoleCommand("mrp_chasse_trace")
		Ed.Abandonner()
		f:Close()
	end

	local basZones = vgui.Create("Panel", colZones)
	basZones:Dock(BOTTOM)
	basZones:SetTall(S(42))
	basZones:DockMargin(0, S(10), 0, 0)
	local bRetracer = bouton(basZones, "Retracer", "edit")
	local bSuppr = bouton(basZones, "Supprimer", "trash", "ghost")
	function basZones:PerformLayout(w, h)
		local half = math.floor((w - S(8)) / 2)
		bRetracer:SetPos(0, 0) bRetracer:SetSize(half, h)
		bSuppr:SetPos(half + S(8), 0) bSuppr:SetSize(w - half - S(8), h)
	end

	local listeZones = vgui.Create("MRPScrollPanel", colZones)
	listeZones:Dock(FILL)
	local listeEspeces = vgui.Create("MRPScrollPanel", colEspeces)
	listeEspeces:Dock(FILL)
	local defil = vgui.Create("MRPScrollPanel", colReglages)
	defil:Dock(FILL)

	local construireZones, construireEspeces, construireReglages

	function construireZones()
		listeZones:Clear()
		if #C.ZonesClient == 0 then
			local vide = listeZones:Add("Panel")
			vide:Dock(TOP)
			vide:SetTall(S(48))
			function vide:Paint()
				draw.SimpleText("Aucune zone pour l'instant.", MRP.Font.Small, 0, 0, MRP.Color.TextMuted)
				draw.SimpleText("« Tracer une zone » donne l'outil.", MRP.Font.Small, 0, S(22), MRP.Color.TextMuted)
			end
		end
		for _, z in ipairs(C.ZonesClient) do
			local row = listeZones:Add("MRPListItem")
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, S(6))
			row:SetLabel(z.nom)
			local n = table.Count(z.especes or {})
			row:SetMeta(n == 0 and "Aucune espèce" or (n .. (n > 1 and " espèces" or " espèce")))
			row:SetMetaColor(n == 0 and MRP.Color.Warning or MRP.Color.TextMuted)
			row:SetSelected(z.uid == choisie)
			row.DoClick = function()
				if choisie == z.uid then return end
				choisie, espece = z.uid, nil
				construireZones()
				construireEspeces()
				construireReglages()
			end
		end
		local ok = zoneParUid(choisie) ~= nil
		bRetracer:SetEnabled(ok)
		bSuppr:SetEnabled(ok)
	end

	function construireEspeces()
		listeEspeces:Clear()
		local z = zoneParUid(choisie)
		if not z then return end

		local tete = listeEspeces:Add("MRPListItem")
		tete:Dock(TOP)
		tete:DockMargin(0, 0, 0, S(10))
		tete:SetLabel("Réglages de la zone")
		tete:SetMeta(("%d bêtes, une toutes les %d s"):format(z.max or 0, z.delai or 0))
		tete:SetSelected(espece == nil)
		tete.DoClick = function()
			espece = nil
			construireEspeces()
			construireReglages()
		end

		for _, e in ipairs(especesTriees()) do
			local cfg = z.especes[e.id]
			local row = listeEspeces:Add("MRPListItem")
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, S(4))
			row:SetLabel(e.nom)
			if cfg then
				row:SetMeta(("%s - %d"):format(RARETE_NOM[cfg.r] or "", cfg.f))
				row:SetMetaColor((MRP.Color.Rarity and MRP.Color.Rarity[cfg.r]) or MRP.Color.Text)
			else
				row:SetMeta(e.actif and "Absente" or "Absente (coupée au catalogue)")
				row:SetMetaColor(MRP.Color.TextMuted)
			end
			row:SetSelected(espece == e.id)
			row.DoClick = function()
				espece = e.id
				construireEspeces()
				construireReglages()
			end
		end
	end

	local function titre(texte, aide)
		local t = defil:Add("Panel")
		t:Dock(TOP)
		t:SetTall(S(aide and 58 or 36))
		t:DockMargin(0, S(4), 0, S(6))
		function t:Paint(w)
			draw.SimpleText(texte, MRP.Font.Title, 0, 0, MRP.Color.Text)
			if aide then draw.SimpleText(aide, MRP.Font.Small, 0, S(30), MRP.Color.TextMuted) end
		end
	end

	local function carte(def, get, push)
		local h = MRP.ConfigUI.Build(defil, def, { get = get, push = push })
		if h then
			if IsValid(h.card) then h.card:Dock(TOP) h.card:DockMargin(0, 0, 0, S(8)) end
			poignees[#poignees + 1] = h
		end
		return h
	end

	local function champZone(cle)
		return function(v, onAck)
			demander(3, { uid = choisie, champ = cle, v = v }, function(ok, msg, _, val) onAck(ok, msg, val) end)
		end
	end

	 
	local function pousserEspece(id, modifier)
		return function(v, onAck)
			local cfg = table.Copy(reglageDe(choisie, id) or {})
			modifier(cfg, v)
			demander(4, { uid = choisie, espece = id, cfg = cfg }, function(ok, msg, _, val) onAck(ok, msg, val) end)
		end
	end

	function construireReglages()
		defil:Clear()
		poignees = {}
		local z = zoneParUid(choisie)
		if not z then return end
		local uid = choisie

		if not espece then
			titre(z.nom, "Le nom que lisent les chasseurs, et combien de bêtes y vivent à la fois.")
			carte({ key = "nom", type = "text", maxlen = 48, label = "Nom",
				help = "L'encyclopédie le montre : « Forêt des Sables », « Bois du lac »..." },
				function() local x = zoneParUid(uid) return x and x.propre or "" end, champZone("nom"))
			carte({ key = "max", type = "number", min = 1, max = 30, decimals = 0, label = "Bêtes en même temps",
				help = "Tant qu'un chasseur est dans la zone. Les appeaux du chasseur le mieux équipé en ajoutent un peu." },
				function() local x = zoneParUid(uid) return x and x.max end, champZone("max"))
			carte({ key = "delai", type = "number", min = 1, max = 120, decimals = 0, suffix = " s", label = "Une bête de plus toutes les",
				help = "Le temps entre deux apparitions, à peu près." },
				function() local x = zoneParUid(uid) return x and x.delai end, champZone("delai"))
			return
		end

		local e = C.ParId[espece]
		if not e then return end
		local id = espece
		local cfg = reglageDe(uid, id)
		titre(e.nom, cfg and "Ce qu'elle vaut dans cette zone." or "Absente de cette zone.")

		carte({ key = "present", type = "bool", label = "Vit dans cette zone",
			help = e.actif and "Cochée : elle peut apparaître ici, avec les réglages ci-dessous." or "Coupée au catalogue : elle n'apparaîtra nulle part tant qu'elle n'est pas rendue chassable." },
			function() return reglageDe(uid, id) ~= nil end,
			function(v, onAck)
				local nv = v and { f = 10, r = e.rarete or 1, m = tousMoments() } or nil
				demander(4, { uid = uid, espece = id, cfg = nv }, function(ok, msg) onAck(ok, msg, nil) end)
			end)

		if not cfg then return end

		carte({ key = "f", type = "number", min = 1, max = 100, decimals = 0, label = "Fréquence",
			help = "Sa part du tirage face aux autres bêtes de la zone : 50 sort cinq fois plus souvent que 10." },
			function() local c = reglageDe(uid, id) return c and c.f end,
			pousserEspece(id, function(c, v) c.f = v end))
		carte({ key = "r", type = "choice", label = "Rareté dans cette zone", choices = RARETES,
			help = "Ce que lisent les chasseurs (visée, encyclopédie). Les appeaux font sortir plus souvent les peu communes et les rares." },
			function() local c = reglageDe(uid, id) return c and c.r end,
			pousserEspece(id, function(c, v) c.r = tonumber(v) or 1 end))

		for _, md in ipairs(C.Moments) do
			local m = md.id
			local heures = C.MomentHeures and C.MomentHeures(m) or ""
			carte({ key = "m_" .. m, type = "bool", label = md.nom .. (heures ~= "" and (" (" .. heures .. ")") or ""),
				help = m == "nuit" and "Elle n'apparaît qu'aux moments cochés. Tout coché : à toute heure." or nil },
				function()
					local c = reglageDe(uid, id)
					for _, x in ipairs(c and c.m or {}) do if x == m then return true end end
					return false
				end,
				pousserEspece(id, function(c, v)
					local out = {}
					for _, x in ipairs(c.m or {}) do if x ~= m then out[#out + 1] = x end end
					if v then out[#out + 1] = m end
					c.m = out
				end))
		end
	end

	bRetracer.DoClick = function()
		local z = zoneParUid(choisie)
		if not z then return end
		RunConsoleCommand("mrp_chasse_trace")
		Ed.Charger(z)
		MRP.Notify(("« %s » est dans l'outil : déplacez ses points, puis %s pour enregistrer."):format(z.nom,
			MRP.Keys and MRP.Keys.Bind("+reload") or "Rechargement"), "info")
		f:Close()
	end

	bSuppr.DoClick = function()
		local z = zoneParUid(choisie)
		if not z then return end
		MRP.Confirm("Supprimer la zone", ("« %s » et ses réglages disparaissent, ses bêtes s'en vont."):format(z.nom), function()
			demander(2, { uid = z.uid }, function(ok, msg)
				if not ok then return refus(ok, msg) end
				if msg then MRP.Notify(msg, "success") end
			end)
		end, { confirmLabel = "Supprimer", variant = "danger" })
	end

	 
	 
	 
	local forme = nil
	local function formeActuelle()
		local z = zoneParUid(choisie)
		return tostring(choisie) .. "|" .. tostring(espece) .. "|" .. tostring(z ~= nil) .. "|" .. tostring(espece and reglageDe(choisie, espece) ~= nil)
	end

	hook.Add("MRP_Chasse.Zones", f, function()
		if not IsValid(f) then return end
		if not zoneParUid(choisie) then
			choisie, espece = C.ZonesClient[1] and C.ZonesClient[1].uid, nil
		end
		construireZones()
		construireEspeces()
		local nf = formeActuelle()
		if nf ~= forme then
			forme = nf
			construireReglages()
		else
			for _, h in ipairs(poignees) do if h.IsValid and h:IsValid() then h:Sync() end end
		end
	end)

	construireZones()
	construireEspeces()
	construireReglages()
	forme = formeActuelle()

	 
	local ancien = construireReglages
	construireReglages = function()
		ancien()
		forme = formeActuelle()
	end
end


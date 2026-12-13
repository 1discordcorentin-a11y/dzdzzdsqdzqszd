-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_encyclopedie.lua



















local C = MRP_Chasse





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

local RARETES = { "Commun", "Peu commun", "Rare", "Très rare", "Légendaire" }

local function S(v) return MRP.S and MRP.S(v) or v end
local function CS() return MRP.FxStyle and MRP.FxStyle.Carnet end
local function rareteNom(r) return (MRP.Fx and MRP.Fx.Raretes and MRP.Fx.Raretes[r]) or RARETES[r] or "" end

local function kg(v)
	return ((v < 10 and string.format("%.1f", v) or string.format("%d", math.Round(v))):gsub("%.", ","))
end

 
 
function C.ZonesDeEspece(id)
	local out = {}
	for _, z in ipairs(C.ZonesClient or {}) do
		local cfg = z.especes and z.especes[id]
		if istable(cfg) then
			out[#out + 1] = { nom = z.nom or "?", r = tonumber(cfg.r) or 1, m = istable(cfg.m) and cfg.m or {},
				pos = Vector(z.cx, z.cy, (z.zmin + z.zmax) / 2) }
		end
	end
	table.sort(out, function(a, b) return a.nom < b.nom end)
	return out
end







function C.PrixEspece(e)
	local p = e.poids or { 0, 0 }
	return C.Valeur(e, Lerp(1 / 2.6, p[1], p[2])), C.Valeur(e, p[2])
end

 
function C.BaliseZone(nom, pos)
	local P = MRP_Phone
	if not (P and P.SetWaypoint) then
		MRP.Notify("Le GPS du téléphone n'est pas disponible.", "warning")
		return
	end
	P.SetWaypoint(pos, nom, "mrp_chasse.zone")
	MRP.Play("Select")
	MRP.Notify(("GPS : direction « %s »."):format(nom), "success")
end

 
function C.RareteEspece(e)
	local best
	for _, z in ipairs(C.ZonesDeEspece(e.id)) do best = math.min(best or 9, z.r) end
	return best or e.rarete or 1
end

 






local ICONE_MOMENT = { aube = "sun", jour = "sun", crepuscule = "moon", nuit = "moon" }

function C.InfosEspece(e)
	local out = {}

	local zs = C.ZonesDeEspece(e.id)

	local ou = {}
	for _, z in ipairs(zs) do
		ou[#ou + 1] = { icone = "pin", texte = z.nom .. " - " .. rareteNom(z.r), gps = z.pos, zone = z.nom }
	end
	if #ou == 0 then ou[1] = { icone = "pin", doux = true, texte = "Aucune zone de chasse pour l'instant" } end
	out[#out + 1] = { id = "ou", titre = "Où la trouver", lignes = ou }

	 
	local vu, n = {}, 0
	for _, z in ipairs(zs) do
		for _, m in ipairs(z.m) do if not vu[m] then vu[m] = true n = n + 1 end end
	end
	local quand = {}
	if n == 0 or n >= #C.Moments then
		quand[1] = { icone = "clock", texte = "À toute heure" }
	else
		local maintenant = C.Moment and C.Moment()
		for _, md in ipairs(C.Moments) do
			if vu[md.id] then
				local m = md.id
				local h = C.MomentHeures and C.MomentHeures(m) or ""
				quand[#quand + 1] = { icone = ICONE_MOMENT[m] or "clock", fort = m == maintenant,
					texte = md.nom .. (h ~= "" and (", " .. h) or "") .. (m == maintenant and " - maintenant" or "") }
			end
		end
		quand[#quand + 1] = { icone = "clock", doux = true, texte = "Jamais le reste du temps" }
	end
	out[#out + 1] = { id = "quand", titre = "Quand", lignes = quand }

	local fusils = {}
	for _, f in ipairs(C.Fusils or {}) do
		if (f.calibre or 0) == (e.arme or 1) or (f.calibre or 0) <= 0 then fusils[#fusils + 1] = f end
	end
	out[#out + 1] = { id = "arme", titre = "Avec quelle arme", fusils = fusils,
		lignes = { { icone = "weapon", texte = (C.Calibres[e.arme or 1] or "") .. " : une autre arme abîme la peau" },
			{ icone = "lock", doux = true, texte = "Elle ne se montre qu'aux chasseurs qui ont acheté son fusil (ou l'arbalète)" } } }

	local comment = { { icone = "target", texte = "Une balle à la tête ou au cœur : la peau au meilleur prix" } }
	if e.groupe and e.groupe[2] > 1 then
		comment[#comment + 1] = { icone = "users", texte = ("En groupe de %d à %d : les autres fuient au premier coup"):format(e.groupe[1], e.groupe[2]) }
	end
	if e.charge then comment[#comment + 1] = { icone = "warning", texte = "Blessée, elle charge son tireur" } end
	if e.oiseau then comment[#comment + 1] = { icone = "arrowup", texte = "S'envole à l'alerte" } end
	if (e.ouie or 0) >= 1200 then comment[#comment + 1] = { icone = "eye", texte = "Entend de loin : approchez accroupi" } end
	out[#out + 1] = { id = "comment", titre = "Comment la chasser", lignes = comment }

	local courant, haut = C.PrixEspece(e)
	out[#out + 1] = { id = "prix", titre = "Ce qu'elle rapporte", lignes = {
		{ icone = "money", fort = true, texte = ("Environ %s au comptoir"):format(MRP.Money(courant)) },
		{ icone = "star", texte = ("Jusqu'à %s pour un grand sujet"):format(MRP.Money(haut)) },
		{ icone = "info", doux = true, texte = "Moins si la peau est abîmée" },
	} }

	local gab = { { icone = "gauge", texte = ("%s à %s kg"):format(kg(e.poids[1]), kg(e.poids[2])) } }
	if e.cors then gab[#gab + 1] = { icone = "star", texte = ("Bois de %d à %d cors"):format(e.cors[1], e.cors[2]) } end
	if e.trophee then gab[#gab + 1] = { icone = "star", texte = "Sa tête se garde en trophée" } end
	out[#out + 1] = { id = "gabarit", titre = "Gabarit", lignes = gab }

	return out
end

 







local modeles = {}

local function modele(mdl)
	local m = modeles[mdl]
	if IsValid(m) then return m end
	if not (isstring(mdl) and mdl ~= "" and util.IsValidModel(mdl)) then return nil end
	m = ClientsideModel(mdl, RENDERGROUP_OTHER)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m:SetIK(false)
	modeles[mdl] = m
	return m
end

function C.DessinerModele(mdl, x, y, w, h, opts)
	opts = opts or {}
	local m = modele(mdl)
	if not m then return false end
	m:SetPos(vector_origin)
	 
	 
	local lacet = opts.lacet
	if not lacet then
		local a, b = m:GetModelBounds()
		lacet = (b.y - a.y) > (b.x - a.x) and 90 or 0
	end
	m:SetAngles(Angle(0, lacet, 0))
	 
	 
	local mn, mx = m:GetModelBounds()
	local centre = m:LocalToWorld((mn + mx) / 2)
	local dx, dz = math.max(mx.x - mn.x, mx.y - mn.y), (mx.z - mn.z)
	local fov = 30
	local demi = math.max(dx / 2, dz / 2 * w / math.max(h, 1)) * 1.12
	local dist = demi / math.tan(math.rad(fov / 2))
	local cam0 = centre + Vector(0, -dist, dist * 0.08)
	cam.Start3D(cam0, (centre - cam0):Angle(), fov, x, y, w, h, 1, dist * 4)
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(0.9, 0.9, 0.9)
		render.SetModelLighting(BOX_TOP, 1.6, 1.6, 1.6)
		render.SetModelLighting(BOX_FRONT, 1.3, 1.3, 1.3)
		render.SetModelLighting(BOX_BACK, 1.3, 1.3, 1.3)
		m:DrawModel()
		render.SuppressEngineLighting(false)
	cam.End3D()
	return true
end






local images = {}
function C.DessinerFusil(f, x, y, w, h)
	if not f then return end
	local chemin = f.icone
	local mat = chemin and images[chemin]
	if chemin and mat == nil then
		mat = Material(chemin)
		if mat:IsError() then mat = false end
		images[chemin] = mat
	end
	if not mat then return C.DessinerModele(C.ModeleFusil(f), x, y, w, h) end
	 
	local bw, bh = w, w / 2.5
	if bh > h then bh, bw = h, h * 2.5 end
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(x + (w - bw) / 2, y + (h - bh) / 2, bw, bh, 0, 0.3, 1, 0.7)
end

 
function C.ModeleFusil(f)
	local w = f and weapons.Get(f.classe)
	return w and w.WorldModel or ""
end

 

 
local function veinure(x, y, w, h, col, seed)
	surface.SetDrawColor(col.r, col.g, col.b, 120)
	local n = math.floor(h / S(9))
	for i = 1, n do
		local yy = y + i * h / (n + 1) + math.sin(i * 1.7 + seed) * S(3)
		local x0 = x + math.abs(math.sin(i * 2.3 + seed)) * w * 0.3
		surface.DrawRect(x0, yy, w * (0.4 + 0.5 * math.abs(math.cos(i * 0.9 + seed))), math.max(1, S(1)))
	end
end

local function lignes(txt, fnt, w)
	return MRP.WrapText and MRP.WrapText(txt, fnt, w) or { txt }
end

local livre

function C.OuvrirEncyclopedie()
	if IsValid(livre) then livre:Remove() end
	local cs = CS()
	if not cs then return end
	local cov = cs.Couvertures.bois

	local liste = {}
	for _, e in ipairs(C.Especes or {}) do
		if e.actif and e.modele ~= "" and #C.ZonesDeEspece(e.id) > 0 then liste[#liste + 1] = e end
	end
	if #liste == 0 then
		MRP.Notify(#(C.Especes or {}) == 0 and "L'encyclopédie n'est pas encore arrivée du serveur."
			or "Aucune bête n'est encore installée dans une zone de chasse.", "warning")
		return
	end
	table.sort(liste, function(a, b)
		if (a.arme or 1) ~= (b.arme or 1) then return (a.arme or 1) < (b.arme or 1) end
		local ra, rb = C.RareteEspece(a), C.RareteEspece(b)
		if ra ~= rb then return ra < rb end
		return a.nom < b.nom
	end)

	local f = vgui.Create("EditablePanel")
	livre = f
	f:SetSize(math.min(S(cs.W + 120), ScrW() - S(40)), math.min(S(cs.H + 120), ScrH() - S(40)))
	f:Center()
	f:MakePopup()
	f:SetKeyboardInputEnabled(true)
	f.t0 = RealTime()
	 
	f.vif = MRP.Vif ~= nil and MRP.Vif.OpenWindow ~= nil
	vif("OpenWindow", f)
	MRP.Play("Open")
	 
	 
	function f:OnKeyCodePressed(k)
		if k == KEY_ESCAPE or k == KEY_E or k == KEY_TAB then MRP.Play("Close") self:Remove() end
	end
	function f:Think()
		if input.IsKeyDown(KEY_ESCAPE) then
			gui.HideGameUI()
			MRP.Play("Close")
			self:Remove()
		end
	end

	local pad, spine = S(cs.Pad), S(cs.Spine)

	function f:Paint(w, h)
		local base = surface.GetAlphaMultiplier()
		local a = self.vif and 1 or math.Clamp((RealTime() - self.t0) * 6, 0, 1)
		surface.SetAlphaMultiplier(base * a)
		MRP.Draw.RoundedBox(0, 0, w, h, S(cs.Radius), cov[1])
		veinure(S(6), S(6), w - S(12), h - S(12), cov[2], 7)
		surface.SetDrawColor(cov[3])
		surface.DrawOutlinedRect(S(8), S(8), w - S(16), h - S(16), math.max(1, S(2)))
		local px, py, pw, ph = pad, pad, (w - pad * 2 - spine) / 2, h - pad * 2
		MRP.Draw.RoundedBox(px, py, pw, ph, S(6), cs.Page)
		MRP.Draw.RoundedBox(px + pw + spine, py, pw, ph, S(6), cs.Page)
		surface.SetDrawColor(cov[2])
		surface.DrawRect(px + pw, py - S(4), spine, ph + S(8))
		surface.SetAlphaMultiplier(base)
		if MRP.Vif and MRP.Vif.WithPanel then MRP.Vif.WithPanel(self, MRP.Draw.Spark, 0, 0)
		elseif MRP.Draw.Spark then MRP.Draw.Spark(0, 0) end
	end

	local w, h = f:GetSize()
	local pw, ph = (w - pad * 2 - spine) / 2, h - pad * 2
	local inner = S(24)
	local lw, lh = pw - inner * 2, ph - inner * 2

	local choisi = liste[1]

	 
	local gauche = vgui.Create("Panel", f)
	gauche:SetPos(pad + inner, pad + inner)
	gauche:SetSize(lw, lh)
	function gauche:Paint(gw)
		draw.SimpleText("Encyclopédie du gibier", MRP.Font.H2, 0, 0, cs.Ink)
		draw.SimpleText(("%d espèces - où, quand, avec quoi, et ce qu'elles rapportent"):format(#liste), MRP.Font.Body, 0, S(40), cs.InkSoft)
		surface.SetDrawColor(cs.PageEdge)
		surface.DrawRect(0, S(70), gw, math.max(1, S(2)))
	end

	 
	local vueH = math.floor(lh * 0.36)
	local vue = vgui.Create("DModelPanel", gauche)
	vue:SetPos(0, S(82))
	vue:SetSize(lw, vueH)
	vue:SetFOV(30)
	vue.LayoutEntity = function() end

	 
	local defil = vgui.Create("DScrollPanel", gauche)
	defil:SetPos(0, S(82) + vueH + S(12))
	defil:SetSize(lw, lh - (S(82) + vueH + S(12)))
	local barre = defil:GetVBar()
	barre:SetWide(S(6))
	function barre:Paint() end
	function barre.btnUp:Paint() end
	function barre.btnDown:Paint() end
	function barre.btnGrip:Paint(bw, bh) MRP.Draw.RoundedBox(0, 0, bw, bh, bw / 2, cs.PageEdge) end

	 
	local droite = vgui.Create("Panel", f)
	droite:SetPos(pad + pw + spine + inner, pad + inner)
	droite:SetSize(lw, lh)
	 
	droite.defil = 0
	function droite:OnMouseWheeled(delta)
		local max = math.max(0, (self.hauteur or 0) - self:GetTall())
		self.defil = math.Clamp(self.defil - delta * S(70), 0, max)
		return true
	end
	function droite:Paint(dw, dh)
		local e = choisi
		if not e then return end
		local deborde = (self.hauteur or 0) > dh
		if deborde then dw = dw - S(14) end
		local y = -self.defil
		draw.SimpleText(e.nom, MRP.Font.H3, 0, y, cs.Ink)
		y = y + S(36)
		local rar = C.RareteEspece(e)
		local rcol = (MRP.Color.Rarity and MRP.Color.Rarity[rar]) or cs.Ink
		draw.SimpleText(MRP.Upper and MRP.Upper(rareteNom(rar)) or rareteNom(rar), MRP.Font.SmallStrong, 0, y, rcol)
		y = y + S(28)
		if (e.description or "") ~= "" then
			for _, l in ipairs(lignes(e.description, MRP.Font.Body, dw)) do
				draw.SimpleText(l, MRP.Font.Body, 0, y, cs.Ink)
				y = y + S(24)
			end
		end
		local sx, sy = self:LocalToScreen(0, 0)
		local mx, my = self:CursorPos()
		self.cibles = {}
		for _, r in ipairs(C.InfosEspece(e)) do
			y = y + S(10)
			draw.SimpleText(MRP.Upper and MRP.Upper(r.titre) or r.titre, MRP.Font.SmallStrong, 0, y, cs.InkSoft)
			y = y + S(24)
			 
			if r.fusils and #r.fusils > 0 then
				local n = #r.fusils
				local gap = S(12)
				local cw = math.min((dw - gap * (n - 1)) / n, S(220))
				local ch = math.floor(cw * 0.42)
				for i, f in ipairs(r.fusils) do
					local cx = (i - 1) * (cw + gap)
					MRP.Draw.RoundedBox(cx, y, cw, ch + S(26), S(6), cs.PageEdge)
					C.DessinerFusil(f, cx + S(6), y + S(4), cw - S(12), ch - S(4))
					draw.SimpleText(f.court or f.nom, MRP.Font.SmallStrong, cx + cw / 2, y + ch + S(13), cs.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				y = y + ch + S(34)
			end
			for _, l in ipairs(r.lignes or {}) do
				local ic = S(18)
				if MRP.Icon then MRP.Icon(l.icone or "info", S(2), y + S(2), ic, l.fort and (MRP.Brand and MRP.Brand.Coral or cs.Ink) or cs.InkSoft) end
				 
				local large = dw - S(30)
				if l.gps then
					local txt = "Y aller"
					surface.SetFont(MRP.Font.SmallStrong)
					local tw = surface.GetTextSize(txt)
					local bw, bh = tw + S(34), S(22)
					local bx, by = dw - bw, y
					local hov = mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
					MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, hov and cs.Ink or cs.PageEdge)
					if MRP.Icon then MRP.Icon("pin", bx + S(8), by + S(3), S(16), hov and cs.Page or cs.Ink) end
					draw.SimpleText(txt, MRP.Font.SmallStrong, bx + S(28), by + bh / 2, hov and cs.Page or cs.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					self.cibles[#self.cibles + 1] = { bx, by, bw, bh, l.zone, l.gps }
					large = large - bw - S(8)
				end
				for k, t in ipairs(lignes(l.texte, l.fort and MRP.Font.BodyStrong or MRP.Font.Body, large)) do
					draw.SimpleText(t, l.fort and MRP.Font.BodyStrong or MRP.Font.Body, S(30), y, l.doux and cs.InkSoft or cs.Ink)
					y = y + S(23)
				end
			end
		end
		self.hauteur = y + self.defil + S(12)
	end

	 
	local peindre = droite.Paint
	function droite:Paint(dw, dh)
		peindre(self, dw, dh)
		local h = self.hauteur or 0
		if h > dh then
			local bh = math.max(S(30), dh * dh / h)
			local by = (dh - bh) * (self.defil / math.max(h - dh, 1))
			MRP.Draw.RoundedBox(dw - S(6), by, S(6), bh, S(3), cs.PageEdge)
		end
	end
	droite:SetMouseInputEnabled(true)
	local function cibleSous(pnl)
		local mx, my = pnl:CursorPos()
		for _, c in ipairs(pnl.cibles or {}) do
			if mx >= c[1] and mx <= c[1] + c[3] and my >= c[2] and my <= c[2] + c[4] then return c end
		end
	end
	function droite:Think()
		local c = cibleSous(self)
		self:SetCursor(c and "hand" or "arrow")
	end
	function droite:OnMousePressed(code)
		if code ~= MOUSE_LEFT then return end
		local c = cibleSous(self)
		if c then C.BaliseZone(c[5], c[6]) end
	end

	 
	local function montrer(e)
		choisi = e
		droite.defil = 0
		vue:SetModel(e.modele)
		local ent = vue:GetEntity()
		if IsValid(ent) then
			if e.skin then ent:SetSkin(e.skin) end
			local seq = C.Animation and C.Animation(ent, "idle", e)
			if seq and seq >= 0 then ent:ResetSequence(seq) ent:SetCycle(0.3) ent:SetPlaybackRate(0) end
			local mn, mx = ent:GetRenderBounds()
			local centre = (mn + mx) / 2
			local taille = (mx - mn):Length()
			vue:SetLookAt(centre)
			vue:SetCamPos(centre + Vector(taille * 0.2, -taille * 2.3, taille * 0.45))
		end
	end

	for _, e in ipairs(liste) do
		local b = defil:Add("DButton")
		b:Dock(TOP)
		b:SetTall(S(30))
		b:SetText("")
		function b:Paint(bw, bh)
			local actif = choisi == e
			local d = S(8)
			MRP.Draw.RoundedBox(0, bh / 2 - d / 2, d, d, d / 2, (MRP.Color.Rarity and MRP.Color.Rarity[C.RareteEspece(e)]) or cs.Ink)
			local fnt = actif and MRP.Font.BodyStrong or MRP.Font.Body
			 
			 
			local hov = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
			local nx = S(16) + hov * S(4)
			draw.SimpleText(e.nom, fnt, nx, bh / 2, (actif or self:IsHovered()) and cs.Ink or cs.InkSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			 
			local prix = "≈ " .. MRP.Money((C.PrixEspece(e)))
			surface.SetFont(MRP.Font.SmallStrong)
			local pw = surface.GetTextSize(prix)
			draw.SimpleText(prix, MRP.Font.SmallStrong, bw - S(10), bh / 2, cs.Ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			draw.SimpleText(C.Calibres[e.arme or 1] or "", MRP.Font.Small, bw - S(10) - pw - S(12), bh / 2, cs.InkSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if actif then
				surface.SetFont(fnt)
				local tw = surface.GetTextSize(e.nom)
				local open = MRP.Motion(self, "trait", 1, MRP.Speed.Fast)
				MRP.Draw.RoundedBox(nx, bh - S(5), tw * open, S(3), S(1), MRP.Brand and MRP.Brand.Coral or cs.Ink)
			else
				MRP.MotionSet(self, "trait", 0)
			end
		end
		b.DoClick = function()
			MRP.Play("Select")
			montrer(e)
		end
	end

	 
	local close = vgui.Create("DButton", f)
	close:SetText("")
	close:SetSize(S(30), S(30))
	close:SetPos(w - S(30) - S(10), S(10))
	function close:Paint(cw) MRP.Icon("close", 0, 0, cw, self:IsHovered() and cs.Page or cs.PageEdge) end
	close.DoClick = function() MRP.Play("Close") f:Remove() end

	montrer(choisi)
end


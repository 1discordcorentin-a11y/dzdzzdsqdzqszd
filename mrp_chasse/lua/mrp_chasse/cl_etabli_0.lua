-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_etabli.lua














local C = MRP_Chasse

local function S(v) return MRP.S and MRP.S(v) or v end
local function font(role) return (MRP.Font and (MRP.Font[role] or MRP.Font.Body)) or "DermaDefault" end
local function col(name, repli) return (MRP.Color and MRP.Color[name]) or repli or color_white end

local function nombre(v)
	local s = tostring(math.Round(v))
	return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
end

local function decimal(v)
	return (string.format("%.1f", v):gsub("%.", ","))
end





local LIGNES = {
	{ cle = "portee", nom = "Portée", txt = function(v) return nombre(v * 0.01905) .. " m" end },
	{ cle = "degats", nom = "Dégâts", txt = function(v) return nombre(v) end },
	{ cle = "dispersion", nom = "Précision (dispersion)", txt = function(v) return decimal(v) .. "°" end },
	{ cle = "ident", nom = "Identification", txt = function(v) return nombre(v * 0.01905) .. " m" end },
	{ cle = "balancement", nom = "Stabilité (balancement)", txt = function(v) return decimal(v) .. "°" end },
	{ cle = "souffle", nom = "Souffle retenu", txt = function(v) return decimal(v) .. " s" end },
	{ cle = "bruit", nom = "Bruit du tir", txt = function(v) return nombre(v * 0.01905) .. " m" end },
}

local function envoyer(comptoir, action, f, a)
	net.Start("mrp_chasse.Etabli")
	net.WriteEntity(comptoir)
	net.WriteUInt(action, 2)
	net.WriteUInt(f.ordre, 3)
	net.WriteUInt(a and a.ordre or 0, 4)
	net.SendToServer()
	surface.PlaySound("buttons/lever7.wav")
end

 
local function amelioDe(f)
	local out = {}
	for _, a in ipairs(C.Ameliorations) do
		if C.FusilA(f, a.id) then out[#out + 1] = a end
	end
	return out
end

local etabli

local function ouvrir(comptoir)
	if IsValid(etabli) then etabli:Remove() end

	local lp = LocalPlayer()
	local choisi = C.FusilActifNW(lp)  
	local survol                       

	local f = vgui.Create("MRPFrame")
	etabli = f
	 
	 
	local auCoffre = IsValid(comptoir) and comptoir:GetNW2Bool("mrp_chasse.pickup", false)
	f:SetTitle(auCoffre and "Coffre du pick-up" or "Établi du chasseur")
	if f.SetSubtitle then
		f:SetSubtitle(auCoffre and "Prenez le fusil de votre choix, achetez ses pièces"
			or "Vos fusils et leurs pièces - on change de fusil au coffre du pick-up de chasse")
	end
	if f.SetResponsiveSize then f:SetResponsiveSize(0.7, 0.78, 960, 640, 1400, 940) else f:SetSize(1200, 800) f:Center() end
	if f.Open then f:Open() else f:MakePopup() end

	local body = f.Body or f
	local gap = S(MRP.Space and MRP.Space.MD or 16)

	 
	local bandeau = vgui.Create("Panel", body)
	bandeau:Dock(TOP)
	 
	 
	bandeau:SetTall(S(150))
	bandeau:DockMargin(0, 0, 0, gap)

	local cartes = {}
	for _, fu in ipairs(C.Fusils) do
		local carte = vgui.Create("Panel", bandeau)
		carte:SetMouseInputEnabled(true)
		carte:SetCursor("hand")
		cartes[#cartes + 1] = carte

		local b = vgui.Create("MRPButton", carte)
		if b.SetButtonSize then b:SetButtonSize("sm") end
		b:SetVisible(false)

		function carte:OnMousePressed() choisi = fu end

		function carte:Think()
			local possede = C.PossedeNW(lp, fu)
			local actif = C.FusilActifNW(lp) == fu
			local etat = tostring(possede) .. tostring(actif)
			if etat == self.etat then return end
			self.etat = etat
			if actif then
				b:SetVisible(false)
			elseif possede then
				b:SetVisible(true)
				if auCoffre then
					b:SetLabel("Prendre l'arme")
					if b.SetVariant then b:SetVariant("secondary") end
					b.DoClick = function() choisi = fu envoyer(comptoir, 2, fu) end
				else
					b:SetLabel("Au pick-up")
					if b.SetVariant then b:SetVariant("ghost") end
					b.DoClick = function()
						choisi = fu
						MRP.Notify("Ce fusil se prend au coffre de votre pick-up de chasse, au concessionnaire de service.", "info", 5)
					end
				end
			else
				b:SetVisible(true)
				b:SetLabel("Acheter - " .. MRP.Money(fu.prix))
				if b.SetVariant then b:SetVariant("primary") end
				b.DoClick = function() choisi = fu envoyer(comptoir, 1, fu) end
			end
			if b.SizeToLabel then b:SizeToLabel() end
			self:InvalidateLayout()
		end

		function carte:PerformLayout(w, h)
			b:SetPos(w - b:GetWide() - S(12), h - b:GetTall() - S(12))
		end

		function carte:Paint(w, h)
			local sel = choisi == fu
			local possede = C.PossedeNW(lp, fu)
			local actif = C.FusilActifNW(lp) == fu
			local hover = self:IsHovered() or self:IsChildHovered()

			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius and MRP.Radius.MD or 8),
				(sel or hover) and col("SurfaceHover", col("Surface")) or col("Surface"))
			if sel then MRP.Draw.RoundedBox(0, h - S(3), w, S(3), 0, col("Accent")) end

			local tw = w - S(28)
			local function coupe(t, f) return MRP.Truncate and MRP.Truncate(t, f, tw) or t end
			draw.SimpleText(coupe(fu.nom, font("Title")), font("Title"), S(14), S(12), possede and col("Text") or col("TextMuted", col("Text")))
			draw.SimpleText(coupe((C.GibierDuFusil and C.GibierDuFusil(fu)) or fu.gibier or "", font("Small")), font("Small"), S(14), S(44), col("TextMuted", col("Text")))

			 
			local p = C.ProgresPrecision(fu, C.NiveauxDe(lp, fu))
			local bw = tw
			MRP.Draw.RoundedBox(S(14), S(72), bw, S(4), S(2), col("Border"))
			MRP.Draw.RoundedBox(S(14), S(72), math.max(math.floor(bw * p), S(4)), S(4), S(2), col("Accent"))

			 
			local etiquette = actif and "En main" or (possede and "À vous" or "En vente")
			local ec = actif and col("Success", col("Accent")) or (possede and col("Text") or col("TextMuted", col("Text")))
			local ry = h - S(12) - (IsValid(b) and b:GetTall() or S(42)) / 2
			draw.SimpleText(etiquette, font("Small"), S(14), ry, ec, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	function bandeau:PerformLayout(w, h)
		local n = #cartes
		local cw = math.floor((w - gap * (n - 1)) / n)
		for i, c in ipairs(cartes) do
			c:SetPos((i - 1) * (cw + gap), 0)
			c:SetSize(cw, h)
		end
	end

	 
	 
	 
	if auCoffre then
		local rang = vgui.Create("Panel", body)
		rang:Dock(TOP)
		rang:SetTall(S(58))
		rang:DockMargin(0, 0, 0, gap)

		local bm = vgui.Create("MRPButton", rang)
		if bm.SetButtonSize then bm:SetButtonSize("sm") end
		bm:SetIcon("box")
		bm:SetVariant("secondary")
		bm.DoClick = function() envoyer(comptoir, 3, C.FusilActifNW(lp)) end

		local function munition()
			local wep = (C.FusilEnMain and C.FusilEnMain(lp)) or (C.FusilPorte and C.FusilPorte(lp))
			local nom = IsValid(wep) and game.GetAmmoName(wep:GetPrimaryAmmoType()) or nil
			return (nom and nom ~= "") and nom or "mrp_chasse_cartouche"
		end

		function rang:Think()
			local lbl = ("Une boîte ×%d - %s"):format(C.Int("munitions_boite"), MRP.Money(C.Int("munitions_prix")))
			if lbl ~= self.lbl then
				self.lbl = lbl
				bm:SetLabel(lbl)
				if bm.SizeToLabel then bm:SizeToLabel() end
				self:InvalidateLayout()
			end
		end

		function rang:PerformLayout(w, h)
			bm:SetPos(w - bm:GetWide() - S(12), math.floor((h - bm:GetTall()) / 2))
		end

		function rang:Paint(w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius and MRP.Radius.MD or 8), col("Surface"))
			local n, max = lp:GetAmmoCount(munition()), C.Int("munitions_max")
			draw.SimpleText("Munitions", font("Title"), S(14), h / 2, col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(("%d sur %d portées"):format(n, max), font("Small"), S(150), h / 2,
				n >= max and col("TextMuted", col("Text")) or col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	 
	local gauche = vgui.Create("Panel", body)
	gauche:Dock(LEFT)
	gauche:DockMargin(0, 0, gap, 0)

	local vue = vgui.Create("MRPWeaponView", gauche)
	vue:Dock(TOP)
	vue:SetWeapon(choisi.base)
	if vue.SetSpin then vue:SetSpin(true) end

	local fiche = vgui.Create("Panel", gauche)
	fiche:Dock(FILL)

	function gauche:PerformLayout(w, h)
		vue:SetTall(math.floor(h * 0.4))
	end

	 
	local dernier, arme
	local function apercu()
		if arme ~= choisi then
			arme = choisi
			vue:SetWeapon(choisi.base)
			dernier = nil
		end

		local niv = C.NiveauxDe(lp, choisi)
		local nouvelles = {}
		if survol and C.PossedeNW(lp, choisi) then
			local a = C.AmelioParId[survol]
			local n = (niv[survol] or 0) + 1
			if a and C.Palier(C.AmelioId(choisi, survol), n) then
				niv[survol] = n
				local liste = choisi.pieces[survol]
				if liste then nouvelles = liste[math.min(n, #liste)] or {} end
			end
		end

		local pieces = C.PiecesPour(choisi, niv)
		local cle = choisi.id .. "|" .. table.concat(pieces, ",") .. "|" .. tostring(survol)
		if cle ~= dernier and vue.m_display then
			dernier = cle
			vue.m_display:SetAttachments(pieces)
			if #nouvelles > 0 and vue.m_display.SetHighlight then
				vue.m_display:SetHighlight(nouvelles, col("Accent"), nil)
			elseif vue.m_display.ClearHighlight then
				vue.m_display:ClearHighlight()
			end
		end
		return niv
	end

	local anim = {}
	function fiche:Paint(w, h)
		local niv = apercu()
		local maintenant = C.FicheFusil(lp, choisi, C.NiveauxDe(lp, choisi))
		local futur = C.FicheFusil(lp, choisi, niv)

		 
		local lo, hi = {}, {}
		for _, fu in ipairs(C.Fusils) do
			local max = {}
			for _, a in ipairs(C.Ameliorations) do max[a.id] = #a.niveaux end
			for _, fi in ipairs({ C.FicheFusil(lp, fu, {}), C.FicheFusil(lp, fu, max) }) do
				for _, l in ipairs(LIGNES) do
					local v = fi[l.cle]
					lo[l.cle] = math.min(lo[l.cle] or v, v)
					hi[l.cle] = math.max(hi[l.cle] or v, v)
				end
			end
		end

		local y, lh = S(8), math.max(S(40), math.floor((h - S(8)) / #LIGNES))
		for _, l in ipairs(LIGNES) do
			local v, vf = maintenant[l.cle], futur[l.cle]
			local mieuxHaut = l.cle ~= "dispersion" and l.cle ~= "balancement" and l.cle ~= "bruit"
			local function part(x)
				local a, b = lo[l.cle], hi[l.cle]
				if b == a then return 1 end
				local p = (x - a) / (b - a)
				if not mieuxHaut then p = 1 - p end
				return math.Clamp(0.06 + 0.94 * p, 0.04, 1)
			end

			anim[l.cle] = Lerp(FrameTime() * 10, anim[l.cle] or part(vf), part(vf))

			draw.SimpleText(l.nom, font("Small"), 0, y, col("TextMuted", col("Text")))
			local change = math.abs(vf - v) > 0.001
			local txt = l.txt(v)
			if change then txt = txt .. "  →  " .. l.txt(vf) end
			draw.SimpleText(txt, font("Small"), w, y, change and col("Accent") or col("Text"), TEXT_ALIGN_RIGHT)

			local by, bh = y + S(22), S(6)
			MRP.Draw.RoundedBox(0, by, w, bh, bh / 2, col("Border"))
			MRP.Draw.RoundedBox(0, by, math.floor(w * anim[l.cle]), bh, bh / 2, col("Accent"))
			MRP.Draw.RoundedBox(0, by, math.floor(w * part(v)), bh, bh / 2, col("Text"))

			y = y + lh
		end
	end

	 
	local liste = vgui.Create("MRPScrollPanel", body)
	liste:Dock(FILL)

	function body:PerformLayout(w, h)
		gauche:SetWide(math.floor(w * 0.42))
	end

	local lignes = {}
	local function construire()
		for _, r in ipairs(lignes) do if IsValid(r) then r:Remove() end end
		lignes = {}

		for _, a in ipairs(amelioDe(choisi)) do
			local fu = choisi
			local id = C.AmelioId(fu, a.id)

			local row = liste:Add("Panel")
			lignes[#lignes + 1] = row
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, S(MRP.Space and MRP.Space.SM or 11))
			row:SetTall(S(100))
			row:SetMouseInputEnabled(true)

			local b = vgui.Create("MRPButton", row)

			function row:OnCursorEntered() survol = a.id end
			function row:OnCursorExited() if survol == a.id then survol = nil end end

			function row:Think()
				local possede = C.PossedeNW(lp, fu)
				local n = C.NiveauNW(lp, id)
				local p = C.Palier(id, n + 1)
				local etat = tostring(possede) .. n .. ":" .. tostring(p and p.prix)
				if etat == self.etat then return end
				self.etat = etat

				if not possede and not a.global then
					b:SetLabel("Fusil à acheter")
					if b.SetVariant then b:SetVariant("secondary") end
					b:SetEnabled(false)
				elseif p then
					b:SetLabel("Monter - " .. MRP.Money(p.prix))
					if b.SetVariant then b:SetVariant("primary") end
					b:SetEnabled(true)
				else
					b:SetLabel("Au maximum")
					if b.SetVariant then b:SetVariant("secondary") end
					b:SetEnabled(false)
				end
				if b.SizeToLabel then b:SizeToLabel() end
				self:InvalidateLayout()
			end

			b.DoClick = function() envoyer(comptoir, 0, fu, a) end
			b.OnCursorEntered = function() survol = a.id end

			function row:PerformLayout(w, h)
				b:SetPos(w - b:GetWide() - S(16), h / 2 - b:GetTall() / 2)
			end

			function row:Paint(w, h)
				local n = C.NiveauNW(lp, id)
				local actuel = n > 0 and C.Palier(id, n)
				local suivant = C.Palier(id, n + 1)
				local hover = survol == a.id

				MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius and MRP.Radius.MD or 8), hover and col("SurfaceHover", col("Surface")) or col("Surface"))
				if hover then MRP.Draw.RoundedBox(0, 0, S(4), h, S(2), col("Accent")) end

				if MRP.Icon then MRP.Icon(a.icone, S(18), h / 2 - S(16), S(32), hover and col("Accent") or col("Text")) end

				local x = S(66)
				local titre = C.AmelioNom(fu, a.id) .. (a.global and "  -  tous fusils" or "")
				draw.SimpleText(titre, font("Title"), x, S(12), col("Text"))

				 
				local d, gx = S(8), x
				for i = 1, #a.niveaux do
					MRP.Draw.RoundedBox(gx, S(42), d * 2, d, d / 2, i <= n and col("Accent") or col("TextMuted", col("Text")))
					gx = gx + d * 2 + S(4)
				end

				local ligne = actuel and actuel.nom or "D'origine"
				if suivant then ligne = ligne .. "  -  ensuite : " .. (suivant.nom or ("niveau " .. (n + 1))) end
				draw.SimpleText(ligne, font("Small"), gx + S(8), S(38), col("Text"))
				draw.SimpleText(a.description, font("Small"), x, S(66), col("TextMuted", col("Text")))
			end
		end
	end

	construire()

	 
	 
	local guet = vgui.Create("Panel", body)
	guet:SetSize(0, 0)
	guet:SetMouseInputEnabled(false)
	local montre = choisi
	function guet:Think()
		if montre ~= choisi then
			montre = choisi
			survol = nil
			construire()
		end
	end
end

net.Receive("mrp_chasse.EtabliOuvrir", function()
	local ent = net.ReadEntity()
	ouvrir(ent)
end)

C.OuvrirEtabliClient = ouvrir


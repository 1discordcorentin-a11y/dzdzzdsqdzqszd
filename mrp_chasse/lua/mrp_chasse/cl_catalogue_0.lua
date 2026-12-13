-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_catalogue.lua


















local C = MRP_Chasse
local SET = "mrp_chasse.catalogue"

local function S(v) return MRP.S(v) end

 
 
 

local function recevoir(cat)
	if not (istable(cat) and istable(cat.ordre)) then return end
	C.CatalogueClient = cat
	C.OublierAnimations()
	C.AppliquerFiches(cat)
end

MRP.Sync.OnChange(SET, "mrp_chasse", recevoir)
if MRP.Sync.Has(SET) then recevoir(MRP.Sync.Get(SET)) end

 
 
 

local attente, numero = {}, 0

local function demander(action, ecrire, rappel)
	numero = (numero % 65535) + 1
	local req = numero
	if rappel then
		attente[req] = rappel
		timer.Simple(6, function()
			local cb = attente[req]
			if cb then attente[req] = nil cb(false, "timeout") end
		end)
	end
	net.Start("mrp_chasse.Catalogue")
		net.WriteUInt(req, 16)
		net.WriteUInt(action, 3)
		ecrire()
	net.SendToServer()
end

net.Receive("mrp_chasse.CatalogueAck", function()
	local req = net.ReadUInt(16)
	local ok = net.ReadBool()
	local why = MRP.Net.ReadString(120)
	local t = MRP.Net.ReadTable(4096)
	local cb = attente[req]
	attente[req] = nil
	if cb then cb(ok, why ~= "" and why or nil, istable(t) and t.v or nil) end
end)

local function champ(id, cle, v, rappel)
	demander(1, function()
		MRP.Net.WriteString(id, 32)
		MRP.Net.WriteString(cle, 32)
		MRP.Net.WriteTable({ v = v })
	end, rappel)
end

local function refus(ok, why)
	if not ok then MRP.Notify(why == "timeout" and "Le serveur n'a pas répondu." or (why or "Refusé."), "warning") end
end

 
 
 

local sonde = {}    

local function modeleSonde(mdl)
	if not (isstring(mdl) and mdl ~= "" and util.IsValidModel(mdl)) then return nil end
	local m = sonde[mdl]
	if not IsValid(m) then
		m = ClientsideModel(mdl, RENDERGROUP_OTHER)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		sonde[mdl] = m
	end
	return m
end

local function viderSondes()
	for _, m in pairs(sonde) do if IsValid(m) then m:Remove() end end
	sonde = {}
end

local courante    

local ETATS_NOMS = { idle = "repos", walk = "marche", run = "course", fly = "vol", attaque = "attaque", mort = "mort" }

function C.ChoixSequences(etat)
	local e = courante and C.ParId[courante]
	local out = {}
	local m = e and modeleSonde(e.modele)
	local auto = "Automatique"
	if m then
		local sansImpose = { anims = {} }
		local s = C.Animation(m, etat, sansImpose)
		auto = s and ("Automatique (trouvée : " .. m:GetSequenceName(s) .. ")") or "Automatique (le modèle n'en a pas)"
	end
	out[1] = { value = "", label = auto }
	if m then
		local list = m:GetSequenceList() or {}
		for i = 0, #list do
			if list[i] then out[#out + 1] = { value = list[i], label = list[i] } end
		end
	end
	return out
end

 
local function calculer(e)
	local m = modeleSonde(e.modele)
	if not m then return nil end
	local mins, maxs = m:GetModelBounds()
	if not mins then return nil end
	local k = e.echelle or 1
	local long = math.max(maxs.x - mins.x, maxs.y - mins.y) * k
	local large = math.min(maxs.x - mins.x, maxs.y - mins.y) * k
	local haut = (maxs.z - math.max(mins.z, 0)) * k
	return {
		hull_r = math.Clamp(math.Round((large * 0.5 + long * 0.25) * 0.5), 2, 90),
		hull_h = math.Clamp(math.Round(haut * 0.9), 4, 160),
		cou = math.Clamp(math.Round(long * 0.12), 0, 80),
	}
end

 
 
 

local MOTS = { "anim", "chasse", "bird", "oiseau", "wild", "creature", "fauna", "zoo", "pets", "critter", "tsbb", "deer", "bear" }

local function candidats()
	if C.ModelesCandidats then return C.ModelesCandidats end
	local out, vu = {}, {}
	local function ajouter(p) if not vu[p] then vu[p] = true out[#out + 1] = p end end

	local function parcourir(dir, prof, garde)
		local fichiers, dossiers = file.Find(dir .. "*", "GAME")
		if garde then
			for _, f in ipairs(fichiers or {}) do
				if string.EndsWith(f, ".mdl") then ajouter(dir .. f) end
			end
		end
		if prof <= 0 then return end
		for _, d in ipairs(dossiers or {}) do
			local low = string.lower(d)
			local g = garde
			if not g then
				for _, mot in ipairs(MOTS) do if string.find(low, mot, 1, true) then g = true break end end
			end
			parcourir(dir .. d .. "/", prof - 1, g)
		end
	end
	parcourir("models/", 4, false)
	for _, e in ipairs(C.Especes) do if e.modele ~= "" then ajouter(e.modele) end end
	table.sort(out)
	C.ModelesCandidats = out
	return out
end

local function choisirModele(id)
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Choisir un modèle")
	if f.SetSubtitle then f:SetSubtitle("Les modèles d'animaux installés sur le serveur") end
	f:SetSize(S(760), S(720))
	f:Center()
	if f.Open then f:Open() else f:MakePopup() end
	local body = f.Body or f

	local recherche = vgui.Create("MRPTextEntry", body)
	recherche:Dock(TOP)
	recherche:DockMargin(0, 0, 0, S(10))
	if recherche.SetPlaceholder then recherche:SetPlaceholder("Rechercher (cerf, tsbb, bird...)") end

	local liste = vgui.Create("MRPScrollPanel", body)
	liste:Dock(FILL)

	local function remplir()
		liste:Clear()
		local q = string.lower(recherche:GetValue() or "")
		local n = 0
		for _, p in ipairs(candidats()) do
			if q == "" or string.find(string.lower(p), q, 1, true) then
				n = n + 1
				if n > 250 then break end
				local row = liste:Add("MRPListItem")
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, S(4))
				row:SetTall(S(40))
				row:SetLabel(p)
				row.DoClick = function()
					champ(id, "modele", p, refus)
					f:Close()
				end
			end
		end
	end
	recherche.OnValueChange = remplir
	recherche.OnChange = remplir
	remplir()
end

 
 
 

local fen

local function etatEspece(e)
	if not util.IsValidModel(e.modele or "") then return "Modèle introuvable", MRP.Color.Danger end
	if not e.actif then return "Coupée", MRP.Color.TextMuted end
	return "Chassable", MRP.Color.Success
end

function C.OuvrirCatalogue()
	if IsValid(fen) then fen:Remove() end
	if not C.CatalogueClient then
		MRP.Notify("Le catalogue n'est pas encore arrivé du serveur.", "warning")
		return
	end

	local f = vgui.Create("MRPFrame")
	fen = f
	f:SetTitle("Catalogue du gibier")
	if f.SetSubtitle then f:SetSubtitle("Chaque espèce, et tout ce qui la règle") end
	if f.SetResponsiveSize then f:SetResponsiveSize(0.82, 0.86, 1100, 700, 1700, 1000) else f:SetSize(1400, 900) f:Center() end
	if f.Open then f:Open() else f:MakePopup() end
	f.OnRemove = function()
		viderSondes()
		MRP.Sync.StopListening(SET, "mrp_chasse.fenetre")
	end

	local body = f.Body or f
	local gap = S(MRP.Space.MD)
	local choisi = C.CatalogueClient.ordre[1]

	 
	local gauche = vgui.Create("Panel", body)
	gauche:Dock(LEFT)
	gauche:DockMargin(0, 0, gap, 0)

	local ajouter = vgui.Create("MRPButton", gauche)
	ajouter:Dock(TOP)
	ajouter:DockMargin(0, 0, 0, S(10))
	ajouter:SetLabel("Ajouter une bête")
	ajouter:SetIcon("plus")
	ajouter:SetVariant("primary")

	local outils = vgui.Create("Panel", gauche)
	outils:Dock(BOTTOM)
	outils:SetTall(S(42) * 2 + S(8))
	outils:DockMargin(0, S(10), 0, 0)

	local liste = vgui.Create("MRPScrollPanel", gauche)
	liste:Dock(FILL)

	local function bouton(parent, label, icone, variant)
		local b = vgui.Create("MRPButton", parent)
		b:SetButtonSize("sm")
		b:SetLabel(label)
		if icone then b:SetIcon(icone) end
		b:SetVariant(variant or "secondary")
		return b
	end
	local bDup = bouton(outils, "Dupliquer", "layers")
	local bCoupe = bouton(outils, "Couper", "lock")
	local bSuppr = bouton(outils, "Supprimer", "trash", "ghost")
	local bHaut = bouton(outils, "", "arrowup", "ghost")
	local bBas = bouton(outils, "", "arrowdown", "ghost")
	function outils:PerformLayout(w, h)
		local bh = S(42)
		local half = math.floor((w - S(8)) / 2)
		bDup:SetPos(0, 0) bDup:SetSize(half, bh)
		bCoupe:SetPos(half + S(8), 0) bCoupe:SetSize(w - half - S(8), bh)
		local q = math.floor((w - S(16)) / 4)
		bSuppr:SetPos(0, bh + S(8)) bSuppr:SetSize(q * 2, bh)
		bHaut:SetPos(q * 2 + S(8), bh + S(8)) bHaut:SetSize(q, bh)
		bBas:SetPos(q * 3 + S(16), bh + S(8)) bBas:SetSize(w - q * 3 - S(16), bh)
	end

	 
	local droite = vgui.Create("Panel", body)
	droite:Dock(FILL)

	function body:PerformLayout(w)
		gauche:SetWide(math.floor(w * 0.27))
	end

	local poignees = {}
	local construireFiche, construireListe

	 
	function construireListe()
		liste:Clear()
		for _, id in ipairs(C.CatalogueClient.ordre) do
			local e = C.ParId[id]
			if e then
				local row = liste:Add("MRPListItem")
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, S(6))
				row:SetLabel(e.nom)
				local txt, couleur = etatEspece(e)
				row:SetMeta(txt)
				row:SetMetaColor(couleur)
				row:SetSelected(id == choisi)
				row.DoClick = function()
					if choisi == id then return end
					choisi = id
					construireListe()
					construireFiche()
				end
			end
		end
		local e = C.ParId[choisi]
		bCoupe:SetLabel(e and e.actif and "Couper" or "Rendre chassable")
		bCoupe:SetIcon(e and e.actif and "lock" or "unlock")
	end

	 
	local apercu, etatApercu = nil, "walk"

	function construireFiche()
		droite:Clear()
		poignees = {}
		courante = choisi
		local e = C.ParId[choisi]
		if not e then return end

		local defil = vgui.Create("MRPScrollPanel", droite)
		defil:Dock(FILL)

		 
		local haut = defil:Add("Panel")
		haut:Dock(TOP)
		haut:SetTall(S(300))
		haut:DockMargin(0, 0, 0, S(12))

		local vue = vgui.Create("DModelPanel", haut)
		vue:Dock(LEFT)
		vue:SetFOV(30)
		apercu = vue
		function vue:Paint(w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface)
			if not IsValid(self.Entity) then
				draw.SimpleText("Modèle introuvable", MRP.Font.Small, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return
			end
			DModelPanel.Paint(self, w, h)
		end
		function vue:LayoutEntity(ent)
			ent:SetAngles(Angle(0, (RealTime() * 18) % 360, 0))
			if self.etat ~= etatApercu then
				self.etat = etatApercu
				local s = C.Animation(ent, etatApercu, C.ParId[choisi])
				if not s and etatApercu ~= "idle" then s = C.Animation(ent, "idle", C.ParId[choisi]) end
				if s then ent:ResetSequence(s) ent:SetCycle(0) end
				ent:SetPlaybackRate(1)
			end
			self:RunAnimation()
		end
		if util.IsValidModel(e.modele) then
			vue:SetModel(e.modele)
			local ent = vue.Entity
			if IsValid(ent) then
				C.Habiller(ent, e)
				local mins, maxs = ent:GetModelBounds()
				local centre = (mins + maxs) / 2
				local r = (maxs - mins):Length()
				vue:SetLookAt(centre)
				vue:SetCamPos(centre + Vector(r * 1.1, r * 0.9, r * 0.45))
				vue.etat = nil
			end
		end

		local info = vgui.Create("Panel", haut)
		info:Dock(FILL)
		info:DockMargin(S(14), 0, 0, 0)

		local boutons = vgui.Create("Panel", info)
		boutons:Dock(TOP)
		boutons:SetTall(S(42))
		local etiquettes = { { "idle", "Repos" }, { "walk", "Marche" }, { "run", "Course" }, { "fly", "Vol" } }
		for _, x in ipairs(etiquettes) do
			local b = bouton(boutons, x[2], nil, "ghost")
			b:Dock(LEFT)
			b:DockMargin(0, 0, S(6), 0)
			b:SizeToLabel()
			b.DoClick = function() etatApercu = x[1] end
		end

		local resume = vgui.Create("Panel", info)
		resume:Dock(FILL)
		resume:DockMargin(0, S(10), 0, 0)
		function resume:Paint(w, h)
			local ent = IsValid(vue.Entity) and vue.Entity
			local y = 0
			local function ligne(txt, col)
				draw.SimpleText(txt, MRP.Font.Small, 0, y, col or MRP.Color.Text)
				y = y + S(24)
			end
			if not ent then ligne("Choisissez un modèle (section « Modèle ») pour voir la bête.", MRP.Color.TextMuted) return end
			ligne("Animations trouvées dans le modèle :", MRP.Color.TextMuted)
			for _, etat in ipairs(C.EtatsAnimation) do
				local s = C.Animation(ent, etat, C.ParId[choisi])
				ligne(("%s : %s"):format(ETATS_NOMS[etat], s and ent:GetSequenceName(s) or "aucune"),
					s and MRP.Color.Text or ((etat == "walk" or etat == "run") and MRP.Color.Warning or MRP.Color.TextMuted))
			end
			local phy = util.GetModelInfo and util.GetModelInfo(ent:GetModel())
			if phy then
				local ragdoll = (phy.KeyValues or ""):find("ragdollconstraint", 1, true) ~= nil
				ligne(ragdoll and "Ragdoll : oui, la bête tombe en vrai corps" or "Ragdoll : non (elle se couche sur le flanc)",
					ragdoll and MRP.Color.Success or MRP.Color.Warning)
			end
		end

		local actions = vgui.Create("Panel", info)
		actions:Dock(BOTTOM)
		actions:SetTall(S(42))
		local bModele = bouton(actions, "Choisir le modèle", "search", "secondary")
		bModele:Dock(LEFT)
		bModele:SizeToLabel()
		bModele.DoClick = function() choisirModele(choisi) end
		local bCalc = bouton(actions, "Calculer depuis le modèle", "gauge", "secondary")
		bCalc:Dock(LEFT)
		bCalc:DockMargin(S(8), 0, 0, 0)
		bCalc:SizeToLabel()
		bCalc.DoClick = function()
			local v = calculer(C.ParId[choisi])
			if not v then return MRP.Notify("Modèle introuvable : rien à mesurer.", "warning") end
			for k, x in pairs(v) do champ(choisi, k, x, refus) end
			MRP.Notify(("Boîte %d × %d, cou %d : proposés d'après le modèle."):format(v.hull_r, v.hull_h, v.cou), "info")
		end

		 
		for _, sec in ipairs(C.SectionsGibier) do
			local titre = defil:Add("Panel")
			titre:Dock(TOP)
			titre:SetTall(S(54))
			titre:DockMargin(0, S(12), 0, S(4))
			function titre:Paint(w, h)
				draw.SimpleText(sec.titre, MRP.Font.Title, 0, 0, MRP.Color.Text)
				draw.SimpleText(sec.aide, MRP.Font.Small, 0, S(30), MRP.Color.TextMuted)
			end

			for _, ch in ipairs(C.ChampsGibier) do
				if ch.section == sec.id then
					local id = choisi
					local h = MRP.ConfigUI.Build(defil, ch, {
						get = function()
							local fi = C.CatalogueClient and C.CatalogueClient.fiches[id]
							return fi and fi[ch.key]
						end,
						push = function(v, onAck)
							champ(id, ch.key, v, function(ok, why, val) onAck(ok, why, val) end)
						end,
					})
					if h then
						if IsValid(h.card) then h.card:Dock(TOP) h.card:DockMargin(0, 0, 0, S(8)) end
						poignees[#poignees + 1] = h

						 
						if ch.sound and IsValid(h.card) then
							local b = bouton(h.card, "Écouter", "bell", "ghost")
							b:Dock(TOP)
							b:DockMargin(0, S(6), 0, 0)
							b.DoClick = function()
								local fi = C.CatalogueClient.fiches[id]
								local liste = {}
								for p in string.gmatch(fi and fi[ch.key] or "", "[^,;]+") do liste[#liste + 1] = string.Trim(p) end
								if #liste == 0 then return MRP.Notify("Aucun son : la bête se tait à ce moment-là.", "info") end
								surface.PlaySound(liste[math.random(#liste)])
							end
						end
					end
				end
			end
		end
	end

	 
	ajouter.DoClick = function()
		local choix = {}
		for _, t in ipairs(C.TypesGibier) do choix[#choix + 1] = { label = t.nom, data = t.id } end
		MRP.Choose("Nouvelle bête : son type", choix, function(_, _, typeId)
			MRP.Prompt("Nouvelle bête", "Son nom (ce que lisent les joueurs)", function(nom)
				demander(2, function()
					MRP.Net.WriteString(typeId, 32)
					MRP.Net.WriteString(nom or "", 48)
				end, function(ok, why, id)
					if not ok then return refus(ok, why) end
					choisi = id
					MRP.Notify("Ajoutée, coupée tant qu'elle n'a pas son modèle.", "info")
				end)
			end, { placeholder = "Belette, sanglier, faisan..." })
		end, { subtitle = "Le type pré-remplit vitesses, ouïe, vie et prix : on ne corrige que ce qui change." })
	end
	bDup.DoClick = function()
		demander(3, function() MRP.Net.WriteString(choisi, 32) end, function(ok, why, id)
			if not ok then return refus(ok, why) end
			choisi = id
		end)
	end
	bCoupe.DoClick = function()
		local e = C.ParId[choisi]
		if e then champ(choisi, "actif", not e.actif, refus) end
	end
	bSuppr.DoClick = function()
		local e = C.ParId[choisi]
		if not e then return end
		MRP.Confirm("Supprimer " .. e.nom, "Sa fiche part du catalogue et les bêtes en jeu s'en vont. Les trophées déjà pris restent dans les salles. Pour la retirer un temps seulement, préférez « Couper ».",
			function()
				local id = choisi
				demander(4, function() MRP.Net.WriteString(id, 32) end, function(ok, why)
					if not ok then return refus(ok, why) end
					choisi = C.CatalogueClient.ordre[1]
				end)
			end, { confirmLabel = "Supprimer", variant = "danger" })
	end
	bHaut.DoClick = function() demander(5, function() MRP.Net.WriteString(choisi, 32) net.WriteBool(false) end, refus) end
	bBas.DoClick = function() demander(5, function() MRP.Net.WriteString(choisi, 32) net.WriteBool(true) end, refus) end

	 
	 
	 
	local modeleVu = C.ParId[choisi] and C.ParId[choisi].modele
	local ficheVue = choisi
	MRP.Sync.OnChange(SET, "mrp_chasse.fenetre", function(cat)
		if not IsValid(f) then return end
		recevoir(cat)
		if not C.ParId[choisi] then choisi = C.CatalogueClient.ordre[1] end
		construireListe()
		local e = C.ParId[choisi]
		if choisi ~= ficheVue or (e and e.modele ~= modeleVu) then
			ficheVue, modeleVu = choisi, e and e.modele
			construireFiche()
		else
			for _, h in ipairs(poignees) do if h.IsValid and h:IsValid() then h:Sync() end end
		end
	end)

	construireListe()
	construireFiche()
end


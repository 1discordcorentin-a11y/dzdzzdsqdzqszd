-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/cl_menu_droits.lua
















local A = MRP_Admin
local Menu = A.Menu

if not Menu then return end

local UI = Menu.UI

local function S(n) return MRP.S(n) end

 
local memo = { section = nil }

 
local PLAFONDS = { 60, 360, 1440, 4320, 10080, 20160, 43200, 0 }

local function texteMinutes(m)
	if m == 0 then return "Sans limite" end

	return "Jusqu'à " .. A.PenaltyText({ kind = "ban", minutes = m })
end

local function dire(ok, d)
	if ok then
		MRP.Notify(istable(d) and d.message or "C'est fait.", "success")
	else
		MRP.Notify(tostring(d), "danger")
	end
end

local function labelDe(d, id)
	for _, g in ipairs(d.groupes or {}) do
		if g.id == id then return g.label end
	end

	return tostring(id)
end

Menu.Builders.droits = function(body, ctx)
	local page = vgui.Create("MRPScrollPanel", body)
	page:Dock(FILL)
	page:SetItemSpacing(MRP.Space.MD)

	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("lock", "Droits", "Les accès de chaque grade du staff. ULX les donne et les retire en ton nom, et reste juge.")

	local hb = head:Body()

	local section = UI.add(hb, "MRPComboBox")
	section:SetPlaceholder("Section")

	local filtre = UI.add(hb, "MRPTextEntry")
	filtre:SetIcon("filter")
	filtre:SetPlaceholder("Chercher un accès dans toutes les sections")

	UI.label(hb, "Case pleine : le grade a l'accès. Case pâle : il l'hérite d'un grade inférieur, c'est là-bas qu'il se décoche. "
		.. "Case grisée : grade égal ou supérieur au tien, accès que tu n'as pas, ou réglé dans XGUI seulement.", "Small", MRP.Color.TextMuted)

	local liens = {}

	for _, l in ipairs(A.AvailableLinks and A.AvailableLinks() or {}) do liens[l.id] = l end

	if liens.xgui then
		local row = UI.row(hb)

		row:SetAlign("right")
		UI.button(row, "Ouvrir XGUI", "external", "secondary", liens.xgui.open)
	end

	local holder = UI.add(page, "MRPColumn")

	holder:SetGap(MRP.Space.MD)

	UI.label(holder, "Lecture des droits…", "Small", MRP.Color.TextMuted)

	local etat = { q = "" }
	local dernier = 0
	local cellules = {}  
	local charger

	 

	local function peutModifier(d, g, ligne, coche)
		local peut = d.peut or {}

		if ligne.fige then return false, "Cet accès se règle dans XGUI seulement." end
		if not g.modifiable then return false, "Grade égal ou supérieur au tien : il ne se règle pas d'ici." end
		if not ligne.a then return false, "Tu ne donnes pas un accès que tu n'as pas." end
		if coche and not peut.cocher then return false, "ULX ne te donne pas « ulx groupallow »." end
		if not coche and not peut.decocher then return false, "ULX ne te donne pas « ulx groupdeny »." end

		return true
	end

	local function basculer(d, i, ligne)
		local g = d.groupes[i]
		local c = ligne.cases[i] or ""

		if c ~= "" and c ~= "=" then
			return MRP.Notify(("Hérité de %s : c'est là qu'il se décoche."):format(labelDe(d, string.sub(c, 2))), "warning")
		end

		local coche = c == ""
		local ok, pourquoi = peutModifier(d, g, ligne, coche)

		if not ok then return MRP.Notify(pourquoi, "warning") end

		local titre = coche and "Donner cet accès ?" or "Retirer cet accès ?"
		local texte = ("%s : « %s » (%s). ULX le fait en ton nom, avec « ulx %s »."):format(g.label, ligne.label, ligne.nom,
			coche and "groupallow" or "groupdeny")

		MRP.Confirm(titre, texte, function()
			Menu.Request("droits_cocher", { groupe = g.id, acces = ligne.nom, valeur = coche }, function(ok2, r)
				dire(ok2, r)
				charger(true)
			end)
		end, { confirmLabel = coche and "Donner" or "Retirer", variant = coche and nil or "danger" })
	end

	local function changerPlafond(d, g, ligne)
		local choices = {}

		for _, m in ipairs(PLAFONDS) do choices[#choices + 1] = { label = texteMinutes(m), data = m, icon = "clock" } end

		choices[#choices + 1] = { label = "Autre durée…", data = -1, icon = "edit" }

		local function envoyer(m)
			MRP.Confirm("Changer le plafond ?", ("%s : bannir %s. ULX le pose en ton nom (« ulx groupallow »)."):format(g.label,
				string.lower(texteMinutes(m))), function()
				Menu.Request("droits_plafond", { groupe = g.id, minutes = m }, function(ok, r)
					dire(ok, r)
					charger(true)
				end)
			end, { confirmLabel = "Changer" })
		end

		MRP.Choose("Plafond de ban : " .. g.label, choices, function(_, _, m)
			if m ~= -1 then return envoyer(m) end

			MRP.Prompt("Plafond de ban : " .. g.label, "La durée la plus longue qu'il peut donner, en heures.", function(h)
				envoyer(math.floor(h * 60))
			end, { numeric = true, min = 1, max = 87600, placeholder = "72", confirmLabel = "Suivant" })
		end, { subtitle = "Jamais plus que ton propre plafond" })
	end

	 

	local function largeurs(w, n)
		local col = math.Clamp(math.floor(w * 0.5 / math.max(n, 1)), S(70), S(130))

		return w - col * n, col
	end

	 
	local function entete(parent, d)
		local p = UI.add(parent, "Panel")

		p:SetTall(S(34))
		p.Paint = function(_, w, h)
			local n = #d.groupes
			local lab, col = largeurs(w, n)

			MRP.Draw.Text("Accès", MRP.Font.SmallStrong, S(MRP.Space.SM), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			for i, g in ipairs(d.groupes) do
				local x = lab + (i - 0.5) * col

				MRP.Draw.Text(MRP.Truncate(g.label, MRP.Font.Micro, col - S(6)), MRP.Font.Micro, x, h / 2,
					g.modifiable and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			MRP.Draw.Box(0, h - 1, w, 1, MRP.Color.Border)
		end

		return p
	end

	local function cellule(row, d, i)
		local c = row:Add("Panel")

		c:SetCursor("hand")
		c.Paint = function(self, w, h)
			local ligne = row.ligne
			local v = ligne.cases[i] or ""
			local g = d.groupes[i]
			local libre = not ligne.fige and g.modifiable and ligne.a
			local t = S(22)
			local x, y = math.floor((w - t) / 2), math.floor((h - t) / 2)
			local C = MRP.Color

			 
			if v == "=" then
				MRP.Draw.RoundedBox(x, y, t, t, MRP.Radius.XS, libre and C.Success or C.TextDisabled)
				MRP.Icon("check", x + S(3), y + S(3), t - S(6), C.TextInverse)
			elseif v ~= "" then
				MRP.Draw.RoundedBox(x, y, t, t, MRP.Radius.XS, libre and C.SuccessSoft or C.Border)
				MRP.Icon("check", x + S(3), y + S(3), t - S(6), libre and C.Success or C.TextDisabled)
			else
				MRP.Draw.Outline(x, y, t, t, MRP.Radius.XS, 1, libre and C.BorderStrong or C.Border)
			end

			if libre and self:IsHovered() then
				MRP.Draw.Outline(x - S(2), y - S(2), t + S(4), t + S(4), MRP.Radius.XS, 1, C.Accent)
			end
		end

		c.OnCursorEntered = function(self)
			local v = row.ligne.cases[i] or ""

			self:SetTooltip(v == "=" and (d.groupes[i].label .. " : l'a en propre")
				or v ~= "" and (d.groupes[i].label .. " : hérité de " .. labelDe(d, string.sub(v, 2)))
				or (d.groupes[i].label .. " : ne l'a pas"))
		end

		c.OnMousePressed = function(_, code)
			if code == MOUSE_LEFT and etat.d then basculer(etat.d, i, row.ligne) end
		end

		return c
	end

	local function ligneGrille(parent, d, ligne)
		local row = UI.add(parent, "Panel")

		row:SetTall(S(46))
		row.ligne = ligne
		row.cells = {}

		for i = 1, #d.groupes do row.cells[i] = cellule(row, d, i) end

		row.PerformLayout = function(self, w, h)
			local lab, col = largeurs(w, #d.groupes)

			for i, c in ipairs(self.cells) do c:SetPos(lab + (i - 1) * col, 0) c:SetSize(col, h) end
		end

		row.Paint = function(self, w, h)
			local l = self.ligne
			local lab = largeurs(w, #d.groupes)

			if self:IsHovered() or self:IsChildHovered() then
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.XS, MRP.Color.SurfaceHover)
			end

			local titre = l.label or l.nom

			if l.fige then titre = titre .. " (XGUI)" end

			MRP.Draw.Text(MRP.Truncate(titre, MRP.Font.Small, lab - S(MRP.Space.MD)), MRP.Font.Small, S(MRP.Space.SM), S(7),
				l.fige and MRP.Color.TextDisabled or MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			MRP.Draw.Text(l.nom, MRP.Font.Micro, S(MRP.Space.SM), h - S(7), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end

		cellules[ligne.nom] = row

		return row
	end

	 
	local function cartePlafond(parent, d, ligne)
		local card = UI.add(parent, "MRPCard")

		card:SetHeading("clock", "Plafond de ban", "La durée la plus longue que chaque grade peut donner avec « ulx ban »")

		local corps = card:Body()
		local peut = d.peut or {}

		for i, g in ipairs(d.groupes) do
			local v = ligne.cases[i] or ""
			local bannit = v ~= ""
			local item = UI.add(corps, "MRPListItem")
			local libre = bannit and g.modifiable and ligne.a and peut.cocher

			item:SetLabel(g.label)
			item:SetIcon(bannit and "clock" or "close")
			item:SetMeta(bannit and (ligne.tags and ligne.tags[i] or "sans limite") or "ne bannit pas")
			if not bannit then item:SetMetaColor(MRP.Color.TextMuted) end
			item:SetTall(S(44))

			if libre then
				item:SetTooltip("Changer son plafond")
				item.DoClick = function() changerPlafond(d, g, ligne) end
			else
				item:SetMouseInputEnabled(false)
			end
		end

		return card
	end

	 

	 
	local function aMontrer(d)
		local q = string.lower(etat.q)
		local out = {}

		for _, s in ipairs(d.sections or {}) do
			if q ~= "" or s.id == memo.section then
				local lignes = {}

				for _, l in ipairs(s.lignes or {}) do
					if q == "" or string.find(string.lower((l.label or "") .. " " .. l.nom), q, 1, true) then
						lignes[#lignes + 1] = l
					end
				end

				if #lignes > 0 then out[#out + 1] = { id = s.id, titre = s.titre, lignes = lignes } end
			end
		end

		return out
	end

	local function structure(d, montre)
		local t = { etat.q, memo.section }

		for _, g in ipairs(d.groupes or {}) do t[#t + 1] = g.id .. (g.modifiable and "+" or "") end
		for _, s in ipairs(montre) do
			for _, l in ipairs(s.lignes) do t[#t + 1] = l.nom end
		end

		return table.concat(t, "|")
	end

	local function dessiner(d, force)
		local montre = aMontrer(d)
		local sig = structure(d, montre)

		 
		if not force and sig == etat.structure then
			for _, s in ipairs(montre) do
				for _, l in ipairs(s.lignes) do
					local row = cellules[l.nom]

					if IsValid(row) then row.ligne = l end
				end
			end

			if IsValid(etat.plafond) then
				local parent = etat.plafondParent

				etat.plafond:Remove()
				etat.plafond = nil

				for _, s in ipairs(montre) do
					for _, l in ipairs(s.lignes) do
						if l.nom == "ulx ban" and IsValid(parent) then etat.plafond = cartePlafond(parent, d, l) end
					end
				end
			end

			return
		end

		etat.structure = sig
		holder:Clear()
		cellules = {}
		etat.plafond = nil

		if #(d.groupes or {}) == 0 then
			return UI.empty(holder, "lock", "Aucun grade du staff", "ULX ne connaît aucun groupe du staff.")
		end

		if #montre == 0 then
			return UI.label(holder, etat.q ~= "" and "Aucun accès ne correspond." or "Cette section est vide.", "Small", MRP.Color.TextMuted)
		end

		for _, s in ipairs(montre) do
			local card = UI.add(holder, "MRPCard")

			card:SetHeading("lock", s.titre, nil, tostring(#s.lignes), "neutral")

			local corps = card:Body()

			entete(corps, d)

			for _, l in ipairs(s.lignes) do
				ligneGrille(corps, d, l)
			end
		end

		for _, s in ipairs(montre) do
			for _, l in ipairs(s.lignes) do
				if l.nom == "ulx ban" then
					etat.plafondParent = holder
					etat.plafond = cartePlafond(holder, d, l)
				end
			end
		end

		holder:InvalidateLayout()
	end

	local function remplirSections(d)
		local ids = {}

		for _, s in ipairs(d.sections or {}) do ids[#ids + 1] = s.id end

		local sig = table.concat(ids, "|")

		if sig == etat.sections then return end

		etat.sections = sig

		local garde = false

		for _, s in ipairs(d.sections or {}) do
			if s.id == memo.section then garde = true end
		end

		if not garde then memo.section = d.sections and d.sections[1] and d.sections[1].id or nil end

		section:Clear()

		for _, s in ipairs(d.sections or {}) do
			section:AddChoice(("%s (%d)"):format(s.titre, #(s.lignes or {})), s.id, s.id == memo.section)
		end
	end

	section.OnSelect = function(_, _, id)
		if id == memo.section then return end

		memo.section = id

		if etat.d then dessiner(etat.d) end
	end

	charger = function(force)
		dernier = RealTime()

		Menu.Request("droits", nil, function(ok, d)
			if not IsValid(holder) then return end

			if not ok then
				holder:Clear()
				etat.structure = nil

				return UI.label(holder, tostring(d), "Small", MRP.Color.Warning)
			end

			etat.d = d

			remplirSections(d)
			dessiner(d, false)
		end)
	end

	local function filtrer()
		timer.Create("MRP_Admin.Menu.FiltreDroits", 0.3, 1, function()
			if not IsValid(filtre) or not etat.d then return end

			etat.q = string.Trim(filtre:GetValue() or "")

			dessiner(etat.d)
		end)
	end

	filtre.OnChange = filtrer
	filtre.OnEnter = filtrer

	charger()

	 
	ctx.refresh = function()
		if RealTime() - dernier >= 15 then charger() end
	end
end


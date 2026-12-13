-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/cl_menu_equipe.lua















local A = MRP_Admin
local Menu = A.Menu

if not Menu then return end

local UI = Menu.UI

local function S(n) return MRP.S(n) end

local function scroller(body)
	local p = vgui.Create("MRPScrollPanel", body)
	p:Dock(FILL)
	p:SetItemSpacing(MRP.Space.MD)

	return p
end

 
local function dire(ok, d, ok_texte)
	if ok then
		MRP.Notify(istable(d) and d.message or ok_texte or "C'est fait.", "success")
	else
		MRP.Notify(tostring(d), "danger")
	end
end

 
 
 

 
local function versSid64(texte)
	texte = string.Trim(texte or "")

	if string.match(texte, "^7656119%d%d%d%d%d%d%d%d%d%d$") then return texte end

	local steam = string.match(string.upper(texte), "^(STEAM_%d:%d:%d+)$")

	if steam then
		local sid = util.SteamIDTo64(steam)

		return sid ~= "0" and sid or nil
	end

	local u = string.match(texte, "^%[?U:1:(%d+)%]?$")

	if u then
		local n = tonumber(u)

		if n then return util.SteamIDTo64(("STEAM_0:%d:%d"):format(n % 2, math.floor(n / 2))) end
	end
end

local function heures(s)
	s = tonumber(s) or 0

	if s < 60 then return "0 min" end

	return MRP.FormatDuration(s)
end

 
local function sousLigne(m)
	local parts = {}

	if m.poste then
		parts[1] = "En poste"
	elseif m.enligne then
		parts[1] = "En ligne"
	elseif (tonumber(m.vu) or 0) > 0 then
		parts[1] = "Vu " .. Menu.Depuis(tonumber(m.vu))
	else
		parts[1] = "Dernière venue inconnue"
	end

	parts[#parts + 1] = ("poste : %s sur 7 jours, %s sur 30, %s en tout"):format(heures(m.h7), heures(m.h30), heures(m.total))

	if m.s7 ~= nil then
		parts[#parts + 1] = ("sanctions données : %d sur 7 jours, %d sur 30"):format(tonumber(m.s7) or 0, tonumber(m.s30) or 0)
	end

	return table.concat(parts, ", ")
end

Menu.Builders.equipe = function(body, ctx)
	local page = scroller(body)

	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("users", "Équipe", "Les membres du staff, connectés ou non. Un clic : sa fiche, son grade.")

	local filtre = UI.add(head:Body(), "MRPTextEntry")
	filtre:SetIcon("filter")
	filtre:SetPlaceholder("Filtrer : nom, grade, SteamID")

	local actions = UI.row(head:Body())

	actions:SetAlign("right")

	local note = UI.label(head:Body(), "", "Small", MRP.Color.TextMuted)

	local holder = UI.add(page, "MRPColumn")

	holder:SetGap(MRP.Space.SM)

	UI.label(holder, "Lecture de l'équipe…", "Small", MRP.Color.TextMuted)

	local etat = { q = "" }
	local dernier = 0
	local charger

	local function changerGrade(m)
		local choices = {}

		for _, g in ipairs(etat.d and etat.d.groupes or {}) do
			if g.id ~= m.groupe then choices[#choices + 1] = { label = g.label, data = g.id, icon = "shield" } end
		end

		if #choices == 0 then return MRP.Notify("Aucun autre grade que tu puisses donner.", "warning") end

		MRP.Choose("Grade de " .. m.nom, choices, function(_, label, id)
			MRP.Confirm("Changer de grade ?", ("%s passe %s. ULX le fait en ton nom et l'écrit à son journal."):format(m.nom, label), function()
				Menu.Request("equipe_rang", { sid = m.sid, groupe = id }, function(ok, d)
					dire(ok, d)
					charger(true)
				end)
			end, { confirmLabel = "Changer" })
		end, { subtitle = "Aujourd'hui : " .. tostring(m.label) })
	end

	local function retirer(m)
		MRP.Confirm("Retirer du staff ?", ("%s quitte le staff (%s) et redevient joueur. Son poste, s'il en a un, prend fin."):format(m.nom, tostring(m.label)), function()
			Menu.Request("equipe_retirer", { sid = m.sid }, function(ok, d)
				dire(ok, d)
				charger(true)
			end)
		end, { confirmLabel = "Retirer", variant = "danger" })
	end

	local function ouvrirMembre(m)
		local d = etat.d or {}
		local peut = d.peut or {}
		local choices = { { label = "Ouvrir sa fiche", data = "fiche", icon = "user" } }

		if m.gerer and peut.rang and istable(d.groupes) and #d.groupes > 0 then
			choices[#choices + 1] = { label = "Changer de grade", data = "grade", icon = "shield" }
		end

		if m.gerer and peut.retirer then
			choices[#choices + 1] = { label = "Retirer du staff", data = "retirer", icon = "logout" }
		end

		if #choices == 1 then return Menu.OpenFiche({ sid = m.sid }) end

		MRP.Choose(m.nom, choices, function(_, _, quoi)
			if quoi == "fiche" then Menu.OpenFiche({ sid = m.sid })
			elseif quoi == "grade" then changerGrade(m)
			elseif quoi == "retirer" then retirer(m) end
		end, { subtitle = tostring(m.label) })
	end

	local function ajouter()
		local d = etat.d or {}

		if not istable(d.groupes) or #d.groupes == 0 then
			return MRP.Notify("Aucun grade que tu puisses donner.", "warning")
		end

		MRP.Prompt("Ajouter au staff", "Son SteamID, sous n'importe quelle forme (STEAM_0:…, 7656119…, [U:1:…]). Il n'a pas besoin d'être connecté.", function(texte)
			local sid = versSid64(texte)

			if not sid then return MRP.Notify("Ce n'est pas un SteamID.", "warning") end

			local choices = {}

			for _, g in ipairs(d.groupes) do choices[#choices + 1] = { label = g.label, data = g.id, icon = "shield" } end

			MRP.Choose("Quel grade ?", choices, function(_, label, id)
				Menu.Request("equipe_rang", { sid = sid, groupe = id }, function(ok, r)
					dire(ok, r)
					charger(true)
				end)
			end, { subtitle = util.SteamIDFrom64(sid) })
		end, { placeholder = "STEAM_0:1:12345678", confirmLabel = "Suivant" })
	end

	local function dessiner(d)
		holder:Clear()
		actions:Clear()

		local peut = d.peut or {}

		if peut.rang and istable(d.groupes) and #d.groupes > 0 then
			UI.button(actions, "Ajouter au staff", "plus", "primary", ajouter)
		end

		local site = d.site == "absent" and "Le site n'est pas branché : pas de compte des sanctions données."
			or d.site == "erreur" and ("Site : " .. tostring(d.siteErr or "ne répond pas") .. ".")
			or nil

		note:SetText(site or "")
		note:SetVisible(site ~= nil)

		local q = string.lower(etat.q)
		local membres = {}

		for _, m in ipairs(istable(d.membres) and d.membres or {}) do
			local cherche = string.lower(table.concat({ m.nom or "", m.rp or "", m.label or "", m.groupe or "", m.sid or "",
				m.sid and util.SteamIDFrom64(m.sid) or "" }, " "))

			if q == "" or string.find(cherche, q, 1, true) then membres[#membres + 1] = m end
		end

		local enPoste, enLigne = 0, 0

		for _, m in ipairs(d.membres or {}) do
			if m.poste then enPoste = enPoste + 1 end
			if m.enligne then enLigne = enLigne + 1 end
		end

		Menu.Render.tuiles(holder, { tuiles = {
			{ label = "Membres du staff", valeur = tostring(#(d.membres or {})), icone = "users" },
			{ label = "En ligne", valeur = tostring(enLigne), icone = "user" },
			{ label = "En poste", valeur = tostring(enPoste), ton = enPoste > 0 and "success" or nil, icone = "shield" },
		} })

		local card = UI.add(holder, "MRPCard")

		card:SetHeading("users", "Membres", q ~= "" and ("Filtre : « " .. etat.q .. " »") or "Du grade le plus haut au plus bas",
			tostring(#membres), "neutral")

		local corps = card:Body()

		if #membres == 0 then
			UI.label(corps, q ~= "" and "Personne ne correspond." or "Personne dans les groupes du staff.", "Small", MRP.Color.TextMuted)
		end

		for _, m in ipairs(membres) do
			local item = UI.add(corps, "MRPListItem")
			local nom = m.rp and (m.nom .. " (" .. m.rp .. ")") or m.nom
			local sous = sousLigne(m)

			item:SetLabel(nom)
			item:SetIcon(m.poste and "shield" or "user")
			item:SetMeta(m.label)
			if m.poste then item:SetMetaColor(MRP.Color.Success) elseif not m.enligne then item:SetMetaColor(MRP.Color.TextMuted) end
			item:SetTall(S(52))
			item:SetTooltip(m.gerer and "Sa fiche, son grade" or "Ouvrir sa fiche")
			UI.sous(item, sous)
			item.DoClick = function() ouvrirMembre(m) end
		end

		holder:InvalidateLayout()
	end

	charger = function(force)
		dernier = RealTime()

		Menu.Request("equipe", nil, function(ok, d)
			if not IsValid(holder) then return end

			if not ok then
				holder:Clear()

				return UI.label(holder, tostring(d), "Small", MRP.Color.Warning)
			end

			 
			local sig = etat.q .. (util.TableToJSON(d) or "")

			if not force and sig == etat.sig then return end

			etat.sig, etat.d = sig, d

			dessiner(d)
		end)
	end

	local function filtrer()
		timer.Create("MRP_Admin.Menu.FiltreEquipe", 0.3, 1, function()
			if not IsValid(filtre) or not etat.d then return end

			etat.q = string.Trim(filtre:GetValue() or "")
			etat.sig = nil

			dessiner(etat.d)
		end)
	end

	filtre.OnChange = filtrer
	filtre.OnEnter = filtrer

	charger()

	 
	ctx.refresh = function()
		if RealTime() - dernier >= 20 then charger() end
	end
end

 
 
 

local function sousmap(op)
	net.Start("mrp_admin.sousmap")
		net.WriteUInt(op, 2)
	net.SendToServer()
end

Menu.Builders.serveur = function(body, ctx)
	local page = scroller(body)

	local head = UI.add(page, "MRPCard")

	head:SetVariant("elevated")
	head:SetHeading("settings", "Serveur", "L'état du serveur, relu toutes les 5 secondes. Pas de redémarrage depuis le jeu.")

	local gestes = UI.add(head:Body(), "MRPGrid")

	gestes:SetMinColumn(220)
	gestes:SetGap(MRP.Space.XS)

	local holder = UI.add(page, "MRPColumn")

	holder:SetGap(MRP.Space.MD)

	UI.label(holder, "Lecture de l'état…", "Small", MRP.Color.TextMuted)

	local dernier = 0
	local gestesVus

	local function poserGestes(g)
		local sig = util.TableToJSON(g or {}) or ""

		if sig == gestesVus then return end

		gestesVus = sig
		gestes:Clear()

		local liste = {}

		if g.annonce and A.AskAnnonce then
			liste[#liste + 1] = { "Annonce", "bell", A.AskAnnonce }
		end

		if g.portes then
			liste[#liste + 1] = { "Remettre les portes en état", "lock", function()
				net.Start("mrp_admin.portes")
				net.SendToServer()
			end }
		end

		if g.sousmap then
			liste[#liste + 1] = { "Tester ma position (sous la carte)", "pin", function() sousmap(1) end }
			liste[#liste + 1] = { "Remesurer la carte", "refresh", function()
				MRP.Confirm("Remesurer la carte ?", "La mesure du sol le plus bas est relancée (faite à chaque démarrage). Quelques secondes.",
					function() sousmap(2) end, { confirmLabel = "Mesurer" })
			end }
		end

		if g.perf then
			liste[#liste + 1] = { "Performances (mrp_perf)", "clock", function() RunConsoleCommand("mrp_perf") end }
		end

		if #liste == 0 then
			return UI.label(gestes, "Aucun geste de cette page n'est ouvert à ton grade.", "Small", MRP.Color.TextMuted)
		end

		for i, l in ipairs(liste) do
			local b = gestes:Add("MRPButton")

			b:SetLabel(l[1])
			b:SetIcon(l[2])
			b:SetVariant(i == 1 and "primary" or "secondary")
			b:SetFullWidth(true)
			b.DoClick = function()
				local ok, err = pcall(l[3])

				if not ok then ErrorNoHalt("[mrp_admin] page Serveur : " .. tostring(err) .. "\n") end
			end
		end
	end

	local function charger()
		dernier = RealTime()

		Menu.Request("serveur", nil, function(ok, d)
			if not IsValid(holder) then return end

			holder:Clear()

			if not ok then return UI.label(holder, tostring(d), "Small", MRP.Color.Warning) end

			poserGestes(istable(d.gestes) and d.gestes or {})

			Menu.Render.tuiles(holder, { tuiles = istable(d.tuiles) and d.tuiles or {} })

			if istable(d.alerte) then
				local lignes = {
					{ l = "Quand", v = Menu.Depuis(tonumber(d.alerte.quand)) },
				}

				if d.alerte.duree then lignes[#lignes + 1] = { l = "Durée du gel", v = tostring(d.alerte.duree) .. " ms", ton = d.alerte.duree >= 500 and "warning" or nil } end
				if d.alerte.cause then lignes[#lignes + 1] = { l = "Cause", v = d.alerte.cause } end

				Menu.Render.carte(holder, { icone = "warning", titre = "Dernier gel relevé", sous = "La sonde de mrp_perf", lignes = lignes })
			end

			if istable(d.top) and #d.top > 0 then
				Menu.Render.liste(holder, { icone = "bag", titre = "Entités les plus nombreuses", sous = "Par classe", lignes = d.top })
			end

			holder:InvalidateLayout()
		end)
	end

	charger()

	ctx.refresh = function()
		if RealTime() - dernier >= 5 then charger() end
	end
end


-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/menu/cl_menu.lua













local A = MRP_Admin
local Menu = A.Menu

if not Menu then return end

local M = A.Mod
local Net = MRP.Net

local function S(n) return MRP.S(n) end

 
 
 

local pending = {}
local seq = 0

 
 
 
function Menu.Request(op, args, cb)
	seq = seq % 65535 + 1

	local id = seq

	pending[id] = cb or false

	net.Start(Menu.NET_REQ)
		net.WriteUInt(id, 16)
		Net.WriteString(op, 32)
		Net.WriteTable(args or {})
	net.SendToServer()

	timer.Create("MRP_Admin.Menu.Req" .. id, 10, 1, function()
		local p = pending[id]

		if p == nil then return end

		pending[id] = nil

		if p then p(false, "Le serveur ne répond pas.") end
	end)
end

net.Receive(Menu.NET_REP, function()
	local id = net.ReadUInt(16)
	local ok = net.ReadBool()
	local data

	if ok then data = Net.ReadTable() else data = Net.ReadString(200) end

	 
	if id == 0 then
		if ok and istable(data) and data.push == "caps" and IsValid(Menu.Frame) then Menu.ReloadCaps() end

		return
	end

	local cb = pending[id]

	pending[id] = nil
	timer.Remove("MRP_Admin.Menu.Req" .. id)

	if cb then cb(ok, ok and (data or {}) or data) end
end)

 
net.Receive(Menu.NET_OPEN, function()
	local page = Net.ReadString(32)
	local sid = Net.ReadString(20)

	Menu.Open(page ~= "" and page or nil, sid ~= "" and { sid = sid } or nil)
end)

 
 
 

local UI = {}

Menu.UI = UI

function UI.add(parent, class)
	local p = parent:Add(class)
	p:Dock(TOP)

	return p
end

function UI.label(parent, text, role, color)
	local l = UI.add(parent, "MRPLabel")
	l:SetRole(role or "Body")
	if color then l:SetColor(color) end
	l:SetWrap(true)
	l:SetText(text or "")

	return l
end

function UI.button(row, text, icon, variant, onClick)
	local b = row:Add("MRPButton")
	b:SetLabel(text)
	if icon then b:SetIcon(icon) end
	if variant then b:SetVariant(variant) end
	b:SizeToLabel()
	b.DoClick = onClick

	return b
end

function UI.row(parent)
	local row = UI.add(parent, "MRPRow")
	row:SetGap(MRP.Space.XS)

	return row
end

function UI.empty(parent, icon, title, text)
	local e = UI.add(parent, "MRPEmptyState")
	e:SetIcon(icon or "info")
	e:SetTitle(title or "")
	e:SetDescription(text or "")

	return e
end

 
 
 
function UI.sous(item, texte)
	if not texte or texte == "" then return end

	if item.SetSub then return item:SetSub(texte) end

	item.PaintOver = function(_, w, h)
		MRP.Draw.Text(MRP.Truncate(texte, MRP.Font.Micro, w * 0.6), MRP.Font.Micro,
			S(52), h - S(9), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end

UI.TONES = {
	danger = MRP.Color.Danger, warning = MRP.Color.Warning,
	success = MRP.Color.Success, info = MRP.Color.Info,
}

 
function Menu.Date(t)
	if not t or t <= 0 then return "inconnu" end

	return os.date("%d/%m/%Y à %H:%M", t)
end

 

 
 
 
function Menu.Args(d)
	local uid = tonumber(d and d.uid)
	local sid = d and (d.sid or d.sid64)

	if not (isstring(sid) and string.match(sid, "^7656119%d+$")) then sid = nil end

	return { uid = uid and uid >= 1 and math.floor(uid) or nil, sid = sid }
end

 
function Menu.NomDe(d)
	if not d then return "?" end

	return (d.rp ~= nil and d.rp ~= "" and d.rp) or (d.nom ~= nil and d.nom ~= "" and d.nom) or d.steamid
		or (d.sid64 and util.SteamIDFrom64(d.sid64)) or "?"
end

 
 
 

 
local FREE_DURATIONS = { 60, 360, 1440, 4320, 10080, 20160, 43200, 0 }

 
 
 
 
 
 
 
 
function Menu.LancerGeste(fiche, g, after, objet)
	local nom = Menu.NomDe(fiche)
	local W = A.Warn

	local function send(extra)
		local args = Menu.Args(fiche)

		args.geste = g.id
		args.inverse = g.actif or nil

		if istable(objet) then
			if isnumber(objet.id) then args.objet = objet.id end
			if isstring(objet.cle) then args.cle = objet.cle end
			if istable(objet.objets) then args.objets = objet.objets end
		end

		for k, v in pairs(extra or {}) do args[k] = v end

		Menu.Request("geste", args, function(ok, res)
			if not ok then return MRP.Notify(res, "danger") end

			if not (istable(res) and res.silence) then
				MRP.Notify((istable(res) and res.message) or (g.label .. " : demandé à ULX."), "success")
			end

			if after then timer.Simple(0.5, after) end
		end)
	end

	 
	if g.client == "warn" or g.client == "oral" then
		if not (W and W.Ask) then return MRP.Notify("Avertissements indisponibles.", "warning") end

		W.Ask(fiche.sid64, nom, g.client == "oral")

		if after then timer.Simple(3, after) end

		return
	end

	if g.client == "rembourser" or g.client == "entretien" then
		local p = fiche.uid and Player(fiche.uid)

		if not IsValid(p) then
			return MRP.Notify("Ton jeu ne voit pas encore ce joueur : rapproche-toi, ou sors-le de l'AFK Farm.", "warning")
		end

		if g.client == "rembourser" then
			if A.OpenRefund then return A.OpenRefund(p) end
		else
			local item = A.EntretienItem and A.EntretienItem(p)

			if item then return item.run() end

			return MRP.Notify("Entretien impossible avec ce joueur pour le moment.", "warning")
		end

		return
	end

	 
	 
	 
	local quoi = istable(objet) and isstring(objet.nom) and objet.nom or nom

	local function finir(extra)
		if not g.confirmer then return send(extra) end

		MRP.Confirm(g.label, quoi .. " : " .. g.confirmer, function() send(extra) end,
			{ confirmLabel = g.label, variant = g.danger and "danger" or nil })
	end

	local function avecMotif(extra)
		if not (g.motif or g.demande == "motif") then return finir(extra) end

		MRP.Prompt(g.label .. " : " .. quoi, "Motif : il reste au journal du staff", function(text)
			text = MRP.CleanLine(string.Trim(text or ""), 120)

			if text == "" then return end

			extra.motif = text
			finir(extra)
		end, { placeholder = "Pourquoi ce geste", confirmLabel = "Valider" })
	end

	if g.demande == "nom" then
		return MRP.Prompt(g.label .. " : " .. quoi, g.aide or "Prénom et nom, séparés par une espace", function(text)
			text = MRP.CleanLine(string.Trim(text or ""), 64)

			if text ~= "" then avecMotif({ texte = text }) end
		end, { default = istable(objet) and objet.nom or nil, confirmLabel = "Valider" })
	end

	if g.demande == "montant" then
		return MRP.Prompt(g.label .. " : " .. quoi, g.aide or "Montant", function(n)
			avecMotif({ montant = math.floor(tonumber(n) or 0) })
		end, { numeric = true, min = g.min, max = g.max, default = istable(objet) and objet.valeur or nil, confirmLabel = "Valider" })
	end

	if g.demande == "choix" then
		local list = {}

		for _, c in ipairs(istable(objet) and istable(objet.choix) and objet.choix or g.choix or {}) do
			if istable(c) and c.id ~= nil then list[#list + 1] = { label = tostring(c.label or c.id), data = c.id, icon = c.icone } end
		end

		if #list == 0 then return MRP.Notify("Rien à choisir pour le moment.", "warning") end

		return MRP.Choose(g.label .. " : " .. quoi, list, function(_, _, id) avecMotif({ choix = id }) end,
			{ subtitle = g.aide })
	end

	 
	if g.demande == "metier" then
		local list = {}

		for _, job in ipairs(RPExtraTeams or {}) do
			if isstring(job.command) and string.match(job.command, "^[%w_%.%-]+$") then
				list[#list + 1] = { label = tostring(job.name or job.command), data = job.command, cat = tostring(job.category or "") }
			end
		end

		table.sort(list, function(x, y)
			if x.cat ~= y.cat then return x.cat < y.cat end

			return x.label < y.label
		end)

		if #list == 0 then return MRP.Notify("Aucun métier.", "warning") end

		return MRP.Choose(g.label .. " : " .. quoi, list, function(_, _, cmd) avecMotif({ choix = cmd }) end,
			{ subtitle = g.aide or "Le métier" })
	end

	if g.demande == "motif" then return avecMotif({}) end

	if g.demande == "cellule" then
		local choices = {}

		for _, secs in ipairs(A.JailDurations()) do
			choices[#choices + 1] = { label = A.JailText(secs), data = secs, icon = "clock" }
		end

		choices[#choices + 1] = { label = "Jusqu'à libération", data = 0, icon = "key" }

		return MRP.Choose("Cellule pour " .. nom, choices, function(_, _, secs)
			send({ secondes = secs or 0 })
		end, { subtitle = "Durée" })
	end

	if g.demande == "kick" or g.demande == "ban" then
		local kind = g.demande
		local modifier = g.id == "ban_modifier"

		local function apply(row)
			if kind == "kick" then
				return MRP.Confirm("Exclure " .. nom .. " ?", "Motif : " .. row.label, function()
					send({ motif = row.label })
				end, { confirmLabel = "Exclure", variant = "danger" })
			end

			local final = row.minutes == 0
			local title = modifier and ("Nouveau ban : " .. A.PenaltyText(row))
				or (final and "Bannir définitivement ?" or ("Bannir " .. A.PenaltyText(row) .. " ?"))

			local function go() send({ minutes = row.minutes, motif = row.label }) end

			MRP.Confirm(title, nom .. ", motif : " .. row.label .. (modifier and ". La durée compte depuis le début du ban." or ""),
				function()
					if not final then return go() end

					 
					MRP.Confirm("Vraiment définitif ?", nom .. " ne pourra plus revenir, sauf levée du ban.", go,
						{ confirmLabel = "Bannir définitivement", variant = "danger" })
				end, { confirmLabel = modifier and "Modifier" or "Bannir", variant = "danger" })
		end

		local function askFree()
			local function reason(minutes)
				MRP.Prompt((kind == "kick" and "Exclure " or "Bannir ") .. nom, "Motif", function(text)
					text = MRP.CleanLine(string.Trim(text or ""), 120)

					if text ~= "" then apply({ label = text, kind = kind, minutes = minutes }) end
				end, { placeholder = "Ce que le joueur a fait", confirmLabel = "Valider" })
			end

			if kind == "kick" then return reason() end

			local choices = {}

			for _, m in ipairs(FREE_DURATIONS) do
				if M.CanBanFor(LocalPlayer(), m) then
					choices[#choices + 1] = { label = A.PenaltyText({ kind = "ban", minutes = m }), data = m }
				end
			end

			if #choices == 0 then return MRP.Notify("Ton grade ne peut donner aucune de ces durées (XGUI).", "warning") end

			MRP.Choose((modifier and "Modifier le ban de " or "Bannir ") .. nom, choices, function(_, _, m) reason(m) end,
				{ subtitle = modifier and "Durée totale depuis le début du ban, puis motif" or "Durée, puis motif" })
		end

		local choices = {}

		for _, row in ipairs(A.ScaleRows and A.ScaleRows(kind) or {}) do
			choices[#choices + 1] = { label = row.label .. ", " .. A.PenaltyText(row), data = row }
		end

		if #choices == 0 then return askFree() end

		choices[#choices + 1] = { label = "Autre motif…", data = false, icon = "edit" }

		return MRP.Choose((kind == "kick" and "Exclure " or (modifier and "Modifier le ban de " or "Bannir ")) .. nom, choices,
			function(_, _, row)
				if row then return apply(row) end

				askFree()
			end, { subtitle = "Barème" })
	end

	 
	avecMotif({})
end

 
 
 
 
function Menu.Gestes(parent, fiche, onglet, after, b)
	b = b or {}

	local list = {}

	for _, g in ipairs(fiche.gestes or {}) do
		if g.onglet == onglet and not g.objet then list[#list + 1] = g end
	end

	if #list == 0 and b.cacher then return end

	local card = UI.add(parent, "MRPCard")
	local body = card:Body()
	local icone = b.icone or (onglet == "assistance" and "medkit" or "shield")
	local titre = b.titre or (onglet == "assistance" and "Assistance" or "Gestes")

	if #list == 0 then
		card:SetHeading(icone, titre, fiche.pourquoi
			or (fiche.enligne and "Rien que ton grade puisse lancer sur ce joueur maintenant"
				or "Rien que ton grade puisse lancer sur un joueur déconnecté"))

		return card
	end

	card:SetHeading(icone, titre, b.sous or "Les commandes ULX que ton grade peut lancer, revues par le serveur",
		tostring(#list), "neutral")

	local grid = UI.add(body, "MRPGrid")
	grid:SetMinColumn(180)
	grid:SetGap(MRP.Space.XS)

	for _, g in ipairs(list) do
		local b = grid:Add("MRPButton")

		b:SetLabel(g.label)
		b:SetIcon(g.icone)
		b:SetVariant(g.actif and "success" or (g.danger and "danger" or "secondary"))
		b:SetFullWidth(true)
		b.DoClick = function() Menu.LancerGeste(fiche, g, after) end
	end

	return card
end

 
 
 
 
 
 
 
 
 

local LIENS = {
	logs = function(fiche)
		if A.OpenPlayerLogsId then return A.OpenPlayerLogsId(fiche.sid64) end
	end,
	warns = function(fiche)
		if A.OpenWarns then A.OpenWarns(fiche.sid64) end
	end,
	copier = function(fiche)
		SetClipboardText(("%s | %s | %s"):format(Menu.NomDe(fiche), fiche.steamid or "", fiche.sid64 or ""))
		MRP.Notify("SteamID copiés.", "success")
	end,
	profil = function(fiche)
		gui.OpenURL("https://steamcommunity.com/profiles/" .. (fiche.sid64 or ""))
	end,
	 
	offrir_vehicule = function()
		if istable(MRP_Concession) and isfunction(MRP_Concession.GiftOpen) then return MRP_Concession.GiftOpen() end

		MRP.Notify("La concession n'est pas disponible.", "warning")
	end,
	 
	 
	garderobe = function(fiche)
		if istable(MRP_Char) and isfunction(MRP_Char.OpenAdmin) and isstring(fiche.sid64) then
			return MRP_Char.OpenAdmin(fiche.sid64)
		end

		MRP.Notify("La fenêtre des personnages n'est pas disponible.", "warning")
	end,
	 
	site_fiche = function(fiche)
		local url = Menu.Site and isstring(fiche.sid64) and string.match(fiche.sid64, "^7656119%d+$")
			and Menu.Site("/equipe/#s-" .. fiche.sid64)

		if url then gui.OpenURL(url) else MRP.Notify("Le site n'est pas branché.", "warning") end
	end,
}

 
 
 
 
function Menu.Site(chemin)
	local api = istable(MRP.Settings) and isfunction(MRP.Settings.Get) and MRP.Settings.Get("mrp_discord", "api_url")
	local origine = isstring(api) and string.match(string.Trim(api), "^(https://[%w%.%-]+)")

	return origine and (origine .. (chemin or "/")) or nil
end

Menu.Liens = LIENS

local RENDER = {}

Menu.Render = RENDER

function RENDER.carte(parent, b)
	local card = UI.add(parent, "MRPCard")

	card:SetHeading(b.icone or "info", b.titre or "", b.sous, b.tag, b.ton)

	local body = card:Body()

	for _, l in ipairs(b.lignes or {}) do
		UI.label(body, (l.l or "") .. " : " .. tostring(l.v or ""), "Body", UI.TONES[l.ton or ""])
	end

	if b.texte then UI.label(body, b.texte, "Small", MRP.Color.TextMuted) end

	return card
end

function RENDER.liste(parent, b)
	local card = UI.add(parent, "MRPCard")

	card:SetHeading(b.icone or "menu", b.titre or "", b.sous, b.lignes and #b.lignes > 0 and tostring(#b.lignes) or nil, "neutral")

	local body = card:Body()

	if not b.lignes or #b.lignes == 0 then
		UI.label(body, b.vide or "Rien à montrer.", "Small", MRP.Color.TextMuted)

		return card
	end

	for _, l in ipairs(b.lignes) do
		local item = UI.add(body, "MRPListItem")

		item:SetLabel(l.titre or "")
		item:SetIcon(l.icone)
		item:SetMeta(l.tag)
		if l.ton and UI.TONES[l.ton] then item:SetMetaColor(UI.TONES[l.ton]) end
		item:SetTall(S(l.sous and 52 or 44))

		 
		local sid = isstring(l.sid) and string.match(l.sid, "^7656119%d+$") and l.sid

		if sid then
			item:SetTooltip("Ouvrir sa fiche")
			item.DoClick = function() Menu.OpenFiche({ sid = sid }) end
		else
			item:SetMouseInputEnabled(false)
		end

		UI.sous(item, l.sous)
	end

	return card
end

function RENDER.tuiles(parent, b)
	local grid = UI.add(parent, "MRPGrid")
	grid:SetMinColumn(190)
	grid:SetGap(MRP.Space.SM)

	for _, t in ipairs(b.tuiles or {}) do
		if vgui.GetControlTable("MRPStatsTile") then
			local tile = grid:Add("MRPStatsTile")

			tile:SetLabel(t.label or "")
			tile:SetValue(t.valeur or "-")
			tile:SetHint(t.aide)
			tile:SetTone(UI.TONES[t.ton or ""])  
		else
			local card = grid:Add("MRPCard")

			card:SetHeading(t.icone or "info", t.valeur or "-", t.label, nil, t.ton)
		end
	end

	return grid
end

function RENDER.barres(parent, b)
	if not vgui.GetControlTable("MRPStatsBars") or not b.points or #b.points == 0 then return end

	local bars = UI.add(parent, "MRPStatsBars")

	bars:SetData(b.titre or "", b.points, function(v) return tostring(math.Round(v)) end)
	bars:SetTall(S(220))

	return bars
end

function RENDER.gestes(parent, b, ctx)
	if not ctx or not ctx.fiche then return end

	return Menu.Gestes(parent, ctx.fiche, b.onglet or "sanctions", ctx.after, b)
end

 
 
 
 
 
function RENDER.objets(parent, b, ctx)
	local card = UI.add(parent, "MRPCard")
	local lignes = istable(b.lignes) and b.lignes or {}

	card:SetHeading(b.icone or "menu", b.titre or "", b.sous, #lignes > 0 and tostring(#lignes) or nil, "neutral")

	local body = card:Body()

	if #lignes == 0 then UI.label(body, b.vide or "Rien à montrer.", "Small", MRP.Color.TextMuted) end

	local fiche = ctx and ctx.fiche
	local defs = {}

	for _, g in ipairs(fiche and fiche.gestes or {}) do defs[g.id] = g end

	 
	 
	 
	local sel = istable(b.selection) and defs[b.selection.geste] and b.selection or nil
	local coches, cochables, majSelection = {}, {}, nil

	if sel then
		for _, l in ipairs(lignes) do
			if l.coche and isnumber(l.id) then cochables[#cochables + 1] = l end
		end

		if #cochables == 0 then sel = nil end
	end

	for _, l in ipairs(lignes) do
		local item = UI.add(body, "MRPListItem")

		item:SetLabel(l.titre or "")
		item:SetIcon(l.icone)
		item:SetMeta(l.tag)
		if l.ton and UI.TONES[l.ton] then item:SetMetaColor(UI.TONES[l.ton]) end
		item:SetTall(S(l.sous and 52 or 44))

		local gestes, noms = {}, {}

		for _, id in ipairs(istable(l.gestes) and l.gestes or {}) do
			local g = defs[id]

			if g then
				gestes[#gestes + 1] = g
				noms[#noms + 1] = g.label
			end
		end

		if sel and l.coche and isnumber(l.id) then
			item:SetTooltip("Cocher")
			item.DoClick = function()
				coches[l.id] = not coches[l.id] or nil
				item:SetSelected(coches[l.id] == true)
				item:SetIcon(coches[l.id] and "check" or l.icone)
				MRP.Play("Click")
				majSelection()
			end
		elseif #gestes > 0 then
			item:SetTooltip(table.concat(noms, ", "))
			item.DoClick = function()
				if #gestes == 1 then return Menu.LancerGeste(fiche, gestes[1], ctx.after, l) end

				local choices = {}

				for _, g in ipairs(gestes) do choices[#choices + 1] = { label = g.label, data = g, icon = g.icone } end

				MRP.Choose(l.titre or "", choices, function(_, _, g) Menu.LancerGeste(fiche, g, ctx.after, l) end,
					{ subtitle = "Que faire ?" })
			end
		else
			item:SetMouseInputEnabled(false)
		end

		UI.sous(item, l.sous)
		l.item = item
	end

	if sel then
		local row = UI.row(body)
		row:DockMargin(0, S(MRP.Space.SM), 0, 0)
		row:SetTall(S(36))

		local tout = row:Add("MRPCheckBox")
		tout:SetCompact(true)
		tout:SetLabel("Tout cocher")
		tout:SizeToContents()

		local bouton = UI.button(row, sel.label or "Valider la sélection", sel.icone, "primary", function()
			local ids, nom = {}, nil

			for _, l in ipairs(cochables) do
				if coches[l.id] then
					ids[#ids + 1] = l.id
					nom = l.nom or l.titre
				end
			end

			if #ids == 0 then return end

			Menu.LancerGeste(fiche, defs[sel.geste], ctx.after, {
				objets = ids, nom = #ids == 1 and nom or (#ids .. " achats"),
			})
		end)

		bouton:SetButtonSize("sm")

		majSelection = function()
			local n, total = 0, 0

			for _, l in ipairs(cochables) do
				if coches[l.id] then
					n = n + 1
					total = total + (tonumber(l.valeur) or 0)
				end
			end

			local trop = sel.plafond and total > sel.plafond

			if n == 0 then
				bouton:SetLabel(sel.label or "Valider la sélection")
			elseif trop then
				bouton:SetLabel(("%s : au-delà de ton plafond"):format(MRP.Money(total)))
			else
				bouton:SetLabel(("%s (%d) - %s"):format(sel.label or "Valider", n, MRP.Money(total)))
			end

			bouton:SizeToLabel()
			bouton:SetEnabled(n > 0 and not trop)
			row:InvalidateLayout()

			tout:SetChecked(n > 0 and n == #cochables, true)
		end

		tout.OnChange = function(_, on)
			for _, l in ipairs(cochables) do
				coches[l.id] = on or nil

				if IsValid(l.item) then
					l.item:SetSelected(on == true)
					l.item:SetIcon(on and "check" or l.icone)
				end
			end

			majSelection()
		end

		majSelection()
	end

	if b.pied then UI.label(body, b.pied, "Small", MRP.Color.TextMuted) end

	return card
end

function RENDER.avertissements(parent, b, ctx)
	local W = A.Warn
	local card = UI.add(parent, "MRPCard")
	local n = tonumber(b.n) or 0

	card:SetHeading("warning", "Avertissements", n > 0 and (n .. " actif" .. (n > 1 and "s" or "") .. (b.suite and (", " .. b.suite) or ""))
		or "Aucun avertissement actif", n > 0 and tostring(n) or nil, n > 0 and "warning" or "neutral")

	local body = card:Body()

	if not b.rows or #b.rows == 0 then
		UI.label(body, "Aucun avertissement, ni oral, à son nom.", "Small", MRP.Color.TextMuted)
	end

	for _, r in ipairs(b.rows or {}) do
		local state, tone = "Actif", "warning"

		if W and W.StateOf then state, tone = W.StateOf(r) end

		local item = UI.add(body, "MRPListItem")

		item:SetLabel(r.reason or "")
		item:SetIcon(r.oral and "message" or "warning")
		item:SetMeta(state)
		if UI.TONES[tone or ""] then item:SetMetaColor(UI.TONES[tone]) end
		item:SetMouseInputEnabled(false)
		item:SetTall(S(52))

		local detail = W and W.DetailText and W.DetailText(r, false) or ""

		UI.sous(item, detail)
	end

	if ctx and ctx.fiche and A.OpenWarns then
		local row = UI.row(body)
		row:SetAlign("right")

		UI.button(row, "Tout l'historique", "clock", "ghost", function() A.OpenWarns(ctx.fiche.sid64) end)
	end

	return card
end

function RENDER.liens(parent, b, ctx)
	local card = UI.add(parent, "MRPCard")

	card:SetHeading("external", b.titre or "Liens")

	local row = UI.row(card:Body())

	for _, l in ipairs(b.liens or {}) do
		local fn = istable(l) and LIENS[l.k]

		if fn and not (l.k == "logs" and not (A.HasPlayerLogs and A.HasPlayerLogs())) then
			UI.button(row, l.label or l.k, l.icone, "secondary", function() fn(ctx and ctx.fiche or {}) end)
		end
	end

	return card
end

 
function Menu.Blocs(parent, blocs, ctx)
	for _, b in ipairs(istable(blocs) and blocs or {}) do
		local fn = istable(b) and RENDER[b.t]

		if fn then
			local ok, err = pcall(fn, parent, b, ctx)

			if not ok then ErrorNoHalt("[mrp_admin] Modernly Menu, bloc " .. tostring(b.t) .. " : " .. tostring(err) .. "\n") end
		end
	end
end

 
 
 

local PINS_COOKIE = "mrp_admin_menu_pins"

local function pins()
	local t = util.JSONToTable(cookie.GetString(PINS_COOKIE, "[]") or "[]")
	local out = {}

	for _, id in ipairs(istable(t) and t or {}) do
		if isstring(id) then out[id] = true end
	end

	return out
end

local function togglePin(id)
	local p = pins()

	p[id] = not p[id] or nil

	cookie.Set(PINS_COOKIE, util.TableToJSON(table.GetKeys(p)))
end

 
local function pagesOf(caps)
	local out = {}

	for _, p in ipairs(caps and caps.pages or {}) do
		if Menu.Builders[p.id] then out[#out + 1] = p end
	end

	return out
end

local function fillNav(f)
	local nav = f.nav
	local current = nav:GetActiveTab()
	local list = pagesOf(Menu.Caps)
	local pinned = pins()
	local first, rest = {}, {}

	for _, p in ipairs(list) do
		if pinned[p.id] then first[#first + 1] = p else rest[#rest + 1] = p end
	end

	nav:Clear()

	if #first > 0 then
		nav:AddHeader("Épinglées")

		for _, p in ipairs(first) do nav:AddTab(p.id, p.titre, p.icone).pinned = true end

		nav:AddHeader("Pages")
	end

	for _, p in ipairs(rest) do nav:AddTab(p.id, p.titre, p.icone) end

	f.pages = {}

	for _, p in ipairs(list) do f.pages[p.id] = true end

	if current and f.pages[current] then nav:SetActiveTab(current, true) end
end

 
 
 
local function show(f, id, arg)
	if not f.pages[id] then
		id = nil

		for _, p in ipairs(pagesOf(Menu.Caps)) do id = p.id break end
	end

	f.body:Clear()

	if not id then
		local holder = vgui.Create("MRPScrollPanel", f.body)
		holder:Dock(FILL)

		return UI.empty(holder, "lock", "Rien à montrer", "Ton grade n'a accès à aucune page de ce menu (XGUI, catégorie ModernlyRP).")
	end

	f.nav:SetActiveTab(id, true)

	local ctx = { frame = f, page = id, arg = arg }

	f.ctx = ctx
	f.nextRefresh = RealTime() + (Menu.Caps.rafraichir or 3)

	local ok, err = pcall(Menu.Builders[id], f.body, ctx)

	if not ok then
		ErrorNoHalt("[mrp_admin] Modernly Menu, page " .. id .. " : " .. tostring(err) .. "\n")

		local holder = vgui.Create("MRPScrollPanel", f.body)
		holder:Dock(FILL)
		UI.empty(holder, "error", "Page indisponible", "Une erreur l'a empêchée de s'afficher : elle est dans ta console.")
	end
end

 
function Menu.Go(id, arg)
	if IsValid(Menu.Frame) then show(Menu.Frame, id, arg) end
end

local function build(page, arg)
	local caps = Menu.Caps

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Modernly Menu")
	f:SetSubtitle((caps.rang or "Staff") .. ", ce que ton grade peut faire")
	f:SetResponsiveSize(0.74, 0.82, 1040, 640, 1560, 1000)

	Menu.Frame = f

	local left = vgui.Create("Panel", f.Body)
	left:Dock(LEFT)
	left:SetWide(S(240))
	left.Paint = function() end

	 
	local search = vgui.Create("MRPTextEntry", left)
	search:Dock(TOP)
	search:SetPlaceholder("Chercher un joueur")
	search:SetIcon("search")
	search.OnEnter = function(self)
		local q = string.Trim(self:GetValue() or "")

		if q ~= "" and f.pages.joueurs then show(f, "joueurs", { q = q }) end
	end

	local nav = vgui.Create("MRPTabs", left)
	nav:SetVertical(true)
	nav:Dock(FILL)
	nav:DockMargin(0, S(MRP.Space.SM), 0, 0)
	nav:SetPinnable(true)

	f.nav = nav
	f.search = search

	local body = vgui.Create("Panel", f.Body)
	body:Dock(FILL)
	body:DockMargin(S(MRP.Space.LG), 0, 0, 0)
	body.Paint = function() end

	f.body = body

	fillNav(f)

	nav.OnTabChanged = function(_, id) show(f, id) end
	nav.OnTabPinned = function(_, id)
		togglePin(id)
		fillNav(f)
	end

	 
	local baseThink = f.Think

	f.Think = function(self)
		if baseThink then baseThink(self) end

		local ctx = self.ctx

		if ctx and ctx.refresh and RealTime() >= (self.nextRefresh or 0) then
			self.nextRefresh = RealTime() + (Menu.Caps.rafraichir or 3)

			local ok, err = pcall(ctx.refresh)

			if not ok then ErrorNoHalt("[mrp_admin] Modernly Menu, rafraîchir : " .. tostring(err) .. "\n") end
		end
	end

	f:Open()

	show(f, page or caps.ouverture or "accueil", arg)
end

 
 
 
 
local function openWith(caps, page, arg)
	Menu.Caps = caps

	if IsValid(Menu.Frame) then
		fillNav(Menu.Frame)
		Menu.Frame:MakePopup()

		return show(Menu.Frame, page or Menu.Frame.nav:GetActiveTab(), arg)
	end

	build(page, arg)
end

function Menu.Open(page, arg)
	Menu.Request("caps", nil, function(ok, caps)
		if not ok then return MRP.Notify(caps, "danger") end

		openWith(caps, page, arg)
	end)
end

 
 
 
 
 
function Menu.OpenPage(id, sinon)
	if not Menu.CanOpen() then
		if sinon then sinon() end

		return
	end

	Menu.Request("caps", nil, function(ok, caps)
		if ok then
			for _, p in ipairs(pagesOf(caps)) do
				if p.id == id then return openWith(caps, id) end
			end
		end

		if sinon then sinon() end
	end)
end

 
function Menu.OpenFiche(cible)
	Menu.Open("joueurs", cible)
end

 
function Menu.ReloadCaps()
	Menu.Request("caps", nil, function(ok, caps)
		if not ok or not IsValid(Menu.Frame) then return end

		Menu.Caps = caps
		fillNav(Menu.Frame)

		local f = Menu.Frame
		local current = f.ctx and f.ctx.page

		if current and not f.pages[current] then show(f, nil) end
	end)
end

 
 
function Menu.CanOpen()
	return MRP.HasAccess(LocalPlayer(), Menu.PRIV) == true
end

concommand.Add("mrp_menu", function() Menu.Open() end)

 
function A.OpenSanctions(focus)
	Menu.Open("joueurs", IsValid(focus) and { uid = focus:UserID(), sid = focus:SteamID64() } or nil)
end

concommand.Add("mrp_sanctions", function() A.OpenSanctions() end)


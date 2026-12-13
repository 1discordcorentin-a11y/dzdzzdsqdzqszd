-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/cl_admin.lua












local S = MRP.S
local Net = MRP.Net
local A = {}                                   

local function money(n) return MRP.Money and MRP.Money(n or 0) or ("$" .. (n or 0)) end

local function label(parent, text, role, color)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role or "Body")
	if color then l:SetColor(color) end
	l:SetText(text)
	return l
end

local function section(parent, text)
	local l = label(parent, text, "Title")
	l:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.XS))
	return l
end

local function clearScroll(scroll)
	if IsValid(scroll) then scroll:GetCanvas():Clear() end
end

local function item(parent, text, meta, icon, onClick, selected)
	local r = vgui.Create("MRPListItem", parent)
	r:Dock(TOP)
	r:DockMargin(0, 0, 0, S(MRP.Space.XXS))
	r:SetLabel(text)
	if meta then r:SetMeta(meta) end
	if icon then r:SetIcon(icon) end
	r:SetSelected(selected or false)
	r.DoClick = onClick
	return r
end

 
local function placeholder(parent, icon, title, text)
	local slot = vgui.Create("MRPPlaceholder", parent)
	slot:Dock(TOP)
	slot:SetIcon(icon)
	slot:SetTitle(title)
	slot:SetText(text)
	return slot
end

local function column(parent, wide)
	local col = vgui.Create("Panel", parent)
	col:Dock(wide and LEFT or FILL)
	if wide then
		col:SetWide(S(wide))
		col:DockMargin(0, 0, S(MRP.Space.LG), 0)
	end
	return col
end

 
 
 

local function askAccount(sid)
	A.sid = sid
	net.Start("mrp_char.AdminAccount") Net.WriteString(sid, 20) net.SendToServer()
end

local function fillPlayers(list)
	clearScroll(A.players)
	if #list == 0 then
		placeholder(A.players, "users", "Aucun joueur connecté", "Cherchez un SteamID64 ci-dessus")
		return
	end
	for _, p in ipairs(list) do
		item(A.players, p.char and (p.char .. "  (" .. p.steamName .. ")") or p.steamName,
			p.char and money(p.money) or "aucun personnage", "user",
			function() askAccount(p.sid) end, A.sid == p.sid)
	end
end

 
 
 

local function act(op, write)
	net.Start("mrp_char.AdminAct")
	Net.WriteString(op, 16)
	write()
	net.SendToServer()
end

 
local function buttonRow(parent, buttons)
	local row = vgui.Create("Panel", parent)
	row:Dock(TOP)
	row:SetTall(S(40))
	row:DockMargin(0, 0, 0, S(MRP.Space.SM))
	for _, b in ipairs(buttons) do
		local btn = vgui.Create("MRPButton", row)
		btn:Dock(LEFT)
		btn:DockMargin(0, 0, S(MRP.Space.SM), 0)
		btn:SetLabel(b.label)
		if b.icon then btn:SetIcon(b.icon) end
		btn:SetVariant(b.variant or "secondary")
		btn:SizeToLabel()
		btn.DoClick = b.click
	end
	return row
end

 
 
 

local function askChar(id)
	A.charId = id
	net.Start("mrp_char.AdminChar") net.WriteUInt(id, 32) net.SendToServer()
end

local function fillAccount(acc)
	clearScroll(A.chars)
	local head = acc.nick and (acc.nick .. (acc.online and "  (connecté)" or "")) or acc.sid
	label(A.chars, head, "Title")
	label(A.chars, ("SteamID64 %s"):format(acc.sid), "Caption", MRP.Color.TextMuted)
	local creations = acc.delayH ~= nil
		and ("prochaine création : %s."):format(acc.nextCreate and ("dans " .. acc.nextCreate) or "possible")
		or ("%d création(s) sur %d dans la fenêtre."):format(acc.creations or 0, acc.perWindow or 0)
	label(A.chars, ("%d personnage(s) sur %d ; %s"):format(#acc.chars, acc.max or 0, creations), "Caption", MRP.Color.TextSoft)
		:DockMargin(0, 0, 0, S(MRP.Space.SM))
	label(A.chars, ("Argent de départ : %d versement(s) sur %d en %d jours.")
		:format(acc.grants or 0, acc.grantsMax or 0, acc.grantsDays or 0), "Caption", MRP.Color.TextSoft)
		:DockMargin(0, 0, 0, S(MRP.Space.SM))
	buttonRow(A.chars, {
		{ label = "Autoriser une création", icon = "plus", click = function()
			MRP.Confirm("Autoriser une création",
				("Le délai depuis sa dernière création est levé : le joueur peut créer un personnage tout de suite (dans la limite de %d personnages).")
					:format(acc.max or 0),
				function() act("creations", function() Net.WriteString(acc.sid, 20) end) end,
				{ confirmLabel = "Autoriser" })
		end },
		{ label = "Rendre l'argent de départ", icon = "refresh", click = function()
			MRP.Confirm("Rendre l'argent de départ",
				("Les versements de ces %d derniers jours ne comptent plus : ses prochains personnages recevront de nouveau %s chacun.")
					:format(acc.grantsDays or 30, money(acc.startMoney)),
				function() act("startmoney", function() Net.WriteString(acc.sid, 20) end) end,
				{ confirmLabel = "Rendre" })
		end },
	})
	if #acc.chars == 0 then
		placeholder(A.chars, "user", "Aucun personnage", "Ce compte n'a encore créé personne")
	end
	for _, c in ipairs(acc.chars) do
		item(A.chars, c.name .. (c.played and "  (joué)" or ""), money(c.wallet),
			c.sex == "f" and "user" or "user", function() askChar(c.id) end, A.charId == c.id)
	end
end

 
 
 

local function sendItem(id, itemId, give)
	net.Start("mrp_char.AdminItem")
	net.WriteUInt(id, 32) net.WriteUInt(itemId, 16) net.WriteBool(give)
	net.SendToServer()
end

local function itemName(id)
	local it = MRP_Char.Item(id, true)
	return it and ("N° %d  %s%s%s"):format(id, it.name, it.hidden and " (masqué)" or "",
		it.premium and " - premium, au compte (Homme et Femme)" or "") or ("N° %d  (inconnu)"):format(id)
end

 
 
local function choosePremium(c)
	local P = MRP_Char.PremiumData
	if not (P and P.designs) then return MRP.Notify("La collection premium n'est pas chargée.", "warning") end
	local order = {}
	for id, d in pairs(P.designs) do
		local b = P.brands and P.brands[d.brand] or {}
		order[#order + 1] = { id = id, d = d, bo = b.order or 99, b = b.name or tostring(d.brand) }
	end
	table.sort(order, function(a, b)
		if a.bo ~= b.bo then return a.bo < b.bo end
		return (a.d.order or 0) < (b.d.order or 0)
	end)
	local choices = {}
	for _, e in ipairs(order) do
		local itemId = e.d[c.sex == "f" and "f" or "m"]
		if itemId then
			choices[#choices + 1] = { label = ("%s - %s%s"):format(e.b, e.d.name, e.d.ultra and "  (Ultra)" or ""), data = itemId,
				icon = "sparkle" }
		end
	end
	MRP.Choose("Donner une pièce premium", choices, function(_, _, itemId) sendItem(c.id, itemId, true) end,
		{ subtitle = "Au compte du joueur, en version Homme et Femme, sur tous ses personnages." })
end

local function fillChar(c)
	clearScroll(A.detail)
	local d = A.detail
	label(d, c.name, "H2")
	label(d, ("Personnage %d, %s, visage %s%s"):format(c.id, c.sex == "f" and "femme" or "homme", c.face,
		c.playing and ", joué en ce moment" or ""), "Caption", MRP.Color.TextSoft)

	section(d, "Gestion")
	label(d, ("%s en poche."):format(money(c.wallet)), "Small", MRP.Color.TextSoft)
		:DockMargin(0, 0, 0, S(MRP.Space.XS))
	 
	if istable(c.forced) then
		label(d, ("Nouveau nom demandé par %s : %s"):format(c.forced.by ~= "" and c.forced.by or "l'équipe",
			c.forced.motif ~= "" and c.forced.motif or "sans motif"), "Small", MRP.Color.Warning)
			:DockMargin(0, 0, 0, S(MRP.Space.XS))
	end
	buttonRow(d, {
		{ label = "Modifier l'argent", icon = "wallet", click = function()
			MRP.Prompt("Argent en poche de " .. c.name, "Le montant remplace ce qu'il a en poche (la banque n'est pas touchée).",
				function(v) act("money", function() net.WriteUInt(c.id, 32) net.WriteUInt(math.floor(v), 32) end) end,
				{ numeric = true, min = 0, max = 1000000000, default = c.wallet, suffix = "$", confirmLabel = "Fixer" })
		end },
		{ label = "Renommer", icon = "edit", click = function()
			MRP.Prompt("Renommer " .. c.name, "Prénom et nom, séparés par un espace (mêmes règles qu'à la création).",
				function(v)
					local first, last = string.match(string.Trim(v or ""), "^(%S+)%s+(%S+)$")
					if not first then return MRP.Notify("Écrivez le prénom puis le nom, séparés par un espace.", "warning") end
					act("rename", function() net.WriteUInt(c.id, 32) Net.WriteString(first, 32) Net.WriteString(last, 32) end)
				end, { default = (c.firstname or "") .. " " .. (c.lastname or ""), confirmLabel = "Renommer" })
		end },
		{ label = "Supprimer", icon = "trash", variant = "danger", click = function()
			MRP.Confirm("Supprimer " .. c.name,
				"Définitif : son argent en poche et en banque, son sac, ses véhicules, son niveau et le reste partent avec lui. "
					.. (c.playing and "Le joueur revient à l'écran des personnages." or ""),
				function() act("delete", function() net.WriteUInt(c.id, 32) end) end,
				{ confirmLabel = "Supprimer", variant = "danger" })
		end },
	})
	 
	buttonRow(d, {
		{ label = "Forcer un nouveau nom", icon = "warning", click = function()
			if not MRP_Char.AskForceMotif then return end
			MRP_Char.AskForceMotif(c.name, function(motif)
				act("forcename", function() net.WriteUInt(c.id, 32) Net.WriteString(motif, 160) end)
			end, istable(c.forced) and c.forced.motif ~= "" and c.forced.motif or nil)
		end },
	})

	section(d, "Tenue")
	for _, slot in ipairs(MRP_Char.Slots) do
		local id = c.outfit[slot] or c.outfit[tostring(slot)]
		label(d, ("%s : %s"):format(MRP_Char.SlotLabel[slot], id and itemName(tonumber(id)) or "pièce de base"), "Small")
	end

	section(d, ("Garde-robe (%d)"):format(#c.owned))
	local give = vgui.Create("Panel", d)
	give:Dock(TOP)
	give:SetTall(S(40))
	give:DockMargin(0, 0, 0, S(MRP.Space.SM))
	local btn = vgui.Create("MRPButton", give)
	btn:Dock(RIGHT)
	btn:SetLabel("Donner")
	btn:SetIcon("plus")
	btn:SetVariant("primary")
	btn:SizeToLabel()
	btn:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	local entry = vgui.Create("MRPTextEntry", give)
	entry:Dock(FILL)
	entry:SetNumeric(true)
	entry:SetPlaceholder("N° de l'article à donner")
	btn.DoClick = function()
		local n = tonumber(entry:GetValue())
		if n and n > 0 then sendItem(c.id, n, true) end
	end
	if MRP_Char.PremiumData and next(MRP_Char.PremiumData.designs or {}) then
		local pm = vgui.Create("MRPButton", give)
		pm:Dock(RIGHT)
		pm:SetLabel("Pièce premium")
		pm:SetIcon("sparkle")
		pm:SetVariant("secondary")
		pm:SizeToLabel()
		pm:DockMargin(S(MRP.Space.SM), 0, 0, 0)
		pm.DoClick = function() choosePremium(c) end
	end
	if #c.owned == 0 then placeholder(d, "bag", "Rien d'acheté", "Seulement les pièces de départ") end
	for _, id in ipairs(c.owned) do
		local row = vgui.Create("Panel", d)
		row:Dock(TOP)
		row:SetTall(S(34))
		row:DockMargin(0, 0, 0, S(MRP.Space.XXS))
		local rm = vgui.Create("MRPButton", row)
		rm:Dock(RIGHT)
		rm:SetLabel("Retirer")
		rm:SetVariant("secondary")
		rm:SizeToLabel()
		rm.DoClick = function()
			MRP.Confirm("Retirer " .. itemName(id), "L'article est repris au personnage, et déséquipé s'il le portait.",
				function() sendItem(c.id, id, false) end, { confirmLabel = "Retirer", variant = "danger" })
		end
		local l = vgui.Create("MRPLabel", row)
		l:Dock(FILL)
		l:SetRole("Small")
		l:SetText(itemName(id))
	end

	section(d, "Détail du modèle")
	local m = c.dump
	if not m then
		label(d, "Visible seulement quand le joueur est connecté et joue ce personnage.", "Caption", MRP.Color.TextMuted)
		return
	end
	label(d, ("%s, skin %d"):format(m.model, m.skin or 0), "Small")
	for _, bg in ipairs(m.bodygroups or {}) do
		label(d, ("bodygroup %-12s %d / %d"):format(bg.name, bg.value, bg.max), "Caption", MRP.Color.TextSoft)
	end
	for _, mt in ipairs(m.materials or {}) do
		label(d, ("matériau %2d  %s%s"):format(mt.index, mt.name, mt.sub and ("  ->  " .. mt.sub) or ""),
			"Caption", mt.sub and MRP.Color.Text or MRP.Color.TextMuted)
	end
end

 
 
 

local function scrollIn(parent)
	local s = vgui.Create("MRPScrollPanel", parent)
	s:Dock(FILL)
	return s
end

local function openAdmin()
	if IsValid(A.frame) then A.frame:Remove() end
	A = {}
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Personnages des joueurs")
	f:SetSubtitle("Personnages, argent, garde-robe et modèle porté. Les actions repassent par les privilèges du serveur.")
	f:SetResponsiveSize(0.8, 0.8, 1000, 620, 1600, 980)
	A.frame = f

	local left = column(f.Body, 300)
	local search = vgui.Create("MRPSearch", left)
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, S(MRP.Space.SM))
	search:SetPlaceholder("SteamID64 d'un compte")
	search.OnSearch = function(_, t)
		t = string.Trim(t or "")
		if t:match("^%d+$") and #t >= 17 then askAccount(t) end
	end
	local review = vgui.Create("MRPButton", left)
	review:Dock(TOP)
	review:SetTall(S(36))
	review:DockMargin(0, 0, 0, S(MRP.Space.SM))
	review:SetVariant("secondary")
	review:SetIcon("warning")
	review:SetLabel("Noms à revoir")
	review.DoClick = function() if MRP_Char.OpenNameReview then MRP_Char.OpenNameReview() end end
	local title = label(left, "Connectés", "Title")
	title:DockMargin(0, 0, 0, S(MRP.Space.XS))
	A.players = scrollIn(left)

	local mid = column(f.Body, 340)
	A.chars = scrollIn(mid)
	label(A.chars, "Choisissez un joueur.", "Caption", MRP.Color.TextMuted)

	local right = column(f.Body)
	A.detail = scrollIn(right)
	label(A.detail, "Choisissez un personnage.", "Caption", MRP.Color.TextMuted)

	f:Open()
	net.Start("mrp_char.AdminPlayers") net.SendToServer()
end

 
 
 
 
 
function MRP_Char.OpenAdmin(sid64)
	openAdmin()
	sid64 = isstring(sid64) and string.Trim(sid64) or nil
	if sid64 and sid64:match("^%d+$") and #sid64 >= 17 then askAccount(sid64) end
end

 
concommand.Add("mrp_char_admin", function(_, _, args) MRP_Char.OpenAdmin(args and args[1]) end)

 
 
 

 
function MRP_Char.AskForceMotif(name, onMotif, default)
	MRP.Prompt("Forcer un nouveau nom",
		("%s devra choisir un nouveau nom avant de continuer à jouer (tout de suite s'il le joue, sinon à son retour). "
			.. "Motif montré au joueur :"):format(name or "Le personnage"),
		function(v) onMotif(string.Trim(tostring(v or ""))) end,
		{ default = default or "Ce nom n'est pas accepté sur le serveur.", confirmLabel = "Forcer" })
end

 
 
 
function MRP_Char.ForceRenameAimed()
	local function send(p, motif)
		if not IsValid(p) then return end
		net.Start("mrp_char.ForcePlayer") net.WriteEntity(p) Net.WriteString(motif, 160) net.SendToServer()
	end
	local function ask(p)
		MRP_Char.AskForceMotif(MRP.VraiNom and MRP.VraiNom(p) or p:Nick(), function(motif) send(p, motif) end)
	end

	local me = LocalPlayer()
	local tr = IsValid(me) and me:GetEyeTrace()
	local aimed = tr and IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity ~= me and tr.Entity or nil
	if aimed then return ask(aimed) end

	local choices = {}
	for _, p in player.Iterator() do
		if p ~= me then
			local steam = p.SteamName and p:SteamName() or ""
			local nom = MRP.VraiNom and MRP.VraiNom(p) or p:Nick()
			choices[#choices + 1] = { label = steam ~= "" and steam ~= nom and ("%s  (%s)"):format(nom, steam) or nom, data = p, icon = "user" }
		end
	end
	if #choices == 0 then return MRP.Notify("Aucun autre joueur connecté.", "warning") end
	table.sort(choices, function(a, b) return string.lower(a.label) < string.lower(b.label) end)
	MRP.Choose("Forcer un nouveau nom", choices, function(_, _, p) if IsValid(p) then ask(p) end end,
		{ subtitle = "Aucun joueur visé : choisissez-le dans la liste." })
end

 
 
 
 
local R = {}

local function fillReview(t)
	local scroll = R.list
	if not IsValid(scroll) then return end
	scroll:GetCanvas():Clear()
	local list = istable(t.list) and t.list or {}
	R.count:SetText(#list == 0 and "Aucun nom à revoir : tous les personnages suivent les règles."
		or ("%d personnage(s)%s."):format(tonumber(t.total) or #list, (tonumber(t.total) or 0) > #list and (", %d montrés"):format(#list) or ""))
	for _, e in ipairs(list) do
		local row = vgui.Create("MRPPanel", scroll)
		row:Dock(TOP)
		row:SetTall(S(84))
		row:SetVariant("surface")
		row:SetPadding(MRP.Space.SM)
		row:DockMargin(0, 0, 0, S(MRP.Space.XS))

		local btn = vgui.Create("MRPButton", row)
		btn:Dock(RIGHT)
		btn:SetVariant(e.forced and "secondary" or "primary")
		btn:SetLabel(e.forced and "Redemander" or "Forcer un nouveau nom")
		btn:SetIcon("edit")
		btn:SizeToLabel()
		btn.DoClick = function()
			MRP_Char.AskForceMotif(e.name, function(motif)
				net.Start("mrp_char.AdminAct") Net.WriteString("forcename", 16) net.WriteUInt(tonumber(e.id) or 0, 32)
					Net.WriteString(motif, 160) net.SendToServer()
			end, e.forced or (e.reason ~= "Nom correct" and "Ce nom n'est pas accepté sur le serveur." or nil))
		end

		local text = vgui.Create("Panel", row)
		text:Dock(FILL)
		local function line(s, role, color)
			local l = vgui.Create("MRPLabel", text)
			l:Dock(TOP)
			l:SetRole(role)
			if color then l:SetColor(color) end
			l:SetText(s)
			return l
		end
		line(("%s  (n° %s)"):format(e.name or "?", tostring(e.id)), "BodyStrong")
		line(e.reason or "", "Small", MRP.Color.Danger)
		line((e.forced and ("Nouveau nom demandé : %s. "):format(e.forced) or "")
			.. (e.online and ("Connecté%s."):format(e.nick and (" (" .. e.nick .. ")") or "") or ("Compte " .. tostring(e.sid) .. ", hors ligne.")),
			"Caption", MRP.Color.TextMuted)
	end
end

function MRP_Char.OpenNameReview()
	if IsValid(R.frame) then R.frame:Remove() end
	R = {}
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Noms à revoir")
	f:SetSubtitle("Personnages dont le nom enfreint les règles d'aujourd'hui. Le joueur choisira lui-même le nouveau nom.")
	f:SetResponsiveSize(0.6, 0.75, 760, 520, 1200, 900)
	R.frame = f
	R.count = label(f.Body, "Chargement…", "Small", MRP.Color.TextSoft)
	R.count:DockMargin(0, 0, 0, S(MRP.Space.SM))
	R.list = scrollIn(f.Body)
	f:Open()
	net.Start("mrp_char.NameReview") net.SendToServer()
end

concommand.Add("mrp_noms_a_revoir", function() MRP_Char.OpenNameReview() end)

net.Receive("mrp_char.NameReview", function()
	local t = Net.ReadTable(60000)
	if not istable(t) then return end
	 
	if not IsValid(R.frame) then
		if t.quiet then return end
		MRP_Char.OpenNameReview()
	end
	fillReview(t)
end)

net.Receive("mrp_char.AdminPlayers", function()
	local t = Net.ReadTable(60000)
	if istable(t) and IsValid(A.frame) then fillPlayers(t.list or {}) end
end)

net.Receive("mrp_char.AdminAccount", function()
	local t = Net.ReadTable(60000)
	if not istable(t) or not IsValid(A.frame) then return end
	fillAccount(t)
	 
	local still = false
	for _, c in pairs(t.chars or {}) do if tonumber(c.id) == A.charId then still = true end end
	if A.charId and not still then
		A.charId = nil
		clearScroll(A.detail)
		label(A.detail, "Choisissez un personnage.", "Caption", MRP.Color.TextMuted)
	end
end)

net.Receive("mrp_char.AdminChar", function()
	local t = Net.ReadTable(60000)
	if not istable(t) or not IsValid(A.frame) then return end
	 
	t.outfit = MRP_Char.TextKeys(t.outfit)
	local owned = {}
	for _, id in pairs(t.owned or {}) do owned[#owned + 1] = tonumber(id) end
	table.sort(owned)
	t.owned = owned
	fillChar(t)
	if A.sid then askAccount(A.sid) end            
end)

 
 
 

net.Receive("mrp_char.Vendors", function()
	local t = Net.ReadTable(60000)
	if not istable(t) then return end
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Boutiques de vêtements")
	f:SetSubtitle("Vendeurs : ce que chacun vend, dans quelle monnaie, à quel prix.")
	f:SetResponsiveSize(0.4, 0.6, 560, 420, 760, 760)
	local s = vgui.Create("MRPScrollPanel", f.Body)
	s:Dock(FILL)
	local list = t.list or {}
	if #list == 0 then
		placeholder(s, "bag", "Aucune boutique", "Posez un vendeur de vêtements dans l'éditeur de pose (" .. MRP.Keys.Of("mrp_pose") .. ")")
	end
	for _, v in ipairs(list) do
		local zone = v.kind == "zone"
		local meta = ("%s n° %d%s, prix × %s%s"):format(zone and "Zone" or "Vendeur", v.id, v.dist and (", à " .. v.dist .. " m") or "",
			v.mult or 1, v.ultra and ", réservée Ultra" or "")
		item(s, v.title .. (v.spawned and "" or "  (absent de la carte)"), meta, zone and "target" or "bag", function()
			net.Start("mrp_char.VendorPick") net.WriteUInt(v.id, 16) net.WriteBool(zone) net.SendToServer()
			f:Close()
		end)
	end
	f:Open()
end)

 
 
 






local function faceAllowed(id) return MRP.Settings.Get("mrp_character", "creator_face_" .. id) ~= false end

local FACE = {}

function FACE:Init()
	self:SetText("")
	self:SetCursor("hand")
	self.view = vgui.Create("DModelPanel", self)
	self.view:SetMouseInputEnabled(false)
	self.view:SetFOV(26)
	self.view:SetAmbientLight(Color(90, 92, 100))
	self.view:SetDirectionalLight(BOX_TOP, Color(255, 250, 240))
	self.view:SetDirectionalLight(BOX_FRONT, Color(170, 175, 190))
	self.view.LayoutEntity = function(v, ent)
		ent:SetAngles(Angle(0, v.m_yaw or 0, 0))
		local head = ent:LookupBone("ValveBiped.Bip01_Head1")
		local pos = head and ent:GetBonePosition(head) or Vector(0, 0, 64)
		v:SetLookAt(pos + Vector(0, 0, 1))
		v:SetCamPos(pos + Vector(34, 0, 2))
	end
end

function FACE:Setup(id)
	self.id = id
	local f = MRP_Char.Faces[id]
	self.view:SetModel(f.model)
	local ent = self.view.Entity
	if IsValid(ent) then
		MRP_Char.Apply(ent, id, (MRP_Char.CleanStarterOutfit(f.sex, {})))
		local seq = ent:LookupSequence("idle_all_01")
		if seq and seq >= 0 then ent:ResetSequence(seq) end
	end
	self.label = ("%s %s"):format(f.sex == "f" and "Femme" or "Homme", id:match("%d+$") or id)
	self.sub = f.dark and "Peau foncée" or "Peau claire"
end

function FACE:PerformLayout(w, h)
	self.view:SetPos(MRP.S(4), MRP.S(4))
	self.view:SetSize(w - MRP.S(8), h - MRP.S(56))
end

function FACE:Think()
	self.view.m_yaw = self:IsHovered() and math.sin(RealTime() * 1.5) * 25 or 0
end

function FACE:Paint(w, h)
	local on = faceAllowed(self.id)
	local r = MRP.S(MRP.Radius.LG)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover))
	if on then MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text) end
	local pad = MRP.S(MRP.Space.SM)
	draw.SimpleText(self.label, MRP.Font.BodyStrong, pad, h - MRP.S(46), on and MRP.Color.Text or MRP.Color.TextMuted)
	draw.SimpleText(on and "Proposé" or "Retiré", MRP.Font.Caption or MRP.Font.Small, pad, h - MRP.S(22),
		on and MRP.Color.Success or MRP.Color.TextMuted)
	draw.SimpleText(self.sub, MRP.Font.Caption or MRP.Font.Small, w - pad, h - MRP.S(22), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
end

function FACE:PaintOver(w, h)
	 
	if not faceAllowed(self.id) then MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Alpha(MRP.Color.Surface, 170)) end
end

function FACE:DoClick()
	if MRP.Play then MRP.Play("Click") end
	local on = faceAllowed(self.id)
	if on then
		 
		local sex, left = MRP_Char.Faces[self.id].sex, 0
		for fid, f in pairs(MRP_Char.Faces) do if f.sex == sex and fid ~= self.id and faceAllowed(fid) then left = left + 1 end end
		if left == 0 then
			MRP.Notify(("C'est le dernier visage %s proposé : les joueurs ne pourront plus créer de %s."):format(
				sex == "f" and "féminin" or "masculin", sex == "f" and "femme" or "homme"), "warning", 6)
		end
	end
	MRP.Settings.Push("mrp_character", "creator_face_" .. self.id, not on)
end

vgui.Register("MRPCharFaceCard", FACE, "DButton")

function MRP_Char.OpenFacePicker()
	if not MRP.HasAccess(LocalPlayer(), "mrp_character_manage") then
		return MRP.Notify("Réservé à l'équipe.", "warning")
	end
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Visages proposés à la création")
	f:SetSubtitle("Cliquez sur un visage pour le proposer ou le retirer. Les personnages existants gardent le leur.")
	f:SetResponsiveSize(0.7, 0.85, 900, 620, 1500, 1040)
	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)
	for _, sex in ipairs({ "m", "f" }) do
		local head = scroll:Add("Panel")
		head:SetTall(MRP.S(44))
		local title = vgui.Create("MRPLabel", head)
		title:Dock(LEFT)
		title:SetRole("H3")
		title:SetText(sex == "f" and "Femmes" or "Hommes")
		title:SizeToContents()
		local tog = vgui.Create("MRPToggle", head)
		tog:Dock(RIGHT)
		tog:SetWide(MRP.S(300))
		tog:SetLabel(sex == "f" and "Personnages féminins proposés" or "Personnages masculins proposés")
		local key = sex == "f" and "creator_female" or "creator_male"
		tog:SetChecked(MRP.Settings.Get("mrp_character", key) ~= false, true)
		tog.OnChange = function(_, v) MRP.Settings.Push("mrp_character", key, v and true or false) end
		local grid = scroll:Add("MRPGrid")
		grid:SetColumns(6)
		grid:SetGap(MRP.Space.SM)
		for _, id in ipairs(MRP_Char.FaceOrder) do
			if MRP_Char.Faces[id].sex == sex then
				local card = vgui.Create("MRPCharFaceCard", grid)
				card:SetTall(MRP.S(250))
				card:Setup(id)
			end
		end
	end
	f:Open()
end

concommand.Add("mrp_char_visages", function() MRP_Char.OpenFacePicker() end)

 
 
 






function MRP_Char.OpenJobOutfits()
	if not MRP.HasAccess(LocalPlayer(), "mrp_settings") then
		return MRP.Notify("Réservé à l'équipe.", "warning")
	end
	local S = MRP.S
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Métiers et tenues")
	f:SetSubtitle("Garder la tenue du personnage, ou prendre l'uniforme du métier. Par défaut, tous gardent la tenue.")
	f:SetResponsiveSize(0.5, 0.8, 720, 560, 1100, 1000)

	local jobs = {}
	for index, job in pairs(RPExtraTeams or {}) do
		if isstring(job.command) and job.command ~= "" then jobs[#jobs + 1] = { index = index, job = job } end
	end
	table.sort(jobs, function(a, b)
		local ca, cb = a.job.category or "", b.job.category or ""
		if ca ~= cb then return ca < cb end
		return (a.job.name or "") < (b.job.name or "")
	end)

	local function key(job) return "job_keep_" .. job.command end
	local function keeps(job)
		local v = MRP.Settings.Get("mrp_character", key(job))
		if v == nil then return not job.mrpUniform end
		return v == true
	end

	local toggles, faceInfo = {}, {}
	local bar = vgui.Create("Panel", f.Body)
	bar:Dock(TOP)
	bar:SetTall(S(40))
	bar:DockMargin(0, 0, 0, S(MRP.Space.SM))
	local function all(v)
		for _, e in ipairs(jobs) do
			if keeps(e.job) ~= v then MRP.Settings.Push("mrp_character", key(e.job), v) end
			if IsValid(toggles[e.job.command]) then toggles[e.job.command]:SetChecked(v, true) end
			if faceInfo[e.job.command] then faceInfo[e.job.command](v) end
		end
	end
	local b1 = vgui.Create("MRPButton", bar)
	b1:Dock(LEFT)
	b1:SetLabel("Tous gardent la tenue")
	b1:SetVariant("secondary")
	b1:SetIcon("user")
	b1:SizeToLabel()
	b1.DoClick = function() all(true) end
	local b2 = vgui.Create("MRPButton", bar)
	b2:Dock(LEFT)
	b2:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	b2:SetLabel("Tous en uniforme")
	b2:SetVariant("secondary")
	b2:SetIcon("layers")
	b2:SizeToLabel()
	b2.DoClick = function() all(false) end

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)
	local lastCat
	for _, e in ipairs(jobs) do
		local job = e.job
		local cat = job.category or "Autres"
		if cat ~= lastCat then
			lastCat = cat
			local h = scroll:Add("MRPLabel")
			h:Dock(TOP)
			h:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.XS))
			h:SetRole("H3")
			h:SetText(cat)
		end
		local row = scroll:Add("MRPPanel")
		row:Dock(TOP)
		row:SetTall(S(76))
		row:DockMargin(0, 0, 0, S(MRP.Space.XS))
		row:SetVariant("sunken")
		row:DockPadding(S(MRP.Space.MD), S(MRP.Space.XS), S(MRP.Space.MD), S(MRP.Space.XS))
		local color = job.color or MRP.Color.TextMuted
		local old = row.Paint
		row.Paint = function(self, w, h)
			old(self, w, h)
			MRP.Draw.RoundedBox(0, S(10), S(4), h - S(20), S(MRP.Radius.SM), color)
		end
		local model = istable(job.model) and job.model[1] or job.model
		if isstring(model) then
			local icon = vgui.Create("SpawnIcon", row)
			icon:Dock(LEFT)
			icon:SetWide(S(52))
			icon:DockMargin(S(8), 0, S(MRP.Space.SM), 0)
			icon:SetModel(model)
			icon:SetTooltip("Uniforme du métier : " .. model)
			icon:SetMouseInputEnabled(false)
		end
		local tog = vgui.Create("MRPToggle", row)
		tog:Dock(RIGHT)
		tog:SetWide(S(320))
		tog:SetLabel("Garde la tenue du personnage")
		tog:SetChecked(keeps(job), true)
		toggles[job.command] = tog
		 
		 
		local faces = vgui.Create("MRPLabel", row)
		faces:Dock(BOTTOM)
		faces:SetRole("Small")
		faces:SetColor(MRP.Color.TextMuted)
		 
		local imposeBtn, clearBtn
		local function showFaces(keep)
			faces:SetVisible(true)
			if IsValid(imposeBtn) then imposeBtn:SetVisible(keep) end
			if IsValid(clearBtn) then clearBtn:SetVisible(keep and MRP_Char.JobOutfitAll(e.index) ~= nil) end
			if keep then
				faces:SetText(MRP_Char.JobOutfitSummary(e.index))
				return
			end
			local c = MRP_Char.JobFace.ForTeam(e.index)
			local missing = MRP_Char.JobFace.Missing(e.index)
			local total = #(MRP_Char.FaceOrder or {})
			if not c or not next(c.faces) then
				faces:SetText("Aucun modèle aux visages des personnages : modèle du métier au hasard")
			elseif #missing == 0 then
				faces:SetText(("Visage du personnage : %d / %d"):format(total, total))
			else
				faces:SetText(("Visage du personnage : %d / %d, manquent %s"):format(total - #missing, total, table.concat(missing, ", ")))
			end
		end
		 
		 
		clearBtn = vgui.Create("MRPButton", row)
		clearBtn:Dock(RIGHT)
		clearBtn:DockMargin(S(MRP.Space.XS), S(MRP.Space.XS), 0, S(MRP.Space.XS))
		clearBtn:SetVariant("ghost")
		clearBtn:SetIcon("close")
		clearBtn:SetLabel("Retirer")
		clearBtn:SizeToLabel()
		clearBtn:SetTooltip("Retirer la tenue imposée (hommes ou femmes)")
		clearBtn.DoClick = function()
			local all = MRP_Char.JobOutfitAll(e.index) or {}
			local choices = {}
			if istable(all.m) then choices[#choices + 1] = { label = "Tenue des hommes", data = "m", icon = "user" } end
			if istable(all.f) then choices[#choices + 1] = { label = "Tenue des femmes", data = "f", icon = "user" } end
			if #choices == 0 then return end
			MRP.Choose("Retirer la tenue imposée", choices, function(sex)
				net.Start("mrp_char.JobTenue")
				net.WriteUInt(1, 1)
				MRP.Net.WriteString(job.command, 48)
				net.WriteBool(sex == "f")
				net.SendToServer()
			end, { subtitle = job.name or job.command })
		end
		imposeBtn = vgui.Create("MRPButton", row)
		imposeBtn:Dock(RIGHT)
		imposeBtn:DockMargin(S(MRP.Space.XS), S(MRP.Space.XS), 0, S(MRP.Space.XS))
		imposeBtn:SetVariant("secondary")
		imposeBtn:SetIcon("layers")
		imposeBtn:SetLabel("Imposer ma tenue")
		imposeBtn:SizeToLabel()
		imposeBtn:SetTooltip("Ce que porte votre personnage (vêtements et accessoires) devient la tenue du métier, pour son sexe.")
		imposeBtn.DoClick = function()
			net.Start("mrp_char.JobTenue")
			net.WriteUInt(0, 1)
			MRP.Net.WriteString(job.command, 48)
			net.SendToServer()
		end
		showFaces(keeps(job))
		faceInfo[job.command] = showFaces
		tog.OnChange = function(_, v)
			MRP.Settings.Push("mrp_character", key(job), v and true or false)
			showFaces(v)
		end
		local name = vgui.Create("MRPLabel", row)
		name:Dock(FILL)
		name:SetRole("BodyStrong")
		name:SetText(job.name or job.command)
	end
	 
	hook.Add("MRP.SettingChanged", f, function(_, addon, key)
		if addon ~= "mrp_character" or not isstring(key) then return end
		local command = key:match("^job_tenue_(.+)$")
		if command and faceInfo[command] then faceInfo[command](toggles[command] and toggles[command]:GetChecked()) end
	end)
	f:Open()
end

 
 
 
function MRP_Char.JobOutfitSummary(teamNr)
	local all = MRP_Char.JobOutfitAll(teamNr)
	if not all then return "Tenue du personnage. « Imposer ma tenue » : ce que vous portez devient celle du métier." end
	local A = MRP_Accessories
	local function list(d)
		if not istable(d) then return "leur tenue" end
		local names = {}
		for _, slot in ipairs(MRP_Char.Slots) do
			local it = MRP_Char.Item(tonumber(d[slot]))
			if it then names[#names + 1] = it.name end
		end
		for _, e in pairs(istable(d.acc) and d.acc or {}) do
			local item = istable(e) and A and A.Get and A.Get(e.id)
			if item then names[#names + 1] = item.name end
		end
		return #names > 0 and table.concat(names, ", ") or "leur tenue"
	end
	return ("Tenue imposée. Hommes : %s. Femmes : %s."):format(list(all.m), list(all.f))
end

concommand.Add("mrp_metiers_tenues", function() MRP_Char.OpenJobOutfits() end)

 
 
 






local PS = {}

local function para(parent, text, role, color)
	local l = label(parent, text, role, color)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	return l
end                                     

local function staffSend(op, view, fill)
	net.Start("mrp_char.PremiumStaff")
	net.WriteUInt(op, 3)
	Net.WriteString(view or "state", 16)
	if fill then fill() end
	net.SendToServer()
end

 
function MRP_Char.PremiumStaffAsk(view)
	staffSend(0, view == "sale" and "sale" or "state")
end

local function gold(v) return MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(v or 0) or ("%.2f G"):format((v or 0) / 1e6) end

local function pill(parent, text, fg, bg)
	local p = vgui.Create("Panel", parent)
	p:Dock(RIGHT)
	p:DockMargin(S(MRP.Space.XS), S(9), 0, S(9))
	surface.SetFont(MRP.Font.Micro)
	local tw = surface.GetTextSize(MRP.Upper(text))
	p:SetWide(tw + S(MRP.Space.SM) * 2)
	p.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.Pill), bg)
		MRP.Draw.Text(MRP.Upper(text), MRP.Font.Micro, w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	return p
end

local function fillState(body, t)
	local scroll = scrollIn(body)
	section(scroll, "La collection")
	para(scroll, t.open and "Ouverte : les pièces en vente s'achètent (boutique Gold, lots, boutiques de la ville)."
		or "Fermée : rien ne se vend, chacun garde et porte ce qu'il a. (Réglage « Collection en vente ».)",
		"Body", t.open and MRP.Color.Success or MRP.Color.Warning)
	local tiers = istable(t.tiers) and t.tiers or {}
	label(scroll, ("Barème : %s, %s, %s"):format(gold(tiers[1]), gold(tiers[2]), gold(tiers[3])), "Small")
	local offs = istable(t.offs) and t.offs or {}
	label(scroll, ("Remises : ensemble -%d %%, pack marque -%d %%, lancement -%d %%"):format(tonumber(offs[1]) or 0,
		tonumber(offs[2]) or 0, tonumber(offs[3]) or 0), "Small")
	local n, prov, off, owners = 0, 0, 0, 0
	for _, d in ipairs(istable(t.designs) and t.designs or {}) do
		n = n + 1
		if d.pv then prov = prov + 1 end
		if d.off or d.shop then off = off + 1 end
		owners = owners + (tonumber(d.own) or 0)
	end
	para(scroll, ("%d pièces, dont %d provisoires (pas encore leur vrai modèle) et %d retirées de la vente ; %d possessions en tout.")
		:format(n, prov, off, owners), "Small", MRP.Color.TextSoft)
	if t.test then label(scroll, "Mode d'essai actif pour vous : vous voyez et pouvez acheter les pièces provisoires.", "Small", MRP.Color.Info) end

	section(scroll, "Pack de lancement")
	local l = t.launch
	if not istable(l) then
		placeholder(scroll, "calendar", "Aucune date réglée", "Tenue, début et durée se règlent dans « Pack de lancement »")
	else
		label(scroll, ("%s, -%d %%"):format(tostring(l.n), tonumber(l.off) or 0), "BodyStrong")
		label(scroll, ("Du %s au %s (heure de Paris)."):format(tostring(l.a), tostring(l.z)), "Small")
		para(scroll, l.on and "En cours : il se voit dans le rayon Premium, l'onglet Promotion et les boutiques de vêtements."
			or l.past and "Terminé." or "À venir.", "Small", l.on and MRP.Color.Success or MRP.Color.TextMuted)
	end

	local foot = vgui.Create("Panel", body)
	foot:Dock(BOTTOM)
	foot:SetTall(S(44))
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)
	local sale = vgui.Create("MRPButton", foot)
	sale:Dock(RIGHT)
	sale:SetLabel("Pièces en vente")
	sale:SetIcon("sparkle")
	sale:SetVariant("secondary")
	sale:SizeToLabel()
	sale.DoClick = function() MRP_Char.PremiumStaffAsk("sale") end
	if istable(l) and not l.past then
		local stop = vgui.Create("MRPButton", foot)
		stop:Dock(RIGHT)
		stop:DockMargin(0, 0, S(MRP.Space.SM), 0)
		stop:SetLabel("Arrêter le lancement maintenant")
		stop:SetIcon("close")
		stop:SetVariant("danger")
		stop:SizeToLabel()
		stop.DoClick = function()
			MRP.Confirm("Arrêter le pack de lancement", "La date de début est vidée : le pack disparaît tout de suite de la boutique "
				.. "Gold et des boutiques de la ville. Ce qui a été acheté reste acheté.",
				function() staffSend(2, "state") end, { confirmLabel = "Arrêter", variant = "danger" })
		end
	end
end

local function fillSale(body, t)
	local help = label(body, "Retirer une pièce : elle sort de la boutique Gold, des lots, des boutiques de la ville et de la vitrine "
		.. "des dressings. Ceux qui l'ont la gardent, la portent et la teignent.", "Small", MRP.Color.TextMuted)
	help:SetWrap(true) help:SetAutoHeight(true)
	help:DockMargin(0, 0, 0, S(MRP.Space.SM))
	local scroll = scrollIn(body)
	local brand
	for _, d in ipairs(istable(t.designs) and t.designs or {}) do
		if d.b ~= brand then
			brand = d.b
			section(scroll, tostring(brand))
		end
		local row = vgui.Create("MRPPanel", scroll)
		row:Dock(TOP)
		row:SetTall(S(46))
		row:DockMargin(0, 0, 0, S(MRP.Space.XXS))
		row:DockPadding(S(MRP.Space.MD), 0, S(MRP.Space.XS), 0)
		local off = d.off == true
		local b = vgui.Create("MRPButton", row)
		b:Dock(RIGHT)
		b:DockMargin(S(MRP.Space.SM), S(7), 0, S(7))
		b:SetButtonSize("sm")
		b:SetLabel(off and "Remettre en vente" or "Retirer de la vente")
		b:SetIcon(off and "check" or "minus")
		b:SetVariant(off and "secondary" or "danger")
		b:SizeToLabel()
		b.DoClick = function()
			staffSend(1, "sale", function() Net.WriteString(d.id, 64) net.WriteBool(not off) end)
		end
		if (tonumber(d.own) or 0) > 0 then pill(row, ("%d compte%s"):format(d.own, d.own > 1 and "s" or ""), MRP.Color.Text, MRP.Color.ControlBgHover) end
		if off then pill(row, "Retirée", MRP.Color.Danger, MRP.Color.DangerSoft) end
		if d.shop then pill(row, "Retirée (boutique admin)", MRP.Color.Danger, MRP.Color.DangerSoft) end
		if d.pv then pill(row, "Provisoire", MRP.Color.Warning, MRP.Color.WarningSoft) end
		if d.u then pill(row, "Ultra", MRP.Color.Ink, MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent) end
		local name = vgui.Create("MRPLabel", row)
		name:Dock(FILL)
		name:SetRole("Body")
		name:SetText(("%s - %s - %s"):format(tostring(d.n), d.s == "bas" and "bas" or "haut", gold(d.p)))
		name:SetContentAlignment(4)
	end
end

net.Receive("mrp_char.PremiumStaffState", function()
	local view = Net.ReadString(16)
	local t = Net.ReadTable(30000)
	if not istable(t) then return end
	if not IsValid(PS.frame) then
		local f = vgui.Create("MRPFrame")
		f:SetSize(S(760), math.min(S(780), math.floor(ScrH() * 0.86)))
		f:Center()
		PS.frame = f
		f:Open()
	end
	local f = PS.frame
	f:SetTitle(view == "sale" and "Pièces en vente" or "Collection premium")
	f:SetSubtitle(view == "sale" and "Marque par marque. Les prix suivent le barème (réglages de la section Collection premium)."
		or "L'état de la collection et du pack de lancement.")
	f.Body:Clear()
	if view == "sale" then fillSale(f.Body, t) else fillState(f.Body, t) end
end)

 
 
 





function MRP_Char.OpenTextureDiag()
	local choices = {}
	for _, p in player.Iterator() do
		if not p:IsBot() then choices[#choices + 1] = { label = MRP.VraiNom(p), data = p } end
	end
	if #choices == 0 then MRP.Notify("Aucun joueur connecté.", "info", 3) return end
	table.sort(choices, function(a, b) return string.lower(a.label) < string.lower(b.label) end)
	MRP.Choose("Diagnostic des textures", choices, function(p)
		if not IsValid(p) then return end
		net.Start("mrp_char.DiagAsk")
		net.WriteEntity(p)
		net.SendToServer()
	end, { subtitle = "Le joueur qui voit les tenues grises. Son jeu renvoie ce qu'il affiche, sans rien lui montrer." })
end

local diagParts = {}

local function diagImage(parent, blob, name, ratio)
	file.CreateDir("mrp_diag")
	local path = ("mrp_diag/%s_%d.jpg"):format(name, os.time())
	file.Write(path, blob)
	local img = parent:Add("MRPImage")
	img:Dock(TOP)
	img:DockMargin(0, 0, 0, S(MRP.Space.SM))
	img:SetFit("contain")
	img:SetRatio(ratio)
	img:SetMaterial(Material("../data/" .. path))
	return img
end

local function diagWindow(nick, parts)
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Diagnostic des textures")
	f:SetSubtitle(nick .. " : son écran, une teinture recomposée chez lui, puis le rapport.")
	f:SetResponsiveSize(0.6, 0.86, 720, 560, 1200, 1000)
	f:Open()

	local copy = f.Body:Add("MRPButton")
	copy:Dock(BOTTOM)
	copy:DockMargin(0, S(MRP.Space.SM), 0, 0)
	copy:SetTall(S(40))
	copy:SetVariant("secondary")
	copy:SetIcon("layers")
	copy:SetLabel("Copier le rapport")
	copy.DoClick = function()
		SetClipboardText(parts[0] or "")
		MRP.Notify("Rapport copié.", "success", 2)
	end

	local scroll = f.Body:Add("MRPScrollPanel")
	scroll:Dock(FILL)
	if parts[1] then diagImage(scroll, parts[1], "ecran", ScrW() / ScrH()) end
	if parts[2] then diagImage(scroll, parts[2], "teinture", 1) end
	local txt = scroll:Add("MRPLabel")
	txt:Dock(TOP)
	txt:SetRole("MonoSmall")
	txt:SetWrap(true)
	txt:SetAutoHeight(true)
	txt:SetText(parts[0] or "(rapport absent)")
end

net.Receive("mrp_char.DiagShow", function()
	local nick = Net.ReadString(64)
	local kind, i, total, n = net.ReadUInt(2), net.ReadUInt(6), net.ReadUInt(6), net.ReadUInt(16)
	local p = diagParts[kind]
	if not p or p.total ~= total then p = { total = total, n = 0 } diagParts[kind] = p end
	if not p[i] then p.n = p.n + 1 end
	p[i] = net.ReadData(n)
	if kind ~= 0 or p.n < p.total then return end
	 
	local done = {}
	for k, q in pairs(diagParts) do
		if q.n == q.total then done[k] = table.concat(q, "", 1, q.total) end
	end
	diagParts = {}
	diagWindow(nick, done)
end)


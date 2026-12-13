-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_warns.lua

















local A = MRP_Admin
local W = A.Warn

 
if not W then return end
local Net = MRP.Net

local function S(n) return MRP.S(n) end

 
 
 
local function rpName(p)
	if not IsValid(p) then return "?" end

	local rp = hook.Run("MRP.VraiNom", p) or (p.getDarkRPVar and p:getDarkRPVar("rpname"))

	if isstring(rp) and rp ~= "" then return rp end

	return p.SteamName and p:SteamName() or p:Nick()
end

local function when(t) return os.date("%d/%m à %H:%M", t) end
local function day(t) return os.date("%d/%m/%Y", t) end

 
function W.ActiveText(n)
	n = tonumber(n) or 0

	if n == 0 then return "Aucun avertissement actif" end

	return W.Plural(n) .. (n > 1 and " actifs" or " actif")
end

local function daysText(days)
	days = days or W.Days()

	if days == 0 then return "Ils comptent sans limite de durée" end

	return ("Chacun compte %d jours, puis expire"):format(days)
end

local function add(parent, class)
	if parent.GetCanvas then return parent:Add(class) end

	local p = vgui.Create(class, parent)
	p:Dock(TOP)

	return p
end

local function label(parent, text, role, color)
	local l = add(parent, "MRPLabel")
	l:Dock(TOP)
	l:SetRole(role or "Body")
	if color then l:SetColor(color) end
	l:SetWrap(true)
	l:SetText(text)

	return l
end

local function placeholder(parent, icon, title, text)
	local slot = add(parent, "MRPPlaceholder")
	slot:Dock(TOP)
	slot:SetIcon(icon)
	slot:SetTitle(title)
	slot:SetText(text)

	return slot
end

local function button(row, text, icon, variant, onClick)
	local b = row:Add("MRPButton")
	b:SetLabel(text)
	if icon then b:SetIcon(icon) end
	if variant then b:SetVariant(variant) end
	b:SizeToLabel()
	b.DoClick = onClick

	return b
end

 
 
 
 
local function equalRow(parent)
	local row = add(parent, "Panel")
	row:Dock(TOP)
	row:DockMargin(0, S(MRP.Space.XS), 0, 0)
	row:SetTall(S(44))
	row.Paint = function() end
	row.PerformLayout = function(self, w, h)
		local kids = {}

		for _, c in ipairs(self:GetChildren()) do
			if c:IsVisible() then kids[#kids + 1] = c end
		end

		if #kids == 0 then return end

		local gap = S(MRP.Space.XS)
		local cw = math.floor((w - gap * (#kids - 1)) / #kids)
		local tall = 0

		for _, c in ipairs(kids) do tall = math.max(tall, c:GetTall()) end
		if tall > 0 and tall ~= h then self:SetTall(tall) h = tall end

		for i, c in ipairs(kids) do
			c:SetWide(cw)
			c:SetPos((i - 1) * (cw + gap), math.floor((h - c:GetTall()) / 2))
		end
	end

	return row
end

local function equalButton(row, text, icon, variant, onClick)
	local b = vgui.Create("MRPButton", row)
	b:SetLabel(text)
	if icon then b:SetIcon(icon) end
	if variant then b:SetVariant(variant) end
	b.DoClick = onClick
	row:InvalidateLayout()

	return b
end

 
 
 
function W.ParseId(v)
	v = string.Trim(tostring(v or ""))

	local s64 = string.match(v, "(7656119%d%d%d%d%d%d%d%d%d%d)")

	if s64 then return s64 end

	local up = string.upper(v)

	if string.match(up, "^STEAM_[0-5]:[01]:%d+$") then
		local s = util.SteamIDTo64(up)

		if s and s ~= "0" then return s end
	end

	local acc = tonumber(string.match(up, "^%[?U:1:(%d+)%]?$") or "")

	if acc then
		local s = util.SteamIDTo64(("STEAM_0:%d:%d"):format(acc % 2, math.floor(acc / 2)))

		if s and s ~= "0" then return s end
	end
end

 
local function detailText(r, forPlayer)
	local parts = { ("Par %s le %s"):format(r.staff ~= "" and r.staff or "le staff", when(r.t)) }

	if r.removedAt then
		parts[#parts + 1] = ("retiré par %s le %s"):format(r.removedBy or "le staff", day(r.removedAt))
	elseif r.oral then
		parts[#parts + 1] = "oral, le joueur ne le voit pas"
	elseif r.clearedAt then
		parts[#parts + 1] = "compteur remis à zéro le " .. day(r.clearedAt)
	elseif r.active then
		local exp = W.ExpireAt(r.t)

		if exp then parts[#parts + 1] = "compte jusqu'au " .. day(exp) end
	else
		parts[#parts + 1] = "expiré"
	end

	if r.pending then
		parts[#parts + 1] = "à décider : " .. string.gsub(r.sanction or "", "^proposé : ", "")
	elseif r.sanction then
		parts[#parts + 1] = (forPlayer and "il t'a valu : " or "règle : ") .. r.sanction
	end

	if r.message and not forPlayer then parts[#parts + 1] = "message : " .. r.message end

	return table.concat(parts, ", ")
end

local function stateOf(r)
	if r.removedAt then return "Retiré", "neutral" end
	if r.pending then return "À décider", "danger" end
	if r.oral then return "Oral", "info" end
	if r.clearedAt then return "Remis à zéro", "neutral" end
	if r.active then return "Actif", "warning" end

	return "Expiré", "neutral"
end

 
W.DetailText = detailText
W.StateOf = stateOf

 
 
 

function W.Query(kind, id)
	net.Start("mrp_admin.warn.query")
		net.WriteUInt(kind, 2)
		 
		 
		 
		if kind == 2 or kind == 3 then Net.WriteString(id or "", 32) end
	net.SendToServer()
end

function W.Send(sid, reason, oral)
	net.Start("mrp_admin.warn.add")
		Net.WriteString(sid, 32)
		Net.WriteString(reason, W.REASON_MAX * 4)
		net.WriteBool(oral and true or false)
	net.SendToServer()
end

function W.Decide(id, apply)
	net.Start("mrp_admin.warn.decide")
		net.WriteUInt(id, 32)
		net.WriteBool(apply and true or false)
	net.SendToServer()
end

function W.Remove(id)
	net.Start("mrp_admin.warn.remove")
		net.WriteUInt(id, 32)
	net.SendToServer()
end

 
local waiting

local function oralLines(rows, reason)
	local same, other = {}, {}

	for _, o in ipairs(rows or {}) do
		local line = ("%s, le %s par %s"):format(o.reason, os.date("%d/%m", o.t), o.staff ~= "" and o.staff or "le staff")

		if MRP.Fold(o.reason) == MRP.Fold(reason) then same[#same + 1] = line else other[#other + 1] = line end
	end

	return same, other
end

local function ask(w, rows)
	if waiting ~= w then return end

	waiting = nil

	local same, other = oralLines(rows, w.reason)
	local text = w.reason

	if #same > 0 then
		text = text .. "\n\nDéjà averti à l'oral pour ce motif : " .. table.concat(same, " ; ") .. "."
	end

	if #other > 0 then
		text = text .. "\n\nAutres oraux : " .. table.concat(other, " ; ") .. "."
	end

	if w.oral then
		text = text .. "\n\nNote interne au staff : le joueur ne verra rien et elle ne compte pas."
	end

	MRP.Confirm((w.oral and "Noter à l'oral pour " or "Avertir ") .. w.name .. " ?", text, function()
		W.Send(w.sid, w.reason, w.oral)
	end, { confirmLabel = w.oral and "Noter" or "Avertir" })
end

 
function W.Confirm(sid, name, reason, oral)
	local w = { sid = sid, name = name, reason = reason, oral = oral }

	waiting = w
	W.Query(3, sid)

	timer.Simple(1.5, function() ask(w, nil) end)
end

 
function W.AskFree(sid, name, oral)
	MRP.Prompt((oral and "Noter à l'oral pour " or "Avertir ") .. name, "Motif", function(text)
		text = MRP.CleanLine(text or "", W.REASON_MAX)

		if text ~= "" then W.Confirm(sid, name, text, oral) end
	end, { placeholder = "Ce que le joueur a fait", confirmLabel = "Valider" })
end

 
function W.Ask(sid, name, oral)
	local choices = {}

	for _, r in ipairs(W.Reasons()) do
		choices[#choices + 1] = { label = r.label, data = r.label, icon = oral and "message" or "warning" }
	end

	choices[#choices + 1] = { label = "Autre motif…", data = false, icon = "edit" }

	MRP.Choose((oral and "Noter à l'oral pour " or "Avertir ") .. name, choices, function(_, _, reason)
		if reason then return W.Confirm(sid, name, reason, oral) end

		W.AskFree(sid, name, oral)
	end, { subtitle = oral and "Motif de l'oral, invisible pour le joueur" or "Motif" })
end

 
 
 

function A.CanWarn()
	return MRP.HasAccess(LocalPlayer(), W.PRIV) == true
end

 
function A.WarnTarget(target)
	if not IsValid(target) then return end

	W.Ask(target:SteamID64() or "", rpName(target))
end

 
function A.WarnPills(target)
	local pills = {}

	for _, r in ipairs(W.Reasons()) do
		pills[#pills + 1] = {
			label = r.label, icon = "warning",
			run = function()
				if IsValid(target) then W.Confirm(target:SteamID64() or "", rpName(target), r.label) end
			end,
		}
	end

	pills[#pills + 1] = {
		label = "Autre motif", icon = "edit",
		run = function()
			if IsValid(target) then W.AskFree(target:SteamID64() or "", rpName(target)) end
		end,
	}

	pills[#pills + 1] = {
		label = "À l'oral", icon = "message",
		run = function()
			if IsValid(target) then W.Ask(target:SteamID64() or "", rpName(target), true) end
		end,
	}

	pills[#pills + 1] = {
		label = "Historique", icon = "clock",
		run = function() A.OpenWarns(target) end,
	}

	return pills
end

 
 
 

 
 
 
local function playerWindow(d, notice)
	if IsValid(A.WarnNoticeFrame) then A.WarnNoticeFrame:Remove() end

	local rows = istable(d.rows) and d.rows or {}
	local active = tonumber(d.active) or 0

	local f = vgui.Create("MRPFrame")

	if notice then
		f:SetTitle(#rows > 1 and (#rows .. " avertissements") or "Avertissement")
		f:SetSubtitle("Le staff t'a averti")
		f:SetClosable(false)
	else
		f:SetTitle("Tes avertissements")
		f:SetSubtitle("Ce que le staff t'a donné")
	end

	f:SetDraggable(false)
	f:SetResponsiveSize(0.3, 0.6, 480, 420, 600, 720)

	A.WarnNoticeFrame = f

	 
	local foot = vgui.Create("Panel", f.Body)
	foot:Dock(BOTTOM)
	foot:SetTall(S(44))
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)
	foot.Paint = function() end

	local ok = vgui.Create("MRPButton", foot)
	ok:Dock(RIGHT)
	ok:SetVariant("primary")
	ok:SetLabel(notice and "J'ai compris" or "Fermer")
	ok:SizeToLabel(MRP.Space.MD)
	ok.DoClick = function()
		if notice then
			local ids = {}

			for i, r in ipairs(rows) do
				if i > 15 then break end
				if r.id then ids[#ids + 1] = r.id end
			end

			net.Start("mrp_admin.warn.seen")
				net.WriteUInt(#ids, 4)
				for _, id in ipairs(ids) do net.WriteUInt(id, 32) end
			net.SendToServer()
		end

		f:Close()
	end

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.SM)

	 
	local sum = body:Add("MRPCard")
	sum:SetHeading("warning", W.ActiveText(active), d.next or daysText(d.days), nil, nil)
	sum:SetVariant("elevated")

	if d.next then label(sum:Body(), daysText(d.days) .. ".", "Small", MRP.Color.TextMuted) end

	if #rows == 0 then
		placeholder(body, "check", "Rien à ton nom", "Aucun avertissement")
	end

	for _, r in ipairs(rows) do
		local tag, tone = stateOf(r)
		local c = body:Add("MRPCard")

		 
		 
		c:SetHeading(r.active and "warning" or "clock", r.reason,
			("Par %s le %s"):format(r.staff ~= "" and r.staff or "le staff", when(r.t)), tag, tone)

		if r.hint and r.hint ~= "" then label(c:Body(), r.hint, "Body", MRP.Color.TextSoft) end
		if r.message then label(c:Body(), r.message, "BodyStrong") end

		local more = {}
		local exp = r.active and W.ExpireAt(r.t)

		if exp then more[#more + 1] = "Compte jusqu'au " .. day(exp) .. "." end
		if not r.active and not r.removedAt then more[#more + 1] = "Expiré, il ne compte plus." end
		if r.sanction then more[#more + 1] = "Il t'a valu : " .. r.sanction .. "." end

		if #more > 0 then label(c:Body(), table.concat(more, " "), "Small", MRP.Color.TextMuted) end
	end

	f:Open()
end

 
local function busy()
	if MRP_Intro and MRP_Intro.Playing and MRP_Intro.Playing() then return true end

	local screen = MRP_Char and MRP_Char.Screen

	if screen and screen.IsOpen and screen.IsOpen() then return true end

	local lp = LocalPlayer()

	return not IsValid(lp) or not lp:Alive()
end

 
 
 
 
 
local function whenFree(fn)
	local calm, tries = 0, 0

	timer.Create("mrp_admin.warn.wait", 1, 0, function()
		tries = tries + 1
		calm = busy() and 0 or calm + 1

		if calm >= 2 or tries >= 600 then
			timer.Remove("mrp_admin.warn.wait")
			fn()
		end
	end)
end

net.Receive("mrp_admin.warn.notice", function()
	local d = Net.ReadTable(65000)

	if istable(d) then whenFree(function() playerWindow(d, true) end) end
end)

net.Receive("mrp_admin.warn.mine", function()
	local d = Net.ReadTable(65000)

	if istable(d) then playerWindow(d, false) end
end)

net.Receive("mrp_admin.warn.announce", function()
	local name = Net.ReadString(64)
	local reason = Net.ReadString(255)

	 
	chat.AddText(MRP.Brand.Coral, "[Avertissement] ", MRP.Color.OverlayText,
		("%s a reçu un avertissement : %s."):format(name, reason))
end)

 
net.Receive("mrp_admin.warn.staff", function()
	local msg = Net.ReadString(255)
	local decide = net.ReadBool()

	chat.AddText(MRP.Brand.Coral, "[Avertissements] ", MRP.Color.OverlayText, msg)
	MRP.Notify(msg, decide and "warning" or "info", decide and 8 or 5)

	if decide and IsValid(A.WarnFrame) and A.WarnFrame.selected == "home" then W.Query(1) end
end)

 
 
 

local function proposed(r)
	return (string.gsub(r.sanction or "", "^proposé : ", ""))
end

 
 
 
 
 
function W.OpenDetail(r, opts)
	opts = opts or {}

	if IsValid(A.WarnDetail) then A.WarnDetail:Remove() end

	local tag, tone = stateOf(r)
	local f = vgui.Create("MRPFrame")
	f:SetTitle(r.oral and "Avertissement oral" or "Avertissement")
	f:SetSubtitle(opts.who or (r.name ~= "" and r.name) or (r.sid and util.SteamIDFrom64(r.sid)) or "")
	f:SetResponsiveSize(0.28, 0.5, 460, 380, 620, 640)

	A.WarnDetail = f

	 
	local foot = vgui.Create("Panel", f.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)
	foot:SetTall(S(44))
	foot.Paint = function() end

	local row = equalRow(foot)
	row:Dock(FILL)
	row:DockMargin(0, 0, 0, 0)

	local canRemove = MRP.HasAccess(LocalPlayer(), W.PRIV_REMOVE) == true

	if opts.onPlayer then
		equalButton(row, "Voir le joueur", "user", "secondary", function()
			f:Close()
			opts.onPlayer()
		end)
	end

	equalButton(row, "Copier le motif", "layers", "ghost", function()
		SetClipboardText(r.reason or "")
		MRP.Notify("Motif copié.", "info")
	end)

	if canRemove and not r.removedAt and r.id then
		equalButton(row, r.oral and "Retirer l'oral" or "Retirer", "trash", "danger", function()
			MRP.Confirm(r.oral and "Retirer cet oral ?" or "Retirer cet avertissement ?", (r.reason or "") .. ", " .. when(r.t), function()
				W.Remove(r.id)
				if IsValid(f) then f:Close() end
			end, { confirmLabel = "Retirer", variant = "danger" })
		end)
	end

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.SM)

	local c = body:Add("MRPCard")
	c:SetHeading(r.oral and "message" or (r.active and "warning" or "clock"), "Motif", nil, tag, tone)
	c:SetVariant("elevated")
	label(c:Body(), r.reason or "", "BodyStrong")

	local info = body:Add("MRPCard")
	info:SetHeading("clock", "Détail", nil, nil, nil)

	local ib = info:Body()
	local function line(k, v)
		if not v or v == "" then return end
		label(ib, k, "Small", MRP.Color.TextMuted)
		label(ib, v, "Body")
	end

	line("Donné par", r.staff ~= "" and r.staff or "le staff")
	line("Le", os.date("%d/%m/%Y à %H:%M", r.t))
	if r.sid then line("SteamID", util.SteamIDFrom64(r.sid)) end

	if r.removedAt then
		line("Retiré", ("par %s le %s"):format(r.removedBy or "le staff", day(r.removedAt)))
	elseif r.oral then
		line("Oral", "Note interne au staff : le joueur ne le voit pas, et il ne compte pour aucune règle.")
	elseif r.clearedAt then
		line("Compteur", "Remis à zéro le " .. day(r.clearedAt))
	elseif r.active then
		local exp = W.ExpireAt(r.t)
		line("Compte jusqu'au", exp and day(exp) or "sans limite de durée")
	else
		line("État", "Expiré, il ne compte plus")
	end

	if r.pending then
		line("À décider", proposed(r))
	elseif r.sanction then
		line("Règle appliquée", r.sanction)
	end

	if r.message then line("Message au joueur", r.message) end

	f:Open()
end

local function renderHome(f, page, d)
	local rows = istable(d.rows) and d.rows or {}
	local todo = istable(d.pending) and d.pending or {}

	 
	if #todo > 0 then
		local canDecide = MRP.HasAccess(LocalPlayer(), W.PRIV_DECIDE) == true
		local t = page:Add("MRPCard")
		t:SetHeading("warning", "À décider", canDecide and "Sanctions proposées par les règles"
			or "Un membre du staff qui a le droit doit trancher", tostring(#todo), "danger")
		t:SetVariant("elevated")

		for _, r in ipairs(todo) do
			local who = r.name ~= "" and r.name or util.SteamIDFrom64(r.sid)

			label(t:Body(), ("%s : %s"):format(who, proposed(r)), "BodyStrong")
			label(t:Body(), ("Dernier avertissement : %s, %s"):format(r.reason, when(r.t)), "Small", MRP.Color.TextMuted)

			local row = add(t:Body(), "MRPRow")
			row:Dock(TOP)
			row:SetGap(MRP.Space.XS)
			row:SetAlign("right")

			button(row, "Voir le joueur", nil, "ghost", function()
				f.selected = r.sid
				f:FillList()
				W.Query(2, r.sid)
			end)

			if canDecide then
				button(row, "Refuser", nil, "secondary", function()
					MRP.Confirm("Refuser la sanction ?", who .. " n'aura rien de plus. L'avertissement reste.", function()
						W.Decide(r.id, false)
					end, { confirmLabel = "Refuser" })
				end)

				button(row, "Appliquer", "check", "primary", function()
					MRP.Confirm("Appliquer la sanction ?", ("%s : %s"):format(who, proposed(r)), function()
						W.Decide(r.id, true)
					end, { confirmLabel = "Appliquer", variant = "danger" })
				end)
			end
		end
	end

	local c = page:Add("MRPCard")
	c:SetHeading("clock", "Derniers avertissements", "Tous les joueurs, du plus récent au plus ancien",
		#rows > 0 and tostring(#rows) or nil, "brand")

	local body = c:Body()

	if #rows == 0 then
		placeholder(body, "check", "Aucun avertissement", "Ceux que le staff donnera s'afficheront ici")
	end

	for _, r in ipairs(rows) do
		local who = r.name ~= "" and r.name or util.SteamIDFrom64(r.sid)

		local item = add(body, "MRPListItem")
		item:Dock(TOP)
		item:SetLabel(who .. " : " .. r.reason .. (r.oral and " (oral)" or ""))
		item:SetIcon(r.oral and "message" or (r.active and "warning" or "clock"))
		item:SetMuted(not r.active)
		item:SetMeta(os.date("%d/%m", r.t))
		item:SetTooltip(detailText(r))
		item.DoClick = function()
			W.OpenDetail(r, {
				who = who,
				onPlayer = function()
					if not IsValid(f) then return end
					f.selected = r.sid
					f:FillList()
					W.Query(2, r.sid)
				end,
			})
		end
	end
end

local function renderPlayer(f, page, d)
	local rows = istable(d.rows) and d.rows or {}
	local title = d.rp or d.name or d.steamid or "?"
	local canRemove = MRP.HasAccess(LocalPlayer(), W.PRIV_REMOVE) == true

	 
	local head = page:Add("MRPCard")
	head:SetHeading("user", title, d.steamid, d.online and "En ligne" or "Hors ligne", d.online and "success" or "neutral")
	head:SetVariant("elevated")

	local hb = head:Body()

	if d.rp and d.name and d.name ~= d.rp then
		label(hb, "Nom Steam : " .. d.name, "Small", MRP.Color.TextMuted)
	end

	label(hb, W.ActiveText(d.active) .. "." .. (d.next and (" " .. d.next) or ""), "BodyStrong")

	if not d.online then
		label(hb, "Hors ligne : l'avertissement l'attendra à sa prochaine connexion.", "Small", MRP.Color.TextMuted)
	end

	local row = equalRow(hb)
	equalButton(row, "Noter à l'oral", "message", "secondary", function() W.Ask(d.sid, title, true) end)
	equalButton(row, "Avertir", "warning", "primary", function() W.Ask(d.sid, title) end)

	local row2 = equalRow(hb)
	equalButton(row2, "Copier le SteamID", "layers", "ghost", function()
		SetClipboardText(d.steamid or "")
		MRP.Notify("SteamID copié.", "info")
	end)

	 
	local hist = page:Add("MRPCard")
	hist:SetHeading("clock", "Historique", daysText(), #rows > 0 and tostring(#rows) or nil, "neutral")

	local body = hist:Body()

	if #rows == 0 then
		placeholder(body, "check", "Rien à son nom", "Aucun avertissement pour ce joueur")
	end

	for _, r in ipairs(rows) do
		local tag = stateOf(r)

		local item = add(body, "MRPListItem")
		item:Dock(TOP)
		item:SetLabel(r.reason)
		item:SetIcon(r.removedAt and "trash" or (r.oral and "message" or (r.active and "warning" or "clock")))
		item:SetMuted(not r.active and not r.oral and not r.pending)
		item:SetMeta(tag)
		if r.active then item:SetMetaColor(MRP.Color.Warning) end
		if r.pending then item:SetMetaColor(MRP.Color.Danger) end

		label(body, detailText(r), "Small", MRP.Color.TextMuted)

		item:SetTooltip(canRemove and not r.removedAt and "Clic : le motif en entier, ou le retirer" or "Clic : le motif en entier")
		item.DoClick = function()
			r.sid = r.sid or d.sid
			W.OpenDetail(r, { who = title })
		end
	end
end

 
 
 
function A.OpenWarns(focus)
	if not A.CanWarn() then
		return MRP.Notify("Tu n'as pas accès aux avertissements.", "danger")
	end

	if IsValid(A.WarnFrame) then A.WarnFrame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Avertissements")
	f:SetSubtitle("Avertir, consulter, retirer")
	f:SetResponsiveSize(0.5, 0.72, 760, 520, 1100, 900)

	A.WarnFrame = f

	f.counts = {}
	 
	f.selected = (IsValid(focus) and focus:SteamID64())
		or (isstring(focus) and string.match(focus, "^7656119%d+$") and focus) or "home"

	 
	local left = vgui.Create("Panel", f.Body)
	left:Dock(LEFT)
	left:SetWide(S(300))
	left.Paint = function() end

	local search = vgui.Create("MRPTextEntry", left)
	search:Dock(TOP)
	search:SetPlaceholder("Nom, ou SteamID d'un absent")
	search:SetIcon("search")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, S(MRP.Space.SM), 0, 0)
	list:SetItemSpacing(MRP.Space.XS)

	 
	local right = vgui.Create("MRPScrollPanel", f.Body)
	right:Dock(FILL)
	right:DockMargin(S(MRP.Space.LG), 0, 0, 0)
	right:SetItemSpacing(MRP.Space.SM)

	function f:FillList()
		list:Clear()

		local q = MRP.Fold(string.Trim(search:GetValue() or ""))

		local home = list:Add("MRPListItem")
		home:SetLabel("Derniers avertissements")
		home:SetIcon("clock")
		home:SetSelected(self.selected == "home")
		home.DoClick = function()
			self.selected = "home"
			self:FillList()
			W.Query(1)
		end

		 
		local typed = W.ParseId(search:GetValue())

		if typed and not player.GetBySteamID64(typed) then
			local it = list:Add("MRPListItem")
			it:SetLabel(util.SteamIDFrom64(typed))
			it:SetIcon("user")
			it:SetMeta("hors ligne")
			it:SetSelected(self.selected == typed)
			it.DoClick = function()
				self.selected = typed
				self:FillList()
				W.Query(2, typed)
			end
		end

		local bySid = list:Add("MRPListItem")
		bySid:SetLabel("Joueur absent : SteamID…")
		bySid:SetIcon("search")
		bySid:SetTooltip("Avertir ou consulter un joueur déconnecté")
		bySid.DoClick = function()
			MRP.Prompt("Joueur absent", "SteamID", function(v)
				local sid = W.ParseId(v)

				if not sid then return MRP.Notify("SteamID illisible : « STEAM_0:1:… », « 7656… » ou un lien de profil.", "danger") end
				if not IsValid(self) then return end

				self.selected = sid
				self:FillList()
				W.Query(2, sid)
			end, { placeholder = "STEAM_0:1:12345678, 7656119…, lien de profil", confirmLabel = "Ouvrir" })
		end

		local players = player.GetHumans()

		table.sort(players, function(a, b) return string.lower(rpName(a)) < string.lower(rpName(b)) end)

		for _, p in ipairs(players) do
			local sid = p:SteamID64() or ""
			local steam = p.SteamName and p:SteamName() or p:Nick()

			if q == "" or string.find(MRP.Fold(rpName(p)), q, 1, true) or string.find(MRP.Fold(steam), q, 1, true) then
				local n = self.counts[sid] or 0

				local item = list:Add("MRPListItem")
				item:SetLabel(rpName(p))
				item:SetIcon("user")
				item:SetSelected(self.selected == sid)

				if n > 0 then
					item:SetMeta(tostring(n))
					item:SetMetaColor(MRP.Color.Warning)
				end

				item.DoClick = function()
					self.selected = sid
					self:FillList()
					W.Query(2, sid)
				end
			end
		end
	end

	function f:ShowHome(d)
		self.counts = {}

		for _, c in ipairs(istable(d.counts) and d.counts or {}) do
			if isstring(c.sid) then self.counts[c.sid] = tonumber(c.n) or 0 end
		end

		self:FillList()

		if self.selected ~= "home" then return end

		right:Clear()
		renderHome(self, right, d)
	end

	function f:ShowPlayer(d)
		self.selected = d.sid
		self.counts[d.sid] = d.online and (tonumber(d.active) or 0) or self.counts[d.sid]
		self:FillList()

		right:Clear()
		renderPlayer(self, right, d)
	end

	search.OnChange = function() f:FillList() end
	search.OnEnter = function()
		local sid = W.ParseId(search:GetValue())

		if not sid then return end

		f.selected = sid
		f:FillList()
		W.Query(2, sid)
	end

	f:FillList()
	f:Open()

	if f.selected == "home" then
		W.Query(1)
	else
		W.Query(2, f.selected)

		 
		timer.Simple(0.4, function()
			if IsValid(f) then W.Query(1) end
		end)
	end
end

net.Receive("mrp_admin.warn.data", function()
	local d = Net.ReadTable(65000)

	if istable(d) and d.kind == "orals" then
		if waiting and waiting.sid == d.sid then ask(waiting, d.rows) end
		return
	end

	local f = A.WarnFrame

	if not istable(d) or not IsValid(f) then return end

	if d.kind == "home" then
		f:ShowHome(d)
	elseif d.kind == "player" and (f.selected == d.sid or f.selected == "home") then
		f:ShowPlayer(d)
	end
end)

 
 
 
 
 
 
 

local ACTION_LABEL = {}

for _, a in ipairs(W.Actions) do ACTION_LABEL[a.id] = a.label end

 
local function ruleLines(r)
	local what = r.action == "ban" and W.RuleText(r) or string.lower(ACTION_LABEL[r.action] or r.action)
	local tags = {}

	if r.action ~= "message" then tags[#tags + 1] = r.auto and "automatique" or "à valider par le staff" end
	if r.alert then tags[#tags + 1] = "staff prévenu" end
	if r.reset then tags[#tags + 1] = "remise à zéro" end
	if r.message ~= "" then tags[#tags + 1] = "message au joueur" end

	return ("Au %s avertissement : %s"):format(W.Ordinal(r.count), what), table.concat(tags, ", ")
end

 
 
 
local function editRule(rule, taken, onSave, onDelete)
	rule = rule or { count = 1, action = "message", auto = true, alert = true, reset = false,
		duration = "1 j", reason = "", message = "" }

	local f = vgui.Create("MRPFrame")
	f:SetTitle(onDelete and ("Règle du " .. W.Ordinal(rule.count)) or "Nouvelle règle")
	f:SetSubtitle("Comptée sur les avertissements écrits actifs")
	f:SetDraggable(false)
	f:SetResponsiveSize(0.34, 0.86, 560, 600, 680, 900)

	 
	local foot = vgui.Create("Panel", f.Body)
	foot:Dock(BOTTOM)
	foot:SetTall(S(44))
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)
	foot.Paint = function() end

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.XS)

	local function caption(text)
		local l = label(body, text, "Small", MRP.Color.TextMuted)
		l:DockMargin(0, S(MRP.Space.SM), 0, 0)
	end

	local function entry(value, placeholder)
		local e = body:Add("MRPTextEntry")
		e:SetTall(S(46))
		e:SetPlaceholder(placeholder or "")
		e:SetValue(value or "")

		return e
	end

	local function toggle(text, desc, value)
		local t = body:Add("MRPToggle")
		t:SetLabel(text)
		t:SetDescription(desc)
		t:SetChecked(value, true)
		t:SetTall(S(52))

		return t
	end

	caption("Au combien-ième avertissement écrit actif")
	local count = entry(tostring(rule.count), "3")
	count:SetNumeric(true)

	caption("Ce qui se passe")
	local action = body:Add("MRPComboBox")
	action:SetTall(S(46))

	for _, a in ipairs(W.Actions) do action:AddChoice(a.label, a.id, a.id == rule.action) end

	caption("Durée du ban (« 6 h », « 1 j », « 2 sem », « définitif »)")
	local duration = entry(rule.duration ~= "" and rule.duration or "1 j", "1 j")

	local auto = toggle("Automatique", "Décoché : le staff applique ou refuse.", rule.auto)
	local alert = toggle("Prévenir le staff en ligne", "Une ligne dans le chat du staff quand la règle est atteinte.", rule.alert)
	local reset = toggle("Remise à zéro", "Ensuite, le compte repart de zéro.", rule.reset)

	caption("Motif de l'exclusion ou du ban (vide : « {nombre} avertissements actifs (dernier : {motif}) »)")
	local reason = entry(rule.reason, "{nombre} avertissements actifs (dernier : {motif})")

	caption("Message au joueur, dans sa fenêtre d'avertissement (facultatif)")
	local message = entry(rule.message, "Dernier rappel avant l'exclusion.")

	label(body, "Variables : {nombre} avertissements, {motif} du dernier, {joueur}, {staff} qui a averti, {duree} du ban.",
		"Small", MRP.Color.TextMuted):DockMargin(0, S(MRP.Space.SM), 0, 0)

	 
	local function refresh()
		local _, id = action:GetSelected()
		local sanction = id == "kick" or id == "ban"

		duration:SetEnabled(id == "ban")
		duration:SetAlpha(id == "ban" and 255 or 90)
		auto:SetEnabled(sanction)
		auto:SetAlpha(sanction and 255 or 90)
		reason:SetEnabled(sanction)
		reason:SetAlpha(sanction and 255 or 90)
	end

	action.OnSelect = function() refresh() end
	refresh()

	local save = vgui.Create("MRPButton", foot)
	save:Dock(RIGHT)
	save:SetVariant("primary")
	save:SetLabel("Enregistrer")
	save:SizeToLabel(MRP.Space.MD)
	save.DoClick = function()
		local _, id = action:GetSelected()
		local n = tonumber(count:GetValue())

		if not n or n < 1 or n > 99 or n ~= math.floor(n) then
			return MRP.Notify("Le nombre d'avertissements va de 1 à 99.", "warning")
		end

		if taken[n] then
			return MRP.Notify(("Une règle existe déjà au %s."):format(W.Ordinal(n)), "warning")
		end

		if id == "ban" then
			local p = A.ParsePenalty(duration:GetValue())

			if not p or p.kind ~= "ban" then
				return MRP.Notify("Durée illisible : « 6 h », « 1 j », « 2 sem » ou « définitif ».", "warning")
			end
		end

		local clean = W.CleanRule({
			count = n, action = id, auto = auto:GetChecked(), alert = alert:GetChecked(), reset = reset:GetChecked(),
			duration = duration:GetValue(), reason = reason:GetValue(), message = message:GetValue(),
		})

		if not clean then return MRP.Notify("Règle incomplète.", "warning") end

		f:Close()
		onSave(clean)
	end

	local cancel = vgui.Create("MRPButton", foot)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() f:Close() end

	if onDelete then
		local del = vgui.Create("MRPButton", foot)
		del:Dock(LEFT)
		del:SetVariant("danger")
		del:SetIcon("trash")
		del:SetLabel("Supprimer")
		del:SizeToLabel(MRP.Space.MD)
		del.DoClick = function()
			MRP.Confirm("Supprimer cette règle ?", (ruleLines(rule)), function()
				f:Close()
				onDelete()
			end, { confirmLabel = "Supprimer", variant = "danger" })
		end
	end

	f:Open()
end

 
local function rulesControl(parent, def, b)
	local PAD, ITEM_H, GAP, BTN_H = MRP.Space.SM, 52, MRP.Space.XS, 44

	local wrap = parent:Add("MRPPanel")
	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local working = W.CleanRules(b.get()) or {}
	local kids = {}
	local rebuild

	local function push()
		b.push(table.Copy(working))
	end

	local function takenExcept(i)
		local out = {}

		for j, r in ipairs(working) do
			if j ~= i then out[r.count] = true end
		end

		return out
	end

	rebuild = function()
		for _, k in ipairs(kids) do if IsValid(k) then k:Remove() end end
		kids = {}

		local total = S(PAD) * 2

		if #working == 0 then
			local l = wrap:Add("MRPLabel")
			l:Dock(TOP)
			l:SetRole("Small")
			l:SetColor(MRP.Color.TextMuted)
			l:SetText("Aucune règle : les avertissements ne déclenchent rien.")
			l:SetTall(S(32))
			kids[#kids + 1] = l
			total = total + S(32) + S(GAP)
		end

		for i, r in ipairs(working) do
			local title, tags = ruleLines(r)

			local item = wrap:Add("MRPListItem")
			item:Dock(TOP)
			item:SetTall(S(ITEM_H))
			item:DockMargin(0, 0, 0, S(GAP))
			item:SetLabel(title)
			item:SetIcon(r.action == "message" and "message" or (r.action == "kick" and "logout" or "lock"))
			item:SetMeta(r.action ~= "message" and (r.auto and "auto" or "à valider") or nil)
			if r.action ~= "message" and not r.auto then item:SetMetaColor(MRP.Color.Warning) end
			item:SetTooltip(tags ~= "" and tags or nil)
			item.DoClick = function()
				editRule(r, takenExcept(i), function(nr)
					working[i] = nr
					working = W.CleanRules(working) or {}
					push()
					rebuild()
				end, function()
					table.remove(working, i)
					push()
					rebuild()
				end)
			end

			kids[#kids + 1] = item
			total = total + S(ITEM_H) + S(GAP)
		end

		local row = wrap:Add("MRPRow")
		row:Dock(TOP)
		row:SetTall(S(BTN_H))

		local addBtn = row:Add("MRPButton")
		addBtn:SetVariant("secondary")
		addBtn:SetIcon("plus")
		addBtn:SetLabel("Ajouter une règle")
		addBtn:SizeToLabel()
		addBtn:SetEnabled(#working < W.RULES_MAX)
		addBtn.DoClick = function()
			local last = working[#working]

			editRule({ count = last and math.min(99, last.count + 1) or 1, action = "message", auto = true, alert = true,
				reset = false, duration = "1 j", reason = "", message = "" }, takenExcept(0), function(nr)
				working[#working + 1] = nr
				working = W.CleanRules(working) or {}
				push()
				rebuild()
			end)
		end

		kids[#kids + 1] = row
		total = total + S(BTN_H)

		wrap:SetTall(total)

		if IsValid(parent) then parent:InvalidateLayout(true) end
	end

	rebuild()

	return wrap, function(value)
		working = W.CleanRules(value) or {}
		rebuild()
	end
end

 
function W.InstallEditor()
	local UI = MRP.ConfigUI

	if not UI or not UI.Builders or not UI.Card then return end

	UI.Builders.warnrules = function(parent, def, b)
		local c = UI.Card(parent, def, b)
		local wrap, set = rulesControl(c, def, b)

		return c, wrap, set
	end
end

W.InstallEditor()


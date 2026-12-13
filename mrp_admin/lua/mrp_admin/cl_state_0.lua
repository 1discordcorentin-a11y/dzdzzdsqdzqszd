-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_state.lua







local A = MRP_Admin
local Net = MRP.Net

 
 
A.NoclipCvar = A.NoclipCvar or CreateClientConVar(A.NOCLIP_CVAR or "mrp_admin_noclip_vitesse", "1", true, true,
	"Vitesse du noclip en poste (multiplicateur, borné par le serveur)")

 
 
A.TicketsCvar = A.TicketsCvar or CreateClientConVar(A.TICKETS_CVAR or "mrp_admin_tickets_hors_poste", "0", true, true,
	"Recevoir les tickets sReport hors poste (0/1)")

net.Receive("mrp_admin.result", function()
	local ok = net.ReadBool()
	local msg = Net.ReadString(200)

	if msg ~= "" then MRP.Notify(msg, ok and "success" or "danger") end
end)

 
 
function A.SendDuty(op)
	net.Start("mrp_admin.duty")
		net.WriteUInt(op, 3)
	net.SendToServer()
end





function A.RequestHours()
	net.Start("mrp_admin.hours")
	net.SendToServer()
end

net.Receive("mrp_admin.hours", function()
	local rows = Net.ReadTable()

	if not istable(rows) then return end

	if #rows == 0 then
		return MRP.Notify("Aucune heure de service pour l'instant.", "info")
	end

	local choices = {}

	for _, r in ipairs(rows) do
		local dur = MRP.FormatDuration and MRP.FormatDuration(r.seconds or 0) or (math.floor((r.seconds or 0) / 60) .. " min")

		choices[#choices + 1] = {
			label = (r.name or r.sid or "?") .. "  -  " .. dur .. (r.now and "  (en poste)" or ""),
			data = r.sid,
			icon = r.now and "eye" or "clock",
		}
	end

	MRP.Choose("Heures de service", choices, function() end,
		{ subtitle = "Temps passé en poste, du plus présent au moins présent" })
end)

function A.AskWebhook()
	MRP.Prompt("Salon des prises de poste", "Adresse du webhook Discord", function(v)
		net.Start("mrp_admin.webhook")
			Net.WriteString(string.Trim(v or ""), 200)
		net.SendToServer()
	end, { placeholder = "https://discord.com/api/webhooks/…", confirmLabel = "Enregistrer" })
end

 
 
 
 
 

function A.AskAnnonce()
	MRP.Prompt("Annonce à tout le serveur", "Le message, affiché en grand en haut de l'écran de chaque joueur.", function(v)
		v = string.Trim(v or "")
		if v == "" then return end
		net.Start("mrp_admin.annonce")
			Net.WriteString(v, 208)
		net.SendToServer()
	end, { placeholder = "Redémarrage du serveur dans 10 minutes…", confirmLabel = "Annoncer" })
end

local function annonceLayout(a)
	local w = math.min(ScrW() - MRP.SH(40), math.max(MRP.S(560), ScrW() * 0.5))
	local pad = MRP.S(18)

	if a.wrapW ~= w then
		a.lines = MRP.WrapText(a.texte, MRP.Font.H2, w - pad * 2)
		while #a.lines > 4 do table.remove(a.lines) end
		a.wrapW = w
	end

	local lh = draw.GetFontHeight(MRP.Font.H2)
	local head = draw.GetFontHeight(MRP.Font.HudStrong) + MRP.S(8)

	return w, pad * 2 + head + #a.lines * lh, pad, head, lh
end

local function annoncePaint(card, x, y, w, h, alpha)
	local a = card.data
	local _, _, pad, head, lh = annonceLayout(a)
	local St = MRP.Sticker

	 
	local radius = MRP.SH(MRP.Radius.LG)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 235 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Brand.Coral, alpha))

	draw.SimpleText("ANNONCE DU STAFF", MRP.Font.HudStrong, x + w / 2, y + pad,
		MRP.Alpha(MRP.Brand.Peach, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	for i, l in ipairs(a.lines) do
		local ty = y + pad + head + (i - 1) * lh
		if St and St.Text then
			St.Text(l, MRP.Font.H2, x + w / 2, ty, MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		else
			draw.SimpleText(l, MRP.Font.H2, x + w / 2, ty, MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end
end

net.Receive("mrp_admin.annonce_show", function()
	local texte = Net.ReadString(208)
	local duree = net.ReadUInt(8)
	if texte == "" or not (MRP.Moment and MRP.Moment.Push) then
		if texte ~= "" then chat.AddText(MRP.Brand.Coral, "[Annonce du staff] ", color_white, texte) end
		return
	end

	MRP.Moment.Push({
		key = "mrp_admin.annonce",
		hold = math.max(duree, 4),
		data = { texte = texte },
		size = function(card) local w, h = annonceLayout(card.data) return w, h end,
		paint = function(card, x, y, w, h, alpha)
			if MRP.Draw.Screen then return MRP.Draw.Screen(annoncePaint, card, x, y, w, h, alpha) end
			return annoncePaint(card, x, y, w, h, alpha)
		end,
		show = function() MRP.Play("Info", true) end,
	})
end)










A.Soldes = A.Soldes or setmetatable({}, { __mode = "k" })

function A.CanSeeSoldes()
	return A.PRIV_SOLDES ~= nil and MRP.HasAccess(LocalPlayer(), A.PRIV_SOLDES) == true
end

local function soldesWanted(lp)
	return A.IsOnDuty(lp) and A.InGroups(lp, "vision_groups")
end

timer.Create("MRP_Admin.Soldes", 2, 0, function()
	local lp = LocalPlayer()

	if not IsValid(lp) or not soldesWanted(lp) or not A.CanSeeSoldes() then return end

	net.Start("mrp_admin.soldes")
	net.SendToServer()
end)

 
function A.RequestSoldes()
	if not A.CanSeeSoldes() then return end

	net.Start("mrp_admin.soldes")
	net.SendToServer()
end

net.Receive("mrp_admin.soldes", function()
	local fresh = setmetatable({}, { __mode = "k" })

	for _ = 1, net.ReadUInt(8) do
		local p = Entity(net.ReadUInt(16))
		local row = { personal = net.ReadDouble(), joint = {} }

		if net.ReadBool() then row.savings = net.ReadDouble() end

		for i = 1, net.ReadUInt(4) do
			row.joint[i] = { name = Net.ReadString(48), balance = net.ReadDouble() }
		end

		if IsValid(p) and p:IsPlayer() then fresh[p] = row end
	end

	A.Soldes = fresh

	hook.Run("MRP_Admin.SoldesUpdated")
end)

local function money(n)
	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(math.floor(n)) or tostring(math.floor(n))
end

A.FormatMoney = money

 
function A.SoldesOf(p)
	return IsValid(p) and A.Soldes[p] or nil
end

 
function A.BankText(p)
	local r = A.SoldesOf(p)

	if not r then return nil end

	local text = "Banque " .. money(r.personal)

	if r.savings and r.savings > 0 then text = text .. ", livret " .. money(r.savings) end

	local joint = 0

	for _, j in ipairs(r.joint) do joint = joint + j.balance end

	if #r.joint > 0 then text = text .. ", " .. (#r.joint > 1 and "comptes communs " or "compte commun ") .. money(joint) end

	return text
end






function A.RequestSanctionRights()
	net.Start("mrp_admin.sanction_rights")
	net.SendToServer()
end

net.Receive("mrp_admin.sanction_rights", function()
	local rows = Net.ReadTable()

	if not istable(rows) then return end

	if IsValid(A.RightsFrame) then A.RightsFrame:Remove() end

	local S = MRP.S
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Sanctions de chaque groupe")
	f:SetSubtitle("Lu dans les droits d'ULX (XGUI) : ce que le Modernly Menu montre à chacun")
	f:SetResponsiveSize(0.4, 0.6, 560, 420, 820, 760)

	A.RightsFrame = f

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.SM)

	if #rows == 0 then
		local ph = body:Add("MRPPlaceholder")
		ph:Dock(TOP)
		ph:SetIcon("users")
		ph:SetTitle("Aucun groupe")
		ph:SetText("Aucun groupe n'a l'accès mrp_admin_menu (XGUI, catégorie ModernlyRP).")
	end

	for _, r in ipairs(rows) do
		local list = istable(r.list) and r.list or {}
		local c = body:Add("MRPCard")
		c:SetHeading("shield", tostring(r.group), #list > 0 and (#list .. " sanction" .. (#list > 1 and "s" or "")) or "Aucune sanction dans ULX",
			nil, nil)

		local l = c:Body():Add("MRPLabel")
		l:Dock(TOP)
		l:SetRole("Body")
		l:SetWrap(true)
		l:SetText(#list > 0 and table.concat(list, ", ") .. "." or "Ce groupe ouvre le menu, mais ULX ne lui donne aucune sanction : il n'y verra rien.")
		l:SetColor(#list > 0 and MRP.Color.Text or MRP.Color.TextMuted)
	end

	f:Open()
end)


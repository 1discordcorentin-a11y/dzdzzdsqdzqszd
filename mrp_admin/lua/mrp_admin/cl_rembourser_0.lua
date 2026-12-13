-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_rembourser.lua







local A = MRP_Admin

local function S(n) return MRP.S(n) end

local function rpName(p)
	if not IsValid(p) then return "?" end

	local rp = hook.Run("MRP.VraiNom", p) or (p.getDarkRPVar and p:getDarkRPVar("rpname"))

	if isstring(rp) and rp ~= "" then return rp end

	return p.SteamName and p:SteamName() or p:Nick()
end

local function add(parent, class)
	local p = parent:Add(class)
	p:Dock(TOP)

	return p
end

local function label(parent, text, role, color)
	local l = add(parent, "MRPLabel")
	l:SetRole(role or "Body")
	if color then l:SetColor(color) end
	l:SetWrap(true)
	l:SetText(text)

	return l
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

 
 
 
 
 
 
 
 

local NET_REFUND = "mrp_admin.rembourser"
local refund = {}

 
function A.CanRefund()
	return A.RefundRights ~= nil and A.RefundRights(LocalPlayer()).voir == true
end

local function askDeaths(p, op, mort, choix)
	net.Start(NET_REFUND)
		net.WriteUInt(op or 1, 2)
		net.WriteUInt(p:EntIndex(), 16)

		if op == 2 or op == 3 then net.WriteUInt(mort, 4) end

		if op == 2 then
			net.WriteUInt(#choix.armes, 5)
			for _, i in ipairs(choix.armes) do net.WriteUInt(i, 5) end
			net.WriteUInt(#choix.munitions, 6)
			for _, i in ipairs(choix.munitions) do net.WriteUInt(i, 6) end
			net.WriteBool(choix.armure == true)
		end
	net.SendToServer()
end

local function refundPlaceholder(list, icon, title, text)
	local ph = list:Add("MRPPlaceholder")
	ph:SetIcon(icon)
	ph:SetTitle(title)
	ph:SetText(text)
end

function A.OpenRefund(p)
	if not IsValid(p) then return end
	if IsValid(refund.f) then refund.f:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Rembourser une mort")
	f:SetSubtitle(rpName(p) .. ", ce qu'il avait sur lui à ses dernières morts")
	f:SetResponsiveSize(0.36, 0.66, 540, 440, 720, 780)

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	refundPlaceholder(list, "clock", "Chargement", "Lecture des dernières morts")

	refund.f, refund.p, refund.list = f, p, list

	f:Open()
	askDeaths(p, 1)
end

 
local function refundBox(body, text, note, ouverte)
	local box = add(body, "MRPCheckBox")
	box:SetTall(S(34))
	box:SetLabel(text .. (note and ("  (" .. note .. ")") or ""))

	if not ouverte then
		box:SetEnabled(false)
		box:SetMouseInputEnabled(false)
	end

	return box
end

local function refundSection(body, text)
	local l = label(body, text, "Small", MRP.Color.TextMuted)
	l:DockMargin(0, MRP.Space.XS, 0, 0)
end

local function fillRefund(morts, droits)
	local list, p = refund.list, refund.p
	local ruban = false

	list:Clear()

	if #morts == 0 then
		return refundPlaceholder(list, "check", "Rien à rendre",
			"Aucune mort notée avec des armes, des munitions ou de l'armure depuis le redémarrage du serveur")
	end

	if not droits.armes and not droits.equipement then
		local info = list:Add("MRPCard")
		info:SetHeading("info", "Lecture seule", "Ton grade voit ce que le joueur avait, un collègue peut le lui rendre")
	end

	for i, m in ipairs(morts) do
		local c = list:Add("MRPCard")
		c:SetHeading("combat", os.date("Mort le %d/%m à %H:%M", m.t),
			m.cause ~= "" and ("Tué par " .. m.cause) or "Sans tueur connu", i == 1 and "La dernière" or nil, "neutral")

		local body = c:Body()
		local boxes = { armes = {}, munitions = {} }
		local restantes, names = 0, {}

		if #m.armes > 0 then
			refundSection(body, "Armes")

			for j, w in ipairs(m.armes) do
				local note = w.rendue and "déjà rendue" or (w.porte and "encore portée") or (not droits.armes and "hors de ton grade") or nil
				local ouverte = not w.rendue and not w.porte and droits.armes
				local box = refundBox(body, w.nom, note, ouverte)

				if ouverte then
					restantes = restantes + 1
					boxes.armes[j] = box
					names[box] = w.nom
				end
			end
		end

		if #m.munitions > 0 then
			refundSection(body, "Munitions")

			for j, x in ipairs(m.munitions) do
				local note

				if x.rendue then note = "déjà rendues"
				elseif x.manque <= 0 then note = "il en a déjà autant"
				elseif not droits.equipement then note = "hors de ton grade"
				elseif x.manque < x.n then note = x.manque .. " à rendre" end

				local ouverte = not x.rendue and x.manque > 0 and droits.equipement
				local box = refundBox(body, x.nom .. " : " .. x.n, note, ouverte)

				if ouverte then
					restantes = restantes + 1
					boxes.munitions[j] = box
					names[box] = x.nom
				end
			end
		end

		if m.armure then
			local a = m.armure
			local note

			if a.rendue then note = "déjà rendue"
			elseif a.manque <= 0 then note = "il en a déjà autant"
			elseif not droits.equipement then note = "hors de ton grade"
			elseif a.manque < a.n then note = a.manque .. " à rendre" end

			refundSection(body, "Armure")

			local ouverte = not a.rendue and a.manque > 0 and droits.equipement
			local box = refundBox(body, "Armure : " .. a.n, note, ouverte)

			if ouverte then
				restantes = restantes + 1
				boxes.armure = box
				names[box] = "Armure"
			end
		end

		if restantes > 0 then
			local row = add(body, "MRPRow")
			row:SetGap(MRP.Space.XS)
			row:SetAlign("right")
			row:DockMargin(0, MRP.Space.XS, 0, 0)

			button(row, "Rendre la sélection", "check", "secondary", function()
				local choix, chosen = { armes = {}, munitions = {}, armure = false }, {}

				for j, box in pairs(boxes.armes) do
					if IsValid(box) and box:GetChecked() then choix.armes[#choix.armes + 1] = j chosen[#chosen + 1] = names[box] end
				end

				for j, box in pairs(boxes.munitions) do
					if IsValid(box) and box:GetChecked() then choix.munitions[#choix.munitions + 1] = j chosen[#chosen + 1] = names[box] end
				end

				if IsValid(boxes.armure) and boxes.armure:GetChecked() then
					choix.armure = true
					chosen[#chosen + 1] = "Armure"
				end

				if #chosen == 0 then return MRP.Notify("Coche au moins une ligne.", "warning") end

				MRP.Confirm("Rendre à " .. rpName(p) .. " ?", table.concat(chosen, ", "), function()
					if IsValid(p) then askDeaths(p, 2, i, choix) end
				end, { confirmLabel = "Rendre" })
			end)

			 
			button(row, "Tout rendre", "check", ruban and "secondary" or "primary", function()
				local all = {}

				for _, n in pairs(names) do all[#all + 1] = n end

				MRP.Confirm("Tout rendre à " .. rpName(p) .. " ?",
					table.concat(all, ", ") .. ". Les munitions et l'armure complètent ce qu'il a déjà, sans argent.", function()
					if IsValid(p) then askDeaths(p, 3, i) end
				end, { confirmLabel = "Tout rendre" })
			end)

			ruban = true
		end
	end
end

net.Receive(NET_REFUND, function()
	local idx = net.ReadUInt(16)
	local droits = { armes = net.ReadBool(), equipement = net.ReadBool() }
	local morts = {}

	for i = 1, net.ReadUInt(4) do
		local m = { t = net.ReadUInt(32), cause = MRP.Net.ReadString(64), armes = {}, munitions = {} }

		for j = 1, net.ReadUInt(5) do
			m.armes[j] = { nom = MRP.Net.ReadString(64), class = MRP.Net.ReadString(64), rendue = net.ReadBool(), porte = net.ReadBool() }
		end

		for j = 1, net.ReadUInt(6) do
			m.munitions[j] = { nom = MRP.Net.ReadString(48), n = net.ReadUInt(16), manque = net.ReadUInt(16), rendue = net.ReadBool() }
		end

		if net.ReadBool() then
			m.armure = { n = net.ReadUInt(10), manque = net.ReadUInt(10), rendue = net.ReadBool() }
		end

		morts[i] = m
	end

	if not IsValid(refund.f) or not IsValid(refund.p) or refund.p:EntIndex() ~= idx then return end

	fillRefund(morts, droits)
end)



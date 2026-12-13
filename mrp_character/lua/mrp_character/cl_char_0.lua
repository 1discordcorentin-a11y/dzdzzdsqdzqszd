-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/cl_char.lua








MRP_Char.ClientList = MRP_Char.ClientList or nil

net.Receive("mrp_char.List", function()
	MRP_Char.ClientList = MRP.Net.ReadTable(60000)
	hook.Run("MRP_Char.ListUpdated", MRP_Char.ClientList)
end)

net.Receive("mrp_char.Result", function()
	local ok = net.ReadBool()
	local msg = MRP.Net.ReadString(200)
	if MRP.Notify then MRP.Notify(msg, ok and "success" or "danger") end
	print("[personnages] " .. msg)
	hook.Run("MRP_Char.Result", ok, msg)
end)








MRP_Char.Worn = MRP_Char.Worn or { has = false, outfit = {}, last = {} }

net.Receive("mrp_char.Worn", function()
	local t = MRP.Net.ReadTable(6000)
	if not istable(t) then return end
	local worn = { has = t.has == true, civil = t.civil == true, face = isstring(t.face) and t.face or nil, outfit = {}, last = {}, tints = {} }
	for k, v in pairs(istable(t.outfit) and t.outfit or {}) do worn.outfit[k] = tonumber(v) or 0 end
	for k, v in pairs(istable(t.last) and t.last or {}) do worn.last[k] = tonumber(v) end
	 
	for id, layers in pairs(istable(t.tints) and t.tints or {}) do
		id = tonumber(id)
		if id and istable(layers) then
			local out = {}
			for k, zones in pairs(layers) do
				k = tonumber(k)
				if k and istable(zones) then
					out[k] = {}
					for z, col in pairs(zones) do
						z, col = tonumber(z), tonumber(col)
						if z and col then out[k][z] = col end
					end
				end
			end
			worn.tints[id] = out
		end
	end
	MRP_Char.Worn = worn
	hook.Run("MRP_Char.WornChanged", worn)
end)

function MRP_Char.ToggleSlot(slot)
	net.Start("mrp_char.SlotToggle") MRP.Net.WriteString(slot, 16) net.SendToServer()
end

 
 
 






local SLOT_ICONS = { haut = "clothes_top", dessous = "layers", bas = "clothes_bottom" }

 
 
local function clothRow(col, slot, item, name, line, label, variant, icon)
	local S = MRP.S
	local row = col:Add("Panel")
	row:SetTall(S(76))
	local face = MRP_Char.Worn.face
	local live
	if item and face and MRP_Char.Faces[face] and vgui.GetControlTable("MRPCharLive") then
		live = vgui.Create("MRPCharLive", row)
		live:SetGarment(face, item)
		live:SetSpinning(false)
		 
		 
		if MRP.Photo then MRP.Photo.Wrap(live) end
	end
	local b = vgui.Create("MRPButton", row)
	b:SetLabel(label)
	b:SetVariant(variant)
	b:SetIcon(icon)
	b:SetButtonSize("sm")
	b:SizeToLabel()
	b.DoClick = function()
		if MRP.Play then MRP.Play("Click") end
		MRP_Char.ToggleSlot(slot)
	end
	row.PerformLayout = function(_, w, h)
		local pad = S(MRP.Space.XS)
		if IsValid(live) then live:SetPos(pad, pad) live:SetSize(h - pad * 2, h - pad * 2) end
		b:SetPos(w - b:GetWide() - S(MRP.Space.SM), (h - b:GetTall()) / 2)
	end
	row.Think = function()
		if IsValid(live) then live:SetSpinning(row:IsHovered() or row:IsChildHovered()) end
	end
	row.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.Surface)
		if not IsValid(live) then
			local sz = S(26)
			MRP.Icon(SLOT_ICONS[slot] or "user", (h - sz) / 2, (h - sz) / 2, sz, MRP.Color.TextSoft)
		end
		local x = h + S(MRP.Space.XS)
		local room = w - x - b:GetWide() - S(MRP.Space.MD)
		draw.SimpleText(MRP.Truncate(name, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong, x, h / 2 - S(11),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(MRP.Truncate(line, MRP.Font.Small, room), MRP.Font.Small, x, h / 2 + S(13),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	return row
end

hook.Add("MRP_Accessories.QuickBuild", "MRP_Char.Clothes", function(col, title, note)
	local worn = MRP_Char.Worn
	if not worn or not worn.has then return end
	title(col, "Vêtements")
	if not worn.civil then
		note(col, "Votre métier impose sa tenue : vos vêtements reviennent quand vous le quittez.")
		return
	end
	for _, slot in ipairs(MRP_Char.Slots) do
		local label = MRP_Char.SlotLabel[slot]
		local cur = MRP_Char.Item(worn.outfit[slot])
		local last = MRP_Char.Item(worn.last[slot])
		if cur then
			clothRow(col, slot, cur, cur.name, label .. ", porté", "Retirer", "secondary", "minus")
		elseif last then
			clothRow(col, slot, last, last.name, label .. ", retiré", "Remettre", "primary", "check")
		elseif MRP_Char.Required[slot] then
			local f = MRP_Char.Faces[worn.face or ""]
			clothRow(col, slot, f and MRP_Char.BaseItem(f.sex, slot), label, "Retiré : la pièce de base sera remise", "Remettre", "primary", "check")
		end
	end
	note(col, "Pour changer de vêtement, ouvrez la garde-robe ou une boutique.")
end)

hook.Add("MRP_Char.WornChanged", "MRP_Char.Clothes", function()
	if MRP_Accessories and MRP_Accessories.RefreshQuick then MRP_Accessories.RefreshQuick() end
end)

function MRP_Char.RequestCreate(first, last, sex, face)
	net.Start("mrp_char.Create")
		MRP.Net.WriteTable({ firstname = first, lastname = last, sex = sex, face = face })
	net.SendToServer()
end

function MRP_Char.RequestSelect(id)
	net.Start("mrp_char.Select") net.WriteUInt(id, 32) net.SendToServer()
end

function MRP_Char.RequestDelete(id, confirm)
	net.Start("mrp_char.Delete") net.WriteUInt(id, 32) MRP.Net.WriteString(confirm or "", 64) net.SendToServer()
end

 

concommand.Add("mrp_perso_liste", function()
	local l = MRP_Char.ClientList
	if not l then print("Liste pas encore reçue.") return end
	print(("Personnages : %d / %d, délai entre deux créations : %s h%s"):format(#l.chars, l.max, tostring(l.delayH or "?"),
		l.canCreate and "" or (" (" .. tostring(l.reason) .. ")")))
	for _, c in ipairs(l.chars) do
		print(("  [%d] %s %s  %s  %s  %s $%s"):format(c.id, c.firstname, c.lastname, c.sex, c.face,
			c.id == l.current and "(joué)" or "", string.Comma(c.wallet)))
	end
end)

concommand.Add("mrp_perso_creer", function(_, _, a)
	if #a < 4 then print("mrp_perso_creer <prénom> <nom> <m|f> <visage>   ex. : mrp_perso_creer Jean Dupont m male_03") return end
	MRP_Char.RequestCreate(a[1], a[2], a[3], a[4])
end)

concommand.Add("mrp_perso_jouer", function(_, _, a)
	MRP_Char.RequestSelect(tonumber(a[1] or "") or 0)
end)

concommand.Add("mrp_perso_supprimer", function(_, _, a)
	if #a < 2 then print("mrp_perso_supprimer <id> <prénom>") return end
	MRP_Char.RequestDelete(tonumber(a[1]) or 0, a[2])
end)


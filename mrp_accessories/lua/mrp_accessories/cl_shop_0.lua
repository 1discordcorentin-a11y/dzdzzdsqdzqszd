-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/cl_shop.lua
















local A = MRP_Accessories

local ui

local MODES = {
	shop = { title = "Boutique d'accessoires", subtitle = "Essayez, achetez, portez : tout s'essaie sur vous avant de payer." },
	wardrobe = { title = "Garde-robe", subtitle = "Retirez et ajustez vos accessoires. Seules certaines pièces se remettent loin du vendeur." },
	edit = { title = "Éditeur d'accessoires", subtitle = "Prix, noms, mise en vente et placements. Les réglages s'appliquent à tout le serveur." },
}

local TIER_BADGE = { commune = "neutral", populaire = "brand", exclusive = "aurora" }

local function tierOf(item) return A.Tiers[item.tier or ""] or A.Tiers.commune end

 
 
 

 
local function occupiedBy(entries)
	local occ = {}
	for i, e in ipairs(entries) do
		local item = A.Get(e.id)
		for _, s in ipairs(item and A.SlotsOf(item) or {}) do occ[s] = i end
	end
	return occ
end






local function previewEntries()
	local entries = {}

	for _, slot in ipairs(A.Slots) do
		local e = A.MyWorn()[slot]
		if e then entries[#entries + 1] = { id = e.id, skin = e.skin, adj = A.MyAdjust(e.id) or e.adj } end
	end

	local item = ui.selected and A.Get(ui.selected)
	if not item then return entries end

	local want = {}
	for _, s in ipairs(A.SlotsOf(item)) do want[s] = true end

	local kept = {}
	for _, e in ipairs(entries) do
		local other = A.Get(e.id)
		local clash = false

		for _, s in ipairs(other and A.SlotsOf(other) or {}) do
			if want[s] then clash = true break end
		end

		if not clash and e.id ~= item.id then kept[#kept + 1] = e end
	end

	kept[#kept + 1] = { id = item.id, skin = ui.skin or 0, adj = ui.liveAdj or A.MyAdjust(item.id),
		override = ui.liveOverride }

	return kept
end

function A.RefreshPreview()
	if not ui or not IsValid(ui.preview) then return end

	 
	if ui.previewModel then
		ui.preview:SetLook(ui.previewModel, 0)
	else
		ui.preview:CopyPlayer(LocalPlayer())
	end

	ui.preview:SetEntries(previewEntries())
end

local function isWorn(id)
	for _, e in pairs(A.MyWorn()) do
		if e.id == id then return true end
	end
	return false
end

 
 
 






local function cardBegin(panel, w, h, opts)
	if MRP.Vif and MRP.Vif.CardBegin then return MRP.Vif.CardBegin(panel, w, h, opts) end

	local r = MRP.S(MRP.Radius.LG)
	local hover = MRP.Motion(panel, "hover", panel:IsHovered() and 1 or 0, MRP.Speed.Fast)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, opts.selected and 1 or hover))
	if opts.selected then MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text) end
end

local function cardEnd(panel, card)
	if card and MRP.Vif and MRP.Vif.CardEnd then MRP.Vif.CardEnd(panel, card) end
end

local function popBegin(panel, key, on, cx, cy, amount)
	return MRP.Vif and MRP.Vif.PopBegin and MRP.Vif.PopBegin(panel, key, on, cx, cy, amount) or false
end

local function popEnd(pushed)
	if pushed and MRP.Vif then MRP.Vif.EndPress(true) end
end

local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetTall(MRP.S(214))

	self.icon = A.PhotoIcon(vgui.Create("MRPAccIcon", self))
end

function CARD:SetItem(item)
	self.item = item
	self.icon:SetItem(item, 0)
	if MRP.Photo then MRP.Photo.Retake(self.icon) end
end

function CARD:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.XS)
	self.icon:SetPos(pad, pad + MRP.S(3))
	self.icon:SetSize(w - pad * 2, h - MRP.S(62) - pad)
end

function CARD:Think()
	self.icon:SetSpinning(self:IsHovered() or (ui and ui.selected == (self.item and self.item.id)))
end

function CARD:Paint(w, h)
	local item = self.item
	if not item then return end

	local r = MRP.S(MRP.Radius.LG)
	local selected = ui and ui.selected == item.id

	 
	 
	local card = cardBegin(self, w, h, { selected = selected })

	 
	 
	local tier = tierOf(item)
	MRP.Draw.Clip(0, 0, w, h, r, MRP.Draw.Box, 0, 0, w, MRP.S(3),
		MRP.Color.Rarity[tier.rarity] or MRP.Color.BorderStrong)

	local pad = MRP.S(MRP.Space.SM)
	local y = h - MRP.S(56)

	draw.SimpleText(MRP.Truncate(item.name, MRP.Font.BodyStrong, w - pad * 2), MRP.Font.BodyStrong,
		pad, y, MRP.Color.Text)

	local owned = A.IsOwned(item.id)
	local worn = isWorn(item.id)
	local line, col

	if worn then
		line, col = "Porté", MRP.Color.Success
	elseif owned then
		line, col = "Possédé", MRP.Color.Success
	elseif item.enabled == false then
		line, col = "Hors vente", MRP.Color.TextMuted
	else
		local money, gold = A.PriceFor(LocalPlayer(), item, "money"), A.Price(item, "gold")
		line = money and MRP.Money(money) or (gold and MRP_Gold.Format(gold)) or "Pas en vente"
		col = money and MRP.Color.TextSoft or MRP.Color.Accent
	end

	draw.SimpleText(line, MRP.Font.Small, pad, y + MRP.S(26), col)

	if worn then
		MRP.Icon("check", w - pad - MRP.S(18), y + MRP.S(27), MRP.S(18), MRP.Color.Success)
	elseif item.skins > 1 then
		draw.SimpleText(item.skins .. " coloris", MRP.Font.Caption or MRP.Font.Small,
			w - pad, y + MRP.S(28), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	end

	cardEnd(self, card)
end

function CARD:DoClick()
	if not ui or not self.item then return end

	MRP.Play("Select")
	A.Select(self.item.id)
end

vgui.Register("MRPAccCard", CARD, "DButton")

 
 
 

local SWATCH = {}

function SWATCH:Init()
	self:SetTall(MRP.S(34))
	self.m_count = 1
end

function SWATCH:SetItem(item, skin)
	self.item = item
	self.m_count = item and item.skins or 1
	self.m_skin = skin or 0
end

function SWATCH:Layout()
	local size, gap = MRP.S(26), MRP.S(8)
	local perRow = math.max(1, math.floor((self:GetWide() + gap) / (size + gap)))
	return size, gap, perRow
end

function SWATCH:PerformLayout(w)
	local size, gap, perRow = self:Layout()
	local rows = math.max(1, math.ceil(self.m_count / perRow))
	local tall = rows * size + (rows - 1) * gap + MRP.S(4)
	if self:GetTall() ~= tall then self:SetTall(tall) end
end

function SWATCH:IndexAt(x, y)
	local size, gap, perRow = self:Layout()
	local col, row = math.floor(x / (size + gap)), math.floor(y / (size + gap))
	if col >= perRow then return nil end
	local i = row * perRow + col
	return i < self.m_count and i or nil
end

function SWATCH:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local i = self:IndexAt(self:CursorPos())
	if i and self.OnPick then MRP.Play("Select") self:OnPick(i) end
end

function SWATCH:Paint(w, h)
	local item = self.item
	if not item or self.m_count <= 1 then return end

	local size, gap, perRow = self:Layout()
	local hovered = self:IsHovered() and self:IndexAt(self:CursorPos())

	for i = 0, self.m_count - 1 do
		local x = (i % perRow) * (size + gap)
		local y = math.floor(i / perRow) * (size + gap) + MRP.S(2)
		local hex = item.swatches and item.swatches[i + 1]
		local col = hex and hex ~= "" and MRP.Hex("#" .. hex) or nil

		 
		if i == self.m_skin then
			MRP.Draw.RoundedBox(x - MRP.S(2), y - MRP.S(2), size + MRP.S(4), size + MRP.S(4),
				(size + MRP.S(4)) / 2, MRP.Color.Text)
		elseif hovered == i then
			MRP.Draw.RoundedBox(x - MRP.S(2), y - MRP.S(2), size + MRP.S(4), size + MRP.S(4),
				(size + MRP.S(4)) / 2, MRP.Color.BorderStrong)
		end

		MRP.Draw.RoundedBox(x, y, size, size, size / 2, col or MRP.Color.ControlBg)

		if not col then
			draw.SimpleText(tostring(i + 1), MRP.Font.Caption or MRP.Font.Small, x + size / 2, y + size / 2,
				MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

vgui.Register("MRPAccSwatches", SWATCH, "Panel")

 
 
 

local function matches(item)
	if ui.cat == "worn" then
		if not isWorn(item.id) then return false end
	elseif item.cat ~= ui.cat then
		return false
	end

	if ui.ownedOnly and not A.IsOwned(item.id) then return false end

	 
	if item.enabled == false and ui.mode ~= "edit" and not A.IsOwned(item.id) then return false end

	if ui.search and ui.search ~= "" then
		local fold = MRP.Fold and MRP.Fold or string.lower
		if not fold(item.name):find(fold(ui.search), 1, true) then return false end
	end

	return true
end

local function refreshGrid()
	if not ui or not IsValid(ui.grid) then return end

	local shown = 0

	for _, card in ipairs(ui.cards) do
		local ok = card.item and matches(card.item)
		card:SetVisible(ok)
		if ok then shown = shown + 1 end
	end

	ui.grid:InvalidateLayout(true)

	if IsValid(ui.empty) then ui.empty:SetVisible(shown == 0) end
end

local function countFor(cat)
	local total, owned = 0, 0

	for _, item in ipairs(A.List()) do
		if item.cat == cat and (item.enabled ~= false or A.IsOwned(item.id) or ui.mode == "edit") then
			total = total + 1
			if A.IsOwned(item.id) then owned = owned + 1 end
		end
	end

	return total, owned
end

local function refreshRail()
	if not ui then return end

	for id, row in pairs(ui.rail or {}) do
		if IsValid(row) then
			row:SetSelected(ui.cat == id)

			if id == "worn" then
				local n = 0
				for _ in pairs(A.MyWorn()) do n = n + 1 end
				row:SetMeta(n > 0 and tostring(n) or nil)
			else
				local total, owned = countFor(id)
				row:SetMeta(owned > 0 and (owned .. "/" .. total) or tostring(total))
			end
		end
	end
end

 
 
 

local function focusFor(item)
	if not item then return A.FullBody end
	return A.SlotFocus[item.slot] or (A.CategoryById[item.cat] and A.CategoryById[item.cat].focus) or A.FullBody
end

local buildDetails

function A.Select(id, keepSkin)
	if not ui then return end

	local item = A.Get(id)

	ui.selected = item and id or nil
	ui.liveAdj, ui.liveOverride, ui.adjusting = nil, nil, false
	A.ProfilePreview = nil

	if not keepSkin then
		 
		ui.skin = 0
		for _, e in pairs(A.MyWorn()) do
			if e.id == id then ui.skin = e.skin end
		end
	end

	if IsValid(ui.preview) then ui.preview:Focus(focusFor(item)) end

	A.RefreshPreview()
	buildDetails()
end

local function confirmBuy(item, currency)
	local price = A.PriceFor(LocalPlayer(), item, currency)
	if not price then return end

	local label = currency == "gold" and MRP_Gold.Format(price) or MRP.Money(price)

	MRP.Confirm("Acheter " .. item.name,
		("%s pour %s. Il sera à vous sur tous vos personnages, et porté tout de suite."):format(item.name, label),
		function() A.SendBuy(item.id, currency, price, ui and ui.skin or 0) end,
		{ confirmLabel = "Acheter", variant = "primary" })
end

local function addButton(row, label, variant, icon, fn)
	local b = row:Add("MRPButton")
	b:SetLabel(label)
	b:SetVariant(variant)
	if icon then b:SetIcon(icon) end
	b:SizeToLabel()
	b.DoClick = fn
	return b
end

function buildDetails()
	if not ui or not IsValid(ui.details) then return end

	local host = ui.details
	host:Clear()

	 
	if ui.adjusting and ui.selected then
		A.BuildAdjust(host, ui)
		return
	end

	local item = ui.selected and A.Get(ui.selected)

	if not item then
		local l = host:Add("MRPLabel")
		l:SetRole("Body")
		l:SetWrap(true)
		l:SetAutoHeight(true)
		l:SetColor(MRP.Color.TextMuted)
		l:SetText(ui.mode == "wardrobe"
			and "Choisissez un accessoire : il apparaît sur vous. Vos accessoires possédés sont listés à gauche, par catégorie."
			or "Choisissez un accessoire pour l'essayer. Il se pose sur vous, par-dessus ce que vous portez déjà.")
		return
	end

	 
	local head = host:Add("MRPRow")
	head:SetGap(MRP.Space.SM)
	head:SetAlign("between")

	local name = head:Add("MRPLabel")
	name:SetRole("H3")
	name:SetText(item.name)
	name:SizeToContentsX()

	local tier = tierOf(item)
	local badge = head:Add("MRPBadge")
	badge:SetVariant(TIER_BADGE[item.tier] or "neutral")
	badge:SetLabel(tier.name)
	badge:SizeToLabel()

	local slots = {}
	for _, s in ipairs(A.SlotsOf(item)) do slots[#slots + 1] = A.SlotNames[s] end

	local info = host:Add("MRPLabel")
	info:SetRole("Small")
	info:SetColor(MRP.Color.TextMuted)
	info:SetText(("Se porte : %s%s"):format(table.concat(slots, " + "),
		item.skins > 1 and (", coloris %d sur %d"):format((ui.skin or 0) + 1, item.skins) or ""))

	if item.skins > 1 then
		local sw = host:Add("MRPAccSwatches")
		sw:SetItem(item, ui.skin or 0)
		sw.OnPick = function(_, i)
			ui.skin = i
			A.RefreshPreview()
			buildDetails()
			for _, card in ipairs(ui.cards) do
				if card.item == item then card.icon:SetSkin(i) end
			end
		end
	end

	 
	local row = host:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	local owned = A.IsOwned(item.id)
	local worn = isWorn(item.id)
	local wornSkin

	for _, e in pairs(A.MyWorn()) do
		if e.id == item.id then wornSkin = e.skin end
	end

	if owned then
		if worn and wornSkin == (ui.skin or 0) then
			addButton(row, "Retirer", "secondary", "minus", function()
				A.SendRemove(item.slot)
				MRP.Play("Click")
			end)
		elseif not A.CanWearHere(item, ui.mode ~= "wardrobe") then
			local l = row:Add("MRPLabel")
			l:SetRole("Small")
			l:SetColor(MRP.Color.TextMuted)
			l:SetText("Se met chez le vendeur d'accessoires.")
			l:SizeToContentsX()
		else
			addButton(row, worn and "Porter ce coloris" or "Porter", "primary", "check", function()
				A.SendWear(item.id, ui.skin or 0)
				MRP.Play("Click")
			end)
		end

		if not item.bonemerge then
			addButton(row, "Ajuster", "ghost", "settings", function()
				ui.adjusting = true
				buildDetails()
			end)
		end
	elseif ui.mode == "shop" then
		local money, gold = A.PriceFor(LocalPlayer(), item, "money"), A.Price(item, "gold")

		if money then
			addButton(row, "Acheter " .. MRP.Money(money), "primary", "money", function() confirmBuy(item, "money") end)
		end

		if gold then
			addButton(row, MRP_Gold.Format(gold), money and "outline" or "primary", "gold",
				function() confirmBuy(item, "gold") end)
		end

		if not money and not gold then
			local l = row:Add("MRPLabel")
			l:SetRole("Small")
			l:SetColor(MRP.Color.TextMuted)
			l:SetText("Pas en vente pour le moment.")
			l:SizeToContentsX()
		end

		 
		if (money or gold) and not item.bonemerge then
			addButton(row, A.Draft[item.id] and "Ajusté" or "Ajuster", "ghost", "settings", function()
				ui.adjusting = true
				buildDetails()
			end)
		end
	else
		local l = row:Add("MRPLabel")
		l:SetRole("Small")
		l:SetColor(MRP.Color.TextMuted)
		l:SetText("En vente chez le vendeur d'accessoires.")
		l:SizeToContentsX()
	end

	if ui.mode == "edit" then
		addButton(row, "Éditer", "outline", "edit", function()
			ui.adjusting = true
			buildDetails()
		end)
	end
end

 
 
 

local function buildRail(parent)
	local rail = parent:Add("MRPColumn")
	rail:Dock(TOP)
	rail:SetGap(MRP.Space.XXS)

	ui.rail = {}

	local function row(id, label, icon)
		local r = rail:Add("MRPListItem")
		r:SetLabel(label)
		r:SetIcon(icon)
		r.DoClick = function()
			MRP.Play("Tab")
			ui.cat = id
			refreshRail()
			refreshGrid()

			local cat = A.CategoryById[id]
			if IsValid(ui.preview) and not ui.selected then ui.preview:Focus(cat and cat.focus or A.FullBody) end
			if IsValid(ui.catTitle) then ui.catTitle:SetText(cat and cat.name or "Ma tenue") end
		end
		ui.rail[id] = r
	end

	row("worn", "Ma tenue", "user")

	local div = rail:Add("MRPDivider")
	div:SetTall(MRP.S(10))

	 
	 
	for _, cat in ipairs(A.Categories) do
		if ui.mode == "edit" or countFor(cat.id) > 0 then row(cat.id, cat.name, cat.icon) end
	end
end

local function buildCenter(parent)
	local top = parent:Add("MRPRow")
	top:Dock(TOP)
	top:SetGap(MRP.Space.SM)
	top:SetAlign("between")
	top:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	ui.catTitle = top:Add("MRPLabel")
	ui.catTitle:SetRole("H2")
	ui.catTitle:SetText(A.CategoryById[ui.cat] and A.CategoryById[ui.cat].name or "Ma tenue")
	ui.catTitle:SetWide(MRP.S(260))

	local search = top:Add("MRPSearch")
	search:SetWide(MRP.S(260))
	search:SetPlaceholder("Rechercher un accessoire…")
	search.OnSearch = function(_, text)
		ui.search = text
		refreshGrid()
	end

	local filters = parent:Add("MRPRow")
	filters:Dock(TOP)
	filters:SetGap(MRP.Space.SM)
	filters:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local toggle = filters:Add("MRPToggle")
	toggle:SetLabel("Seulement ce que je possède")
	toggle:SetChecked(ui.ownedOnly, true)
	toggle:SetWide(MRP.S(330))
	toggle.OnChange = function(_, v)
		ui.ownedOnly = v
		refreshGrid()
	end

	local scroll = parent:Add("MRPScrollPanel")
	scroll:Dock(FILL)

	ui.grid = scroll:Add("MRPGrid")
	ui.grid:SetMinColumn(176)
	ui.grid:SetGap(MRP.Space.SM)

	ui.cards = {}

	for _, item in ipairs(A.List()) do
		if item.model then
			local card = vgui.Create("MRPAccCard", ui.grid)
			card:SetItem(item)
			ui.cards[#ui.cards + 1] = card
		end
	end

	ui.empty = scroll:Add("MRPEmptyState")
	ui.empty:SetTall(MRP.S(220))
	ui.empty:SetTitle("Rien ici")
	ui.empty:SetDescription("Aucun accessoire ne correspond. Décochez « Seulement ce que je possède » "
		.. "ou changez de catégorie.")
	ui.empty:SetIcon("bag")
	ui.empty:SetVisible(false)
end

local function buildStage(parent)
	local stage = parent:Add("MRPPanel")
	stage:Dock(FILL)
	stage:SetVariant("sunken")
	stage:SetRadius(MRP.Radius.XL)

	 
	 
	 
	local floor, serial

	local oldPaint = stage.Paint
	stage.Paint = function(self, w, h)
		oldPaint(self, w, h)

		if serial ~= MRP.ThemeSerial then
			serial = MRP.ThemeSerial
			floor = { angle = 90,
				{ col = MRP.Alpha(MRP.Color.Text, 0), pos = 0 },
				{ col = MRP.Alpha(MRP.Color.Text, 16), pos = 1 } }
		end

		local fy = math.floor(h * 0.78)
		MRP.Draw.Clip(0, 0, w, h, MRP.S(MRP.Radius.XL), MRP.Draw.GradientBox, 0, fy, w, h - fy, floor, 90)
	end

	ui.preview = vgui.Create("MRPAccPreview", stage)
	ui.preview:Dock(FILL)
	ui.preview:CopyPlayer(LocalPlayer())
	ui.preview:Focus(A.FullBody, true)

	 
	local bar = vgui.Create("MRPRow", stage)
	bar:SetGap(MRP.Space.XS)

	local function viewButton(icon, tip, fn)
		local b = bar:Add("MRPIconButton")
		b:SetIcon(icon)
		b:SetSize(MRP.S(38), MRP.S(38))
		if b.MRPTooltip then b:MRPTooltip(tip) end
		b.DoClick = fn
		return b
	end

	viewButton("user", "Vue d'ensemble", function() ui.preview:Focus(A.FullBody) end)
	viewButton("search", "Zoom sur l'accessoire", function()
		local item = ui.selected and A.Get(ui.selected)
		ui.preview:Focus(focusFor(item))
	end)
	viewButton("refresh", "Remettre de face", function() ui.preview.m_yaw = 25 end)

	stage.PerformLayout = function(self, w, h)
		bar:SetSize(MRP.S(38) * 3 + MRP.S(MRP.Space.XS) * 2, MRP.S(38))
		bar:SetPos(w - bar:GetWide() - MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))
	end

	local hint = vgui.Create("MRPLabel", stage)
	hint:SetRole("Caption")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetText("Glisser pour tourner, molette pour zoomer")
	hint:SizeToContentsX()
	hint:SizeToContentsY()
	stage.Think = function(self)
		hint:SetPos(MRP.S(MRP.Space.MD), self:GetTall() - hint:GetTall() - MRP.S(MRP.Space.SM))
	end
end

local function buildDetailsHost(parent)
	local card = parent:Add("MRPPanel")
	card:Dock(BOTTOM)
	card:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.MD)

	 
	 
	local scroll = vgui.Create("MRPScrollPanel", card)
	scroll:Dock(FILL)

	 
	 
	local details = scroll:Add("MRPColumn")
	details:SetGap(MRP.Space.SM)
	ui.details = details

	card.Think = function(self)
		local pad = MRP.S(MRP.Space.MD) * 2
		local want = math.min(details:GetTall() + pad, math.floor(parent:GetTall() * 0.62))
		if math.abs(self:GetTall() - want) > 1 then self:SetTall(want) end
	end
end

function A.IsShopOpen()
	return ui ~= nil and IsValid(ui.frame)
end

function A.CloseShop()
	if ui and IsValid(ui.frame) then ui.frame:Close() end
end

function A.OpenShop(mode)
	mode = MODES[mode] and mode or "wardrobe"

	if ui and IsValid(ui.frame) then
		 
		ui.mode = mode
		ui.frame:SetTitle(MODES[mode].title)
		ui.frame:SetSubtitle(MODES[mode].subtitle)
		refreshGrid()
		buildDetails()
		return
	end

	ui = { mode = mode, cat = "head", ownedOnly = mode == "wardrobe", search = "" }

	if mode == "wardrobe" and next(A.MyWorn()) then ui.cat = "worn" end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(MODES[mode].title)
	f:SetSubtitle(MODES[mode].subtitle)
	f:SetResponsiveSize(0.84, 0.86, 1100, 660, 1760, 1040)
	ui.frame = f

	local body = f.Body

	local left = vgui.Create("Panel", body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(236))
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)
	buildRail(left)

	local right = vgui.Create("Panel", body)
	right:Dock(RIGHT)
	right:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)
	body.PerformLayout = function(self, w)
		right:SetWide(math.floor(w * 0.38))
	end

	buildDetailsHost(right)
	buildStage(right)

	local center = vgui.Create("Panel", body)
	center:Dock(FILL)
	buildCenter(center)

	f.OnClose = function()
		ui = nil
	end

	f:Open()

	refreshRail()
	refreshGrid()
	buildDetails()
	A.RefreshPreview()
end

 
 
 

hook.Add("MRP_Accessories.MineChanged", "MRP_Accessories.Shop", function()
	if not ui then return end
	refreshRail()
	refreshGrid()
	if not ui.adjusting then buildDetails() end
	A.RefreshPreview()
end)

hook.Add("MRP_Accessories.WornChanged", "MRP_Accessories.Shop", function(ply)
	if not ui or ply ~= LocalPlayer() then return end
	refreshRail()
	refreshGrid()
	if not ui.adjusting then buildDetails() end
	A.RefreshPreview()
end)

hook.Add("MRP_Accessories.CatalogChanged", "MRP_Accessories.Shop", function()
	if not ui or not IsValid(ui.frame) then return end

	 
	for _, card in ipairs(ui.cards or {}) do
		if card.item then
			local fresh = A.Get(card.item.id)
			if fresh then card:SetItem(fresh) else card:SetVisible(false) card.item = nil end
		end
	end

	refreshRail()
	refreshGrid()
	if not ui.adjusting then buildDetails() end
	A.RefreshPreview()
end)

 
function A.ShopState() return ui end

function A.RebuildDetails() buildDetails() end

concommand.Add("mrp_accessories_close", A.CloseShop)


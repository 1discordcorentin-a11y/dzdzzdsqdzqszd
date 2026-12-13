-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/cl_screen.lua














local S = function(n) return MRP.S(n) end
local SP = MRP.Space

MRP_Char.Screen = MRP_Char.Screen or {}
local Screen = MRP_Char.Screen
local OVERLAY = "mrp_character"
local ROOT_NAME = "MRPCharScreen"

 
 
for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
	if IsValid(p) and p:GetName() == ROOT_NAME then p:Remove() end
end

 
 
 

local function label(parent, text, role, color)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role or "Body")
	if color then l:SetColor(color) end
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text or "")
	return l
end

local function button(parent, text, variant, icon)
	local b = vgui.Create("MRPButton", parent)
	b:SetLabel(text)
	b:SetVariant(variant or "primary")
	if icon then b:SetIcon(icon) end
	return b
end

local function spacer(parent, h)
	local s = vgui.Create("Panel", parent)
	s:Dock(TOP)
	s:SetTall(S(h))
	s:SetMouseInputEnabled(false)
	return s
end

 
 
 
 
 
 
 
 

function Screen.IsOpen()
	return IsValid(Screen.root)
end

function Screen.Close()
	if IsValid(Screen.root) then Screen.root:Remove() end
	Screen.root = nil
	if MRP.Overlay then MRP.Overlay.Leave(OVERLAY) end
end

 
local function margin() return S(SP.Huge) end
local function logoH() return S(MRP.LogoSize.Screen) end

local function build()
	Screen.Close()
	if MRP.Overlay then MRP.Overlay.Enter(OVERLAY) end

	local root = vgui.Create("EditablePanel")
	root:SetName(ROOT_NAME)
	root:SetSize(ScrW(), ScrH())
	root:MakePopup()
	root:SetKeyboardInputEnabled(true)
	root.Paint = function(_, w, h)
		MRP.Draw.Ambient(0, 0, w, h)

		 
		 
		MRP.Logo.DrawWord(margin(), margin(), Screen.compact and math.floor(logoH() * 0.5) or logoH())

	end
	root.OnRemove = function()
		if MRP.Overlay then MRP.Overlay.Leave(OVERLAY) end
	end
	Screen.root = root

	 
	local back = button(root, "Retour au jeu", "secondary")
	back:SizeToLabel(SP.MD)
	back.DoClick = function() Screen.Close() end
	Screen.back = back

	 
	local side = vgui.Create("Panel", root)
	Screen.side = side

	 
	local preview = vgui.Create("MRPCharPreview", root)
	Screen.preview = preview

	 
	local hint = vgui.Create("MRPLabel", preview)
	hint:SetRole("Caption")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetText("Glisser pour tourner, molette pour approcher")
	hint:SetMouseInputEnabled(false)
	preview.PerformLayout = function(self, w, h)
		hint:SetWide(w)
		hint:SetAlign(TEXT_ALIGN_CENTER)
		hint:SetPos(0, h - hint:GetTall() - S(SP.SM))
	end
	 
	 
	 
	back:SetZPos(10)
	back:MoveToFront()

	root.PerformLayout = function(_, w, h)
		local m = margin()

		back:SetPos(w - m - back:GetWide(), m)

		 
		 
		local top = Screen.compact and (m + math.floor(logoH() * 0.5) + S(SP.LG)) or (m + logoH() + S(SP.XXL))
		local sw = Screen.compact and math.max(360, math.floor(w * 0.5) - m * 2)
			or math.Clamp(math.floor(w * 0.34), 360, S(600))

		side:SetPos(m, top)
		side:SetSize(sw, h - top - m)

		local px = math.floor(w * 0.5)
		preview:SetPos(px, m)
		preview:SetSize(math.floor(w * 0.42), h - m * 2)
	end

	return root
end

local function clearSide()
	local side = Screen.side
	if not IsValid(side) then return end
	for _, c in ipairs(side:GetChildren()) do c:Remove() end
end

 
 
 

local function money(n)
	return MRP.Money and MRP.Money(n) or ("$" .. string.Comma(n or 0))
end

 
local function initials(c)
	local a = utf8.sub and utf8.sub(c.firstname or "", 1, 1) or (c.firstname or ""):sub(1, 1)
	local b = utf8.sub and utf8.sub(c.lastname or "", 1, 1) or (c.lastname or ""):sub(1, 1)
	return string.upper(a .. b)
end

 
 
local function subline(c, current)
	if c.id == current then
		local ply = LocalPlayer()
		local job = ply:getDarkRPVar("job") or team.GetName(ply:Team())
		local level = ply:getDarkRPVar("level")
		return level and ("%s - Niv. %s"):format(job, level) or job
	end
	if not c.last_played or c.last_played <= 0 then return "Jamais joué" end
	local days = math.floor((os.time() - c.last_played) / 86400)
	if days <= 0 then return "Joué aujourd'hui" end
	if days == 1 then return "Joué hier" end
	return ("Joué il y a %d jours"):format(days)
end










local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

local CARD = {}

function CARD:Init()
	self:SetCursor("hand")
	self:SetTall(S(92))
	self.m_selected = false
	self.m_enabled = true
end

 
 
function CARD:SetEnabled(on) self.m_enabled = on ~= false self:SetCursor(self.m_enabled and "hand" or "no") end
function CARD:IsEnabled() return self.m_enabled end
function CARD:DoClick() end
function CARD:OnMousePressed(code)
	if code == MOUSE_LEFT and self.m_enabled then self:DoClick() end
end

function CARD:Paint(w, h)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and self:IsEnabled() and 1 or 0, MRP.Speed.Fast)
	local r = S(MRP.Radius.LG)
	local pad = S(SP.MD)
	local av = h - pad * 2

	if self.m_free then
		MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin),
			MRP.Mix(MRP.Color.BorderStrong, MRP.Color.Text, hover * 0.5))
		MRP.Draw.Circle(pad + av / 2, h / 2, av / 2, MRP.Color.ControlBg)
		local s = S(26)
		MRP.Icon("plus", pad + (av - s) / 2, (h - s) / 2, s,
			self:IsEnabled() and MRP.Color.Text or MRP.Color.TextDisabled)
		local titleCol = self:IsEnabled() and MRP.Color.TextSoft or MRP.Color.TextDisabled
		local tx = pad + av + S(SP.MD)
		if self.m_sub then
			 
			local room = w - tx - pad - MRP.TextWidth(self.m_right or "", MRP.Font.Small) - S(SP.MD)
			MRP.Draw.Text(MRP.Truncate(self.m_title, MRP.Font.Title, room), MRP.Font.Title, tx, h / 2 - S(2),
				titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Text(MRP.Truncate(self.m_sub, MRP.Font.Small, room), MRP.Font.Small, tx, h / 2 + S(2),
				MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		else
			MRP.Draw.Text(self.m_title, MRP.Font.Title, tx, h / 2, titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		MRP.Draw.Text(self.m_right or "", MRP.Font.Small, w - pad, h / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		return
	end

	 
	 
	local card = vif("CardBegin", self, w, h, { selected = self.m_selected, muted = not self:IsEnabled() })
	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover))
		if self.m_selected then
			MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.Text)
		end
	end

	MRP.Draw.Circle(pad + av / 2, h / 2, av / 2, MRP.Color.ControlBgHover)
	MRP.Draw.Text(self.m_initials or "", MRP.Font.H3, pad + av / 2, h / 2, MRP.Color.TextSoft,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local tx = pad + av + S(SP.MD)
	local rightW = MRP.TextWidth(self.m_right or "", MRP.Font.Title) + S(SP.MD)
	local room = w - tx - pad - rightW

	MRP.Draw.Text(MRP.Truncate(self.m_title, MRP.Font.Title, room), MRP.Font.Title, tx, h / 2 - S(2),
		MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	MRP.Draw.Text(MRP.Truncate(self.m_sub or "", MRP.Font.Small, room), MRP.Font.Small, tx, h / 2 + S(2),
		MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text(self.m_right or "", MRP.Font.Title, w - pad, h / 2, MRP.Color.Text,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	vif("CardEnd", self, card)
end

vgui.Register("MRPCharPick", CARD, "Panel")

function Screen.ShowSelect(selectId)
	local list = MRP_Char.ClientList
	if not list then return end
	if not Screen.IsOpen() then build() end
	clearSide()
	if Screen.compact then Screen.compact = false Screen.root:InvalidateLayout(true) end
	local side = Screen.side

	Screen.back:SetVisible(list.current ~= 0)
	Screen.root:InvalidateLayout()

	local n, max = #list.chars, list.max
	local free = math.max(0, max - n)

	label(side, "Choisis ton personnage", "Display")
	label(side, ("%d personnage%s, %d place%s libre%s. Chacun garde son argent, ses biens et son permis.")
		:format(n, n > 1 and "s" or "", free, free > 1 and "s" or "", free > 1 and "s" or ""),
		"BodyLarge", MRP.Color.TextSoft)
	spacer(side, SP.LG)

	local chosen = selectId or Screen.selected or (list.current ~= 0 and list.current) or (list.chars[1] and list.chars[1].id)
	local byId = {}
	for _, c in ipairs(list.chars) do byId[c.id] = c end
	if not byId[chosen] then chosen = list.chars[1] and list.chars[1].id end
	Screen.selected = chosen

	 
	 
	local row = vgui.Create("Panel", side)
	row:Dock(BOTTOM)
	row:DockMargin(0, S(SP.MD), 0, 0)
	row:SetTall(S(60))

	local del = button(row, "", "danger", "trash")
	del:Dock(RIGHT)
	del:SetWide(S(60))
	del:DockMargin(S(SP.SM), 0, 0, 0)
	del:MRPTooltip("Supprimer ce personnage")

	local play = button(row, "Jouer", "primary", "play")
	play:Dock(FILL)

	 
	 
	if Screen.selectError and Screen.selectError ~= "" then
		local err = label(side, Screen.selectError, "Small", MRP.Color.Danger)
		err:Dock(BOTTOM)
		err:DockMargin(0, S(SP.SM), 0, 0)
	end

	local scroll = vgui.Create("MRPScrollPanel", side)
	scroll:Dock(FILL)

	local cards = {}

	local function select(id)
		Screen.selected = id
		local c = byId[id]
		if c then
			Screen.preview:SetFraming("corps")
			Screen.preview.mrpCharId = id      
			Screen.preview:SetCharacter(c.face, c.outfit)
			Screen.preview:SetHeight(c.height)
		end
		for _, card in ipairs(cards) do card.m_selected = card.m_charId == id end
		if Screen.refreshActions then Screen.refreshActions() end
	end

	for _, c in ipairs(list.chars) do
		local card = scroll:Add("MRPCharPick")
		card:Dock(TOP)
		card:SetTall(S(92))
		card:DockMargin(0, 0, 0, S(SP.SM))
		card.m_charId = c.id
		card.m_title = MRP_Char.FullName(c)
		card.m_initials = initials(c)
		card.m_sub = subline(c, list.current)
		card.m_right = money(c.wallet)
		card.DoClick = function() MRP.Play("Click") select(c.id) end
		cards[#cards + 1] = card
	end

	 
	if free > 0 then
		local slot = scroll:Add("MRPCharPick")
		slot:Dock(TOP)
		slot:SetTall(S(92))
		slot:DockMargin(0, 0, 0, S(SP.SM))
		slot.m_free = true
		slot.m_title = "Nouveau personnage"
		if n == 0 then slot.m_sub = "Créez votre premier personnage pour entrer en ville" end
		slot.m_right = list.canCreate and ("%d place%s libre%s"):format(free, free > 1 and "s" or "", free > 1 and "s" or "")
			or (list.reason or "")
		slot:SetEnabled(list.canCreate)
		slot.DoClick = function() Screen.ShowCreator(true) end
	end

	Screen.refreshActions = function()
		local id = Screen.selected
		local c = byId[id]
		play:SetEnabled(c ~= nil and id ~= list.current)
		play:SetLabel(id == list.current and "Déjà en jeu"
			or (c and ("Jouer avec " .. (c.firstname or "")) or "Jouer"))
		del:SetEnabled(c ~= nil)
	end
	play.DoClick = function()
		local id = Screen.selected
		if not byId[id] then return end
		play:SetLoading(true)
		Screen.selectError = nil
		Screen.pendingPlay = id
		Screen.playBtn = play
		timer.Create("MRP_Char.PlayWait", 15, 1, function()
			if not Screen.pendingPlay then return end
			Screen.pendingPlay = nil
			if IsValid(Screen.playBtn) then Screen.playBtn:SetLoading(false) end
			Screen.selectError = "Le serveur n'a pas répondu. Réessayez dans un instant."
			if Screen.IsOpen() and not Screen.draft then Screen.ShowSelect() end
		end)
		MRP_Char.RequestSelect(id)
	end
	del.DoClick = function()
		local c = byId[Screen.selected]
		if not c then return end
		MRP.Prompt("Supprimer " .. MRP_Char.FullName(c),
			"Son argent de poche et sa garde-robe sont perdus. Tapez son prénom pour confirmer.",
			function(value) MRP_Char.RequestDelete(c.id, value) end,
			{ placeholder = c.firstname })
	end

	 
	if n == 0 and free == 0 then
		local slot = scroll:Add("MRPPlaceholder")
		slot:SetIcon("user")
		slot:SetTitle("Aucun personnage")
		slot:SetText(list.reason ~= nil and list.reason ~= "" and list.reason or "Aucune place libre pour en créer un")
	end

	if chosen then select(chosen) else Screen.refreshActions() end
end

 
 
 

local STEPS = { "Identité", "Visage", "Tenue de départ" }

local function newDraft()
	return { step = 1, reached = 1, firstname = "", lastname = "", sex = "m", face = nil, outfit = {}, height = MRP_Char.Config.Height.Default.m }
end

local function facesOf(sex)
	local out = {}
	for _, id in ipairs(MRP_Char.FaceOrder) do
		if MRP_Char.Faces[id].sex == sex and (not MRP_Char.FaceAllowed or MRP_Char.FaceAllowed(id)) then out[#out + 1] = id end
	end
	return out
end

local function defaultOutfit(sex)
	return (MRP_Char.CleanStarterOutfit(sex, {}))
end

local function ensureDraft(d)
	 
	if #facesOf(d.sex) == 0 then d.sex = d.sex == "m" and "f" or "m" end
	local faces = facesOf(d.sex)
	if not table.HasValue(faces, d.face) then d.face = faces[1] end
	 
	if d.outfitSex ~= d.sex then
		d.outfit = defaultOutfit(d.sex)
		d.outfitSex = d.sex
	end
end

local stepBuilders = {}

 
 
 







local nameAsk = { seq = 0 }

 
local function pooled(name) return util.NetworkStringToID(name) ~= 0 end

local function askName(first, last, forced, cb)
	if not pooled("mrp_char.NameCheck") then return end
	nameAsk.seq = nameAsk.seq % 65535 + 1
	nameAsk.cb = { seq = nameAsk.seq, fn = cb }
	net.Start("mrp_char.NameCheck")
		net.WriteUInt(nameAsk.seq, 16)
		net.WriteUInt(forced and 1 or 0, 2)
		MRP.Net.WriteString(first or "", 64)
		MRP.Net.WriteString(last or "", 64)
	net.SendToServer()
end

net.Receive("mrp_char.NameCheck", function()
	local seq, ok = net.ReadUInt(16), net.ReadBool()
	local why = MRP.Net.ReadString(200)
	local cb = nameAsk.cb
	if cb and cb.seq == seq then
		nameAsk.cb = nil
		cb.fn(ok, why)
	end
end)

local function nameKey(d) return (d.firstname or "") .. "\n" .. (d.lastname or "") end

 
local function nameValid(d)
	if MRP_Char.CleanName(d.firstname) == nil or MRP_Char.CleanName(d.lastname) == nil then return false end
	local c = d.nameCheck
	return not (c and c.key == nameKey(d) and c.ok == false)
end

 
 
 
 
local function nameFields(body, d, refresh, forced)
	local serverErr

	local function schedule()
		local k = nameKey(d)
		if d.nameCheck and d.nameCheck.key == k then return end
		d.nameCheck = nil
		if IsValid(serverErr) then serverErr:SetText("") end
		if MRP_Char.CleanName(d.firstname) == nil or MRP_Char.CleanName(d.lastname) == nil then return end
		timer.Create("MRP_Char.NameCheck", 0.45, 1, function()
			if nameKey(d) ~= k then return end
			askName(d.firstname, d.lastname, forced, function(ok, why)
				if nameKey(d) ~= k then return end
				d.nameCheck = { key = k, ok = ok, why = why }
				if IsValid(serverErr) then serverErr:SetText(ok and "" or (why or "")) end
				refresh()
			end)
		end)
	end

	local function field(title, key)
		label(body, title, "Label", MRP.Color.TextSoft)
		local e = vgui.Create("MRPTextEntry", body)
		e:Dock(TOP)
		e:DockMargin(0, S(SP.XXS), 0, S(SP.SM))
		e:SetTall(S(46))
		e:SetValue(d[key])
		e:SetPlaceholder(title)
		local err = label(body, "", "Caption", MRP.Color.Danger)
		local function check()
			local v = e:GetValue()
			d[key] = v
			local _, why = MRP_Char.CleanName(v)
			err:SetText(v ~= "" and why or "")
			schedule()
			refresh()
		end
		e.OnChange = check
		e.OnValueChange = check
		return e
	end
	local first = field("Prénom", "firstname")
	field("Nom", "lastname")
	serverErr = label(body, "", "Small", MRP.Color.Danger)
	 
	 
	local c = d.nameCheck
	if c and c.key == nameKey(d) then
		serverErr:SetText(c.ok and "" or (c.why or ""))
	else
		schedule()
	end
	return first
end

 
stepBuilders[1] = function(body, d, refresh)
	label(body, "Qui êtes-vous ?", "H3")
	label(body, "Le nom se choisit ici, une fois pour toutes. Les autres ne le connaîtront que si vous le leur donnez.", "Small", MRP.Color.TextMuted)
	label(body, "Lettres seulement (accents, trait d'union et apostrophe acceptés). Un nom déjà porté par un autre personnage n'est pas disponible.",
		"Caption", MRP.Color.TextMuted)
	spacer(body, SP.MD)

	local first = nameFields(body, d, refresh, false)
	first:RequestFocus()

	spacer(body, SP.XS)
	label(body, "Sexe", "Label", MRP.Color.TextSoft)
	local row = vgui.Create("Panel", body)
	row:Dock(TOP)
	row:DockMargin(0, S(SP.XXS), 0, 0)
	row:SetTall(S(46))
	local function sexButton(text, sex, dock)
		local b = button(row, text, d.sex == sex and "primary" or "secondary")
		b:Dock(dock)
		b.DoClick = function()
			 
			if not d.heightSet then d.height = MRP_Char.Config.Height.Default[sex] end
			d.sex = sex
			ensureDraft(d)
			Screen.ShowCreator()
		end
		return b
	end
	local bm = sexButton("Homme", "m", LEFT)
	local bf = sexButton("Femme", "f", RIGHT)
	 
	 
	 
	row.PerformLayout = function(_, w)
		local half = math.floor((w - S(SP.XS)) / 2)
		bm:SetWide(half)
		bf:SetWide(half)
	end
	bm:SetEnabled(#facesOf("m") > 0)
	bf:SetEnabled(#facesOf("f") > 0)

	 
	spacer(body, SP.MD)
	local H = MRP_Char.Config.Height
	local htitle = label(body, "Taille : " .. MRP_Char.HeightText(d.height), "Label", MRP.Color.TextSoft)
	local slider = vgui.Create("MRPSlider", body)
	slider:Dock(TOP)
	slider:DockMargin(0, S(SP.XXS), 0, 0)
	slider:SetMin(H.Min)
	slider:SetMax(H.Max)
	slider:SetSuffix(" cm")
	slider:SetValue(d.height, true)
	slider.OnValueChanged = function(_, v)
		d.height, d.heightSet = v, true
		htitle:SetText("Taille : " .. MRP_Char.HeightText(v))
		if IsValid(Screen.preview) then Screen.preview:SetHeight(v) end
	end
	label(body, "De 1 m 50 à 1 m 90. C'est la taille que les autres verront en ville.", "Caption", MRP.Color.TextMuted)
end

 





local FACEPICK = {}






local PORTRAIT = 256
local portraits = {}           
local portraitFrame = 0

local function portraitFor(id)
	local p = portraits[id]
	if p and p.done then return p end
	if portraitFrame == FrameNumber() then return nil end    
	local f = MRP_Char.Faces[id]
	if not f then return nil end
	if not p then
		local name = "mrp_char_face_" .. id
		local rt = GetRenderTargetEx(name, PORTRAIT, PORTRAIT, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
			bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)
		local mat = CreateMaterial(name .. "_mat", "UnlitGeneric", {
			["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
		})
		p = { rt = rt, mat = mat }
		portraits[id] = p
	end
	portraitFrame = FrameNumber()
	 
	 
	local ent = ClientsideModel(f.model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end
	ent:SetNoDraw(true)
	MRP_Char.Apply(ent, id, (MRP_Char.CleanStarterOutfit(f.sex, {})))
	local seq = ent:LookupSequence("idle_all_01")
	if seq and seq >= 0 then ent:ResetSequence(seq) ent:SetCycle(0) end
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetupBones()
	local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
	local head = bone and ent:GetBonePosition(bone)
	if not head or head.z < 30 then head = Vector(0, 0, 65) end
	head = head + Vector(0, 0, 2.5)
	ent:SetEyeTarget(head + Vector(80, 0, 0))
	local eye = head + Vector(30, 0, 0)

	local clip = DisableClipping(true)
	render.PushRenderTarget(p.rt)
	local started = false
	 
	 
	render.SetWriteDepthToDestAlpha(false)
	local ok, err = pcall(function()
		render.OverrideAlphaWriteEnable(true, true)
		render.ClearDepth()
		render.Clear(0, 0, 0, 0)
		cam.Start3D(eye, (head - eye):Angle(), 20, 0, 0, PORTRAIT, PORTRAIT, 1, 400)
		started = true
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(head)
		 
		render.ResetModelLighting(0.4, 0.4, 0.43)
		render.SetModelLighting(BOX_FRONT, 0.95, 0.93, 0.9)
		render.SetModelLighting(BOX_TOP, 1, 0.98, 0.95)
		render.SetModelLighting(BOX_LEFT, 0.5, 0.5, 0.53)
		render.SetModelLighting(BOX_RIGHT, 0.5, 0.5, 0.53)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
		ent:DrawModel()
	end)
	render.SuppressEngineLighting(false)
	if started then cam.End3D() end
	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	DisableClipping(clip)
	ent:Remove()
	if not ok then ErrorNoHalt("[mrp_character] portrait : " .. tostring(err) .. "\n") return nil end
	p.done = true
	return p
end

function FACEPICK:Init()
	self:SetText("")
	self:SetCursor("hand")
end

function FACEPICK:Setup(id, n)
	self.id = id
	local f = MRP_Char.Faces[id]
	self.label = ("Visage %d"):format(n)
	self.sub = f.dark and "Peau foncée" or "Peau claire"
end

function FACEPICK:SetSelected(on) self.m_selected = on and true or false end


function FACEPICK:Paint(w, h)
	local r = S(MRP.Radius.LG)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local card = vif("CardBegin", self, w, h, { selected = self.m_selected })
	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, self.m_selected and 1 or hover))
		if self.m_selected then MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.Text) end
	end
	local p = self.id and portraitFor(self.id)
	if p then
		local iw, ih = w - S(8), h - S(48)
		local side = math.min(iw, ih)
		local popped = vif("PopBegin", self, "vifFace", self:IsHovered(), S(4) + iw / 2, S(4) + ih / 2, 0.06)
		surface.SetMaterial(p.mat)
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(S(4) + (iw - side) / 2, S(4) + (ih - side) / 2, side, side)
		if popped then vif("EndPress", true) end
	end
	local pad = S(SP.SM)
	local font = MRP.Font.CaptionStrong or MRP.Font.SmallStrong or MRP.Font.BodyStrong
	draw.SimpleText(self.label, font, pad, h - S(40), MRP.Color.Text)
	draw.SimpleText(self.m_selected and "Choisi" or self.sub, MRP.Font.Caption or MRP.Font.Small, pad, h - S(22),
		self.m_selected and MRP.Color.Success or MRP.Color.TextMuted)
	vif("CardEnd", self, card)
end

vgui.Register("MRPCharFacePick", FACEPICK, "DButton")

stepBuilders[2] = function(body, d, refresh)
	label(body, "Votre visage", "H3")
	label(body, "Le corps est le même pour tous : seul le visage change. Le teint de la peau suit le visage.", "Small", MRP.Color.TextMuted)
	spacer(body, SP.LG)

	local grid = vgui.Create("MRPGrid", body)
	grid:Dock(TOP)
	grid:SetColumns(4)
	grid:SetGap(SP.SM)
	grid:SetRowHeight(190)
	local cards = {}
	for i, id in ipairs(facesOf(d.sex)) do
		local c = vgui.Create("MRPCharFacePick", grid)
		c:Setup(id, i)
		c:SetSelected(id == d.face)
		c.DoClick = function()
			if MRP.Play then MRP.Play("Select") end
			d.face = id
			for _, o in ipairs(cards) do o:SetSelected(o.id == id) end
			Screen.preview:SetCharacter(d.face, d.outfit)
			refresh()
		end
		cards[#cards + 1] = c
	end
	 
	hook.Run("MRP_Char.CreatorFaceStep", body, d, refresh)
end

 






stepBuilders[3] = function(body, d, refresh)
	local scroll = vgui.Create("MRPScrollPanel", body)
	scroll:Dock(FILL)
	 
	if d.scroll3 then
		local want = d.scroll3
		timer.Simple(0, function()
			if IsValid(scroll) then scroll:GetVBar():SetScroll(want) end
		end)
	end
	local function rebuild()
		d.scroll3 = scroll:GetVBar():GetScroll()
		Screen.ShowCreator()
	end

	d.filters = d.filters or {}
	for _, slot in ipairs(MRP_Char.Slots) do
		local all = (MRP_Char.CreatorSkip or {})[slot] and {} or MRP_Char.CreatorItems(d.sex, slot)
		if #all > 0 then
			local block = scroll:Add("Panel")
			block:Dock(TOP)
			block:DockMargin(0, 0, 0, S(SP.LG))

			local head = vgui.Create("Panel", block)
			head:Dock(TOP)
			head:SetTall(S(34))
			local t = vgui.Create("MRPLabel", head)
			t:Dock(LEFT)
			t:SetRole("Title")
			t:SetText(MRP_Char.SlotLabel[slot])
			t:SetWide(S(160))

			 
			local types = {}
			for _, it in ipairs(all) do
				if not table.HasValue(types, it.type) then types[#types + 1] = it.type end
			end
			local filter = d.filters[slot]
			if #types > 1 then
				local combo = vgui.Create("MRPComboBox", head)
				combo:Dock(RIGHT)
				combo:SetWide(S(170))
				combo:AddChoice("Tous les types", false, not filter)
				for _, ty in ipairs(types) do combo:AddChoice(MRP_Char.TypeLabel[ty] or ty, ty, filter == ty) end
				 
				combo.OnSelect = function(_, _, data)
					d.filters[slot] = data or nil
					rebuild()
				end
			end

			local items = {}
			for _, it in ipairs(all) do
				if not filter or it.type == filter then items[#items + 1] = it end
			end
			 
			local choices = {}
			if not MRP_Char.Required[slot] then choices[1] = false end
			for _, it in ipairs(items) do choices[#choices + 1] = it end

			local grid = vgui.Create("MRPGrid", block)
			grid:Dock(TOP)
			grid:DockMargin(0, S(SP.XS), 0, 0)
			grid:SetMinColumn(150)
			grid:SetGap(SP.SM)
			grid:SetRowHeight(170)
			local cards = {}
			for _, it in ipairs(choices) do
				local c = vgui.Create("MRPCharThumb", grid)
				c:SetGarment(d.face, it or nil)
				c:SetCompact(true)
				c.itemId = it and it.id or nil
				c:SetSelected(c.itemId == d.outfit[slot])
				c.DoClick = function()
					if MRP.Play then MRP.Play("Select") end
					d.outfit[slot] = c.itemId
					for _, o in ipairs(cards) do o:SetSelected(o.itemId == d.outfit[slot]) end
					Screen.preview:SetCharacter(d.face, d.outfit)
				end
				cards[#cards + 1] = c
			end
			block:InvalidateLayout(true)
			block:SizeToChildren(false, true)
			 
			grid.PerformLayout = function(g, w, h)
				vgui.GetControlTable("MRPGrid").PerformLayout(g, w, h)
				block:SizeToChildren(false, true)
			end
		end
	end
end

local function stepValid(d, n)
	if n == 1 then return nameValid(d) end
	return d.face ~= nil
end

function Screen.ShowCreator(reset)
	local list = MRP_Char.ClientList
	if not Screen.IsOpen() then build() end
	if reset or not Screen.draft then Screen.draft = newDraft() end
	local d = Screen.draft
	ensureDraft(d)
	clearSide()
	local side = Screen.side

	Screen.back:SetVisible(list ~= nil and list.current ~= 0)
	Screen.root:InvalidateLayout()

	 
	local compact = d.step == 3
	if Screen.compact ~= compact then
		Screen.compact = compact
		Screen.root:InvalidateLayout(true)
	end
	label(side, "Nouveau personnage", compact and "H3" or "Display")
	if list and not compact then
		 
		 
		local h = tonumber(list.delayH)
		if h then
			if h > 0 then
				local txt = h == 24 and "par jour" or h == 1 and "par heure"
					or h % 24 == 0 and ("tous les %d jours"):format(h / 24)
					or ("toutes les %s heures"):format((tostring(math.Round(h, 1)):gsub("%.", ",")))
				label(side, ("Un nouveau personnage %s au plus"):format(txt), "Small", MRP.Color.TextMuted)
			end
		elseif list.creations and list.perWindow then
			label(side, ("Créations aujourd'hui : %d sur %d"):format(list.creations, list.perWindow), "Small", MRP.Color.TextMuted)
		end
	end
	 
	 
	 
	local blocked = list ~= nil and list.canCreate == false
	if blocked then
		label(side, list.reason ~= nil and list.reason ~= "" and list.reason or "Vous ne pouvez pas créer de personnage pour le moment.",
			"Small", MRP.Color.Danger)
	end
	spacer(side, compact and SP.XS or SP.MD)

	local steps = vgui.Create("MRPSteps", side)
	steps:Dock(TOP)
	steps:SetTall(S(36))
	steps:SetCount(#STEPS)
	steps:SetActive(d.step)
	steps:SetReached(d.reached)
	steps.OnStepClicked = function(_, n)
		if n <= d.reached then d.step = n Screen.ShowCreator() end
	end
	local stepName = vgui.Create("MRPLabel", side)
	stepName:Dock(TOP)
	stepName:SetRole("Caption")
	stepName:SetColor(MRP.Color.TextMuted)
	stepName:SetText(("Étape %d sur %d : %s"):format(d.step, #STEPS, STEPS[d.step])
		.. (compact and ", offerte. Le reste s'achète en boutique." or ""))
	spacer(side, compact and SP.XS or SP.MD)

	 
	local nav = vgui.Create("Panel", side)
	nav:Dock(BOTTOM)
	nav:SetTall(S(48))
	nav:DockMargin(0, S(SP.SM), 0, 0)
	local back = button(nav, d.step == 1 and "Annuler" or "Retour", "ghost")
	back:Dock(LEFT)
	back:SetWide(S(150))
	local last = d.step == #STEPS
	local fwd = button(nav, last and "Créer" or "Suivant", "primary", last and "check" or nil)
	fwd:Dock(RIGHT)
	fwd:SetWide(S(200))

	 
	 
	if Screen.createError and Screen.createError ~= "" then
		local err = label(side, Screen.createError, "Small", MRP.Color.Danger)
		err:Dock(BOTTOM)
		err:DockMargin(0, S(SP.SM), 0, 0)
	end

	 
	 
	 
	local body
	if d.step == 3 then
		body = vgui.Create("Panel", side)
		body:Dock(FILL)
	else
		local scroll = vgui.Create("MRPScrollPanel", side)
		scroll:Dock(FILL)
		body = scroll:GetCanvas()
	end

	local function refresh()
		fwd:SetEnabled(stepValid(d, d.step) and not (last and blocked))
	end
	stepBuilders[d.step](body, d, refresh)
	refresh()

	back.DoClick = function()
		if d.step == 1 then
			Screen.draft = nil
			if list and #list.chars > 0 then Screen.ShowSelect() else Screen.ShowCreator(true) end
			return
		end
		d.step = d.step - 1
		Screen.ShowCreator()
	end
	fwd.DoClick = function()
		if not stepValid(d, d.step) then return end
		if not last then
			d.scroll3 = nil
			d.step = d.step + 1
			d.reached = math.max(d.reached, d.step)
			Screen.ShowCreator()
			return
		end
		fwd:SetLoading(true)
		Screen.createError = nil
		Screen.pendingCreate = true
		Screen.createBtn = fwd
		 
		timer.Create("MRP_Char.CreateWait", 15, 1, function()
			if not Screen.pendingCreate then return end
			Screen.pendingCreate = nil
			if IsValid(Screen.createBtn) then Screen.createBtn:SetLoading(false) end
			Screen.createError = "Le serveur n'a pas répondu. Réessayez dans un instant."
			if Screen.IsOpen() and Screen.draft then Screen.ShowCreator() end
		end)
		local payload = { firstname = d.firstname, lastname = d.lastname, sex = d.sex, face = d.face, outfit = d.outfit, height = d.height }
		 
		hook.Run("MRP_Char.CreatePayload", payload, d)
		net.Start("mrp_char.Create")
			MRP.Net.WriteTable(payload)
		net.SendToServer()
	end

	 
	Screen.preview:SetFraming(d.step == 2 and "visage" or "corps")
	Screen.preview.mrpCharId = nil           
	Screen.preview:SetCharacter(d.face, d.outfit)
	Screen.preview:SetHeight(d.height)
end

 
 
 







local Forced = {}

local function closeForced()
	Forced.active = false
	timer.Remove("MRP_Char.ForcedWait")
	if IsValid(Forced.frame) then Forced.frame:Remove() end
	Forced.frame = nil
end

local function openForced(t)
	Forced.active = true
	Forced.payload = t

	 
	if IsValid(Forced.frame) then
		timer.Remove("MRP_Char.ForcedWait")
		if IsValid(Forced.btn) then Forced.btn:SetLoading(false) end
		if IsValid(Forced.err) then Forced.err:SetText(t.error or "") end
		return
	end

	local d = { firstname = "", lastname = "" }
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Choisissez un nouveau nom")
	f:SetSubtitle("Demandé par l'équipe. Vous reprenez le jeu dès qu'il est validé.")
	f:SetClosable(false)
	f:SetSound(false)
	f:SetResponsiveSize(0.36, 0.62, 520, 560, 760, 780)
	Forced.frame = f

	local body = f.Body
	local old = ((t.firstname or "") .. " " .. (t.lastname or "")):Trim()
	label(body, ("Votre personnage %s doit changer de nom."):format(old ~= "" and old or ""), "BodyStrong")
	label(body, "Motif : " .. tostring(t.motif or MRP_Char.FORCE_MOTIF or ""), "Small", MRP.Color.TextSoft)
	label(body, "Lettres seulement (accents, trait d'union et apostrophe acceptés), un nom qu'aucun autre personnage ne porte.",
		"Caption", MRP.Color.TextMuted)
	spacer(body, SP.MD)

	local btn = button(body, "Valider ce nom", "primary", "check")
	btn:Dock(BOTTOM)
	btn:SetTall(S(48))
	btn:DockMargin(0, S(SP.SM), 0, 0)
	Forced.btn = btn

	local function refresh()
		if IsValid(btn) then btn:SetEnabled(nameValid(d)) end
	end
	local first = nameFields(body, d, refresh, true)
	Forced.err = label(body, t.error or "", "Small", MRP.Color.Danger)
	refresh()

	btn.DoClick = function()
		if not nameValid(d) or not pooled("mrp_char.ForceNameSubmit") then return end
		btn:SetLoading(true)
		if IsValid(Forced.err) then Forced.err:SetText("") end
		net.Start("mrp_char.ForceNameSubmit")
			MRP.Net.WriteString(d.firstname or "", 64)
			MRP.Net.WriteString(d.lastname or "", 64)
		net.SendToServer()
		 
		timer.Create("MRP_Char.ForcedWait", 10, 1, function()
			if IsValid(btn) then btn:SetLoading(false) end
			if IsValid(Forced.err) then Forced.err:SetText("Le serveur n'a pas répondu. Réessayez dans un instant.") end
		end)
	end

	 
	local base = f.OnRemove
	f.OnRemove = function(self)
		if base then base(self) end
		if not Forced.active then return end
		timer.Simple(1, function()
			if Forced.active and not IsValid(Forced.frame) and Forced.payload then openForced(Forced.payload) end
		end)
	end

	f:Open()
	first:RequestFocus()
end

net.Receive("mrp_char.ForceName", function()
	local t = MRP.Net.ReadTable(4000)
	if not istable(t) then return end
	if t.open then openForced(t) else closeForced() end
end)

 
 
 

hook.Add("MRP_Char.Result", "MRP_Char.Screen", function(ok, msg)
	if Screen.pendingCreate then
		Screen.pendingCreate = nil
		timer.Remove("MRP_Char.CreateWait")
		if IsValid(Screen.createBtn) then Screen.createBtn:SetLoading(false) end
		Screen.createError = (not ok) and msg or nil
		if ok then Screen.draft = nil Screen.afterCreate = true
		elseif Screen.IsOpen() and Screen.draft then Screen.ShowCreator() end
	end
	if Screen.pendingPlay then
		Screen.pendingPlay = nil
		timer.Remove("MRP_Char.PlayWait")
		if IsValid(Screen.playBtn) then Screen.playBtn:SetLoading(false) end
		Screen.selectError = (not ok) and msg or nil
		if ok then Screen.Close() return end
		if Screen.IsOpen() and not Screen.draft then Screen.ShowSelect() end
	end
end)

hook.Add("MRP_Char.ListUpdated", "MRP_Char.Screen", function(list)
	if Screen.IsOpen() then
		if Screen.afterCreate then
			 
			Screen.afterCreate = nil
			local newest = list.chars[#list.chars]
			Screen.ShowSelect(newest and newest.id)
		elseif not Screen.draft then
			Screen.ShowSelect()
		else
			Screen.ShowCreator()    
		end
		return
	end
	 
	if list.current == 0 and not Screen.openedOnce then
		Screen.openedOnce = true
		local function open()
			if MRP_Intro and MRP_Intro.Playing and MRP_Intro.Playing() then
				timer.Simple(1, open)
				return
			end
			if #list.chars == 0 then Screen.ShowCreator(true) else Screen.ShowSelect() end
		end
		open()
	end
end)

function Screen.Open()
	net.Start("mrp_char.Ask") net.SendToServer()
	if MRP_Char.ClientList then Screen.ShowSelect() end
end

 
 
 
concommand.Add("mrp_personnages", function() Screen.Open() end)
 
net.Receive("mrp_char.OpenScreen", function() Screen.ShowSelect() end)

 
 
local function registerSelector()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end
	MRP.Vendor.Register("characters", { label = "Personnages", icon = "users", defaultTitle = "Changer de personnage", robbable = false })
end
registerSelector()
hook.Add("MRP.VendorLoaded", "MRP_Char.Selector", registerSelector)
concommand.Add("mrp_createur", function()
	net.Start("mrp_char.Ask") net.SendToServer()
	Screen.ShowCreator(true)
end)


-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_chat.lua























local T = MRP.Chat
local S = MRP.S
local Draw = MRP.Draw

local RECT_KEY = "mrp_chat.rect"

 
 
 

local function readRect()
	local raw = MRP.Recall.Get(RECT_KEY)
	local x, y, w, h

	if isstring(raw) then
		x, y, w, h = string.match(raw, "^([%d%.]+);([%d%.]+);([%d%.]+);([%d%.]+)$")
	end

	x, y, w, h = tonumber(x) or T.X, tonumber(y) or T.Y, tonumber(w) or T.W, tonumber(h) or T.H

	local sw, sh = ScrW(), ScrH()
	local pw = math.Clamp(math.floor(w * sw), S(T.MinW), sw)
	local ph = math.Clamp(math.floor(h * sh), S(T.MinH), sh)

	return math.Clamp(math.floor(x * sw), 0, sw - pw), math.Clamp(math.floor(y * sh), 0, sh - ph), pw, ph
end

local function saveRect(panel)
	local x, y = panel:GetPos()
	local w, h = panel:GetSize()
	local sw, sh = ScrW(), ScrH()

	MRP.Recall.Set(RECT_KEY, ("%.4f;%.4f;%.4f;%.4f"):format(x / sw, y / sh, w / sw, h / sh))
end

function MRP_Chat.ResetRect()
	MRP.Recall.Forget(RECT_KEY)

	local box = MRP_Chat.Box
	if IsValid(box) then
		box:SetPos(readRect())
		box:SetSize(select(3, readRect()))
	end
end

 
 
 

function MRP_Chat.Modes()
	local out = {}

	for _, m in ipairs(MRP_Chat.Config.Modes) do
		if MRP_Chat.ModeAvailable(m) then out[#out + 1] = m end
	end

	return out
end

 
 
 

 
 
 
function MRP_Chat.Send(text, mode, teamOnly)
	text = string.Trim(text or "")
	if text == "" then return end

	local first = string.sub(text, 1, 1)

	if mode and mode.prefix ~= "" and first ~= "/" and first ~= "!" then
		text = mode.prefix .. text
	end

	net.Start("mrp_chat.Say")
		net.WriteBool(teamOnly and true or false)
		MRP.Net.WriteString(text, MRP_Chat.Config.HardMax * 4)
	net.SendToServer()
end

local typingSent, typingWanted, typingLast = false, false, 0

local function flushTyping()
	if typingWanted == typingSent then return end

	typingSent = typingWanted
	typingLast = RealTime()

	net.Start("mrp_chat.Typing")
		net.WriteBool(typingSent)
	net.SendToServer()
end

 
function MRP_Chat.SendTyping(state)
	typingWanted = state and true or false

	local wait = T.TypingRate - (RealTime() - typingLast)

	if wait <= 0 then
		flushTyping()
	else
		timer.Create("MRP_Chat.Typing", wait + 0.01, 1, flushTyping)
	end
end







timer.Create("MRP_Chat.TypingSync", 1, 0, function()
	local open = MRP_Chat.IsOpen and MRP_Chat.IsOpen() or false

	if open ~= typingWanted then MRP_Chat.SendTyping(open) end
end)

 
 
 
 
 
 

local function iconButton(parent, icon, tip, onClick)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.m_icon = icon
	b.DoClick = function()
		MRP.Play("Click")
		onClick()
	end

	if tip then b:MRPTooltip(tip) end

	b.Paint = function(pnl, w, h)
		local hover = MRP.Motion(pnl, "hover", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
		local s = math.floor(math.min(w, h) * 0.5)

		if hover > 0.01 then
			Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Alpha(T.RaiseHover, T.RaiseHover.a * hover))
		end

		MRP.Icon(pnl.m_icon, (w - s) / 2, (h - s) / 2, s, MRP.Mix(T.Muted, T.Text, hover))
	end

	return b
end

 
 
 

local SUGG = {}

function SUGG:Init()
	self.offset = 0
	self:SetMouseInputEnabled(true)
	self:SetCursor("hand")
end

function SUGG:Rows()
	local entry = self.Entry
	if not IsValid(entry) then return {}, 0 end
	return entry:Suggestions()
end

 
function SUGG:WantedHeight()
	local list = self:Rows()
	if #list == 0 then return 0 end

	return math.min(#list, T.SuggestMax) * S(T.Suggest) + S(T.Pad)
end

function SUGG:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local _, my = self:CursorPos()
	local i = math.floor((my - S(T.Pad) / 2) / S(T.Suggest)) + 1 + self.offset

	if IsValid(self.Entry) then
		self.Entry:Accept(i)
		self.Entry:Focus()
	end
end

function SUGG:OnMouseWheeled(d)
	local list = self:Rows()
	self.offset = math.Clamp(self.offset - d, 0, math.max(0, #list - T.SuggestMax))
	return true
end

function SUGG:Paint(w, h)
	local list, sel = self:Rows()
	if #list == 0 then return end

	 
	if sel > 0 then
		if sel <= self.offset then self.offset = sel - 1 end
		if sel > self.offset + T.SuggestMax then self.offset = sel - T.SuggestMax end
	end

	self.offset = math.Clamp(self.offset, 0, math.max(0, #list - T.SuggestMax))

	local r = S(MRP.Radius.MD)
	local rowH = S(T.Suggest)
	local pad = S(T.Pad)
	local is = math.floor(rowH * 0.55)

	Draw.RoundedBox(0, 0, w, h, r, T.Raise)
	Draw.Outline(0, 0, w, h, r, 1, T.Edge)

	local _, my = self:CursorPos()
	local hovered = self:IsHovered() and (math.floor((my - pad / 2) / rowH) + 1 + self.offset) or 0

	for row = 1, math.min(#list, T.SuggestMax) do
		local i = row + self.offset
		local s = list[i]
		if not s then break end

		local y = pad / 2 + (row - 1) * rowH

		if (i == sel or i == hovered) and not s.hint then
			Draw.RoundedBox(S(4), y, w - S(8), rowH, S(MRP.Radius.SM), T.RaiseHover)
		end

		local x = pad

		if s.mat then
			surface.SetMaterial(s.mat)
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(x, y + (rowH - is) / 2, is, is)
			x = x + is + S(8)
		elseif s.icon then
			MRP.Icon(s.icon, x, y + (rowH - is) / 2, is, s.hint and T.Muted or T.Link)
			x = x + is + S(8)
		end

		local font = MRP.Font.HudStrong
		local col = s.hint and T.Soft or (s.col and Color(s.col.r, s.col.g, s.col.b) or T.Text)
		local lw = MRP.TextWidth(s.label, font)

		Draw.Text(MRP.Truncate(s.label, font, w - x - pad), font, x, y + rowH / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if s.desc and s.desc ~= "" then
			local dx = x + lw + S(12)
			local room = w - dx - pad

			if room > S(40) then
				Draw.Text(MRP.Truncate(s.desc, MRP.Font.HudText, room), MRP.Font.HudText, dx, y + rowH / 2,
					T.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end
end

vgui.Register("MRPChatSuggest", SUGG, "Panel")

 
 
 

local BOX = {}

function BOX:Init()
	self.open = false
	self.frac = 0
	self.teamOnly = false
	self.mode = MRP_Chat.Modes()[1]
	self.hearNext = 0

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetZPos(-10)

	self.Log = vgui.Create("MRPChatLog", self)
	MRP_Chat.Log = self.Log

	local box = self

	 
	self.SettingsBtn = iconButton(self, "settings", "Réglages du tchat", function() MRP_Chat.OpenSettings() end)
	self.CloseBtn = iconButton(self, "close", "Fermer (Échap)", function() box:Close() end)

	 
	self.ModeBtn = vgui.Create("DButton", self)
	self.ModeBtn:SetText("")
	self.ModeBtn:MRPTooltip("Mode d'envoi (Tab pour changer)")
	self.ModeBtn.DoClick = function() box:OpenModeMenu() end
	self.ModeBtn.Paint = function(pnl, w, h) box:PaintMode(pnl, w, h) end

	 
	self.Entry = vgui.Create("MRPChatEntry", self)
	self.Entry.OnSubmit = function(_, text) box:Submit(text) end
	self.Entry.OnTab = function(_, dir) box:CycleMode(dir) end
	self.Entry.OnEscape = function() box:Close() end
	self.Entry.OnChange = function(_, text)
		hook.Run("ChatTextChanged", text)
		box.hearNext = 0
	end

	self.EmojiBtn = iconButton(self, "smiley", "Emojis", function() box:ToggleEmoji() end)

	self.SendBtn = vgui.Create("DButton", self)
	self.SendBtn:SetText("")
	self.SendBtn:MRPTooltip("Envoyer (Entrée)")
	self.SendBtn.DoClick = function() box.Entry:Submit() end
	self.SendBtn.Paint = function(pnl, w, h) box:PaintSend(pnl, w, h) end

	self.Sugg = vgui.Create("MRPChatSuggest", self)
	self.Sugg.Entry = self.Entry

	self.chrome = { self.SettingsBtn, self.CloseBtn, self.ModeBtn, self.Entry, self.EmojiBtn, self.SendBtn, self.Sugg }

	self:SetChromeVisible(false)
	self:ApplyMode()
end

function BOX:SetChromeVisible(on)
	for _, p in ipairs(self.chrome) do p:SetVisible(on) end

	if not on and IsValid(self.Picker) then self.Picker:Remove() end
end

 
 
 

function BOX:Geometry()
	local w, h = self:GetSize()
	local pad = S(T.Pad)
	local head = S(T.Header)
	local entryH = S(T.Entry)
	local hearH = S(T.Hear)

	local entryY = h - pad - entryH
	local logY = head
	local logH = entryY - hearH - logY

	return pad, head, entryH, hearH, entryY, logY, logH
end

function BOX:PerformLayout(w, h)
	local pad, head, entryH, hearH, entryY, logY, logH = self:Geometry()

	self.Log:SetPos(0, logY)
	self.Log:SetSize(w, logH)

	local hb = head - S(8)
	self.CloseBtn:SetSize(hb, hb)
	self.CloseBtn:SetPos(w - pad - hb + S(4), (head - hb) / 2)
	self.SettingsBtn:SetSize(hb, hb)
	self.SettingsBtn:SetPos(w - pad - hb * 2 + S(2), (head - hb) / 2)

	 
	local modeW = self:ModeWidth()

	self.ModeBtn:SetPos(pad, entryY)
	self.ModeBtn:SetSize(modeW, entryH)

	self.SendBtn:SetSize(entryH, entryH)
	self.SendBtn:SetPos(w - pad - entryH, entryY)

	self.EmojiBtn:SetSize(entryH, entryH)
	self.EmojiBtn:SetPos(w - pad - entryH * 2 - S(4), entryY)
	self.EmojiBtn:SetVisible(self.open and MRP_Chat.Setting("emojis", true) and #MRP_Chat.EmojiList > 0)

	local ex = pad + modeW + S(6)
	local er = self.EmojiBtn:IsVisible() and (w - pad - entryH * 2 - S(10)) or (w - pad - entryH - S(6))

	self.Entry:SetPos(ex, entryY)
	self.Entry:SetSize(er - ex, entryH)

	self:LayoutSuggest()

	if IsValid(self.Picker) then self:PlacePicker() end
end

function BOX:LayoutSuggest()
	local pad, _, _, _, entryY = self:Geometry()
	local sh = self.Sugg:WantedHeight()

	self.Sugg:SetVisible(self.open and sh > 0)
	self.Sugg:SetSize(self:GetWide() - pad * 2, sh)
	self.Sugg:SetPos(pad, entryY - sh - S(4))
end

 
 
 

function BOX:ModeWidth()
	local m = self.mode
	if not m then return S(40) end

	local font = MRP.Font.HudStrong
	return S(T.Pad) * 2 + S(16) + S(6) + MRP.TextWidth(m.label, font) + S(14)
end

function BOX:ApplyMode()
	local m = self.mode

	if self.teamOnly and (not m or m.id == "local") then
		self.Entry:SetPlaceholder("Message à votre équipe…")
	elseif m and m.id ~= "local" then
		self.Entry:SetPlaceholder(m.label .. "…")
	else
		self.Entry:SetPlaceholder("Écrire un message…")
	end

	self.hearNext = 0
	self:InvalidateLayout()
end

function BOX:SetMode(m)
	self.mode = m
	self:ApplyMode()
end

function BOX:CycleMode(dir)
	local modes = MRP_Chat.Modes()
	if #modes < 2 then return end

	local i = 1
	for k, m in ipairs(modes) do
		if m == self.mode then i = k break end
	end

	i = (i - 1 + (dir or 1)) % #modes + 1

	MRP.Play("Tab")
	self:SetMode(modes[i])
end

function BOX:OpenModeMenu()
	local items = {}
	local box = self

	for _, m in ipairs(MRP_Chat.Modes()) do
		items[#items + 1] = {
			label = m.label .. (m.prefix ~= "" and ("   " .. string.Trim(m.prefix)) or ""),
			icon = m == self.mode and "check" or m.icon,
			onClick = function()
				box:SetMode(m)
				box.Entry:Focus()
			end,
		}
	end

	local x, y = self.ModeBtn:LocalToScreen(0, 0)
	local menu = MRP.Menu(items, x, y)

	 
	 
	if IsValid(menu) then
		timer.Simple(0, function()
			if IsValid(menu) then menu:SetPos(x, math.max(0, y - menu:GetTall() - S(4))) end
		end)
	end
end

function BOX:PaintMode(pnl, w, h)
	local m = self.mode
	if not m then return end

	local hover = MRP.Motion(pnl, "hover", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = S(MRP.Radius.MD)
	local is = S(16)
	local pad = S(T.Pad)

	Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(T.Raise, T.RaiseHover, hover))

	local col = m.id == "local" and T.Soft or T.Link

	MRP.Icon(m.icon, pad, (h - is) / 2, is, col)
	Draw.Text(m.label, MRP.Font.HudStrong, pad + is + S(6), h / 2, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local cs = S(10)
	MRP.Icon("chevronup", w - pad - cs + S(4), (h - cs) / 2, cs, T.Muted)
end

 
function BOX:PaintSend(pnl, w, h)
	local hover = MRP.Motion(pnl, "hover", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = S(MRP.Radius.MD)
	local s = math.floor(h * 0.42)

	Draw.GradientRounded(0, 0, w, h, r, MRP.Grad.Brand)

	if hover > 0.01 then
		Draw.RoundedBox(0, 0, w, h, r, Color(255, 255, 255, 28 * hover))
	end

	MRP.Icon("arrowright", (w - s) / 2, (h - s) / 2, s, MRP.Color.OverlayInk)
end

 
 
 

function BOX:PlacePicker()
	local p = self.Picker
	local pad, _, _, _, entryY = self:Geometry()

	p:SizeToGrid()
	p:SetPos(math.max(pad, self:GetWide() - pad - p:GetWide()), math.max(S(T.Header), entryY - p:GetTall() - S(4)))
end

function BOX:ToggleEmoji()
	if IsValid(self.Picker) then
		self.Picker:Remove()
		return
	end

	local p = vgui.Create("MRPChatEmoji", self)
	self.Picker = p

	local box = self
	p.OnPick = function(_, name)
		local text = box.Entry:GetText()
		local sep = (text ~= "" and not string.find(text, "%s$")) and " " or ""

		box.Entry:SetText(text .. sep .. ":" .. name .. ": ")
		box.Entry:Focus()

		 
		if not input.IsShiftDown() then p:Remove() end
	end

	self:PlacePicker()
	self.Entry:Focus()
end

 
 
 

function BOX:IsOpen()
	return self.open
end

function BOX:Open(teamOnly)
	if self.open then return end

	self.open = true
	self.teamOnly = teamOnly and true or false

	 
	 
	 
	if self.teamOnly then
		local modes = MRP_Chat.Modes()

		for _, want in ipairs({ "o", "g" }) do
			for _, m in ipairs(modes) do
				if m.id == want then
					self.mode = m
					self.teamOnly = false
					break
				end
			end

			if not self.teamOnly then break end
		end
	else
		 
		 
		self.mode = MRP_Chat.Modes()[1]
	end

	self:ApplyMode()

	self:MakePopup()
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(true)

	self:SetChromeVisible(true)
	self:InvalidateLayout(true)

	self.Log:SetLive(false)

	self.Entry:Guard()
	self.Entry:Focus()

	 
	MRP_Chat.SendTyping(true)
	hook.Run("StartChat", teamOnly and true or false)
end

function BOX:Close()
	if not self.open then return end

	self.open = false

	MRP.CloseMenu()

	if MRP_Chat.Pref("clear_close") == 1 then self.Entry:SetText("") end

	self.Entry:ClearSuggestions()
	self.Entry.Field:KillFocus()

	self:SetChromeVisible(false)
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	self.Log:SetLive(true)
	self.dragging, self.resizing = nil, nil
	self:MouseCapture(false)

	 
	 
	MRP_Chat.SendTyping(false)
	hook.Run("FinishChat")
end

function BOX:Submit(text)
	if text ~= "" then
		MRP_Chat.Send(text, self.mode, self.teamOnly)
	end

	self:Close()
end

 
 
 

function BOX:InGrip(mx, my)
	local g = S(T.Grip)
	return mx >= self:GetWide() - g and my >= self:GetTall() - g
end

function BOX:OnMousePressed(code)
	if not self.open or code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()

	if self:InGrip(mx, my) then
		self.resizing = { w = self:GetWide() - mx, h = self:GetTall() - my }
	elseif my <= S(T.Header) then
		self.dragging = { x = mx, y = my }
	else
		return
	end

	self:MouseCapture(true)
end

function BOX:OnMouseReleased(code)
	if code ~= MOUSE_LEFT then return end

	if self.dragging or self.resizing then
		self.dragging, self.resizing = nil, nil
		self:MouseCapture(false)
		saveRect(self)
	end
end

function BOX:Think()
	local target = self.open and 1 or 0
	self.frac = MRP.Approach(self.frac, target, MRP.Speed.Fast)

	local alpha = 255 * self.frac
	for _, p in ipairs(self.chrome) do
		if p:IsVisible() then p:SetAlpha(alpha) end
	end

	 
	local me = LocalPlayer()
	local alive = IsValid(me) and me:Alive()

	if self.wasAlive and not alive and MRP_Chat.Setting("clear_on_death", false) then
		self.Entry:SetText("")
		self:Close()
	end

	self.wasAlive = alive

	if not self.open then return end

	









	if (self.nextFocusCheck or 0) < RealTime() and not input.IsMouseDown(MOUSE_LEFT) and not input.IsMouseDown(MOUSE_RIGHT) then
		self.nextFocusCheck = RealTime() + 0.15

		local kf = vgui.GetKeyboardFocus()
		local lost = not IsValid(kf)
			or ((kf == self or kf:HasParent(self)) and kf:GetClassName() ~= "TextEntry")

		if lost and not self.dragging and not self.resizing then
			self:MoveToFront()
			self:SetKeyboardInputEnabled(true)
			self.Entry:Focus()
		end
	end

	local sw, sh = ScrW(), ScrH()
	local mx, my = gui.MouseX(), gui.MouseY()

	if self.dragging then
		local x = math.Clamp(mx - self.dragging.x, 0, sw - self:GetWide())
		local y = math.Clamp(my - self.dragging.y, 0, sh - self:GetTall())
		self:SetPos(x, y)
	elseif self.resizing then
		local x, y = self:GetPos()
		local w = math.Clamp(mx - x + self.resizing.w, S(T.MinW), sw - x)
		local h = math.Clamp(my - y + self.resizing.h, S(T.MinH), sh - y)
		self:SetSize(w, h)
	else
		local lx, ly = self:CursorPos()

		if self:InGrip(lx, ly) then
			self:SetCursor("sizenwse")
		elseif ly <= S(T.Header) and ly >= 0 then
			self:SetCursor("sizeall")
		else
			self:SetCursor("arrow")
		end
	end

	 
	if self.Sugg:GetTall() ~= self.Sugg:WantedHeight() or self.Sugg:IsVisible() ~= (self.Sugg:WantedHeight() > 0) then
		self:LayoutSuggest()
	end

	 
	if RealTime() >= self.hearNext then
		self.hearNext = RealTime() + 0.25
		self.hearing = MRP_Chat.Hearing(self.Entry:GetText(), self.mode)
	end
end

 
 
 

function BOX:Paint(w, h)
	local f = self.frac
	if f <= 0.01 then return end

	local r = S(T.Radius)
	local bg = MRP_Chat.Pref("bg") / 100
	local pad, head, entryH, hearH, entryY = self:Geometry()

	Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(T.Bg, T.Bg.a * f * bg))
	Draw.Outline(0, 0, w, h, r, 1, MRP.Alpha(T.Edge, T.Edge.a * f))

	 
	local title = MRP_Chat.Setting("title", "Tchat")
	Draw.Text(title ~= "" and title or "Tchat", MRP.Font.HudTitle, pad + S(2), head / 2,
		MRP.Alpha(T.Text, 255 * f), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	surface.SetDrawColor(T.Edge.r, T.Edge.g, T.Edge.b, T.Edge.a * f)
	surface.DrawRect(pad, head - 1, w - pad * 2, 1)

	 
	local hear = self.hearing

	if hear and not self.Sugg:IsVisible() then
		local is = S(14)
		local y = entryY - hearH / 2 - S(2)

		MRP.Icon(hear.icon, pad + S(2), y - is / 2, is, MRP.Alpha(hear.col, 255 * f))
		Draw.Text(MRP.Truncate(hear.text, MRP.Font.HudText, w - pad * 2 - is - S(8)), MRP.Font.HudText,
			pad + S(2) + is + S(6), y, MRP.Alpha(hear.col, 255 * f), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local g = S(T.Grip)
	local d = math.max(2, S(2))

	surface.SetDrawColor(T.Muted.r, T.Muted.g, T.Muted.b, 140 * f)
	for i = 0, 2 do
		for j = 0, 2 - i do
			surface.DrawRect(w - S(4) - d - i * d * 2, h - S(4) - d - j * d * 2, d, d)
		end
	end
end

 
function BOX:PaintOver(w, h)
	if self.frac > 0.95 then
		Draw.Spark(0, 0, MRP.Spark.Small)
	end
end

vgui.Register("MRPChatBox", BOX, "EditablePanel")

 
 
 

function MRP_Chat.IsOpen()
	return IsValid(MRP_Chat.Box) and MRP_Chat.Box:IsOpen()
end

function MRP_Chat.BuildBox()
	local wasOpen = MRP_Chat.IsOpen()
	local draft

	if IsValid(MRP_Chat.Box) then
		draft = MRP_Chat.Box.Entry:GetText()
		MRP_Chat.Box:Remove()
	end

	local box = vgui.Create("MRPChatBox")
	MRP_Chat.Box = box

	local x, y, w, h = readRect()
	box:SetPos(x, y)
	box:SetSize(w, h)

	if draft and draft ~= "" then box.Entry:SetText(draft) end
	if wasOpen then box:Open() end

	return box
end

function MRP_Chat.Clear()
	table.Empty(MRP_Chat.Messages)

	if IsValid(MRP_Chat.Log) then
		MRP_Chat.Log:Invalidate()
		MRP_Chat.Log:ScrollToEnd(true)
	end
end

function MRP_Chat.Open(teamOnly)
	if not IsValid(MRP_Chat.Box) then MRP_Chat.BuildBox() end
	MRP_Chat.Box:Open(teamOnly)
end

function MRP_Chat.Close()
	if IsValid(MRP_Chat.Box) then MRP_Chat.Box:Close() end
end

 
 
 

 
 
MRP_Chat.Engine = MRP_Chat.Engine or {
	AddText = chat.AddText,
	AddNonParsedText = chat.AddNonParsedText,
	Open = chat.Open,
	Close = chat.Close,
	GetChatBoxPos = chat.GetChatBoxPos,
	GetChatBoxSize = chat.GetChatBoxSize,
}

 
 
 
 
local function takeContext()
	local c = MRP_Chat.Ctx

	if c and c.frame == FrameNumber() and IsValid(c.ply) then
		MRP_Chat.Ctx = nil
		return c
	end
end

function chat.AddText(...)
	MRP_Chat.Push(MRP_Chat.Build({ ... }, { localize = true, ctx = takeContext() }))
end

function chat.AddNonParsedText(...)
	MRP_Chat.Push(MRP_Chat.Build({ ... }, { ctx = takeContext() }))
end

function chat.Open(mode)
	MRP_Chat.Open(mode ~= 1)
end

function chat.Close()
	MRP_Chat.Close()
end

function chat.GetChatBoxPos()
	if IsValid(MRP_Chat.Box) then return MRP_Chat.Box:GetPos() end

	local x, y = readRect()
	return x, y
end

function chat.GetChatBoxSize()
	if IsValid(MRP_Chat.Box) then return MRP_Chat.Box:GetSize() end

	local _, _, w, h = readRect()
	return w, h
end

 
 
 
hook.Add("OnPlayerChat", "MRP_Chat.Context", function(ply, text)
	MRP_Chat.SetContext(ply, text)
end, HOOK_MONITOR_HIGH)

 
 
 
 
 
function MRP_Chat.SetContext(ply, text)
	MRP_Chat.Ctx = { ply = ply, text = text, frame = FrameNumber() }
end

 
hook.Add("HUDShouldDraw", "MRP_Chat.Hide", function(name)
	if name == "CHudChat" and IsValid(MRP_Chat.Box) then return false end
end)

hook.Add("PlayerBindPress", "MRP_Chat.Bind", function(_, bind, pressed)
	if bind ~= "messagemode" and bind ~= "messagemode2" then return end
	if not IsValid(MRP_Chat.Box) then return end

	if pressed then
		if MRP_Chat.IsOpen() then
			MRP_Chat.Close()
		else
			MRP_Chat.Open(bind == "messagemode2")
		end
	end

	return true
end)

 
hook.Add("OnPauseMenuShow", "MRP_Chat.Escape", function()
	if MRP_Chat.IsOpen() then
		MRP_Chat.Close()
		return false
	end
end)

 
 
 
hook.Add("DrawChatIndicator", "MRP_Chat.Bubble", function()
	return true
end)

 
net.Receive("mrp_chat.Line", function()
	local ply = net.ReadEntity()
	local teamOnly = net.ReadBool()
	local text = MRP.Net.ReadString(MRP_Chat.Config.HardMax * 4)

	if not IsValid(ply) then return end

	if hook.Call("OnPlayerChat", GAMEMODE, ply, text, teamOnly, not ply:Alive()) ~= true then
		chat.AddText(team.GetColor(ply:Team()), ply:Nick(), T.Text, ": " .. text)
	end

	chat.PlaySound()
end)

 
 
 
 
 
 
local function darkrpChat()
	local col1 = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
	local prefixText = net.ReadString()
	local sender = net.ReadEntity()
	local ply = IsValid(sender) and sender or LocalPlayer()

	if not IsValid(ply) then return end

	if prefixText == "" or not prefixText then
		prefixText = ply:Nick()
		prefixText = prefixText ~= "" and prefixText or ply:SteamName()
	end

	local col2 = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
	local text = net.ReadString()

	if text and text ~= "" then
		local shouldShow

		if IsValid(sender) then
			shouldShow = hook.Call("OnPlayerChat", GAMEMODE, ply, text, false, not ply:Alive(), prefixText, col1, col2)
		end

		if shouldShow ~= true then
			chat.AddNonParsedText(col1, prefixText, col2, ": " .. text)
		end
	elseif hook.Call("ChatText", GAMEMODE, "0", prefixText, prefixText, "darkrp") ~= true then
		chat.AddNonParsedText(col1, prefixText)
	end

	chat.PlaySound()
end

 
if DarkRP then net.Receive("DarkRP_Chat", darkrpChat) end
hook.Add("Initialize", "MRP_Chat.DarkRPChat", function() net.Receive("DarkRP_Chat", darkrpChat) end)

 
 
 
 
 
 
 
 

local function engineText(text, filter)
	text = string.Trim(text or "")
	if text == "" then return end

	if filter == "joinleave" then
		if not MRP_Chat.Setting("join_leave", true) then return end

		local who = string.match(text, "^Player (.+) has joined the game$")
		if who then
			return MRP_Chat.Push(MRP_Chat.Build({ T.Join, "+ ", T.Soft, who, T.Muted, " a rejoint le serveur" }))
		end

		local left, reason = string.match(text, "^Player (.+) left the game %((.*)%)$")
		if left then
			return MRP_Chat.Push(MRP_Chat.Build({ T.Leave, "− ", T.Soft, left, T.Muted,
				" a quitté le serveur" .. (reason ~= "" and (" (" .. reason .. ")") or "") }))
		end
	end

	MRP_Chat.Push(MRP_Chat.BuildSystem(text, filter == "servermsg" and T.Warning or T.System))
end

local function hookGamemode()
	local gm = GAMEMODE
	if not gm or gm.MRP_ChatWrapped then return end

	local base = gm.ChatText

	gm.MRP_ChatWrapped = true
	gm.ChatText = function(g, index, name, text, filter)
		local r = base and base(g, index, name, text, filter)

		if r == true then return true end

		 
		if filter == "darkrp" or not IsValid(MRP_Chat.Box) then return r end

		engineText(text, filter)
		return true
	end
end

hookGamemode()

 
 
 

if IsValid(LocalPlayer()) then
	MRP_Chat.BuildBox()
else
	hook.Add("InitPostEntity", "MRP_Chat.Build", function() MRP_Chat.BuildBox() end)
end

 
hook.Add("MRP.ScreenChanged", "MRP_Chat.Rebuild", function()
	timer.Simple(0, MRP_Chat.BuildBox)
end)

hook.Add("MRP_Chat.PrefsChanged", "MRP_Chat.Apply", function(key)
	local box = MRP_Chat.Box
	if not IsValid(box) then return end

	if key == "size" then box.Entry:ApplyFont() end

	box.Log:Invalidate()
end)

 
hook.Add("MRP.SettingChanged", "MRP_Chat.Apply", function(addon)
	if addon ~= "mrp_chat" or not IsValid(MRP_Chat.Box) then return end

	MRP_Chat.Box:InvalidateLayout()
end)

 
 
 

concommand.Add("mrp_chat_open", function() MRP_Chat.Open(false) end)
concommand.Add("mrp_chat_clear", function() MRP_Chat.Clear() end)
concommand.Add("mrp_chat_rebuild", function() MRP_Chat.BuildBox() end)

 
concommand.Add("mrp_chat_test", function()
	local me = LocalPlayer()
	local jc = team.GetColor(me:Team())

	MRP_Chat.Push(MRP_Chat.Build({ T.Join, "+ ", T.Soft, "Jean Dupont", T.Muted, " a rejoint le serveur" }))
	MRP_Chat.Push(MRP_Chat.Build({ jc, "Marie Curie", T.Text, ": salut tout le monde :wave: ça va ?" }))
	MRP_Chat.Push(MRP_Chat.Build({ Color(120, 200, 255), "(HRP) Paul", T.Text, ": le site est https://modernlyrp.fr, passez voir !" }))

	local ctx = { ply = me, text = "<clr:corail>Annonce <rainbow>arc-en-ciel<rainbow:none> et <shake>secousse<shake:none> :fire:", frame = FrameNumber() }
	local msg = MRP_Chat.Build({ jc, me:Nick(), T.Text, ": " .. ctx.text }, { ctx = ctx })
	MRP_Chat.Push(msg)

	MRP_Chat.Push(MRP_Chat.Build({ jc, "Lucie", T.Text, ": " .. string.rep("Un message très long qui doit passer à la ligne proprement. ", 4) }))
	MRP_Chat.Push(MRP_Chat.BuildSystem("Message du serveur : redémarrage dans 5 minutes.", T.Warning))

	local mention = MRP_Chat.Build({ jc, "Bob", T.Text, ": hé " .. me:Nick() .. ", t'es où ?" },
		{ ctx = { ply = game.GetWorld(), text = "hé " .. me:Nick() .. ", t'es où ?" } })
	mention.mention = true
	MRP_Chat.Push(mention)
end)


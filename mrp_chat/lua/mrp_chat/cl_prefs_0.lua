-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_prefs.lua











local T = MRP.Chat
local S = MRP.S

 
 
 

MRP_Chat.Prefs = {
	size        = { cvar = "mrp_chat_size",        default = T.TextSize, min = T.TextMin, max = T.TextMax },
	time        = { cvar = "mrp_chat_time",        default = 1,  min = 0,  max = 1 },
	live        = { cvar = "mrp_chat_live",        default = 1,  min = 0,  max = 1 },
	life        = { cvar = "mrp_chat_life",        default = T.Life, min = 3, max = 30 },
	mention     = { cvar = "mrp_chat_mention",     default = 1,  min = 0,  max = 1 },
	bg          = { cvar = "mrp_chat_bg",          default = 100, min = 30, max = 100 },
	clear_close = { cvar = "mrp_chat_clear_close", default = 0,  min = 0,  max = 1 },
}

for key, p in pairs(MRP_Chat.Prefs) do
	p.var = CreateClientConVar(p.cvar, tostring(p.default), true, false, "mrp_chat : " .. key, p.min, p.max)

	cvars.RemoveChangeCallback(p.cvar, "MRP_Chat")
	cvars.AddChangeCallback(p.cvar, function()
		hook.Run("MRP_Chat.PrefsChanged", key)
	end, "MRP_Chat")
end

 
function MRP_Chat.Pref(key)
	local p = MRP_Chat.Prefs[key]
	if not p then return 0 end

	return math.Clamp(p.var:GetFloat(), p.min, p.max)
end

function MRP_Chat.SetPref(key, value)
	local p = MRP_Chat.Prefs[key]
	if p then RunConsoleCommand(p.cvar, tostring(value)) end
end

 
function MRP_Chat.Font()
	return MRP.FontCustom(math.floor(MRP_Chat.Pref("size")), "medium", { face = "text" })
end

 
 
 

function MRP_Chat.OpenSettings()
	if IsValid(MRP_Chat.SettingsFrame) then
		MRP_Chat.SettingsFrame:MakePopup()
		return
	end

	local f = vgui.Create("MRPFrame")
	MRP_Chat.SettingsFrame = f

	f:SetTitle("Réglages du tchat")
	f:SetSubtitle("Propres à ce PC, gardés d'une session à l'autre")
	f:SetIcon("message")
	f:SetVeil(false)
	f:SetResponsiveSize(0.28, 0.62, 460, 520, 620, 760)
	f:Open()

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)

	local col = scroll:Add("MRPColumn")
	col:Dock(TOP)
	col:SetGap(MRP.Space.SM)

	local function toggle(key, label, desc)
		local t = col:Add("MRPToggle")
		t:SetLabel(label)
		if desc then t:SetDescription(desc) end
		t:SetChecked(MRP_Chat.Pref(key) == 1, true)
		t.OnChange = function(_, on) MRP_Chat.SetPref(key, on and 1 or 0) end
	end

	local function slider(key, label, suffix)
		local p = MRP_Chat.Prefs[key]
		local s = col:Add("MRPSlider")
		s:SetLabel(label)
		s:SetMin(p.min)
		s:SetMax(p.max)
		s:SetDecimals(0)
		s:SetSuffix(suffix or "")
		s:SetValue(MRP_Chat.Pref(key), true)
		s.OnValueCommitted = function(_, v) MRP_Chat.SetPref(key, math.Round(v)) end
	end

	slider("size", "Taille du texte", " px")
	slider("life", "Durée d'affichage, tchat fermé", " s")
	slider("bg", "Opacité du fond, tchat ouvert", " %")

	toggle("time", "Afficher l'heure", "Devant chaque message, à l'heure de votre PC")
	toggle("live", "Messages à l'écran, tchat fermé",
		"Les derniers messages restent visibles quelques secondes. Désactivé : rien tant qu'on n'ouvre pas")
	toggle("mention", "Signaler quand on me cite",
		"Le message est surligné, avec un son, quand quelqu'un écrit votre nom")
	toggle("clear_close", "Vider la saisie en fermant",
		"Sinon, ce que vous avez commencé à écrire vous attend à la réouverture")

	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.SM)
	row:SetTall(S(60))

	local reset = row:Add("MRPButton")
	reset:SetLabel("Remettre à sa place")
	reset:SetIcon("refresh")
	reset:SetVariant("secondary")
	reset:SizeToLabel()
	reset.DoClick = function()
		MRP_Chat.ResetRect()
		MRP.Notify("Le tchat a repris sa place", "success", 3)
	end

	local clear = row:Add("MRPButton")
	clear:SetLabel("Vider l'historique")
	clear:SetIcon("trash")
	clear:SetVariant("secondary")
	clear:SizeToLabel()
	clear.DoClick = function() MRP_Chat.Clear() end
end

concommand.Add("mrp_chat_config", function() MRP_Chat.OpenSettings() end)

 
 
 
 
 
 
 

local PICK = {}

function PICK:Init()
	self.scroll = 0
	self.hover = nil
	self:SetMouseInputEnabled(true)
end

function PICK:Geometry()
	local pad = S(T.Pad)
	local cell = S(T.Picker)
	local cols = T.PickerCols
	local list = MRP_Chat.EmojiList
	local rows = math.ceil(#list / cols)
	local head = S(26)

	return pad, cell, cols, rows, head
end

 
function PICK:SizeToGrid()
	local pad, cell, cols, rows, head = self:Geometry()

	self:SetSize(pad * 2 + cell * cols, head + pad + cell * math.min(rows, 6))
end

function PICK:CellAt(mx, my)
	local pad, cell, cols, rows, head = self:Geometry()
	local cx = math.floor((mx - pad) / cell)
	local cy = math.floor((my - head + self.scroll) / cell)

	if mx < pad or cx < 0 or cx >= cols or my < head or cy < 0 or cy >= rows then return nil end

	return MRP_Chat.EmojiList[cy * cols + cx + 1]
end

function PICK:OnMouseWheeled(d)
	local _, cell, _, rows, head = self:Geometry()
	local maxS = math.max(0, rows * cell - (self:GetTall() - head - S(T.Pad)))

	self.scroll = math.Clamp(self.scroll - d * cell, 0, maxS)
	return true
end

function PICK:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local name = self:CellAt(self:CursorPos())

	if name and self.OnPick then
		MRP.Play("Select")
		self:OnPick(name)
	end
end

function PICK:Think()
	self.hover = self:IsHovered() and self:CellAt(self:CursorPos()) or nil
	self:SetCursor(self.hover and "hand" or "arrow")
end

function PICK:Paint(w, h)
	local pad, cell, cols, rows, head = self:Geometry()
	local r = S(MRP.Radius.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, r, T.Raise)
	MRP.Draw.Outline(0, 0, w, h, r, 1, T.Edge)

	MRP.Draw.Text(self.hover and (":" .. self.hover .. ":") or "Emojis", MRP.Font.HudStrong,
		pad, head / 2 + S(2), self.hover and T.Text or T.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local x0, y0 = self:LocalToScreen(0, head)

	render.SetScissorRect(x0, y0, x0 + w, y0 + h - head - S(4), true)

	local size = math.floor(cell * 0.72)
	local inset = (cell - size) / 2

	for i, name in ipairs(MRP_Chat.EmojiList) do
		local cx = (i - 1) % cols
		local cy = math.floor((i - 1) / cols)
		local x = pad + cx * cell
		local y = head + cy * cell - self.scroll

		if y > -cell and y < h then
			if name == self.hover then
				MRP.Draw.RoundedBox(x + S(2), y + S(2), cell - S(4), cell - S(4), S(MRP.Radius.SM), T.RaiseHover)
			end

			local mat = MRP_Chat.GetEmoji(name)

			if mat then
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRect(x + inset, y + inset, size, size)
			end
		end
	end

	render.SetScissorRect(0, 0, 0, 0, false)
end

vgui.Register("MRPChatEmoji", PICK, "Panel")


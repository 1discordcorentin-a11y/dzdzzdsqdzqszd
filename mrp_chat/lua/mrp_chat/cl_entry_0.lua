-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_entry.lua

















local T = MRP.Chat
local S = MRP.S

local HISTORY = 50

local PANEL = {}

function PANEL:Init()
	self.history = {}
	self.hpos = 0
	self.draft = ""
	self.sugg = {}
	self.sel = 0
	self.guard = 0
	self.placeholder = "Écrire un message…"

	local field = vgui.Create("DTextEntry", self)
	self.Field = field

	field:Dock(FILL)
	field:DockMargin(S(T.Pad), 0, S(T.Pad), 0)
	field:SetDrawLanguageID(false)
	field:SetPaintBackground(false)
	field:SetHistoryEnabled(false)
	field:SetMultiline(false)
	field:SetUpdateOnType(true)
	field:SetCursorColor(T.Text)
	field:SetHighlightColor(T.Selection)
	field:SetTextColor(T.Text)

	local entry = self

	field.Paint = function(f, w, h)
		if f:GetValue() == "" then
			MRP.Draw.Text(entry.placeholder, f:GetFont(), S(3), h / 2, T.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		f:DrawTextEntryText(T.Text, T.Selection, T.Text)
	end

	 
	 
	field.AllowInput = function()
		if RealTime() < entry.guard then return true end
	end

	field.OnKeyCodeTyped = function(_, code) return entry:OnKey(code) end
	field.OnTextChanged = function() entry:Changed() end

	 
	 
	field.OnEnter = function() end

	self:ApplyFont()
end

function PANEL:ApplyFont()
	self.Field:SetFont(MRP_Chat.Font())
end

function PANEL:SetPlaceholder(text)
	self.placeholder = text or ""
end

 
function PANEL:Guard()
	self.guard = RealTime() + 0.06
end

function PANEL:Focus()
	self.Field:RequestFocus()
	self.Field:SetCaretPos(utf8.len(self.Field:GetValue()) or #self.Field:GetValue())
end

function PANEL:GetText()
	return self.Field:GetValue()
end

function PANEL:SetText(text, caret)
	self.Field:SetText(text or "")
	self.Field:SetCaretPos(caret or (utf8.len(text or "") or 0))
	self:Changed(true)
end

 
 
 

 
function PANEL:Before()
	local text = self.Field:GetValue()
	local caret = self.Field:GetCaretPos()

	if not caret or caret <= 0 then return "", text end

	local before = utf8.sub(text, 1, caret) or text
	return before, string.sub(text, #before + 1)
end

function PANEL:Changed(fromCode)
	local field = self.Field
	local text = field:GetValue()

	 
	local maxLen = math.floor(tonumber(MRP_Chat.Setting("max_len", 300)) or 300)

	if MRP.Length(text) > maxLen then
		local caret = field:GetCaretPos()
		text = MRP.Cut(text, maxLen)
		field:SetText(text)
		field:SetCaretPos(math.min(caret, maxLen))
	end

	if not fromCode then self.hpos = 0 end

	self.sugg = MRP_Chat.Complete((self:Before()))
	self.sel = 0

	self:OnChange(text)
end

function PANEL:OnChange(text) end
function PANEL:OnSubmit(text) end
function PANEL:OnTab() end
function PANEL:OnEscape() end

 
 
 

function PANEL:Suggestions()
	return self.sugg, self.sel
end

 
function PANEL:HasPickable()
	for _, s in ipairs(self.sugg) do
		if not s.hint then return true end
	end

	return false
end

function PANEL:MoveSelection(step)
	local n = #self.sugg
	if n == 0 then return end

	local i = self.sel

	for _ = 1, n do
		i = i + step
		if i < 1 then i = n elseif i > n then i = 1 end
		if not self.sugg[i].hint then break end
	end

	self.sel = i
	MRP.Play("Hover")
end

function PANEL:Accept(i)
	local s = self.sugg[i]

	if not s then
		for k, v in ipairs(self.sugg) do
			if not v.hint then s = v break end
		end
	end

	if not s or s.hint or not s.insert then return false end

	local before, after = self:Before()
	local head = string.sub(before, 1, (s.from or 1) - 1) .. s.insert

	self.Field:SetText(head .. after)
	self.Field:SetCaretPos(utf8.len(head) or #head)
	self:Changed(true)

	MRP.Play("Select")
	return true
end

function PANEL:ClearSuggestions()
	self.sugg = {}
	self.sel = 0
end

 
 
 

function PANEL:Recall(step)
	local n = #self.history
	if n == 0 then return end

	if self.hpos == 0 then self.draft = self.Field:GetValue() end

	self.hpos = math.Clamp(self.hpos + step, 0, n)

	local text = self.hpos == 0 and self.draft or self.history[n - self.hpos + 1]

	self.Field:SetText(text)
	self.Field:SetCaretPos(utf8.len(text) or #text)
	self:Changed(true)
end

function PANEL:Submit()
	local text = string.Trim(self.Field:GetValue())

	self.Field:SetText("")
	self.hpos, self.draft = 0, ""
	self:ClearSuggestions()

	if text ~= "" and self.history[#self.history] ~= text then
		self.history[#self.history + 1] = text
		if #self.history > HISTORY then table.remove(self.history, 1) end
	end

	self:OnSubmit(text)
end

 
 
 

function PANEL:OnKey(code)
	local pickable = self:HasPickable()

	if code == KEY_ENTER or code == KEY_PAD_ENTER then
		if pickable and self.sel > 0 and self:Accept(self.sel) then return true end

		self:Submit()
		return true
	end

	if code == KEY_TAB then
		if pickable then
			self:Accept(self.sel > 0 and self.sel or nil)
		else
			self:OnTab(input.IsShiftDown() and -1 or 1)
		end
		return true
	end

	if code == KEY_UP then
		if pickable then self:MoveSelection(-1) else self:Recall(1) end
		return true
	end

	if code == KEY_DOWN then
		if pickable then self:MoveSelection(1) else self:Recall(-1) end
		return true
	end

	if code == KEY_ESCAPE then
		if #self.sugg > 0 then
			self:ClearSuggestions()
		else
			self:OnEscape()
		end
		return true
	end

	if code == KEY_C and input.IsControlDown() then
		local a, b = self.Field:GetSelectedTextRange()
		local log = MRP_Chat.Log

		if (not a or a == b) and IsValid(log) and log:HasSelection() then
			log:CopySelection()
			return true
		end
	end
end

 
 
function PANEL:Think()
	local maxLen = math.floor(tonumber(MRP_Chat.Setting("max_len", 300)) or 300)
	local counter = MRP.Length(self.Field:GetValue()) > maxLen * 0.8

	if counter ~= self.m_counter then
		self.m_counter = counter
		self.Field:DockMargin(S(T.Pad), 0, S(T.Pad) + (counter and S(64) or 0), 0)
	end
end

function PANEL:Paint(w, h)
	local r = S(MRP.Radius.MD)
	local focus = MRP.Motion(self, "focus", self.Field:HasFocus() and 1 or 0, MRP.Speed.Fast)

	MRP.Draw.RoundedBox(0, 0, w, h, r, T.Raise)
	MRP.Draw.Outline(0, 0, w, h, r, 1, MRP.Mix(T.Edge, MRP.Alpha(T.Link, 110), focus))

	 
	 
	local maxLen = math.floor(tonumber(MRP_Chat.Setting("max_len", 300)) or 300)
	local len = MRP.Length(self.Field:GetValue())

	if len > maxLen * 0.8 then
		MRP.Draw.Text(len .. "/" .. maxLen, MRP.Font.HudMicro, w - S(T.Pad), h / 2,
			len >= maxLen and T.Warning or T.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPChatEntry", PANEL, "Panel")


-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_log.lua





















local T = MRP.Chat
local S = MRP.S

local floor, max, min, Clamp = math.floor, math.max, math.min, math.Clamp
local surface, utf8 = surface, utf8

MRP_Chat.Messages = MRP_Chat.Messages or {}

 
 
 

local function textW(s, font)
	surface.SetFont(font)
	return (surface.GetTextSize(s))
end

local function charCount(s)
	return utf8.len(s) or #s
end

 
local function tagW(s, font)
	return textW(s, font) + S(MRP.Space.XS) * 2
end

 
local function prefixW(s, n, font)
	if n <= 0 then return 0 end

	return textW(utf8.sub(s, 1, n) or s, font)
end

 
 
 

 
 
 
 
local function layoutMessage(msg, W, font, es, withStamp)
	local lines = {}
	local cur = { runs = {}, n = 0 }
	local x = 0

	local function newLine()
		lines[#lines + 1] = cur
		cur = { runs = {}, n = 0 }
		x = 0
	end

	local function addText(piece, seg, pw)
		local last = cur.runs[#cur.runs]

		if last and last.k == "text" and last.seg == seg then
			last.s = last.s .. piece
			last.w = last.w + pw
			last.n = last.n + charCount(piece)
		else
			cur.runs[#cur.runs + 1] = { k = "text", x = x, w = pw, s = piece, seg = seg, n = charCount(piece) }
		end

		cur.n = cur.n + charCount(piece)
		x = x + pw
	end

	local function place(piece, seg)
		local pw = textW(piece, font)

		if x + pw > W and x > 0 then
			 
			if string.Trim(piece) == "" then return end
			newLine()
		end

		if pw <= W then
			addText(piece, seg, pw)
			return
		end

		 
		 
		local chunk = ""

		for _, code in utf8.codes(piece) do
			local c = utf8.char(code)
			local cw = textW(chunk .. c, font)

			if x + cw > W and chunk ~= "" then
				addText(chunk, seg, textW(chunk, font))
				newLine()
				chunk = c
			else
				chunk = chunk .. c
			end
		end

		if chunk ~= "" then addText(chunk, seg, textW(chunk, font)) end
	end

	local segs = msg.segs

	if withStamp and msg.stamp then
		msg.stampSeg = msg.stampSeg or { t = "text", s = msg.stamp .. "  ", col = T.Muted, stamp = true }
		place(msg.stampSeg.s, msg.stampSeg)
	end

	for _, seg in ipairs(segs) do
		if seg.t == "emoji" then
			if x + es > W and x > 0 then newLine() end

			cur.runs[#cur.runs + 1] = { k = "emoji", x = x, w = es, seg = seg, n = 1 }
			cur.n = cur.n + 1
			x = x + es
		elseif seg.t == "tag" then
			local tw = tagW(seg.s, font)

			if x + tw > W and x > 0 then newLine() end

			cur.runs[#cur.runs + 1] = { k = "tag", x = x, w = tw, s = seg.s, seg = seg, n = 1 }
			cur.n = cur.n + 1
			x = x + tw
		elseif seg.s and seg.s ~= "" then
			 
			 
			local parts = string.Explode("\n", seg.s)

			for pi, part in ipairs(parts) do
				if pi > 1 then newLine() end

				local lead = string.match(part, "^%s+")
				if lead then place(lead, seg) end

				for word in string.gmatch(part, "%S+%s*") do
					place(word, seg)
				end
			end
		end
	end

	if #cur.runs > 0 or #lines == 0 then lines[#lines + 1] = cur end

	return lines
end

 
 
 

local PANEL = {}

function PANEL:Init()
	self.msgs = MRP_Chat.Messages
	self.flat = {}
	self.contentH = 0

	self.target = 0         
	self.shown = 0          
	self.stick = true       
	self.unread = 0
	self.live = true

	self:SetMouseInputEnabled(true)
	self:SetCursor("beam")
end

function PANEL:SetLive(live)
	if self.live == live then return end

	self.live = live
	self:ClearSelection()
	self:ScrollToEnd(true)
end

 
function PANEL:Invalidate()
	self.layoutKey = nil
end

function PANEL:Metrics()
	local font = MRP_Chat.Font()

	surface.SetFont(font)
	local _, fh = surface.GetTextSize("Ag")

	local es = floor(fh * T.Emoji)

	return font, fh, es, max(fh, es)
end

function PANEL:ContentRect()
	local pad = S(T.Pad)

	return pad, pad, self:GetWide() - pad * 2 - S(T.Scroll) - S(4), self:GetTall() - pad * 2
end

 
 
 
function PANEL:EnsureLayout()
	local _, _, W = self:ContentRect()
	local font, fh, es, lh = self:Metrics()
	local stamp = MRP_Chat.Pref("time") == 1

	local key = floor(W) .. "|" .. font .. "|" .. (stamp and 1 or 0)

	if self.layoutKey == key then return end

	self.layoutKey = key
	self.W, self.font, self.fh, self.es, self.lh, self.stamp = W, font, fh, es, lh, stamp

	for _, msg in ipairs(self.msgs) do msg.L = nil end

	self:Flatten()
end

function PANEL:LayoutOf(msg)
	if msg.L and msg.L.key == self.layoutKey then return msg.L end

	local lines = layoutMessage(msg, max(self.W, 40), self.font, self.es, self.stamp)
	local gap = S(T.LineGap)

	msg.L = { key = self.layoutKey, lines = lines, h = #lines * self.lh + (#lines - 1) * gap }

	return msg.L
end

 
 
 
 
function PANEL:Flatten(keepSelection)
	local flat = {}
	local y = 0
	local gap, msgGap = S(T.LineGap), S(T.MsgGap)

	for mi, msg in ipairs(self.msgs) do
		local L = self:LayoutOf(msg)

		msg.y = y

		for li, line in ipairs(L.lines) do
			flat[#flat + 1] = { msg = msg, line = line, y = y, first = li == 1 }
			y = y + self.lh + gap
		end

		y = y - gap + msgGap
	end

	self.flat = flat
	self.contentH = max(0, y - msgGap)

	 
	 
	if not keepSelection then self:ClearSelection() end
end

function PANEL:OnPush(msg, trimmed)
	if not self.layoutKey then return end

	if not self.stick and not self.live then
		self.unread = self.unread + 1
	end

	self:Flatten(not trimmed)
end

function PANEL:PerformLayout()
	self:Invalidate()
end

 
 
 

function PANEL:MaxScroll()
	local _, _, _, H = self:ContentRect()
	return max(0, self.contentH - H)
end

function PANEL:ScrollToEnd(instant)
	self.stick = true
	self.unread = 0
	self.target = self:MaxScroll()

	if instant then self.shown = self.target end
end

function PANEL:ScrollBy(dy)
	self.target = Clamp(self.target + dy, 0, self:MaxScroll())
	self.stick = self.target >= self:MaxScroll() - 1

	if self.stick then self.unread = 0 end
end

function PANEL:OnMouseWheeled(delta)
	if self.live then return end

	self:ScrollBy(-delta * (self.lh or 20) * 3)
	return true
end

 
function PANEL:BaseY()
	local _, top, _, H = self:ContentRect()

	if self.contentH < H then
		 
		return top + (H - self.contentH)
	end

	return top - self.shown
end

 
 
 

 
function PANEL:FindLine(y)
	local flat = self.flat
	local lo, hi = 1, #flat

	while lo < hi do
		local mid = floor((lo + hi) / 2)

		if flat[mid].y + self.lh < y then lo = mid + 1 else hi = mid end
	end

	return lo
end

 
function PANEL:XOf(line, c)
	local n = 0

	for _, run in ipairs(line.runs) do
		if c <= n + run.n then
			if run.k ~= "text" then
				return run.x + ((c - n) >= 1 and run.w or 0)
			end

			return run.x + prefixW(run.s, c - n, self.font)
		end

		n = n + run.n
	end

	local last = line.runs[#line.runs]
	return last and (last.x + last.w) or 0
end

 
 
 
function PANEL:HitTest(mx, my)
	if #self.flat == 0 then return nil end

	local left = self:ContentRect()
	local y = my - self:BaseY()
	local fi = Clamp(self:FindLine(y), 1, #self.flat)
	local e = self.flat[fi]

	if y < e.y then
		 
		return fi, 0, nil
	end

	local x = mx - left
	local n = 0

	for _, run in ipairs(e.line.runs) do
		if x < run.x + run.w then
			if x < run.x then return fi, n, nil end

			if run.k ~= "text" then
				return fi, n + ((x - run.x) > run.w / 2 and 1 or 0), run
			end

			 
			 
			local k, prevW = 0, 0

			for _, code in utf8.codes(run.s) do
				local wNext = textW(utf8.sub(run.s, 1, k + 1), self.font)

				if run.x + (prevW + wNext) / 2 > x then break end

				k, prevW = k + 1, wNext
			end

			return fi, n + k, run
		end

		n = n + run.n
	end

	return fi, e.line.n, nil
end

 
 
 

function PANEL:ClearSelection()
	self.anchor, self.caret = nil, nil
end

local function ordered(a, b)
	if a.fi < b.fi or (a.fi == b.fi and a.ci <= b.ci) then return a, b end
	return b, a
end

function PANEL:HasSelection()
	return self.anchor and self.caret
		and (self.anchor.fi ~= self.caret.fi or self.anchor.ci ~= self.caret.ci)
end

 
local function lineText(line, c1, c2)
	local parts = {}
	local n = 0

	for _, run in ipairs(line.runs) do
		local a, b = max(c1, n), min(c2, n + run.n)

		if b > a then
			if run.k == "emoji" then
				parts[#parts + 1] = ":" .. run.seg.name .. ":"
			elseif run.k == "tag" then
				parts[#parts + 1] = "[" .. run.s .. "]"
			else
				parts[#parts + 1] = utf8.sub(run.s, a - n + 1, b - n)
			end
		end

		n = n + run.n
	end

	return table.concat(parts)
end

function PANEL:SelectedText()
	if not self:HasSelection() then return nil end

	local a, b = ordered(self.anchor, self.caret)
	local out = {}

	for fi = a.fi, b.fi do
		local e = self.flat[fi]
		if not e then break end

		if fi > a.fi and e.first then out[#out + 1] = "\n" end

		out[#out + 1] = lineText(e.line,
			fi == a.fi and a.ci or 0,
			fi == b.fi and b.ci or e.line.n)
	end

	return table.concat(out)
end

function PANEL:CopySelection()
	local text = self:SelectedText()
	if not text or text == "" then return false end

	SetClipboardText(text)
	MRP.Notify("Copié dans le presse-papiers", "success", 2)

	return true
end

 
 
 

function PANEL:ScrollbarRect()
	local _, top, _, H = self:ContentRect()
	if self.contentH <= H then return nil end

	local w = S(T.Scroll)
	local x = self:GetWide() - S(T.Pad) - w
	local gh = max(S(24), H * H / self.contentH)
	local gy = top + (H - gh) * (self.shown / max(1, self:MaxScroll()))

	return x, top, w, H, gy, gh
end

function PANEL:UnreadRect()
	if self.unread <= 0 or self.stick then return nil end

	local text = self.unread == 1 and "1 nouveau message" or (self.unread .. " nouveaux messages")
	local font = MRP.Font.HudText
	local w = textW(text, font) + S(T.Pad) * 2 + S(16)
	local h = S(26)

	return (self:GetWide() - w) / 2, self:GetTall() - h - S(T.Pad), w, h, text
end

function PANEL:OnMousePressed(code)
	if self.live then return end

	local mx, my = self:CursorPos()

	if code == MOUSE_RIGHT then
		return self:OpenContextMenu(mx, my)
	end

	if code ~= MOUSE_LEFT then return end

	local ux, uy, uw, uh = self:UnreadRect()

	if ux and mx >= ux and mx <= ux + uw and my >= uy and my <= uy + uh then
		self:ScrollToEnd()
		return
	end

	local bx, by, bw, bh, gy, gh = self:ScrollbarRect()

	if bx and mx >= bx - S(6) then
		 
		if my < gy or my > gy + gh then
			local frac = Clamp((my - by - gh / 2) / max(1, bh - gh), 0, 1)
			self.target = frac * self:MaxScroll()
			self.shown = self.target
			self.stick = frac >= 0.999
		end

		self.dragBar = { y = my, from = self.target }
		self:MouseCapture(true)
		return
	end

	local fi, ci, run = self:HitTest(mx, my)
	if not fi then return end

	self.anchor = { fi = fi, ci = ci }
	self.caret = { fi = fi, ci = ci }
	self.pressRun = run
	self.selecting = true

	self:MouseCapture(true)
end

function PANEL:OnMouseReleased(code)
	if code ~= MOUSE_LEFT then return end

	self:MouseCapture(false)

	if self.dragBar then
		self.dragBar = nil
		return
	end

	self.selecting = false

	 
	 
	if not self:HasSelection() then
		local run = self.pressRun

		if run and run.seg and run.seg.url then
			gui.OpenURL(run.seg.url)
		end

		self:ClearSelection()
	end

	self.pressRun = nil
end

function PANEL:OpenContextMenu(mx, my)
	local fi, _, run = self:HitTest(mx, my)
	local e = fi and self.flat[fi]
	local items = {}

	if self:HasSelection() then
		items[#items + 1] = { label = "Copier la sélection", icon = "check", onClick = function() self:CopySelection() end }
	end

	if e then
		items[#items + 1] = { label = "Copier le message", icon = "message", onClick = function()
			SetClipboardText(e.msg.plain or "")
			MRP.Notify("Message copié", "success", 2)
		end }
	end

	if run and run.seg and run.seg.url then
		local url = run.seg.url

		items[#items + 1] = { label = "Copier le lien", icon = "external", onClick = function()
			SetClipboardText(url)
			MRP.Notify("Lien copié", "success", 2)
		end }
	end

	if not self.stick then
		items[#items + 1] = { separator = true }
		items[#items + 1] = { label = "Aller au dernier message", icon = "arrowdown", onClick = function() self:ScrollToEnd() end }
	end

	if #items > 0 then MRP.Menu(items) end
end

function PANEL:Think()
	if self.live then return end

	local _, my = self:CursorPos()

	if self.dragBar then
		local _, _, _, bh, _, gh = self:ScrollbarRect()

		if bh then
			local ratio = self:MaxScroll() / max(1, bh - gh)
			self.target = Clamp(self.dragBar.from + (my - self.dragBar.y) * ratio, 0, self:MaxScroll())
			self.shown = self.target
			self.stick = self.target >= self:MaxScroll() - 1
		end

		return
	end

	if self.selecting then
		local mx = self:CursorPos()
		local _, top, _, H = self:ContentRect()

		 
		if my < top then
			self:ScrollBy(-(top - my) * FrameTime() * 12)
		elseif my > top + H then
			self:ScrollBy((my - top - H) * FrameTime() * 12)
		end

		local fi, ci = self:HitTest(mx, Clamp(my, top, top + H))
		if fi then self.caret = { fi = fi, ci = ci } end
	elseif self:IsHovered() then
		local mx = self:CursorPos()
		local _, _, run = self:HitTest(mx, my)

		self.hoverRun = run
		self:SetCursor((run and run.seg and run.seg.url) and "hand" or "beam")
	else
		self.hoverRun = nil
	end
end

 
 
 

local shadowCol = Color(0, 0, 0)

 
function PANEL:DrawLine(line, x, y, a, shadow)
	local font, fh, es, lh = self.font, self.fh, self.es, self.lh
	local ty = y + floor((lh - fh) / 2)
	local now = RealTime()
	local so = S(1)

	surface.SetFont(font)

	for i, run in ipairs(line.runs) do
		local rx = x + run.x

		if run.k == "emoji" then
			surface.SetMaterial(run.seg.mat)

			if shadow then
				surface.SetDrawColor(0, 0, 0, 160 * a)
				surface.DrawTexturedRect(rx + so, y + (lh - es) / 2 + so, es, es)
			end

			surface.SetDrawColor(255, 255, 255, 255 * a)
			surface.DrawTexturedRect(rx, y + (lh - es) / 2, es, es)
		elseif run.k == "tag" then
			 
			 
			local col = run.seg.col or T.Text
			local ink = (0.299 * col.r + 0.587 * col.g + 0.114 * col.b) > 140 and MRP.Brand.Ink or MRP.Brand.Paper

			MRP.Draw.RoundedBox(rx, ty, run.w, fh, S(MRP.Radius.XS), MRP.Alpha(col, 255 * a))
			surface.SetFont(font)
			surface.SetTextColor(ink.r, ink.g, ink.b, 255 * a)
			surface.SetTextPos(rx + S(MRP.Space.XS), ty)
			surface.DrawText(run.s)
		else
			local seg = run.seg
			local col = seg.col or T.Text
			local dx, dy = 0, 0

			if seg.fx == "rainbow" then
				col = HSVToColor((now * T.Rainbow + i * 24 + y * 0.5) % 360, 0.55, 1)
			elseif seg.fx == "shake" then
				local amp = S(T.Shake) * (seg.amp or 0.5)
				dx, dy = math.Rand(-amp, amp), math.Rand(-amp, amp)
			end

			local alpha = (col.a or 255) * a

			if shadow then
				shadowCol.a = T.Shadow.a * a
				surface.SetTextColor(shadowCol)
				surface.SetTextPos(rx + dx + so, ty + dy + so)
				surface.DrawText(run.s)
			end

			surface.SetTextColor(col.r, col.g, col.b, alpha)
			surface.SetTextPos(rx + dx, ty + dy)
			surface.DrawText(run.s)

			if seg.url and self.hoverRun == run then
				surface.SetDrawColor(col.r, col.g, col.b, alpha)
				surface.DrawRect(rx, ty + fh - S(2), run.w, math.max(1, S(1)))
			end
		end
	end
end

function PANEL:PaintMention(msg, x, y, w, a)
	local bar = math.max(2, S(2))

	surface.SetDrawColor(T.Mention.r, T.Mention.g, T.Mention.b, T.Mention.a * a)
	surface.DrawRect(x - S(6), y - S(2), w + S(8), msg.L.h + S(4))

	surface.SetDrawColor(T.MentionBar.r, T.MentionBar.g, T.MentionBar.b, 255 * a)
	surface.DrawRect(x - S(6), y - S(2), bar, msg.L.h + S(4))
end

function PANEL:PaintLive(w, h)
	if MRP.Overlay and MRP.Overlay.Active() and not (MRP.Overlay.Keeps and MRP.Overlay.Keeps("chat")) then return end
	if MRP_Chat.Pref("live") ~= 1 then return end

	local left, top, W, H = self:ContentRect()
	local now = RealTime()
	local life = MRP_Chat.Pref("life")
	local cursor = top + H
	local lines = 0
	local gap, msgGap = S(T.LineGap), S(T.MsgGap)

	for i = #self.msgs, 1, -1 do
		local msg = self.msgs[i]
		local age = now - (msg.time or 0)
		local a = age < life and 1 or (1 - (age - life) / T.Fade)

		 
		 
		if a <= 0 then break end

		local L = self:LayoutOf(msg)
		local y = cursor - L.h

		if y < top then break end

		 
		local enter = Clamp(age / MRP.Duration.Base, 0, 1)
		local ease = 1 - (1 - enter) ^ 3
		local oy = (1 - ease) * S(8)

		a = a * ease

		if msg.mention then self:PaintMention(msg, left, y + oy, W, a) end

		for li, line in ipairs(L.lines) do
			self:DrawLine(line, left, y + oy + (li - 1) * (self.lh + gap), a, true)
		end

		cursor = y - msgGap
		lines = lines + #L.lines

		if lines >= T.LiveLines then break end
	end
end

function PANEL:PaintSelection(e, x, y, fi)
	if not self:HasSelection() then return end

	local a, b = ordered(self.anchor, self.caret)
	if fi < a.fi or fi > b.fi then return end

	local c1 = fi == a.fi and a.ci or 0
	local c2 = fi == b.fi and b.ci or e.line.n

	local x1 = self:XOf(e.line, c1)
	local x2 = self:XOf(e.line, c2)

	 
	 
	if fi < b.fi then x2 = max(x2, self.W) end

	if x2 > x1 then
		surface.SetDrawColor(T.Selection)
		surface.DrawRect(x + x1, y, x2 - x1, self.lh)
	end
end

function PANEL:PaintOpen(w, h)
	local left, top, W, H = self:ContentRect()

	 
	if self.stick then self.target = self:MaxScroll() end

	self.target = Clamp(self.target, 0, self:MaxScroll())
	self.shown = MRP.Approach(self.shown, self.target, MRP.Speed.Snap)

	if #self.flat == 0 then
		MRP.Draw.Text("Aucun message pour l'instant.", MRP.Font.HudText, left, top + H,
			T.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		return
	end

	local baseY = self:BaseY()
	local first = self:FindLine(top - baseY)
	local gap = S(T.LineGap)

	 
	 
	while first > 1 and not self.flat[first].first do first = first - 1 end

	for fi = first, #self.flat do
		local e = self.flat[fi]
		local y = baseY + e.y

		if y > top + H then break end

		if e.first and e.msg.mention then self:PaintMention(e.msg, left, y, W, 1) end

		self:PaintSelection(e, left, y, fi)
		self:DrawLine(e.line, left, y, 1, false)
	end

	 
	local bx, by, bw, bh, gy, gh = self:ScrollbarRect()

	if bx then
		local hover = MRP.Motion(self, "bar", (self.dragBar or (self:IsHovered() and select(1, self:CursorPos()) >= bx - S(6))) and 1 or 0, MRP.Speed.Fast)

		MRP.Draw.RoundedBox(bx, by, bw, bh, bw / 2, MRP.Alpha(T.Edge, T.Edge.a * (1 + hover)))
		MRP.Draw.RoundedBox(bx, gy, bw, gh, bw / 2, MRP.Alpha(T.Muted, 120 + 100 * hover))
	end

	 
	local ux, uy, uw, uh, label = self:UnreadRect()

	if ux then
		MRP.Draw.RoundedBox(ux, uy, uw, uh, uh / 2, T.Raise)
		MRP.Draw.Outline(ux, uy, uw, uh, uh / 2, 1, T.Edge)

		local is = S(14)
		MRP.Icon("arrowdown", ux + S(T.Pad), uy + (uh - is) / 2, is, T.Link)
		MRP.Draw.Text(label, MRP.Font.HudText, ux + S(T.Pad) + is + S(6), uy + uh / 2,
			T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function PANEL:Paint(w, h)
	self:EnsureLayout()

	if self.live then
		self:PaintLive(w, h)
	else
		self:PaintOpen(w, h)
	end
end

vgui.Register("MRPChatLog", PANEL, "Panel")

 
 
 

 
 
function MRP_Chat.Push(msg)
	if not msg or not msg.segs or #msg.segs == 0 then return end

	local list = MRP_Chat.Messages
	list[#list + 1] = msg

	local trimmed = false

	while #list > T.Keep do
		table.remove(list, 1)
		trimmed = true
	end

	if msg.mention and MRP_Chat.Pref("mention") == 1 then
		MRP.Play("Info")
	end

	 
	 
	local parts = {}

	for _, seg in ipairs(msg.segs) do
		if seg.t == "emoji" then
			parts[#parts + 1] = ":" .. seg.name .. ":"
		else
			parts[#parts + 1] = seg.col or T.Text
			parts[#parts + 1] = seg.s
		end
	end

	parts[#parts + 1] = "\n"
	MsgC(unpack(parts))

	local log = MRP_Chat.Log

	if IsValid(log) then log:OnPush(msg, trimmed) end

	hook.Run("MRP_Chat.Message", msg)
end


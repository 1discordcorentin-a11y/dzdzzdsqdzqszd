-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_view.lua














local C = MRP_Casino

C.View = C.View or {}
local V = C.View

local OVERLAY = "mrp_casino.view"

function V.Close(instant)
	local cur = V.current
	V.current = nil

	if IsValid(V.panel) then V.panel:Remove() end
	V.panel = nil

	if MRP.Overlay and MRP.Overlay.Has(OVERLAY) then MRP.Overlay.Leave(OVERLAY) end

	if MRP.Cam and MRP.Cam.Active() then
		MRP.Cam.Release(instant and { instant = true } or { duration = MRP.Duration.Base })
	end

	if cur and cur.onClose then cur.onClose(cur) end
end

 
 
 
 
function V.Open(opts)
	V.Close(true)
	V.current = opts
	V.notices = {}

	MRP.Cam.Take({ pos = opts.pos, ang = opts.ang, fov = opts.fov or 50, duration = MRP.Duration.Slow, drawviewer = false })
	 
	if MRP.Overlay then MRP.Overlay.Enter(OVERLAY, { keep = { chat = true, voice = true } }) end

	local pnl = vgui.Create("DPanel")
	pnl:SetSize(ScrW(), ScrH())
	pnl:SetPos(0, 0)
	pnl:MakePopup()
	pnl:SetKeyboardInputEnabled(false)
	pnl:SetCursor("blank")

	pnl.Paint = function(_, w, h)
		if opts.paint then opts.paint(w, h) end
		V.DrawNotices(w, h)
	end
	pnl.OnMousePressed = function(_, code)
		local x, y = input.GetCursorPos()
		if opts.press then opts.press(code, x, y) end
	end
	pnl.OnMouseReleased = function(_, code)
		local x, y = input.GetCursorPos()
		if opts.release then opts.release(code, x, y) end
	end
	pnl.OnCursorMoved = function(_, x, y) if opts.move then opts.move(x, y) end end
	pnl.OnMouseWheeled = function(_, d) if opts.wheel then opts.wheel(d) end end

	 
	local jumpKey = input.GetKeyCode(input.LookupBinding("+jump") or "SPACE")
	if not jumpKey or jumpKey <= 0 then jumpKey = KEY_SPACE end
	local armed = false

	pnl.Think = function()
		local me = LocalPlayer()

		 
		local typing = IsValid(vgui.GetKeyboardFocus()) or (MRP_Chat and MRP_Chat.IsOpen and MRP_Chat.IsOpen())
		local down = input.IsKeyDown(jumpKey)
		if typing then armed = false
		elseif not down then armed = true
		elseif armed then
			armed = false
			if opts.quit then return opts.quit() end
			return V.Close()
		end

		if gui.IsGameUIVisible() then
			gui.HideGameUI()
			if opts.quit then return opts.quit() end
			return V.Close()
		end

		if not IsValid(opts.ent) or not IsValid(me) or not me:Alive() then return V.Close() end
		if opts.alive and not opts.alive() then return V.Close() end

		if opts.think then opts.think() end
	end

	V.panel = pnl
end

function V.Active(kind)
	return V.current ~= nil and (kind == nil or V.current.kind == kind)
end

 
hook.Add("CreateMove", "MRP_Casino.View", function(cmd)
	if not V.current then return end
	cmd:ClearMovement()
	cmd:ClearButtons()
end)

 
hook.Add("PreDrawViewModel", "MRP_Casino.View", function() if V.current then return true end end)
hook.Add("PreDrawPlayerHands", "MRP_Casino.View", function() if V.current then return true end end)

 
if IsValid(V.panel) then V.panel:Remove() end
V.current = nil

 
 
 








local UI = C.UI
local PAL = UI.Pal

 
function V.Hints(w, h, items, title)
	local font, kfont, tfont = MRP.Font.HudText, MRP.Font.HudMicro, MRP.Font.HudStrong
	local pad, gap = MRP.SH(18), MRP.SH(18)
	local th = MRP.SH(44)

	local total = 0
	local parts = {}
	for i, it in ipairs(items) do
		local kw = MRP.TextWidth(it[1], kfont) + MRP.SH(16)
		local tw = MRP.TextWidth(it[2], font)
		parts[i] = { kw = kw, tw = tw }
		total = total + kw + MRP.SH(8) + tw + (i > 1 and gap or 0)
	end

	local tx = title and (MRP.TextWidth(title, tfont) + gap) or 0
	local bw = total + tx + pad * 2
	local x, y = (w - bw) / 2, h - th - MRP.SH(27)

	UI.Panel(x, y, bw, th, th / 2, MRP.SH(1), { single = true })

	local cx = x + pad
	local cy = y + th / 2

	if title then
		UI.Text(title, tfont, cx, cy, PAL.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + tx
	end

	for i, it in ipairs(items) do
		if i > 1 then cx = cx + gap end
		local p = parts[i]
		local kh = MRP.SH(24)
		UI.Box(cx, cy - kh / 2, p.kw, kh, MRP.SH(6), PAL.plumHi)
		UI.Ring(cx, cy - kh / 2, p.kw, kh, MRP.SH(6), MRP.SH(1), PAL.goldDeep)
		draw.SimpleText(it[1], kfont, cx + p.kw / 2, cy, PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cx = cx + p.kw + MRP.SH(8)
		draw.SimpleText(it[2], font, cx, cy, PAL.cream, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + p.tw
	end
end

 
function V.Balance(w, h, extra)
	local text = C.Me.loaded and C.Format(C.Me.chips) or "Solde en chargement…"
	local font = MRP.Font.HudValue
	local pad = MRP.SH(16)
	local chip = MRP.SH(26)
	local bw = MRP.TextWidth(text, font) + pad * 2 + chip + MRP.SH(12)
	local bh = MRP.SH(50)
	local x, y = MRP.SH(27), MRP.SH(27)

	UI.Panel(x, y, bw, bh, bh / 2, MRP.SH(1))
	 
	local cx, cy = x + pad + chip / 2, y + bh / 2
	UI.Circle(cx, cy, chip / 2, PAL.gold)
	UI.Circle(cx, cy, chip / 2 - MRP.SH(4), PAL.plum)
	UI.CircleRing(cx, cy, chip / 2 - MRP.SH(6), MRP.SH(1), PAL.goldDeep)
	UI.Text(text, font, x + pad + chip + MRP.SH(12), cy, PAL.cream, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, MRP.SH(1))

	if extra then
		UI.Text(extra, MRP.Font.HudText, x + MRP.SH(6), y + bh + MRP.SH(8), PAL.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, MRP.SH(1))
	end
end

 
function V.Countdown(w, frac, warn, label)
	local bw, bh = MRP.SH(300), MRP.SH(10)
	local x, y = (w - bw) / 2, MRP.SH(30)
	UI.Box(x - MRP.SH(3), y - MRP.SH(3), bw + MRP.SH(6), bh + MRP.SH(6), (bh + MRP.SH(6)) / 2, PAL.plumDeep)
	UI.Ring(x - MRP.SH(3), y - MRP.SH(3), bw + MRP.SH(6), bh + MRP.SH(6), (bh + MRP.SH(6)) / 2, MRP.SH(1), PAL.goldDeep)
	local fw = math.max(bw * math.Clamp(frac, 0, 1), bh)
	if warn then UI.Box(x, y, fw, bh, bh / 2, PAL.neon) else UI.Grad(x, y, fw, bh, bh / 2, PAL.goldDeep, PAL.gold) end
	UI.Text(label, MRP.Font.HudStrong, w / 2, y + MRP.SH(28), PAL.cream, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, MRP.SH(1))
end

 
function V.TipBox(x, y, bw, bh, over, name)
	local r = MRP.S(14)
	UI.Panel(x, y, bw, bh, r, MRP.S(1), over and { edge = PAL.neon } or nil)
	UI.Text("Pourboire", MRP.Font.HudStrong, x + bw / 2, y + bh / 2 - MRP.S(9), PAL.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(name or "", MRP.Font.HudText, x + bw / 2, y + bh / 2 + MRP.S(13), PAL.soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 
 
 
function V.LayoutButtons(w, h, list, right)
	local bw, bh, gap = MRP.SH(170), MRP.SH(58), MRP.SH(14)
	if right then
		local x = w - bw - MRP.S(36)
		for k, b in ipairs(list) do
			b.x, b.y, b.w, b.h = x, h - right - (#list - k + 1) * (bh + gap), bw, bh
		end
		return list
	end
	local total = #list * bw + math.max(0, #list - 1) * gap
	local x = (w - total) / 2
	local y = h - MRP.SH(27) - MRP.SH(44) - MRP.SH(18) - bh
	for k, b in ipairs(list) do
		b.x, b.y, b.w, b.h = x + (k - 1) * (bw + gap), y, bw, bh
	end
	return list
end

function V.DrawButtons(list, mx, my)
	local pal = PAL
	for _, b in ipairs(list) do
		local over = mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h
		local r = MRP.SH(12)
		if b.primary then
			UI.Action(b.x, b.y, b.w, b.h, r)
		else
			UI.Panel(b.x, b.y, b.w, b.h, r, MRP.SH(1), { single = true, edge = over and pal.neon or nil })
		end
		if over and b.primary then UI.Ring(b.x, b.y, b.w, b.h, r, MRP.SH(2), pal.cream) end
		local ink = b.primary and pal.plumDeep or pal.cream
		if b.sub then
			draw.SimpleText(b.label, MRP.Font.HudStrong, b.x + b.w / 2, b.y + b.h / 2 - MRP.SH(9), ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(b.sub, MRP.Font.HudMicro, b.x + b.w / 2, b.y + b.h / 2 + MRP.SH(12), b.primary and pal.plumDeep or pal.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText(b.label, MRP.Font.HudStrong, b.x + b.w / 2, b.y + b.h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

 
function V.ButtonAt(list, x, y)
	for _, b in ipairs(list or {}) do
		if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then return b end
	end
end

 
 
 
 
 
 
 
 
 

V.notices = V.notices or {}

 
 
local TONE = {
	success = "Success", danger = "Danger", warning = "Warning", brand = "Primary", info = "Info",
}

local function remember(data, kind, life)
	if not V.current then return end

	local text = data
	if istable(data) then
		text = data.text or data.title
		if isstring(data.title) and data.title ~= "" and data.text then text = data.title .. " : " .. data.text end
	end
	kind = istable(data) and data.kind or kind
	life = istable(data) and data.life or life
	text = tostring(text or "")
	if text == "" then return end

	 
	for _, n in ipairs(V.notices) do
		if n.text == text then
			n.born = RealTime()
			return
		end
	end

	table.insert(V.notices, 1, { text = text, kind = kind or "info", born = RealTime(), life = math.Clamp(tonumber(life) or 4, 2, 8) })
	while #V.notices > 3 do table.remove(V.notices) end
end

 
 
 
if MRP.Notify and MRP.Notify ~= C._notifyWrapper then
	local orig = MRP.Notify
	C._notifyWrapper = function(data, kind, life, ...)
		remember(data, kind, life)
		return orig(data, kind, life, ...)
	end
	MRP.Notify = C._notifyWrapper
end

function V.DrawNotices(w, h)
	local now = RealTime()
	local y = MRP.SH(77)
	local font = MRP.Font.HudStrong

	for i = #V.notices, 1, -1 do
		local n = V.notices[i]
		if now - n.born > n.life then table.remove(V.notices, i) end
	end

	for _, n in ipairs(V.notices) do
		local age = now - n.born
		local a = math.Clamp(math.min(age / 0.15, (n.life - age) / 0.4), 0, 1)
		local tw = MRP.TextWidth(n.text, font)
		local pad, dot, gap = MRP.SH(16), MRP.SH(9), MRP.SH(10)
		local bw, bh = pad + dot + gap + tw + pad, MRP.SH(40)
		local x = (w - bw) / 2
		local r = MRP.SH(MRP.Radius.MD)
		local col = MRP.Color[TONE[n.kind] or "Primary"] or MRP.Color.Primary

		surface.SetAlphaMultiplier(a)
		UI.Panel(x, y, bw, bh, bh / 2, MRP.SH(1), { single = true })
		UI.Circle(x + pad + dot / 2, y + bh / 2, dot / 2, UI.Tone[n.kind] or PAL.neon)
		draw.SimpleText(n.text, font, x + pad + dot + gap, y + bh / 2, PAL.cream, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)

		y = y + bh + MRP.SH(6)
	end
end

 
 
function V.Pointer(x, y, pressed)
	local r = MRP.S(pressed and 7 or 9)
	UI.Circle(x, y, r + MRP.S(3), PAL.plumDeep)
	UI.Circle(x, y, r, pressed and PAL.neon or PAL.gold)
end

 
function V.Trace(x0, x1, y)
	UI.Box(math.min(x0, x1), y - MRP.S(3), math.abs(x1 - x0), MRP.S(6), MRP.S(3), PAL.neon)
end


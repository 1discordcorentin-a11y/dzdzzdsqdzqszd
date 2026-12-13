-- oink.industries
-- lua source: addons/mrp_afk/lua/mrp_afk/cl_ecran.lua























local A = MRP_AFK

local NET_ETAT = "mrp_afk.etat"
local NET_GESTE = "mrp_afk.geste"
local OP_ETAT, OP_BILAN, OP_CONFIRMER = 1, 2, 3
local G_ENTRER, G_SORTIR, G_ECRAN, G_DEMANDER = 1, 2, 3, 5

local NB = string.char(0xC2, 0xA0)    

local CARD_W   = 1060
local PAD      = 36
local GAP_COL  = 36
local ICON_BOX = 40
local FADE     = 0.35

local LH_TIGHT = 1.2
local LH_TEXT  = 1.3

local function lh(role, mult) return MRP.LineHeight(role, mult) end

local function caption(text, x, y, col)
	MRP.Draw.Text(MRP.Upper(text), MRP.Font.Label, x, y, col or MRP.Color.TextMuted)
end

local function sound(kind)
	if MRP_Pause and MRP_Pause.Sound then MRP_Pause.Sound(kind) end
end

local function geste(op)
	net.Start(NET_GESTE)
		net.WriteUInt(op, 3)
	net.SendToServer()
end

 
local function clock(s)
	s = math.max(0, math.floor(s))
	if s >= 3600 then return ("%d:%02d:%02d"):format(math.floor(s / 3600), math.floor(s / 60) % 60, s % 60) end
	return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end

 
local function duree(s)
	s = math.max(0, math.floor(s))
	local h, m = math.floor(s / 3600), math.floor(s / 60) % 60
	if h > 0 then return m > 0 and ("%d h %d min"):format(h, m) or ("%d h"):format(h) end
	if m > 0 then return ("%d min"):format(m) end
	return ("%d s"):format(s)
end

local function kindOf(key)
	return A.Kinds[key] or { label = key, icon = "box", format = function(n) return tostring(n) end }
end

local function fmt(key, n)
	local k = kindOf(key)
	return k.format and k.format(n) or tostring(n)
end

 
local function mult(m)
	local t = string.format("%.2f", m)
	t = string.gsub(t, "0+$", "")
	t = string.gsub(t, "%.$", "")
	t = string.gsub(t, "%.", ",")
	return "×" .. t
end

 
 
local function lignesCote(cote)
	local out = {}
	cote = cote or {}

	if istable(cote.objets) and #cote.objets > 0 then
		local n, parts = 0, {}

		for i, o in ipairs(cote.objets) do
			n = n + (o[2] or 0)
			if i <= 3 then parts[#parts + 1] = (o[2] or 0) > 1 and (o[1] .. " x" .. o[2]) or o[1] end
		end

		if #cote.objets > 3 then parts[#parts + 1] = "..." end

		out[#out + 1] = { "box", n > 1 and (n .. " objets rangés") or "1 objet rangé",
			table.concat(parts, ", ") .. ". Ils reviennent à leur place." }
	end

	if (tonumber(cote.vehicules) or 0) > 0 then
		local n = cote.vehicules
		out[#out + 1] = { "key", n > 1 and (n .. " véhicules au garage") or "1 véhicule au garage",
			"À ressortir depuis le garage." }
	end

	if istable(cote.proprietes) then
		for _, p in ipairs(cote.proprietes) do
			if p[3] == "liberee" then
				out[#out + 1] = { "home", p[1] .. " libérée",
					(p[2] or 0) > 0 and ((MRP.Money and MRP.Money(p[2]) or p[2]) .. " remboursés.") or "Rien à rembourser." }
			else
				out[#out + 1] = { "home", p[1] .. " gardée", "Sa taxe est en pause." }
			end
		end
	end

	if (tonumber(cote.props) or 0) > 0 then
		local n = cote.props
		out[#out + 1] = { "trash", n > 1 and (n .. " props retirés") or "1 prop retiré", "Ils ne reviennent pas." }
	end

	if isstring(cote.metier) then
		out[#out + 1] = { "briefcase", cote.metier .. " mis en pause",
			"Repris au retour s'il reste une place." }
	end

	return out
end

 
 
 

local function bouton(parent, onDone)
	local b = vgui.Create("MRPButton", parent)
	b:SetVariant("primary")
	b:SetIcon("play")
	b:SetLabel("Reprendre")
	b:SetButtonSize("lg")
	b:SizeToLabel()

	b.m_hold = 0            
	b.m_pressAt = nil

	function b:SetHold(s)
		self.m_hold = s or 0
		self:SetLabel(self.m_hold > 0 and "Maintenir pour reprendre" or "Reprendre")
	end

	local basePressed = b.OnMousePressed
	local baseReleased = b.OnMouseReleased

	b.OnMousePressed = function(self, code)
		if basePressed then basePressed(self, code) end
		if code == MOUSE_LEFT and self.m_hold > 0 then
			self.m_pressAt = RealTime()
			self.m_tick = 0
		end
	end

	b.OnMouseReleased = function(self, code)
		self.m_pressAt = nil
		if baseReleased then baseReleased(self, code) end
	end

	local baseExited = b.OnCursorExited
	b.OnCursorExited = function(self, ...)
		self.m_pressAt = nil
		if baseExited then return baseExited(self, ...) end
	end

	b.DoClick = function(self)
		if self.m_hold > 0 then return end
		sound("click")
		onDone()
	end

	local baseThink = b.Think
	b.Think = function(self, ...)
		if baseThink then baseThink(self, ...) end
		if not self.m_pressAt then return end

		local t = RealTime() - self.m_pressAt

		if not input.IsMouseDown(MOUSE_LEFT) then
			self.m_pressAt = nil
			return
		end

		local tick = math.floor(t)
		if tick > (self.m_tick or 0) then
			self.m_tick = tick
			sound("click")
		end

		if t >= self.m_hold then
			self.m_pressAt = nil
			sound("close")
			onDone()
		end
	end

	 
	b.PaintOver = function(self, w, h)
		if not self.m_pressAt or self.m_hold <= 0 then return end

		local k = math.Clamp((RealTime() - self.m_pressAt) / self.m_hold, 0, 1)
		local r = MRP.S(MRP.Radius.LG)

		MRP.Draw.RoundedBox(0, 0, w * k, h, r, MRP.Fade(MRP.Color.TextOnBrand or color_black, 0.18))
	end

	return b
end

 
 
 

local CARD = {}

function CARD:Setup(screen)
	self.m_screen = screen
	self.m_wrap = {}
	self.m_flash = {}

	self.m_back = bouton(self, function() screen:Reprendre() end)
end

function CARD:State() return self.m_screen.m_state or {} end

function CARD:Flash(key) self.m_flash[key] = RealTime() end

 
function CARD:Measure(w)
	local st = self:State()
	local pad = MRP.S(PAD)
	local gapCol = MRP.S(GAP_COL)
	local colW = math.floor((w - pad * 2 - gapCol) / 2)
	local W = self.m_wrap
	local L = { colW = colW }

	W.sub = MRP.WrapText(st.mode == "auto"
		and "Vous étiez absent" .. NB .. ": votre personnage est à l'abri, hors du monde. Les gains tombent tout seuls."
		or "Votre personnage est à l'abri, hors du monde. Les gains tombent tout seuls, rien ne se passe autour.",
		MRP.Font.Body, colW)

	self.m_back:SetHold(st.mode == "auto" and 0 or (st.hold or 2))

	 
	local y = pad
	L.chip = y
	y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.XS)
	L.title = y
	y = y + lh("H1", 1.15) + MRP.S(MRP.Space.XXS)
	L.sub = y
	y = y + #W.sub * lh("Body", LH_TEXT) + MRP.S(MRP.Space.LG)

	local ip = MRP.S(MRP.Space.MD)
	L.gauge = y
	L.gaugeH = ip * 2 + lh("BodyStrong", LH_TIGHT) + MRP.S(MRP.Space.SM) + MRP.S(8) + MRP.S(MRP.Space.SM) + lh("Small", LH_TIGHT)
	y = y + L.gaugeH + MRP.S(MRP.Space.LG)

	L.rowsCap = y
	y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.SM)

	local rows = st.rows or {}
	local rowH = math.max(MRP.S(ICON_BOX), lh("BodyStrong", LH_TIGHT) + lh("Small", LH_TEXT))
	L.rowH = rowH
	L.rows = {}

	for i in ipairs(rows) do
		L.rows[i] = y
		y = y + rowH + (i < #rows and MRP.S(MRP.Space.SM) or 0)
	end

	if #rows == 0 then
		L.empty = y
		y = y + lh("Small", LH_TEXT)
	end

	y = y + MRP.S(MRP.Space.XL)
	L.button = y
	y = y + self.m_back:GetTall()

	L.hint = y + MRP.S(MRP.Space.SM)
	if st.mode == "auto" then y = L.hint + lh("Small", LH_TIGHT) end

	local leftH = y

	 
	local textW = colW - MRP.S(ICON_BOX) - MRP.S(MRP.Space.MD)
	local cote = lignesCote(st.cote)
	W.cote = {}

	for i, c in ipairs(cote) do W.cote[i] = { c, MRP.WrapText(c[3], MRP.Font.Small, textW) } end

	y = pad
	L.coteCap = y
	y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.SM)
	L.cote = {}

	if #W.cote == 0 then
		L.coteEmpty = y
		y = y + lh("Small", LH_TEXT)
	end

	for i, c in ipairs(W.cote) do
		L.cote[i] = y
		y = y + math.max(MRP.S(ICON_BOX), lh("BodyStrong", LH_TIGHT) + #c[2] * lh("Small", LH_TEXT))
			+ (i < #W.cote and MRP.S(MRP.Space.MD) or 0)
	end

	if st.news then
		y = y + MRP.S(MRP.Space.LG)
		L.rule = y
		y = y + MRP.S(MRP.Space.LG)
		L.newsCap = y
		y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.SM)

		L.stats = y
		L.statsH = MRP.S(MRP.Space.SM) * 2 + lh("Small", LH_TIGHT) + lh("H3", LH_TIGHT)
		y = y + L.statsH

		W.news = {}

		local announce = MRP_Pause and MRP_Pause.Setting and string.Trim(tostring(MRP_Pause.Setting("announce", "") or "")) or ""
		if announce ~= "" then
			W.news[#W.news + 1] = { "bell", "Annonce du staff", MRP.WrapText(announce, MRP.Font.Small, textW) }
		end

		local entries = MRP_News and MRP_News.Entries and MRP_News.Entries() or {}
		local last = entries[1]
		if last and isstring(last.x) and last.x ~= "" then
			local lines = MRP.WrapText(last.x, MRP.Font.Small, textW)
			while #lines > 3 do table.remove(lines) end
			W.news[#W.news + 1] = { "sparkle", "Dernière nouveauté", lines }
		end

		L.news = {}
		for i, n in ipairs(W.news) do
			y = y + MRP.S(MRP.Space.MD)
			L.news[i] = y
			y = y + math.max(MRP.S(ICON_BOX), lh("BodyStrong", LH_TIGHT) + #n[3] * lh("Small", LH_TEXT))
		end
	end

	local rightH = y

	self.m_L = L

	return math.max(leftH, rightH) + pad
end

function CARD:PerformLayout(w, h)
	local L = self.m_L
	if not L then return end

	local pad = MRP.S(PAD)

	self.m_back:SetWide(L.colW)
	self.m_back:SetPos(pad, L.button)
end

local function iconRow(x, y, icon, title, lines, tone)
	local is = MRP.S(ICON_BOX)
	local ii = MRP.S(20)

	MRP.Draw.RoundedBox(x, y, is, is, MRP.S(MRP.Radius.MD), tone == "muted" and MRP.Color.ControlBg or MRP.Color.PrimarySoft)
	MRP.Icon(icon, x + (is - ii) / 2, y + (is - ii) / 2, ii, tone == "muted" and MRP.Color.TextMuted or MRP.Color.Accent)

	local tx = x + is + MRP.S(MRP.Space.MD)
	MRP.Draw.Text(title, MRP.Font.BodyStrong, tx, y, MRP.Color.Text)

	local ty = y + lh("BodyStrong", LH_TIGHT)
	for _, line in ipairs(lines or {}) do
		MRP.Draw.Text(line, MRP.Font.Small, tx, ty, MRP.Color.TextMuted)
		ty = ty + lh("Small", LH_TEXT)
	end
end

 
local function prochain(st)
	local best, row

	for _, r in ipairs(st.rows or {}) do
		if not r.f and (not best or r.t < best) then best, row = r.t, r end
	end

	return best, row
end

function CARD:Paint(w, h)
	local screen = self.m_screen
	if not IsValid(screen) then return end

	local st = self:State()
	local L, W = self.m_L, self.m_wrap
	if not L then return end

	local r = MRP.S(MRP.Radius.XL)
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	local pad = MRP.S(PAD)
	local colW = L.colW
	local now = CurTime()
	local real = RealTime()
	local since = screen:Elapsed()

	 
	local chipH = lh("Label", LH_TIGHT)
	local dotR = MRP.S(5)
	local pulse = (real * 0.5) % 1
	local dx, dy = pad + dotR, L.chip + chipH / 2
	MRP.Draw.Circle(dx, dy, dotR + MRP.S(8) * pulse, MRP.Fade(MRP.Color.Accent, (1 - pulse) * 0.35))
	MRP.Draw.Circle(dx, dy, dotR, MRP.Color.Accent)
	caption("AFK Farm", pad + dotR * 2 + MRP.S(MRP.Space.SM), L.chip + (chipH - lh("Label", 1)) / 2, MRP.Color.Accent)

	if (st.ultra or 1) > 1 then
		local label = "Ultra " .. mult(st.ultra)
		surface.SetFont(MRP.Font.Label)
		local tw = surface.GetTextSize(MRP.Upper(label))
		local cw = tw + MRP.S(MRP.Space.SM) * 2
		local cx = pad + colW - cw
		MRP.Draw.RoundedBox(cx, L.chip - MRP.S(2), cw, chipH + MRP.S(4), MRP.S(MRP.Radius.Pill), MRP.Color.PrimarySoft)
		caption(label, cx + MRP.S(MRP.Space.SM), L.chip + (chipH - lh("Label", 1)) / 2, MRP.Color.Accent)
	end

	MRP.Draw.Text("Vous êtes en pause", MRP.Font.H1, pad, L.title, MRP.Color.Text)

	local y = L.sub
	for _, line in ipairs(W.sub) do
		MRP.Draw.Text(line, MRP.Font.Body, pad, y, MRP.Color.TextMuted)
		y = y + lh("Body", LH_TEXT)
	end

	 
	local ip = MRP.S(MRP.Space.MD)
	MRP.Draw.RoundedBox(pad, L.gauge, colW, L.gaugeH, MRP.S(MRP.Radius.LG), MRP.Color.ControlBg)

	local gy = L.gauge + ip
	local nextAt, nextRow = prochain(st)
	local left, frac

	if not nextAt then
		MRP.Draw.Text((#(st.rows or {}) == 0) and "Pas de gain en ce moment" or "Plafonds atteints",
			MRP.Font.BodyStrong, pad + ip, gy, MRP.Color.Text)
		frac = 1
	else
		left = math.max(0, nextAt - now)
		local span = math.max(1, nextRow.e)
		local start = math.max(st.since or 0, nextAt - span)
		frac = math.Clamp((now - start) / math.max(1, nextAt - start), 0, 1)

		local label = now < (st.min or 0) and "Premier gain dans" or "Prochain gain dans"
		MRP.Draw.Text(label, MRP.Font.BodyStrong, pad + ip, gy, MRP.Color.Text)
		MRP.Draw.Text(clock(left), MRP.Font.BodyStrong, pad + colW - ip, gy, MRP.Color.Accent, TEXT_ALIGN_RIGHT)
	end

	local by = gy + lh("BodyStrong", LH_TIGHT) + MRP.S(MRP.Space.SM)
	local bw, bh = colW - ip * 2, MRP.S(8)
	MRP.Draw.RoundedBox(pad + ip, by, bw, bh, bh / 2, MRP.Color.Surface)
	if frac > 0 then MRP.Draw.RoundedBox(pad + ip, by, math.max(bh, bw * frac), bh, bh / 2, MRP.Color.Accent) end

	local sy = by + bh + MRP.S(MRP.Space.SM)
	MRP.Draw.Text("En pause depuis " .. duree(since), MRP.Font.Small, pad + ip, sy, MRP.Color.TextMuted)
	if nextRow then
		MRP.Draw.Text("+" .. fmt(nextRow.k, nextRow.n), MRP.Font.Small, pad + colW - ip, sy, MRP.Color.TextSoft, TEXT_ALIGN_RIGHT)
	end

	 
	caption("Ce qui tombe", pad, L.rowsCap)

	if L.empty then
		MRP.Draw.Text("Rien pour l'instant" .. NB .. ": l'AFK Farm ne rapporte rien.", MRP.Font.Small, pad, L.empty, MRP.Color.TextMuted)
	end

	for i, row in ipairs(st.rows or {}) do
		local ry = L.rows[i]
		local k = kindOf(row.k)

		local flash = self.m_flash[row.k]
		if flash and real - flash < 1.6 then
			local a = 1 - (real - flash) / 1.6
			MRP.Draw.RoundedBox(pad - MRP.S(MRP.Space.XS), ry - MRP.S(MRP.Space.XXS), colW + MRP.S(MRP.Space.XS) * 2,
				L.rowH + MRP.S(MRP.Space.XXS) * 2, MRP.S(MRP.Radius.MD), MRP.Fade(MRP.Color.Success, 0.14 * a))
		end

		local every = math.floor((row.e or 600) / 60)
		local sub = ("+%s toutes les %d min"):format(fmt(row.k, row.n), every)
		iconRow(pad, ry, k.icon or "box", k.label or row.k, { sub })

		local right = pad + colW
		MRP.Draw.Text((row.g or 0) > 0 and ("+" .. fmt(row.k, row.g)) or "0", MRP.Font.BodyStrong, right, ry,
			(row.g or 0) > 0 and MRP.Color.Success or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)

		local status = row.f and "Plafond atteint" or ("dans " .. clock(math.max(0, (row.t or now) - now)))
		MRP.Draw.Text(status, MRP.Font.Small, right, ry + lh("BodyStrong", LH_TIGHT), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)

		if flash and real - flash < 1.2 then
			local kk = (real - flash) / 1.2
			MRP.Draw.Text("+" .. fmt(row.k, self.m_flashN and self.m_flashN[row.k] or row.n), MRP.Font.Title,
				right - MRP.S(120), ry - MRP.S(20) * kk, MRP.Fade(MRP.Color.Success, 1 - kk), TEXT_ALIGN_RIGHT)
		end
	end

	if st.mode == "auto" then
		MRP.Draw.Text("ou appuyez sur n'importe quelle touche", MRP.Font.Small, pad + colW / 2, L.hint, MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER)
	end

	 
	local rx = pad + colW + MRP.S(GAP_COL)
	MRP.Draw.Box(rx - MRP.S(GAP_COL) / 2, pad, MRP.S(1), h - pad * 2, MRP.Color.BorderSoft)

	caption("Rangé jusqu'à votre retour", rx, L.coteCap)

	if L.coteEmpty then
		MRP.Draw.Text("Rien à ranger" .. NB .. ": vous n'aviez rien dehors.", MRP.Font.Small, rx, L.coteEmpty, MRP.Color.TextMuted)
	end

	for i, c in ipairs(W.cote) do
		iconRow(rx, L.cote[i], c[1][1], c[1][2], c[2], c[1][1] == "trash" and "muted" or nil)
	end

	if st.news and L.newsCap then
		MRP.Draw.Box(rx, L.rule, colW, MRP.S(1), MRP.Color.BorderSoft)
		caption("En ville", rx, L.newsCap)

		 
		local stats = {
			{ "Joueurs en ligne", tostring(player.GetCount()) },
			{ "Heure en ville", MRP_Cycle and MRP_Cycle.GetTimeString and MRP_Cycle.GetTimeString() or os.date("%H:%M") },
			{ "Dans l'AFK Farm", tostring(screen:CountFarm()) },
		}

		local cw = (colW - MRP.S(MRP.Space.SM) * 2) / 3
		for i, s in ipairs(stats) do
			local cx = rx + (i - 1) * (cw + MRP.S(MRP.Space.SM))
			MRP.Draw.RoundedBox(cx, L.stats, cw, L.statsH, MRP.S(MRP.Radius.LG), MRP.Color.ControlBg)
			MRP.Draw.Text(s[1], MRP.Font.Small, cx + MRP.S(MRP.Space.SM), L.stats + MRP.S(MRP.Space.SM), MRP.Color.TextMuted)
			MRP.Draw.Text(s[2], MRP.Font.H3, cx + MRP.S(MRP.Space.SM), L.stats + MRP.S(MRP.Space.SM) + lh("Small", LH_TIGHT),
				MRP.Color.Text)
		end

		for i, n in ipairs(W.news or {}) do iconRow(rx, L.news[i], n[1], n[2], n[3]) end
	end
end

vgui.Register("MRPAFKCarte", CARD, "EditablePanel")

 
 
 

local SCREEN = {}

function SCREEN:Init()
	self.m_born = RealTime()
	self.m_closing = nil
	self.m_preview = false
	self.m_state = {}

	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:SetAlpha(0)

	self.m_game = vgui.Create("MRPAFKEtincelles", self)

	self.m_card = vgui.Create("MRPAFKCarte", self)
	self.m_card:Setup(self)

	if MRP.Vif and MRP.Vif.OpenWindow then MRP.Vif.OpenWindow(self.m_card) end
end

function SCREEN:SetState(st)
	self.m_state = st or {}
	self.m_game:SetVisible(self.m_state.jeu ~= false)
	self:InvalidateLayout(true)
end

function SCREEN:Elapsed()
	if self.m_preview then return 754 + (RealTime() - self.m_born) end
	return math.max(0, CurTime() - (self.m_state.since or CurTime()))
end

function SCREEN:CountFarm()
	local n = 0
	for _, p in player.Iterator() do if A.InFarm(p) then n = n + 1 end end
	if self.m_preview then n = math.max(n, 1) end
	return n
end

function SCREEN:Gains(list)
	self.m_card.m_flashN = self.m_card.m_flashN or {}

	for _, g in ipairs(list or {}) do
		self.m_card:Flash(g[1])
		self.m_card.m_flashN[g[1]] = g[2]
	end

	sound("open")
end

function SCREEN:Reprendre()
	if self.m_closing then return end

	if self.m_preview then
		if MRP.Notify then MRP.Notify("Aperçu" .. NB .. ": ce bouton ferait revenir le joueur.", "info") end
		return self:Fermer()
	end

	geste(G_SORTIR)
end

function SCREEN:Fermer()
	if self.m_closing then return end
	self.m_closing = RealTime()
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
end

 
 
local IGNORE = {
	[KEY_LSHIFT] = true, [KEY_RSHIFT] = true, [KEY_LCONTROL] = true, [KEY_RCONTROL] = true,
	[KEY_LALT] = true, [KEY_RALT] = true, [KEY_LWIN] = true, [KEY_RWIN] = true,
	[KEY_F12] = true, [KEY_TAB] = true,
}

function SCREEN:OnKeyCodePressed(code)
	if self.m_closing or IGNORE[code] then return end

	if self.m_preview then
		if code == KEY_ESCAPE then self:Fermer() end
		return
	end

	 
end

 
 
 
function SCREEN:WatchKeys(now)
	if self.m_preview or self.m_closing or self.m_state.mode ~= "auto" then return end

	local held = self.m_held
	if not held then
		held = {}
		for code = 1, KEY_LAST do if input.IsKeyDown(code) then held[code] = true end end
		self.m_held = held
		return
	end

	if now - self.m_born < 0.8 then return end

	for code = 1, KEY_LAST do
		if input.IsKeyDown(code) then
			if not held[code] and not IGNORE[code] and code ~= KEY_ESCAPE then
				if now - (self.m_sent or 0) > 1 then
					self.m_sent = now
					self:Reprendre()
				end
				return
			end
		else
			held[code] = nil
		end
	end
end

function SCREEN:Think()
	local now = RealTime()
	local a

	self:WatchKeys(now)

	if self.m_closing then
		a = 1 - (now - self.m_closing) / FADE
		if a <= 0 then
			self:Remove()
			return
		end
	else
		a = math.min(1, (now - self.m_born) / FADE)

		if not self.m_preview and not self.m_ack and now - (self.m_ackSent or 0) > 2 then
			geste(G_ECRAN)
			self.m_ackSent = now
		end

		 
		if not self.m_preview and now - self.m_born > 3 and IsValid(LocalPlayer()) and not A.InFarm(LocalPlayer()) then
			self:Fermer()
		end
	end

	self:SetAlpha(math.Clamp(a, 0, 1) * 255)

	if self:GetWide() ~= ScrW() or self:GetTall() ~= ScrH() then
		self:SetSize(ScrW(), ScrH())
	end

	 
	 
end

function SCREEN:PerformLayout(w, h)
	local card = self.m_card
	local cw = math.min(MRP.S(CARD_W), w - MRP.S(32))
	local ch = card:Measure(cw)

	local logo = MRP.S(MRP.LogoSize.Screen)
	local gapLogo = MRP.S(MRP.Space.XL)
	local total = logo + gapLogo + ch

	local top = math.max(MRP.S(24), math.floor((h - total) / 2) - MRP.S(MRP.Space.XL))

	self.m_logoY = top
	card:SetSize(cw, ch)
	card:SetPos(math.floor((w - cw) / 2), top + logo + gapLogo)
	card:InvalidateLayout(true)

	self.m_game:SetPos(0, 0)
	self.m_game:SetSize(w, h)
	self.m_game:MoveToBack()

	if IsValid(self.m_close) then
		local m = MRP.S(MRP.Space.XL)
		self.m_close:SetPos(w - m - self.m_close:GetWide(), h - m - self.m_close:GetTall())
	end
end

function SCREEN:Paint(w, h)
	MRP.Draw.Ambient(0, 0, w, h)
end

function SCREEN:PaintOver(w, h)
	local size = MRP.S(MRP.LogoSize.Screen)
	local lw = MRP.Logo.WordWidth and MRP.Logo.WordWidth(size) or 0
	if not MRP.Logo.DrawWord((w - lw) / 2, self.m_logoY or 0, size) then
		MRP.Draw.Text("ModernlyRP", MRP.Font.H1, w / 2, (self.m_logoY or 0) + size / 2, MRP.Color.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local card = self.m_card
	if IsValid(card) then
		local cx, cy = card:GetPos()
		MRP.Draw.Spark(cx, cy)
	end

	local m = MRP.S(MRP.Space.XL)

	if self.m_state.jeu ~= false and IsValid(self.m_game) then
		self.m_game:PaintScore(m, h - m - MRP.S(40))
	end

	MRP.Draw.Text("Maj + Échap" .. NB .. ": menu de Garry's Mod", MRP.Font.Micro, w / 2, h - m - lh("Micro", LH_TIGHT),
		MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPAFKEcran", SCREEN, "EditablePanel")

 
 
 

local BILAN = {}

local BILAN_W = 560
local BILAN_LIFE = 10

function BILAN:Init()
	self.m_born = RealTime()
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetAlpha(0)
end

function BILAN:Setup(b)
	local lines = {}

	for _, k in ipairs(A.SortedKinds()) do
		local n = b.gains and b.gains[k.id]
		if n and n > 0 then lines[#lines + 1] = { k.icon or "box", "+" .. fmt(k.id, n), k.label } end
	end

	if #lines == 0 then
		lines[#lines + 1] = { "clock", "Rien n'est tombé", "Le premier gain arrive après quelques minutes de pause." }
	end

	local cote = b.cote or {}

	if istable(cote.objets) and #cote.objets > 0 then
		lines[#lines + 1] = { "box", "Vos objets reviennent", "Remis à leur place dans quelques secondes." }
	end

	if (tonumber(cote.vehicules) or 0) > 0 then
		lines[#lines + 1] = { "key", "Vos véhicules sont au garage", "Ressortez-les quand vous voulez." }
	end

	if istable(b.metier) then
		if b.metier[2] then
			lines[#lines + 1] = { "briefcase", "Vous reprenez " .. tostring(b.metier[1]), "Votre métier vous attendait." }
		else
			lines[#lines + 1] = { "briefcase", "Plus de place en " .. tostring(b.metier[1]),
				"Vous restez Citoyen. Le menu F4 vous attend." }
		end
	end

	self.m_lines = lines
	self.m_duree = b.duree or 0
end

function BILAN:Measure(w)
	local pad = MRP.S(28)
	local textW = w - pad * 2 - MRP.S(ICON_BOX) - MRP.S(MRP.Space.MD)
	local y = pad + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.XS) + lh("H2", 1.15) + MRP.S(MRP.Space.XXS)
		+ lh("Body", LH_TEXT) + MRP.S(MRP.Space.LG)

	self.m_wrapped = {}
	self.m_rowsY = {}

	for i, l in ipairs(self.m_lines) do
		self.m_wrapped[i] = MRP.WrapText(l[3], MRP.Font.Small, textW)
		self.m_rowsY[i] = y
		y = y + math.max(MRP.S(ICON_BOX), lh("BodyStrong", LH_TIGHT) + #self.m_wrapped[i] * lh("Small", LH_TEXT))
			+ MRP.S(MRP.Space.SM)
	end

	return y - MRP.S(MRP.Space.SM) + pad
end

function BILAN:Think()
	local t = RealTime() - self.m_born
	local a

	if t > BILAN_LIFE then
		a = 1 - (t - BILAN_LIFE) / FADE
		if a <= 0 then
			self:Remove()
			return
		end
	else
		a = math.min(1, t / FADE)
	end

	self:SetAlpha(math.Clamp(a, 0, 1) * 255)
end

function BILAN:Paint(w, h)
	local r = MRP.S(MRP.Radius.XL)
	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	local pad = MRP.S(28)
	local y = pad

	caption("De retour", pad, y, MRP.Color.Success)
	y = y + lh("Label", LH_TIGHT) + MRP.S(MRP.Space.XS)
	MRP.Draw.Text("Pendant votre absence", MRP.Font.H2, pad, y, MRP.Color.Text)
	y = y + lh("H2", 1.15) + MRP.S(MRP.Space.XXS)
	MRP.Draw.Text("En pause pendant " .. duree(self.m_duree) .. ".", MRP.Font.Body, pad, y, MRP.Color.TextMuted)

	for i, l in ipairs(self.m_lines) do iconRow(pad, self.m_rowsY[i], l[1], l[2], self.m_wrapped[i]) end

	 
	local k = math.Clamp(1 - (RealTime() - self.m_born) / BILAN_LIFE, 0, 1)
	MRP.Draw.RoundedBox(r, h - MRP.S(3), (w - r * 2) * k, MRP.S(3), MRP.S(2), MRP.Fade(MRP.Color.Accent, 0.6))
end

function BILAN:PaintOver()
	MRP.Draw.Spark(0, 0)
end

vgui.Register("MRPAFKBilan", BILAN, "EditablePanel")

 
 
 

local function ouvrir(st, preview)
	preview = preview and true or false

	 
	if IsValid(A.Panel) and not A.Panel.m_closing and A.Panel.m_preview ~= preview then
		A.Panel:Remove()
		A.Panel = nil
	end

	if IsValid(A.Panel) and not A.Panel.m_closing then
		A.Panel:SetState(st)
		return A.Panel
	end

	if MRP_Pause and MRP_Pause.Close and MRP_Pause.IsOpen and MRP_Pause.IsOpen() then MRP_Pause.Close(true) end

	local p = vgui.Create("MRPAFKEcran")
	p.m_preview = preview and true or false
	p:SetState(st)
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)

	if preview then
		local b = vgui.Create("MRPButton", p)
		b:SetVariant("ghost")
		b:SetIcon("close")
		b:SetLabel("Fermer l'aperçu")
		b:SetButtonSize("sm")
		b:SizeToLabel()
		b.DoClick = function() p:Fermer() end
		p.m_close = b
		p:InvalidateLayout()
	end

	A.Panel = p
	sound("open")

	return p
end

local function bilan(b)
	if IsValid(A.Panel) then A.Panel:Fermer() end
	if IsValid(A.BilanPanel) then A.BilanPanel:Remove() end

	local p = vgui.Create("MRPAFKBilan")
	p:Setup(b)

	local w = math.min(MRP.S(BILAN_W), ScrW() - MRP.S(32))
	local h = p:Measure(w)
	p:SetSize(w, h)
	p:SetPos(math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.12))

	A.BilanPanel = p
end

A.Bilan = bilan

net.Receive(NET_ETAT, function()
	local op = net.ReadUInt(3)
	local data = MRP.Net.ReadTable(32000)
	if not istable(data) then return end

	if op == OP_ETAT then
		local first = not (IsValid(A.Panel) and not A.Panel.m_closing and not A.Panel.m_preview)
		local p = ouvrir(data, false)

		 
		 
		p.m_ack = data.ack == true
		if first or not p.m_ack then
			geste(G_ECRAN)
			p.m_ackSent = RealTime()
		end
		if istable(data.last) then p:Gains(data.last) end
	elseif op == OP_BILAN then
		bilan(data)
	elseif op == OP_CONFIRMER then
		A.Confirmer()
	end
end)

 
 
function A.Demander()
	geste(G_DEMANDER)
end

 
 
 
function A.Confirmer()
	if IsValid(A.Confirmation) then return end
	if IsValid(A.Panel) and not A.Panel.m_closing and not A.Panel.m_preview then return end

	local lignes = { "Votre personnage quitte le monde jusqu'à votre retour" .. NB .. ": personne ne le voit, personne ne peut le toucher." }
	local r = A.Rangements()

	if #r > 0 then
		lignes[#lignes + 1] = ""
		lignes[#lignes + 1] = "En entrant" .. NB .. ":"
		for _, t in ipairs(r) do lignes[#lignes + 1] = "•  " .. t end
	end

	lignes[#lignes + 1] = ""
	lignes[#lignes + 1] = "Pour revenir, maintenez « Reprendre » sur l'écran."

	A.Confirmation = MRP.Confirm("Entrer dans l'AFK Farm" .. NB .. "?", table.concat(lignes, "\n"), function()
		geste(G_ENTRER)
	end, { confirmLabel = "Entrer", cancelLabel = "Rester" })
end

 
hook.Add("OnPauseMenuShow", "MRP_AFK.Ecran", function()
	local p = A.Panel
	if not IsValid(p) or p.m_closing then return end

	if p.m_preview then
		p:Fermer()
	elseif p.m_state.mode == "auto" then
		p:Reprendre()
	end

	return false
end)

 
function A.Preview()
	if MRP_Pause and MRP_Pause.Close and MRP_Pause.IsOpen and MRP_Pause.IsOpen() then MRP_Pause.Close(true) end

	local now = CurTime()
	local rows = {}

	for _, r in ipairs(A.Setting("gains") or {}) do
		if A.Kinds[r.key] and r.actif ~= false and (tonumber(r.montant) or 0) > 0 then
			local every = math.max(60, (tonumber(r.toutes) or 10) * 60)
			rows[#rows + 1] = { k = r.key, n = r.montant, e = every, t = now + every * 0.4, g = r.montant, p = 0 }
		end
	end

	return ouvrir({
		mode = "volontaire", since = now - 754, min = now - 454,
		hold = tonumber(A.Setting("maintien")) or 2, ultra = A.UltraMult(LocalPlayer()),
		rows = rows,
		cote = {
			objets = { { "Imprimante", 2 }, { "Caméra", 1 } },
			vehicules = 1,
			proprietes = { { "Appartement 12", 18000, "liberee" } },
			props = 7,
			metier = "Officier du R.P.D.",
		},
		jeu = A.Setting("jeu") == true,
		news = A.Setting("nouvelles") == true,
	}, true)
end

concommand.Add("mrp_afk_apercu", function() A.Preview() end, nil, "Aperçu de l'écran AFK Farm.")


-- oink.industries
-- lua source: addons/mrp_afk/lua/mrp_afk/cl_etincelles.lua















local GAME = {}

local SERIE_DELAI = 2.5       
local MAX_EN_VOL = 9
local RAYON_PRISE = 34        

function GAME:Init()
	self.m_sparks = {}
	self.m_pops = {}
	self.m_score = 0
	self.m_serie = 0
	self.m_lastCatch = -100
	self.m_next = RealTime() + 1.2
	self.m_record = tonumber(cookie.GetString("mrp_afk_record", "0")) or 0
	self.m_active = true
	self:SetMouseInputEnabled(true)
	self:SetCursor("arrow")
end

function GAME:SetActive(on) self.m_active = on and true or false end

 
function GAME:SetAvoid(rects) self.m_avoid = rects end

local function inside(rects, x, y)
	for _, r in ipairs(rects or {}) do
		if x >= r[1] and x <= r[1] + r[3] and y >= r[2] and y <= r[2] + r[4] then return true end
	end
	return false
end

function GAME:Spawn()
	local w, h = self:GetSize()
	local s = MRP.S(1)
	local vitesse = (55 + math.min(self.m_serie, 30) * 6) * s

	 
	local side = math.random(4)
	local x, y, a

	if side == 1 then x, y, a = -40 * s, math.Rand(0.1, 0.9) * h, math.Rand(-35, 35)
	elseif side == 2 then x, y, a = w + 40 * s, math.Rand(0.1, 0.9) * h, 180 + math.Rand(-35, 35)
	elseif side == 3 then x, y, a = math.Rand(0.1, 0.9) * w, -40 * s, 90 + math.Rand(-35, 35)
	else x, y, a = math.Rand(0.1, 0.9) * w, h + 40 * s, 270 + math.Rand(-35, 35) end

	local rad = math.rad(a)

	self.m_sparks[#self.m_sparks + 1] = {
		x = x, y = y,
		vx = math.cos(rad) * vitesse, vy = math.sin(rad) * vitesse,
		born = RealTime(),
		phase = math.Rand(0, math.pi * 2),
		size = math.Rand(0.8, 1.15),
		rot = math.Rand(-20, 20),
	}
end

function GAME:Catch(i, sp)
	table.remove(self.m_sparks, i)

	local now = RealTime()

	if now - self.m_lastCatch <= SERIE_DELAI then
		self.m_serie = self.m_serie + 1
	else
		self.m_serie = 1
	end

	self.m_lastCatch = now
	self.m_score = self.m_score + 1

	if self.m_score > self.m_record then
		self.m_record = self.m_score
		self.m_newRecord = true
		cookie.Set("mrp_afk_record", tostring(self.m_record))
	end

	self.m_pops[#self.m_pops + 1] = { x = sp.x, y = sp.y, t = now, serie = self.m_serie }

	if MRP_Pause and MRP_Pause.Sound then MRP_Pause.Sound("click") end
end

function GAME:Think()
	local now = RealTime()
	local dt = math.min(FrameTime(), 0.1)
	local w, h = self:GetSize()

	if self.m_active and now >= self.m_next and #self.m_sparks < MAX_EN_VOL then
		self:Spawn()
		local cadence = math.max(0.45, 1.6 - math.min(self.m_serie, 25) * 0.045)
		self.m_next = now + cadence * math.Rand(0.8, 1.25)
	end

	local mx, my = self:CursorPos()
	local survol = self:IsHovered() or vgui.GetHoveredPanel() == self
	local prise = MRP.S(RAYON_PRISE)

	for i = #self.m_sparks, 1, -1 do
		local sp = self.m_sparks[i]

		 
		local wob = math.sin(now * 1.6 + sp.phase) * 18 * MRP.S(1)
		local len = math.max(1, math.sqrt(sp.vx * sp.vx + sp.vy * sp.vy))

		sp.x = sp.x + (sp.vx + (-sp.vy / len) * wob) * dt
		sp.y = sp.y + (sp.vy + (sp.vx / len) * wob) * dt

		local dx, dy = mx - sp.x, my - sp.y

		if survol and self.m_active and dx * dx + dy * dy <= prise * prise then
			self:Catch(i, sp)
		elseif sp.x < -120 or sp.y < -120 or sp.x > w + 120 or sp.y > h + 120 then
			table.remove(self.m_sparks, i)

			 
			if now - sp.born > 2 then self.m_serie = 0 end
		end
	end

	for i = #self.m_pops, 1, -1 do
		if now - self.m_pops[i].t > 0.8 then table.remove(self.m_pops, i) end
	end

	if self.m_serie > 0 and now - self.m_lastCatch > SERIE_DELAI then self.m_serie = 0 end
end

function GAME:Paint(w, h)
	local now = RealTime()
	local m = MRP.Logo and MRP.Logo.Spark

	 
	 
	if m and not m:IsError() then
		for _, sp in ipairs(self.m_sparks) do
			local fadeIn = math.min(1, (now - sp.born) / 0.4)
			local box = MRP.S(58) * sp.size * (0.92 + 0.08 * math.sin(now * 3 + sp.phase))

			surface.SetAlphaMultiplier(fadeIn)
			MRP.Draw.Image(m, sp.x - box / 2, sp.y - box / 2, box, box, color_white)
			surface.SetAlphaMultiplier(1)
		end
	end

	for _, p in ipairs(self.m_pops) do
		local k = (now - p.t) / 0.8
		local ease = 1 - (1 - k) ^ 3

		MRP.Draw.Circle(p.x, p.y, MRP.S(10) + MRP.S(34) * ease, MRP.Fade(MRP.Color.Accent, (1 - k) * 0.28))

		local label = p.serie > 1 and ("+1  ×" .. p.serie) or "+1"
		MRP.Draw.Text(label, MRP.Font.BodyStrong, p.x, p.y - MRP.S(18) - MRP.S(26) * ease,
			MRP.Fade(MRP.Color.Text, 1 - k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
function GAME:PaintScore(x, y)
	local pad = MRP.S(MRP.Space.SM)
	local h = MRP.S(40)
	local cx = x

	local function chip(label, value, accent)
		surface.SetFont(MRP.Font.Small)
		local lw = surface.GetTextSize(label)
		surface.SetFont(MRP.Font.BodyStrong)
		local vw = surface.GetTextSize(value)
		local w = pad * 2 + lw + MRP.S(MRP.Space.XS) + vw

		MRP.Draw.RoundedBox(cx, y, w, h, MRP.S(MRP.Radius.LG), MRP.Color.Surface)
		MRP.Draw.Outline(cx, y, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		MRP.Draw.Text(label, MRP.Font.Small, cx + pad, y + h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(value, MRP.Font.BodyStrong, cx + pad + lw + MRP.S(MRP.Space.XS), y + h / 2,
			accent and MRP.Color.Accent or MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		cx = cx + w + MRP.S(MRP.Space.XS)
	end

	chip("Étincelles", tostring(self.m_score))
	if self.m_serie > 1 then chip("Série", "×" .. self.m_serie, true) end
	chip(self.m_newRecord and "Nouveau record" or "Record", tostring(self.m_record), self.m_newRecord)

	return h
end

vgui.Register("MRPAFKEtincelles", GAME, "Panel")


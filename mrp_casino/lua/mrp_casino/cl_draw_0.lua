-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_draw.lua















local C = MRP_Casino

C.Draw3D = C.Draw3D or {}
local D = C.Draw3D

D.MAT = CreateMaterial("mrp_casino_look_v1", "VertexLitGeneric", {
	["$basetexture"] = "color/white",
	["$model"] = 1,
	["$nocull"] = 1,
})

 
D.GLOW = CreateMaterial("mrp_casino_glow_v1", "UnlitGeneric", {
	["$basetexture"] = "color/white",
	["$vertexcolor"] = 1,
	["$vertexalpha"] = 1,
	["$nocull"] = 1,
})

D.cache = D.cache or {}

local TAU = math.pi * 2

local function build(key, fn)
	local m = D.cache[key]
	if m then return m end

	local verts = {}
	fn(function(p, n) verts[#verts + 1] = { p, n } end)
	if #verts == 0 then return nil end

	m = Mesh()
	mesh.Begin(m, MATERIAL_TRIANGLES, #verts / 3)
	for _, v in ipairs(verts) do
		mesh.Position(v[1])
		mesh.Normal(v[2])
		mesh.Color(255, 255, 255, 255)
		mesh.TexCoord(0, 0, 0)
		mesh.AdvanceVertex()
	end
	mesh.End()

	D.cache[key] = m
	return m
end

local function quad(emit, a, b, c, d, n)
	emit(a, n) emit(b, n) emit(c, n)
	emit(a, n) emit(c, n) emit(d, n)
end

 
function D.Box(mins, maxs)
	local key = ("box%s%s"):format(tostring(mins), tostring(maxs))
	return build(key, function(emit)
		local x0, y0, z0 = mins.x, mins.y, mins.z
		local x1, y1, z1 = maxs.x, maxs.y, maxs.z
		quad(emit, Vector(x1, y0, z0), Vector(x1, y1, z0), Vector(x1, y1, z1), Vector(x1, y0, z1), Vector(1, 0, 0))
		quad(emit, Vector(x0, y1, z0), Vector(x0, y0, z0), Vector(x0, y0, z1), Vector(x0, y1, z1), Vector(-1, 0, 0))
		quad(emit, Vector(x1, y1, z0), Vector(x0, y1, z0), Vector(x0, y1, z1), Vector(x1, y1, z1), Vector(0, 1, 0))
		quad(emit, Vector(x0, y0, z0), Vector(x1, y0, z0), Vector(x1, y0, z1), Vector(x0, y0, z1), Vector(0, -1, 0))
		quad(emit, Vector(x0, y0, z1), Vector(x1, y0, z1), Vector(x1, y1, z1), Vector(x0, y1, z1), Vector(0, 0, 1))
		quad(emit, Vector(x0, y1, z0), Vector(x1, y1, z0), Vector(x1, y0, z0), Vector(x0, y0, z0), Vector(0, 0, -1))
	end)
end

 
function D.Cylinder(radius, height, seg)
	seg = seg or 24
	return build(("cyl%.2f_%.2f_%d"):format(radius, height, seg), function(emit)
		for i = 0, seg - 1 do
			local a0, a1 = i / seg * TAU, (i + 1) / seg * TAU
			local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
			local p0, p1 = Vector(c0 * radius, s0 * radius, 0), Vector(c1 * radius, s1 * radius, 0)
			local up = Vector(0, 0, height)
			quad(emit, p0, p1, p1 + up, p0 + up, Vector((c0 + c1) / 2, (s0 + s1) / 2, 0))
			emit(Vector(0, 0, height), Vector(0, 0, 1)) emit(p0 + up, Vector(0, 0, 1)) emit(p1 + up, Vector(0, 0, 1))
			emit(Vector(0, 0, 0), Vector(0, 0, -1)) emit(p1, Vector(0, 0, -1)) emit(p0, Vector(0, 0, -1))
		end
	end)
end

 
function D.CylinderY(radius, length, seg)
	seg = seg or 24
	return build(("cyly%.2f_%.2f_%d"):format(radius, length, seg), function(emit)
		local h = length / 2
		for i = 0, seg - 1 do
			local a0, a1 = i / seg * TAU, (i + 1) / seg * TAU
			local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
			local p0 = Vector(c0 * radius, 0, s0 * radius)
			local p1 = Vector(c1 * radius, 0, s1 * radius)
			quad(emit, p0 + Vector(0, -h, 0), p1 + Vector(0, -h, 0), p1 + Vector(0, h, 0), p0 + Vector(0, h, 0), Vector((c0 + c1) / 2, 0, (s0 + s1) / 2))
			emit(Vector(0, h, 0), Vector(0, 1, 0)) emit(p0 + Vector(0, h, 0), Vector(0, 1, 0)) emit(p1 + Vector(0, h, 0), Vector(0, 1, 0))
			emit(Vector(0, -h, 0), Vector(0, -1, 0)) emit(p1 + Vector(0, -h, 0), Vector(0, -1, 0)) emit(p0 + Vector(0, -h, 0), Vector(0, -1, 0))
		end
	end)
end

 
function D.Sphere(radius, seg)
	seg = seg or 12
	return build(("sph%.2f_%d"):format(radius, seg), function(emit)
		for i = 0, seg - 1 do
			local t0, t1 = i / seg * math.pi, (i + 1) / seg * math.pi
			for j = 0, seg * 2 - 1 do
				local p0, p1 = j / (seg * 2) * TAU, (j + 1) / (seg * 2) * TAU
				local function v(t, p) return Vector(math.sin(t) * math.cos(p), math.sin(t) * math.sin(p), math.cos(t)) end
				local a, b, c, d = v(t0, p0), v(t0, p1), v(t1, p1), v(t1, p0)
				emit(a * radius, a) emit(b * radius, b) emit(c * radius, c)
				emit(a * radius, a) emit(c * radius, c) emit(d * radius, d)
			end
		end
	end)
end

 
 
 
function D.ArcSlab(center, r0, r1, a0, a1, z0, z1, seg)
	seg = seg or 32
	local key = ("arc%s_%.1f_%.1f_%.1f_%.1f_%.1f_%.1f_%d"):format(tostring(center), r0, r1, a0, a1, z0, z1, seg)
	return build(key, function(emit)
		local function at(r, a, z)
			return Vector(center.x + math.cos(a) * r, center.y + math.sin(a) * r, z)
		end
		for i = 0, seg - 1 do
			local b0 = math.rad(a0 + (a1 - a0) * i / seg)
			local b1 = math.rad(a0 + (a1 - a0) * (i + 1) / seg)
			 
			quad(emit, at(r0, b0, z1), at(r1, b0, z1), at(r1, b1, z1), at(r0, b1, z1), Vector(0, 0, 1))
			quad(emit, at(r0, b1, z0), at(r1, b1, z0), at(r1, b0, z0), at(r0, b0, z0), Vector(0, 0, -1))
			 
			local mid = (b0 + b1) / 2
			quad(emit, at(r1, b0, z0), at(r1, b1, z0), at(r1, b1, z1), at(r1, b0, z1), Vector(math.cos(mid), math.sin(mid), 0))
			if r0 > 0 then
				quad(emit, at(r0, b1, z0), at(r0, b0, z0), at(r0, b0, z1), at(r0, b1, z1), Vector(-math.cos(mid), -math.sin(mid), 0))
			end
		end
	end)
end

 
 
 

local mtx = Matrix()
local WHITE = Vector(1, 1, 1)

 
 
 
function D.Draw(m, ent, pos, ang, col, scale)
	if not m then return end

	mtx:Identity()
	mtx:SetTranslation(ent:LocalToWorld(pos or vector_origin))
	mtx:SetAngles(ent:LocalToWorldAngles(ang or angle_zero))
	if scale then mtx:Scale(isnumber(scale) and Vector(scale, scale, scale) or scale) end

	D.MAT:SetVector("$color2", col and Vector(col.r / 255, col.g / 255, col.b / 255) or WHITE)
	render.SetMaterial(D.MAT)

	cam.PushModelMatrix(mtx)
		m:Draw()
	cam.PopModelMatrix()
end

 
function D.GlowQuad(center, normal, w, h, col)
	render.SetMaterial(D.GLOW)
	render.DrawQuadEasy(center, normal, w, h, col, 0)
end

 
 
D.Paint = MRP.CasinoStyle.Paint    

 
 
 
 
 
 
 
 
 
 
 
 
 

C.UI = C.UI or {}
local UI = C.UI

UI.Pal = MRP.CasinoStyle.Pal    
local P = UI.Pal

local function segs(r) return math.Clamp(math.ceil(r / 3), 2, 14) end










local pools = { {}, {}, {} }

local function buffer(slot, n)
	local p = pools[slot]
	local buf = p[n]
	if not buf then
		buf = {}
		for i = 1, n do buf[i] = { x = 0, y = 0 } end
		p[n] = buf
	end
	return buf
end

local CORNER_A0 = { 180, 270, 0, 90 }

 
local function path(x, y, w, h, r, seg, slot)
	r = math.max(0, math.min(r, w / 2, h / 2))
	local pts = buffer(slot or 1, (seg + 1) * 4)
	local i = 0
	for c = 1, 4 do
		local cx = (c == 1 or c == 4) and x + r or x + w - r
		local cy = c <= 2 and y + r or y + h - r
		local a0 = CORNER_A0[c]
		for k = 0, seg do
			local a = math.rad(a0 + 90 * k / seg)
			i = i + 1
			local p = pts[i]
			p.x, p.y = cx + math.cos(a) * r, cy + math.sin(a) * r
		end
	end
	return pts
end

function UI.Box(x, y, w, h, r, col)
	if w <= 0 or h <= 0 then return end
	draw.NoTexture()
	surface.SetDrawColor(col)
	surface.DrawPoly(path(x, y, w, h, r, segs(r)))
end

local quadBuf = {}

 
function UI.Ring(x, y, w, h, r, t, col)
	if w <= 0 or h <= 0 or t <= 0 then return end
	r = math.max(0, math.min(r, w / 2, h / 2))
	local seg = segs(r)
	local outer = path(x, y, w, h, r, seg, 1)
	local inner = path(x + t, y + t, w - 2 * t, h - 2 * t, math.max(0, r - t), seg, 2)
	draw.NoTexture()
	surface.SetDrawColor(col)
	local n = (seg + 1) * 4
	local q = quadBuf
	for i = 1, n do
		local j = i % n + 1
		q[1], q[2], q[3], q[4] = outer[i], outer[j], inner[j], inner[i]
		surface.DrawPoly(q)
	end
end

function UI.Circle(x, y, r, col) UI.Box(x - r, y - r, r * 2, r * 2, r, col) end
function UI.CircleRing(x, y, r, t, col) UI.Ring(x - r, y - r, r * 2, r * 2, r, t, col) end

local GRAD_H = Material("vgui/gradient-r")
local GRAD_V = Material("vgui/gradient-d")

 
function UI.Grad(x, y, w, h, r, a, b, vertical)
	if w <= 0 or h <= 0 then return end
	UI.Box(x, y, w, h, r, a)
	 
	local seg = segs(r)
	local pts = path(x, y, w, h, r, seg, 3)
	for i = 1, (seg + 1) * 4 do
		local p = pts[i]
		p.u, p.v = (p.x - x) / w, (p.y - y) / h
	end
	surface.SetMaterial(vertical and GRAD_V or GRAD_H)
	surface.SetDrawColor(b)
	surface.DrawPoly(pts)
end

 
 
 
function UI.Panel(x, y, w, h, r, s, opts)
	s = s or 1
	opts = opts or {}
	UI.Grad(x, y, w, h, r, opts.top or P.plum, opts.bottom or P.plumDeep, true)
	UI.Ring(x, y, w, h, r, 2 * s, opts.edge or P.gold)
	if not opts.single then
		local i = 5 * s
		UI.Ring(x + i, y + i, w - 2 * i, h - 2 * i, math.max(0, r - i), 1 * s, ColorAlpha(opts.edge or P.goldDeep, 150))
	end
end

 
function UI.Action(x, y, w, h, r, s)
	UI.Grad(x, y, w, h, r, P.neon, P.gold)
	UI.Ring(x, y, w, h, r, 1.5 * (s or 1), ColorAlpha(P.cream, 120))
end

 
function UI.Text(text, font, x, y, col, ax, ay, s)
	local o = math.max(1, math.floor(2 * (s or 1)))
	draw.SimpleText(text, font, x + o * 0.5, y + o, P.shadow, ax, ay)
	return draw.SimpleText(text, font, x, y, col, ax, ay)
end

 
UI.Tone = { success = P.green, danger = P.red, warning = P.gold, info = P.soft, brand = P.neon }

 
function UI.Fade(x, y, w, h, col, fromTop, steps)
	steps = steps or 8
	local sh = h / steps
	draw.NoTexture()
	for i = 0, steps - 1 do
		local t = (i + 0.5) / steps
		local a = col.a * (fromTop and (1 - t) or t)
		surface.SetDrawColor(col.r, col.g, col.b, a)
		surface.DrawRect(x, y + i * sh, w, sh + 0.5)
	end
end

 
 
function UI.Bubble(text, font, tone)
	local tw, th = MRP.TextSize(text, font)
	local w, h = tw + 44, th + 18
	local col = UI.Tone[tone]
	UI.Panel(-w / 2, -h / 2, w, h, h / 2, 1.2, { single = true, edge = col or P.gold })
	UI.Text(text, font, 0, 0, col and Color(math.min(255, col.r + 40), math.min(255, col.g + 40), math.min(255, col.b + 40)) or P.cream,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.2)
end


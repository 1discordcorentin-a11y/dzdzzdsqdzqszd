-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_config.lua








local C = MRP_Chasse

C.ID = "mrp_chasse"
C.Privilege = "mrp_chasse_manage"
C.JobCommand = "chasseur"
C.Metier = "chasse"                  
C.Quete = "chasse.vente"             
C.Tag = "@@S16@@"                    

C.Classes = {
	animal   = "mrp_chasse_animal",
	carcasse = "mrp_chasse_carcasse",
	comptoir = "mrp_chasse_comptoir",
	fusil    = "mrp_chasse_fusil",
	couteau  = "mrp_chasse_couteau",
	trompe   = "mrp_chasse_trompe",
	jumelles = "mrp_chasse_jumelles",
}

 
C.Sons = {
	trompe_appel = "modernlyrp/chasse/trompe_appel_01.ogg",
	trompe_ralliement = "modernlyrp/chasse/trompe_ralliement_01.ogg",
}

 
 
 
function C.Lisible(ent, classe)
	return IsValid(ent) and (classe == nil or ent:GetClass() == classe) and isfunction(ent.GetEspece)
end

 
function C.CarcasseDe(ent)
	if not IsValid(ent) then return nil end
	if ent:GetClass() == C.Classes.carcasse then return ent end
	local c = ent:GetNW2Entity("mrp_chasse.carc")
	if IsValid(c) and c:GetClass() == C.Classes.carcasse then return c end
end

C.Models = {
	comptoir = "models/player/group03/male_04.mdl",
	 
	 
	ecusson  = "models/modernlyrp/metiers/chasse/ecusson.mdl",
	 
	couteau_v = "models/zeron/v_tac_knife.mdl",
	couteau_w = "models/zeron/w_tac_knife.mdl",
	couteau_lame = "models/zeron/att_vm_p33_me_tac_knife01_v0.mdl",
	 
	trompe = "models/modernlyrp/metiers/chasse/trompe_v2.mdl",
	 
	jumelles = "models/modernlyrp/metiers/chasse/jumelles.mdl",
}











C.Pelages = {
	albinos   = { nom = "albinos",   collection = "albinos",   couleur = Color(242, 238, 230) },
	melanique = { nom = "mélanique", collection = "melanique", couleur = Color(28, 26, 26) },
}
C.PelageOrdre = { "albinos", "melanique" }







function C.CarnetObjets()
	local out = {}
	for _, e in ipairs(C.Especes) do
		if e.collection then
			out[#out + 1] = { id = e.id, nom = e.nom, rarete = e.rarete, modele = e.modele,
				gold = (C.CarnetGold and C.CarnetGold[e.id]) or 0, description = e.description }
		end
	end
	table.sort(out, function(a, b)
		if a.rarete ~= b.rarete then return a.rarete < b.rarete end
		return C.ParId[a.id].ordre < C.ParId[b.id].ordre
	end)
	out[#out + 1] = { id = "albinos", nom = "Pelage albinos", rarete = 4, gold = (C.CarnetGold or {}).albinos or 0,
		description = "Une bête toute blanche : une sur des centaines." }
	out[#out + 1] = { id = "melanique", nom = "Pelage mélanique", rarete = 4, gold = (C.CarnetGold or {}).melanique or 0,
		description = "Une bête toute noire : on en parle encore au comptoir." }
	return out
end

 
function C.Model(final, fallback)
	if final and file.Exists(final, "GAME") then return final end
	return fallback
end















C.ZonePointsMax = 96

local Geo = {}
C.Geo = Geo

 
function Geo.Dedans(px, py, pts)
	local dedans, n = false, #pts
	local j = n
	for i = 1, n do
		local a, b = pts[i], pts[j]
		if (a[2] > py) ~= (b[2] > py) and px < (b[1] - a[1]) * (py - a[2]) / (b[2] - a[2]) + a[1] then
			dedans = not dedans
		end
		j = i
	end
	return dedans
end

 
function Geo.Aire(pts)
	local s, n = 0, #pts
	for i = 1, n do
		local a, b = pts[i], pts[i % n + 1]
		s = s + a[1] * b[2] - b[1] * a[2]
	end
	return math.abs(s) * 0.5
end

 
function Geo.DistSegSqr(px, py, ax, ay, bx, by)
	local dx, dy = bx - ax, by - ay
	local l2 = dx * dx + dy * dy
	local t = l2 > 0 and math.Clamp(((px - ax) * dx + (py - ay) * dy) / l2, 0, 1) or 0
	local qx, qy = ax + dx * t - px, ay + dy * t - py
	return qx * qx + qy * qy
end

local function orient(ax, ay, bx, by, cx, cy)
	local v = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
	return v > 0 and 1 or (v < 0 and -1 or 0)
end

 
function Geo.SeCroise(pts)
	local n = #pts
	for i = 1, n do
		local a, b = pts[i], pts[i % n + 1]
		for j = i + 1, n do
			local c, d = pts[j], pts[j % n + 1]
			local voisins = j == i + 1 or (i == 1 and j == n)
			if not voisins
				and orient(a[1], a[2], b[1], b[2], c[1], c[2]) * orient(a[1], a[2], b[1], b[2], d[1], d[2]) < 0
				and orient(c[1], c[2], d[1], d[2], a[1], a[2]) * orient(c[1], c[2], d[1], d[2], b[1], b[2]) < 0 then
				return true
			end
		end
	end
	return false
end

 
function C.CompilerZone(z)
	local pts = z.pts or {}
	local x0, y0, x1, y1, zmin, zmax = math.huge, math.huge, -math.huge, -math.huge, math.huge, -math.huge
	local sx, sy = 0, 0
	for _, p in ipairs(pts) do
		x0, y0, x1, y1 = math.min(x0, p[1]), math.min(y0, p[2]), math.max(x1, p[1]), math.max(y1, p[2])
		zmin, zmax = math.min(zmin, p[3]), math.max(zmax, p[3])
		sx, sy = sx + p[1], sy + p[2]
	end
	local n = math.max(#pts, 1)
	z.x0, z.y0, z.x1, z.y1, z.zmin, z.zmax = x0, y0, x1, y1, zmin, zmax
	z.aire = #pts >= 3 and Geo.Aire(pts) or 0
	 
	 
	z.cx, z.cy = sx / n, sy / n
	if #pts >= 3 and not Geo.Dedans(z.cx, z.cy, pts) then z.cx, z.cy = (x0 + x1) / 2, (y0 + y1) / 2 end
	z.pos = Vector(z.cx, z.cy, #pts > 0 and (zmin + zmax) / 2 or 0)
	return z
end

 
function C.DansContour(z, x, y)
	if not z.x0 or x < z.x0 or x > z.x1 or y < z.y0 or y > z.y1 then return false end
	return Geo.Dedans(x, y, z.pts)
end

 
function C.DistBord(z, x, y)
	local best, pts, n = math.huge, z.pts, #z.pts
	for i = 1, n do
		local a, b = pts[i], pts[i % n + 1]
		local d = Geo.DistSegSqr(x, y, a[1], a[2], b[1], b[2])
		if d < best then best = d end
	end
	return math.sqrt(best)
end






function C.DansZoneMarge(z, x, y, marge)
	marge = marge or 0
	if marge > 0 then
		if z.x0 and (x < z.x0 - marge or x > z.x1 + marge or y < z.y0 - marge or y > z.y1 + marge) then return false end
		return C.DansContour(z, x, y) or C.DistBord(z, x, y) <= marge
	end
	if not C.DansContour(z, x, y) then return false end
	return marge == 0 or C.DistBord(z, x, y) >= -marge
end

 
function C.DansZone(z, pos)
	return C.DansContour(z, pos.x, pos.y)
end


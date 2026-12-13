-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_tables.lua


















local C = MRP_Casino

C.Geo = C.Geo or {}
local G = C.Geo







local function define(name, values)
	local t = G[name] or {}
	table.Empty(t)
	for k, v in pairs(values) do t[k] = v end
	G[name] = t
	return t
end

 
 
 

define("Slot", {
	model = "models/modernlyrp/casino/royalace_slot.mdl",
	 
	models = { "models/modernlyrp/casino/royalace_slot.mdl", "models/modernlyrp/casino/royalace_slot_set.mdl" },

	 
	 
	 
	themes = { "Royal Sevens", "Pharaoh", "Dragon", "Ocean", "Gold Rush" },

	









	screenWidth = 26,
	mainProfile = { { 2.4, 67, 0 }, { 2.46, 66, 0.0471 }, { 2.52, 65, 0.0942 }, { 2.58, 64, 0.1413 }, { 2.64, 63, 0.1884 },
		{ 2.7, 62, 0.2355 }, { 2.76, 61, 0.2826 }, { 2.82, 60, 0.3297 }, { 2.88, 59, 0.3768 }, { 2.94, 58, 0.4239 },
		{ 3, 57, 0.471 }, { 3.007, 56.55, 0.4922 }, { 3.027, 56.1, 0.5134 }, { 3.061, 55.652, 0.5345 }, { 3.108, 55.204, 0.5557 },
		{ 3.168, 54.758, 0.5768 }, { 3.242, 54.315, 0.598 }, { 3.329, 53.873, 0.6191 }, { 3.43, 53.435, 0.6403 },
		{ 3.543, 52.999, 0.6615 }, { 3.67, 52.567, 0.6826 }, { 3.809, 52.139, 0.7038 }, { 3.961, 51.716, 0.7249 },
		{ 4.126, 51.297, 0.7461 }, { 4.304, 50.884, 0.7673 }, { 4.493, 50.475, 0.7884 }, { 4.695, 50.073, 0.8096 },
		{ 4.909, 49.677, 0.8307 }, { 5.134, 49.288, 0.8519 }, { 5.372, 48.905, 0.873 }, { 5.62, 48.53, 0.8942 },
		{ 5.88, 48.163, 0.9154 }, { 6.15, 47.803, 0.9365 }, { 6.431, 47.452, 0.9577 }, { 6.723, 47.109, 0.9788 },
		{ 7.025, 46.775, 1 } },
	topProfile = { { 1.14, 88, 0 }, { 2.4, 67, 1 } },
	screenLift = 0.04,           
	 
	mainAspect = 26 / 20.9,
	topAspect = 26 / 21.0,
	 
	 
	topJackpotV = { 0.655, 0.895 },
	reelCenter = Vector(4.6, 0, 57),

	 
	 
	 
	deckZ = 39.12,
	keysX = { 16.35, 19.25 },
	keys = {
		{ id = "betdown", y0 = -13.45, y1 = -10.75 },
		{ id = "betup",   y0 = -9.90,  y1 = -7.20 },
		{ id = "lines",   y0 = -6.35,  y1 = -3.65 },
		{ id = "maxbet",  y0 = -2.80,  y1 = -0.10 },
		{ id = "cashout", y0 = 0.75,   y1 = 3.45 },
		{ id = "help",    y0 = 4.30,   y1 = 7.00 },
	},
	spin = Vector(17.8, 11.0, 39.93),
	spinRadius = 2.42,

	 
	 
	eye = Vector(56, 0, 74),
	look = Vector(8, 0, 57),
	fov = 60,
})

 
 
 

define("BJ", {
	model = "models/modernlyrp/casino/royalace_bj_table.mdl",
	 
	 
	 
	modelV2 = "models/modernlyrp/casino/royalace_bj_table_v2.mdl",
	shoeShift = -2.5,

	 
	 
	 
	top = 36.0,                     
	 
	 
	 
	 
	arcCenter = Vector(0, 0, 0),
	arcRadius = 32.5,               
	rimRadius = 42.6,               

	 
	 
	seatAngles = { 72, 48, 24, 0, -24, -48, -72 },
	 
	 
	seatRadius = 50.45,
	chairScale = 1,
	 
	 
	chairYaw = 0,
	betRadius = 26.43,              
	betCircle = 3.2,                
	sideRadius = 22.04,             
	sideCircle = 1.28,              
	 
	cardRadius = 18.6,
	 
	 
	splitShift1 = -5,

	dealer = Vector(6.0, 0, 36.0),           
	 
	 
	 
	 
	 
	 
	shoe = Vector(-0.1, 12.6, 36.75),        
	discard = Vector(4.0, -16.5, 36.0),      
	 
	 
	sign = {
		origin = Vector(-2.421, 27.393, 42.409),    
		right = Vector(0.3746, 0.9271, 0),          
		down = Vector(0.2242, -0.0907, -0.9703),    
		width = 5.90, height = 2.90,
	},
	 
	chairModel = "models/modernlyrp/casino/royalace_bj_stool.mdl",
	podModel = "models/nova/chair_plastic01.mdl",
	 
	 
	podLift = 8.4,
})

G.BJ.SEATS = #G.BJ.seatAngles

 
function G.BJ.OnArc(i, radius, z)
	local a = math.rad(G.BJ.seatAngles[i] or 0)
	local c = G.BJ.arcCenter
	return Vector(c.x + math.cos(a) * radius, c.y + math.sin(a) * radius, z or G.BJ.top)
end

 
function G.BJ.OnArcAt(deg, radius, z)
	local a = math.rad(deg)
	local c = G.BJ.arcCenter
	return Vector(c.x + math.cos(a) * radius, c.y + math.sin(a) * radius, z or G.BJ.top)
end

 
function G.BJ.SeatYaw(i)
	return (G.BJ.seatAngles[i] or 0) + 180
end

 
function G.BJ.SeatPos(i)
	return G.BJ.OnArc(i, G.BJ.seatRadius, 0)
end

 
 
 

define("Island", {
	model = "models/modernlyrp/casino/royalace_slot_island.mdl",
	stools = "models/modernlyrp/casino/royalace_slot_island_stools.mdl",
	 
	 
	 
	faceOffset = 28.9,
	faces = 4,
	 
	 
	board = { dist = 24.02, width = 44, z0 = 122, z1 = 148 },
})

 
function G.Island.Face(k)
	local a = k * 90
	local r = math.rad(a)
	return Vector(math.cos(r) * G.Island.faceOffset, math.sin(r) * G.Island.faceOffset, 0), a
end

 
 
 

define("Wheel", {
	model = "models/modernlyrp/casino/royalace_wheel_stand.mdl",
	wheelModel = "models/modernlyrp/casino/royalace_wheel.mdl",
	 
	 
	hub = Vector(7.0, 0, 90),
	radius = 43.5,
	 
	 
	 
	pointer = 90,
	segments = {
		{ kind = "mult", value = 3 },  { kind = "cash", value = 50 },  { kind = "cash", value = 500 },
		{ kind = "lose" },             { kind = "cash", value = 250 }, { kind = "mult", value = 2 },
		{ kind = "cash", value = 100 }, { kind = "cash", value = 200 }, { kind = "mult", value = 5 },
		{ kind = "lose" },             { kind = "cash", value = 500 }, { kind = "cash", value = 100 },
		{ kind = "ace" },              { kind = "cash", value = 150 }, { kind = "cash", value = 300 },
		{ kind = "mult", value = 2 },  { kind = "cash", value = 50 },  { kind = "cash", value = 1000 },
		{ kind = "lose" },             { kind = "cash", value = 250 }, { kind = "bonus" },
		{ kind = "cash", value = 100 }, { kind = "jackpot" },          { kind = "cash", value = 200 },
	},
	spinTime = 7,
	 
	eye = Vector(120, 0, 92), look = Vector(0, 0, 92),
})

 
 
 

define("Poker", {
	model = "models/modernlyrp/casino/royalace_poker_table.mdl",
	top = 36.0,
	 
	 
	feltHalfW = 18.6, feltStraight = 24.0,
	 
	 
	cushions = {
		Vector(-34.12, -31.09, 0), Vector(-15.33, -55.30, 0), Vector(15.33, -55.30, 0),
		Vector(34.12, -31.09, 0), Vector(34.85, 0, 0), Vector(34.12, 31.09, 0),
		Vector(15.32, 55.30, 0), Vector(-15.33, 55.30, 0), Vector(-34.12, 31.08, 0),
	},
	 
	board = { Vector(1.03, -7.60, 0), Vector(1.03, -4.62, 0), Vector(1.03, -1.60, 0), Vector(1.03, 2.02, 0), Vector(1.03, 5.58, 0) },
	pot = Vector(-8.5, 0, 0),
	dealer = Vector(-14.2, -12.6, 37),       
	chairModel = "models/modernlyrp/casino/royalace_bj_stool.mdl",
	podModel = "models/nova/chair_plastic01.mdl",
	podLift = 8.4,
	chairYaw = 0,
})

local P = G.Poker
P.SEATS = #P.cushions

 
function P.SeatYaw(i)
	local c = P.cushions[i]
	return math.deg(math.atan2(-c.y, -c.x))
end

 
function P.SeatPos(i)
	local c = P.cushions[i]
	local a = math.rad(P.SeatYaw(i))
	return Vector(c.x + math.cos(a) * 0.85, c.y + math.sin(a) * 0.85, 0)
end

 
function P.FeltPoint(i, inset, z)
	local c = P.cushions[i]
	local dir = Vector(c.x, c.y, 0)
	dir:Normalize()

	 
	local function inside(t)
		local x, y = dir.x * t, dir.y * t
		local ay = math.abs(y)
		if ay <= P.feltStraight then return math.abs(x) <= P.feltHalfW end
		return (ay - P.feltStraight) ^ 2 + x * x <= P.feltHalfW ^ 2
	end
	local lo, hi = 0, 60
	for _ = 1, 24 do
		local mid = (lo + hi) / 2
		if inside(mid) then lo = mid else hi = mid end
	end

	local t = math.max(0, lo - inset)
	return Vector(dir.x * t, dir.y * t, z or P.top)
end

 
 
 

define("Decor", {
	 
	 
	models = {
		"models/modernlyrp/casino/royalace_pillar_192.mdl",
		"models/modernlyrp/casino/royalace_pillar_128.mdl",
		"models/modernlyrp/casino/royalace_pillar_256.mdl",
		"models/modernlyrp/casino/royalace_tv.mdl",
		"models/modernlyrp/casino/royalace_tv_stand.mdl",
		"models/modernlyrp/casino/royalace_logo.mdl",
		"models/modernlyrp/casino/poster_lightbox.mdl",
	},
	 
	 
	screens = {
		["models/modernlyrp/casino/royalace_tv.mdl"] = {
			{ origin = Vector(6.80, -57.72, 72.74), right = Vector(0, 1, 0), width = 115.44, height = 64.94 },
		},
		["models/modernlyrp/casino/royalace_tv_stand.mdl"] = {
			{ origin = Vector(3.74, -44.4, 129.95), right = Vector(0, 1, 0), width = 88.8, height = 49.95 },
			{ origin = Vector(-3.74, 44.4, 129.95), right = Vector(0, -1, 0), width = 88.8, height = 49.95 },
		},
	},
	 
	channels = { "accueil", "jackpot", "poker", "tables", "roue" },
})


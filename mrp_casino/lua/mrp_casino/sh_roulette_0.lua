-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_roulette.lua

























local C = MRP_Casino

C.Roul = C.Roul or {}
local R = C.Roul

 
R.Wheel = { 0, 26, 3, 35, 12, 28, 7, 29, 18, 22, 9, 31, 14, 20, 1, 33, 16, 24, 5,
	10, 23, 8, 30, 11, 36, 13, 27, 6, 34, 17, 25, 2, 21, 4, 19, 15, 32 }
R.POCKETS = #R.Wheel
R.ZERO_ANGLE = 0
R.STEP = 360 / R.POCKETS

R.Red = {}
for _, n in ipairs({ 1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36 }) do R.Red[n] = true end

function R.Label(n) return tostring(n) end

function R.Color(n)
	if n == 0 then return "vert" end
	return R.Red[n] and "rouge" or "noir"
end

 
function R.Announce(n)
	if n == 0 then return "Le 0, vert." end
	return ("Le %d, %s, %s, %s."):format(n, R.Color(n), n % 2 == 0 and "pair" or "impair", n <= 18 and "manque" or "passe")
end

 
 
 

R.CANVAS_W, R.CANVAS_H = 2048, 1024
 
R.UNIT_Y = 0.0507585                      
R.UNIT_X = 0.0429638                      
R.ORIGIN = Vector(-18.998, -50.975, 0)    

 
R.ZX0, R.ZX1 = 735, 828               
R.GX0, R.GW = 828, 872 / 12           
R.GY0, R.GH = 257, 290.5 / 3          
R.CX0, R.CX1 = 1700, 1783             
R.DY0, R.DY1 = 548, 642               
R.OY0, R.OY1 = 642, 734               

local GY1 = R.GY0 + 3 * R.GH          

 
local function cell(c, r) return 3 * c - (r - 1) end
local function cellCenter(c, r) return R.GX0 + (c - 0.5) * R.GW, R.GY0 + (r - 0.5) * R.GH end

 
 
 

R.Spots = {}
R.SpotList = {}

local function add(id, kind, numbers, pays, x, y, w, h)
	local s = { id = id, kind = kind, numbers = numbers, pays = pays, x = x, y = y, w = w, h = h, set = {} }
	for _, n in ipairs(numbers) do s.set[n] = true end
	R.Spots[id] = s
	R.SpotList[#R.SpotList + 1] = s
end

 
add("n0", "plein", { 0 }, 35, (R.ZX0 + R.ZX1) / 2, R.GY0 + R.GH * 1.5, R.ZX1 - R.ZX0, R.GH * 3)
for c = 1, 12 do
	for r = 1, 3 do
		local x, y = cellCenter(c, r)
		local n = cell(c, r)
		add("n" .. n, "plein", { n }, 35, x, y, R.GW, R.GH)
	end
end

 
for c = 1, 12 do
	for r = 1, 3 do
		local n = cell(c, r)
		if c < 12 then
			local m = cell(c + 1, r)
			add(("s%d_%d"):format(n, m), "cheval", { n, m }, 17, R.GX0 + c * R.GW, R.GY0 + (r - 0.5) * R.GH)
		end
		if r < 3 then
			local m = cell(c, r + 1)
			add(("s%d_%d"):format(m, n), "cheval", { m, n }, 17, R.GX0 + (c - 0.5) * R.GW, R.GY0 + r * R.GH)
		end
	end
end
add("s0_1", "cheval", { 0, 1 }, 17, R.GX0, R.GY0 + 2.5 * R.GH)
add("s0_2", "cheval", { 0, 2 }, 17, R.GX0, R.GY0 + 1.5 * R.GH)
add("s0_3", "cheval", { 0, 3 }, 17, R.GX0, R.GY0 + 0.5 * R.GH)
 
add("t0_1", "transversale", { 0, 1, 2 }, 11, R.GX0, R.GY0 + 2 * R.GH)
add("t0_2", "transversale", { 0, 2, 3 }, 11, R.GX0, R.GY0 + R.GH)

 
for c = 1, 12 do
	local a = cell(c, 3)
	add("t" .. a, "transversale", { a, a + 1, a + 2 }, 11, R.GX0 + (c - 0.5) * R.GW, GY1)
	if c < 12 then
		add("x" .. a, "sixain", { a, a + 1, a + 2, a + 3, a + 4, a + 5 }, 5, R.GX0 + c * R.GW, GY1)
		for r = 1, 2 do
			local tl = cell(c, r)         
			local nums = { tl, tl - 1, tl + 3, tl + 2 }
			table.sort(nums)
			add(("q%d_%d"):format(nums[1], nums[4]), "carré", nums, 8, R.GX0 + c * R.GW, R.GY0 + r * R.GH)
		end
	end
end
 
add("first4", "carré", { 0, 1, 2, 3 }, 8, R.GX0, GY1)

 
for d = 1, 3 do
	local nums = {}
	for n = 12 * (d - 1) + 1, 12 * d do nums[#nums + 1] = n end
	local w = 4 * R.GW
	add("d" .. d, "douzaine", nums, 2, R.GX0 + (d - 0.5) * w, (R.DY0 + R.DY1) / 2, w, R.DY1 - R.DY0)
end
for r = 1, 3 do
	local nums = {}
	for c = 1, 12 do nums[#nums + 1] = cell(c, r) end
	add("col" .. (4 - r), "colonne", nums, 2, (R.CX0 + R.CX1) / 2, R.GY0 + (r - 0.5) * R.GH, R.CX1 - R.CX0, R.GH)
end

local outside = {
	{ "low", "manque", function(n) return n <= 18 end },
	{ "even", "pair", function(n) return n % 2 == 0 end },
	{ "red", "rouge", function(n) return R.Red[n] end },
	{ "black", "noir", function(n) return not R.Red[n] end },
	{ "odd", "impair", function(n) return n % 2 == 1 end },
	{ "high", "passe", function(n) return n >= 19 end },
}
for i, o in ipairs(outside) do
	local nums = {}
	for n = 1, 36 do if o[3](n) then nums[#nums + 1] = n end end
	local w = 2 * R.GW
	add(o[1], o[2], nums, 1, R.GX0 + (i - 0.5) * w, (R.OY0 + R.OY1) / 2, w, R.OY1 - R.OY0)
end

 
function R.Payout(spotId, n)
	local s = R.Spots[spotId]
	if not s or not s.set[n] then return 0 end
	return s.pays + 1
end

 
 
 

local EDGE = 18    

 
function R.SpotAt(x, y)
	 
	 
	local best, bestD = nil, EDGE
	for _, s in ipairs(R.SpotList) do
		if not s.w then
			local d = math.max(math.abs(x - s.x), math.abs(y - s.y))
			if d < bestD then best, bestD = s, d end
		end
	end
	if best then return best end

	 
	for _, s in ipairs(R.SpotList) do
		if s.w and math.abs(x - s.x) <= s.w / 2 and math.abs(y - s.y) <= s.h / 2 then return s end
	end
end

 
function R.ToCanvas(lx, ly)
	return (ly - R.ORIGIN.y) / R.UNIT_Y, (lx - R.ORIGIN.x) / R.UNIT_X
end

function R.FromCanvas(cx, cy)
	return R.ORIGIN.x + cy * R.UNIT_X, R.ORIGIN.y + cx * R.UNIT_Y
end

 
 
 

R.WHEEL = Vector(3.0, -34.0, 0)      
 
 
R.RING = { inner = 7.6, step = 9.35, outer = 11.85, floor = 38.1, lip = 38.7, rim = 39.0 }
 
R.RING_UV = 1 / 0.04237
R.TRACK_R, R.POCKET_R = 12.4, 8.45   
R.BALL_R = 0.42
R.SPIN_TIME = 7.5                    
R.WHEEL_TURNS = 2                    

 
function R.BowlZ(r)
	local g = R.RING
	if r <= g.step then return g.floor end
	if r <= g.outer then return g.lip + (r - g.step) / (g.outer - g.step) * (g.rim - g.lip) end
	return g.rim + (math.min(r, 13.2) - g.outer) * 0.9
end

 
 
 
 
 
 
function R.WheelAngle(snap, t)
	local l = snap and snap.l
	if not (l and l.r0 and l.r1) then return ((snap and snap.wr) or 0) * R.STEP, 0 end

	local u = math.Clamp((t - l.t) / R.SPIN_TIME, 0, 1)
	local a0, a1 = l.r0 * R.STEP, l.r1 * R.STEP
	local travel = ((a1 - a0) % 360) + 360 * R.WHEEL_TURNS
	return a1 - travel * (1 - u) ^ 2, 2 * travel * (1 - u) / R.SPIN_TIME
end

 
function R.PocketAngle(k, w)
	return R.ZERO_ANGLE + (k - 1) * R.STEP + (w or 0)
end

function R.PocketOf(n)
	for k, v in ipairs(R.Wheel) do if v == n then return k end end
end


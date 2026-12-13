-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_slot.lua
























local C = MRP_Casino

C.Slot = C.Slot or {}
local S = C.Slot

 
S.Symbols = {
	{ id = "cerise",  name = "Cerise",  weight = 20, three = 3,  pitch = 120 },
	{ id = "citron",  name = "Citron",  weight = 16, three = 5,  pitch = -60 },
	{ id = "cloche",  name = "Cloche",  weight = 12, three = 10, pitch = -180 },
	{ id = "bar",     name = "BAR",     weight = 8,  three = 20, pitch = 0,   high = true },
	{ id = "sept",    name = "Sept",    weight = 5,  three = 60, pitch = 60,  high = true },
	{ id = "diamant", name = "Diamant", weight = 2,  jackpot = true, pitch = -120 },
}

S.CHERRY = 1
S.JACKPOT = 6

S.Pay = {
	twoCherries = 2,    
	firstCherry = 1,    
	mixedHigh   = 5,    
}

S.REELS = 3

 
 
 

local function buildStrip(shift)
	local size = 0
	for _, s in ipairs(S.Symbols) do size = size + s.weight end

	local strip = {}

	 
	 
	local order = {}
	for i = #S.Symbols, 1, -1 do order[#order + 1] = i end

	for _, idx in ipairs(order) do
		local w = S.Symbols[idx].weight
		for k = 0, w - 1 do
			local ideal = math.floor((k + 0.5) * size / w + shift * (idx + 1)) % size
			local pos = ideal
			while strip[pos + 1] do pos = (pos + 1) % size end
			strip[pos + 1] = idx
		end
	end

	return strip
end

S.Strips = { buildStrip(0), buildStrip(7), buildStrip(19) }
S.StripSize = #S.Strips[1]

 
function S.SymbolAt(reel, stop)
	local strip = S.Strips[reel]
	return strip[((stop - 1) % #strip) + 1]
end

 
 
 

 
 
 
function S.Evaluate(a, b, c)
	local sa, sb, sc = S.Symbols[a], S.Symbols[b], S.Symbols[c]
	if not (sa and sb and sc) then return 0, "", false end

	if a == b and b == c then
		if sa.jackpot then return 0, "Jackpot", true end
		return sa.three, "Trois " .. sa.name, false
	end

	local cherries = (a == S.CHERRY and 1 or 0) + (b == S.CHERRY and 1 or 0) + (c == S.CHERRY and 1 or 0)
	if cherries == 2 then return S.Pay.twoCherries, "Deux cerises", false end
	if cherries == 1 and a == S.CHERRY then return S.Pay.firstCherry, "Cerise", false end

	if sa.high and sb.high and sc.high then return S.Pay.mixedHigh, "BAR et Sept", false end

	return 0, "", false
end

 
 
function S.RTP()
	local counts = {}
	for r = 1, S.REELS do
		counts[r] = {}
		for _, idx in ipairs(S.Strips[r]) do counts[r][idx] = (counts[r][idx] or 0) + 1 end
	end

	local n = S.StripSize
	local total = n * n * n
	local ev, wins, jackpot = 0, 0, 0

	for a, ca in pairs(counts[1]) do
		for b, cb in pairs(counts[2]) do
			for c, cc in pairs(counts[3]) do
				local p = ca * cb * cc / total
				local mult, _, jp = S.Evaluate(a, b, c)
				ev = ev + p * mult
				if mult > 0 or jp then wins = wins + p end
				if jp then jackpot = jackpot + p end
			end
		end
	end

	return ev, wins, jackpot
end

 
 
 
 
 
 
S.HOUSE_MIN = 0.02
S.safeRatio = nil    

function S.SafeRatio()
	if not S.safeRatio then
		local ev, _, pj = S.RTP()
		S.safeRatio = pj > 0 and math.max(0, (1 - S.HOUSE_MIN - ev) / pj) or 0
	end

	return S.safeRatio
end


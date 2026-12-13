-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_poker.lua












local C = MRP_Casino
local K = C.Cards

C.Poker = C.Poker or {}
local PK = C.Poker

PK.HIGH, PK.PAIR, PK.TWO_PAIR, PK.TRIPS, PK.STRAIGHT, PK.FLUSH, PK.FULL, PK.QUADS, PK.STRAIGHT_FLUSH = 1, 2, 3, 4, 5, 6, 7, 8, 9

PK.Names = {
	"Carte haute", "Paire", "Double paire", "Brelan", "Quinte", "Couleur", "Full", "Carré", "Quinte flush",
}

local RANK_NAME = { [14] = "As", [13] = "Roi", [12] = "Dame", [11] = "Valet" }
local RANK_PLURAL = { [14] = "As", [13] = "Rois", [12] = "Dames", [11] = "Valets" }
local function rankName(r) return RANK_NAME[r] or tostring(r) end
local function plural(r) return RANK_PLURAL[r] or tostring(r) end
 
local function of(r) return r == 14 and "d'As" or ("de " .. plural(r)) end

local function high(c)
	local r = K.Rank(c)
	return r == 1 and 14 or r
end

local function encode(cat, ranks)
	local s = cat
	for i = 1, 5 do s = s * 15 + (ranks[i] or 0) end
	return s
end

 
 
 
function PK.Eval5(cards)
	local counts, suits, ranks = {}, {}, {}
	for _, c in ipairs(cards) do
		local r = high(c)
		counts[r] = (counts[r] or 0) + 1
		suits[K.Suit(c)] = (suits[K.Suit(c)] or 0) + 1
		ranks[#ranks + 1] = r
	end
	table.sort(ranks, function(a, b) return a > b end)

	local flush = false
	for _, n in pairs(suits) do if n == 5 then flush = true end end

	 
	local straightHigh
	local distinct = {}
	for r in pairs(counts) do distinct[#distinct + 1] = r end
	if #distinct == 5 then
		table.sort(distinct, function(a, b) return a > b end)
		if distinct[1] - distinct[5] == 4 then
			straightHigh = distinct[1]
		elseif distinct[1] == 14 and distinct[2] == 5 then
			straightHigh = 5
		end
	end

	if straightHigh and flush then return encode(PK.STRAIGHT_FLUSH, { straightHigh }), PK.STRAIGHT_FLUSH, { straightHigh } end

	 
	local groups = {}
	for r, n in pairs(counts) do groups[#groups + 1] = { r = r, n = n } end
	table.sort(groups, function(a, b)
		if a.n ~= b.n then return a.n > b.n end
		return a.r > b.r
	end)
	local order = {}
	for _, g in ipairs(groups) do order[#order + 1] = g.r end

	local cat
	if groups[1].n == 4 then cat = PK.QUADS
	elseif groups[1].n == 3 and groups[2].n == 2 then cat = PK.FULL
	elseif flush then cat = PK.FLUSH; order = ranks
	elseif straightHigh then cat = PK.STRAIGHT; order = { straightHigh }
	elseif groups[1].n == 3 then cat = PK.TRIPS
	elseif groups[1].n == 2 and groups[2].n == 2 then cat = PK.TWO_PAIR
	elseif groups[1].n == 2 then cat = PK.PAIR
	else cat = PK.HIGH; order = ranks end

	return encode(cat, order), cat, order
end

local COMBOS = {}
do
	 
	for n = 5, 7 do
		local list = {}
		local function rec(start, picked)
			if #picked == 5 then list[#list + 1] = table.Copy(picked) return end
			for i = start, n do
				picked[#picked + 1] = i
				rec(i + 1, picked)
				picked[#picked] = nil
			end
		end
		rec(1, {})
		COMBOS[n] = list
	end
end

 
 
 
function PK.Best(cards)
	local pool = {}
	for _, c in ipairs(cards) do if K.Valid(c) then pool[#pool + 1] = c end end
	if #pool < 5 then return 0, 0, {}, {} end

	local best, bestCat, bestOrder, bestHand = -1, 0, {}, {}
	for _, combo in ipairs(COMBOS[#pool]) do
		local hand = { pool[combo[1]], pool[combo[2]], pool[combo[3]], pool[combo[4]], pool[combo[5]] }
		local score, cat, order = PK.Eval5(hand)
		if score > best then best, bestCat, bestOrder, bestHand = score, cat, order, hand end
	end
	return best, bestCat, bestOrder, bestHand
end

 
function PK.Label(cat, order)
	order = order or {}
	if cat == PK.STRAIGHT_FLUSH and order[1] == 14 then return "Quinte flush royale" end
	if cat == PK.PAIR then return "Paire " .. of(order[1]) end
	if cat == PK.TWO_PAIR then return ("Double paire, %s et %s"):format(plural(order[1]), plural(order[2])) end
	if cat == PK.TRIPS then return "Brelan " .. of(order[1]) end
	if cat == PK.QUADS then return "Carré " .. of(order[1]) end
	if cat == PK.FULL then return ("Full aux %s par les %s"):format(plural(order[1]), plural(order[2])) end
	if cat == PK.HIGH then return "Hauteur " .. rankName(order[1]) end
	return PK.Names[cat] or ""
end

 
 
 

 
 
function PK.AntePays(cat, order)
	if cat == PK.STRAIGHT_FLUSH and order and order[1] == 14 then return 100 end
	if cat == PK.STRAIGHT_FLUSH then return 20 end
	if cat == PK.QUADS then return 10 end
	if cat == PK.FULL then return 3 end
	if cat == PK.FLUSH then return 2 end
	return 1
end

PK.AnteTable = {
	{ "Quinte flush royale", 100 }, { "Quinte flush", 20 }, { "Carré", 10 },
	{ "Full", 3 }, { "Couleur", 2 }, { "Quinte ou moins", 1 },
}

 
function PK.DealerQualifies(cat, order)
	if cat > PK.PAIR then return true end
	return cat == PK.PAIR and (order[1] or 0) >= 4
end


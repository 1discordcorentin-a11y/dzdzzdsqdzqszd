-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_cards.lua












local C = MRP_Casino

C.Cards = C.Cards or {}
local K = C.Cards

K.HIDDEN = 0

K.RankLabel = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
K.SuitName = { "pique", "cœur", "carreau", "trèfle" }
K.SuitRed = { false, true, true, false }

function K.Rank(c) return (c - 1) % 13 + 1 end
function K.Suit(c) return math.floor((c - 1) / 13) + 1 end

function K.Valid(c) return isnumber(c) and c >= 1 and c <= 52 and c == math.floor(c) end

 
function K.Points(c)
	local r = K.Rank(c)
	if r >= 10 then return 10 end
	return r
end

 
 
 
function K.HandValue(cards)
	local total, aces = 0, 0

	for _, c in ipairs(cards) do
		if c ~= K.HIDDEN then
			local p = K.Points(c)
			total = total + p
			if p == 1 then aces = aces + 1 end
		end
	end

	if aces > 0 and total + 10 <= 21 then return total + 10, true end

	return total, false
end

 
function K.IsBlackjack(cards, fromSplit)
	if fromSplit or #cards ~= 2 then return false end
	local v = K.HandValue(cards)
	return v == 21
end

 
function K.CanSplitPair(cards)
	return #cards == 2 and cards[1] ~= K.HIDDEN and cards[2] ~= K.HIDDEN
		and K.Points(cards[1]) == K.Points(cards[2])
end








K.SIDE_PAYS = {
	{ id = "suitedtrips", label = "Brelan couleur", pays = 100 },
	{ id = "straightflush", label = "Quinte couleur", pays = 40 },
	{ id = "trips", label = "Brelan", pays = 30 },
	{ id = "straight", label = "Suite", pays = 10 },
	{ id = "flush", label = "Couleur", pays = 5 },
}

K.SIDE_BY_ID = {}
for _, row in ipairs(K.SIDE_PAYS) do K.SIDE_BY_ID[row.id] = row end

 
 
 
 
function K.TwentyOnePlus3(a, b, c)
	if not (K.Valid(a) and K.Valid(b) and K.Valid(c)) then return nil end

	local r = { K.Rank(a), K.Rank(b), K.Rank(c) }
	table.sort(r)
	local suited = K.Suit(a) == K.Suit(b) and K.Suit(b) == K.Suit(c)
	local trips = r[1] == r[3]
	local straight = (r[2] == r[1] + 1 and r[3] == r[2] + 1)
		or (r[1] == 1 and r[2] == 12 and r[3] == 13)

	if trips and suited then return K.SIDE_BY_ID.suitedtrips end
	if straight and suited then return K.SIDE_BY_ID.straightflush end
	if trips then return K.SIDE_BY_ID.trips end
	if straight then return K.SIDE_BY_ID.straight end
	if suited then return K.SIDE_BY_ID.flush end
end


-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_premium.lua



















MRP_Char.PremiumData = MRP_Char.PremiumData or { brands = {}, kinds = {}, ensembles = {}, designs = {}, launch = {} }
 
local P = setmetatable({}, { __index = function(_, k) return (MRP_Char.PremiumData or {})[k] or {} end })

MRP_Char.PremiumKinds = P.kinds
MRP_Char.PremiumTierDefault = { 0.40, 0.60, 0.75 }    
MRP_Char.PremiumOffDefault = { ensemble = 15, brand = 25, launch = 40 }    
MRP_Char.PremiumPriceBounds = { min = 0.05, max = 1.65 }    

 
 
 

if MRP and MRP.Settings then
	local ID = "mrp_character"
	local function reg(def) MRP.Settings.Register(ID, def) end

	MRP.Settings.Section(ID, "premium", "Collection premium",
		"Les vêtements de marque, achetés en Gold une fois pour tout le compte, en version Homme et Femme.")

	reg({
		key = "premium_open", type = "bool", default = false,
		label = "Collection en vente",
		help = "Fermée : rien ne se vend (boutique Gold, boutiques de la ville, lots), et chacun garde et porte ce qu'il a. "
			.. "Une pièce dont le vrai modèle n'est pas encore là (pièce provisoire) n'est vendue qu'en mode d'essai.",
	})

	local TIERS = {
		"T-shirt, polo, maillot, short",
		"Sweat, pull, gilet, jogging, pantalon et veste de survêtement",
		"Veste, doudoune, coupe-vent, jean, cargo, pantalon de travail",
	}
	for tier, what in ipairs(TIERS) do
		reg({
			key = "premium_price_" .. tier, type = "number", default = MRP_Char.PremiumTierDefault[tier],
			min = MRP_Char.PremiumPriceBounds.min, max = MRP_Char.PremiumPriceBounds.max, decimals = 2, suffix = " G",
			label = ("Prix d'une pièce : %s"):format(what),
			help = tier == 1 and "Le barème : chaque pièce prend le prix de son genre, au centième de Gold. Le même prix pour "
				.. "un joueur Ultra ou non ; les deux versions (Homme et Femme) sont comprises." or nil,
		})
	end

	reg({
		key = "premium_off_ensemble", type = "number", default = MRP_Char.PremiumOffDefault.ensemble, min = 0, max = 90, suffix = " %",
		label = "Remise d'un ensemble (haut et bas)",
		help = "Sur ce qui manque au joueur, à partir de deux pièces manquantes ; arrondi au centième de Gold inférieur.",
	})
	reg({
		key = "premium_off_brand", type = "number", default = MRP_Char.PremiumOffDefault.brand, min = 0, max = 90, suffix = " %",
		label = "Remise d'un pack marque (toutes les pièces d'une marque)",
	})
	reg({
		key = "premium_off_launch", type = "number", default = MRP_Char.PremiumOffDefault.launch, min = 0, max = 90, suffix = " %",
		label = "Remise du pack de lancement",
	})

	local choices = {}
	for id, e in SortedPairsByMemberValue(P.ensembles, "order") do choices[#choices + 1] = { value = id, label = e.name } end
	reg({
		key = "premium_launch_ensemble", type = "choice", default = P.launch.ensemble or (choices[1] and choices[1].value),
		choices = choices,
		label = "Pack de lancement : la tenue",
		help = "L'ensemble vendu à la remise de lancement, dans le rayon Premium, l'onglet Promotion et les boutiques de "
			.. "vêtements de la ville. Pendant le lancement, l'ensemble ordinaire de cette tenue s'efface.",
	})
	reg({
		key = "premium_launch_start", type = "text", default = "", maxlen = 16,
		label = "Pack de lancement : début",
		help = "JJ/MM/AAAA HH:MM, heure de Paris (exemple : 20/10/2026 18:00). Vide : pas de lancement. "
			.. "Vider la case l'arrête tout de suite.",
	})
	reg({
		key = "premium_launch_days", type = "number", default = P.launch.days or 14, min = 1, max = 60, suffix = " jours",
		label = "Pack de lancement : durée",
	})

	 
	 
	reg({
		key = "premium_state", type = "action",
		label = "Où en est la collection",
		help = "Ouverte ou fermée, le barème, les remises et le pack de lancement (dates à l'heure de Paris, en cours ou non), "
			.. "avec « Arrêter le lancement maintenant ».",
		button = "Voir", icon = "info",
		onClick = CLIENT and function() if MRP_Char.PremiumStaffAsk then MRP_Char.PremiumStaffAsk("state") end end or nil,
	})
	reg({
		key = "premium_sale", type = "action",
		label = "Pièces en vente",
		help = "Toutes les pièces, marque par marque : retirer une pièce de la vente (boutique Gold, lots, boutiques de la "
			.. "ville, vitrine du dressing) ou l'y remettre. Ceux qui l'ont la gardent et la portent.",
		button = "Ouvrir la liste", icon = "sparkle",
		onClick = CLIENT and function() if MRP_Char.PremiumStaffAsk then MRP_Char.PremiumStaffAsk("sale") end end or nil,
	})

	reg({
		key = "premium_test", type = "action",
		label = "Mode d'essai",
		help = "Pour vous seul : voir et acheter les pièces provisoires et la collection fermée (boutique Gold et boutiques "
			.. "de la ville). Recliquer pour en sortir. Console : mrp_premium essai.",
		button = "Activer / couper", icon = "sparkle",
		onClick = CLIENT and function() RunConsoleCommand("mrp_premium", "essai") end or nil,
	})
end

local function setting(key, fallback)
	if not (MRP and MRP.Settings and MRP.Settings.Def("mrp_character", key)) then return fallback end
	local v = MRP.Settings.Get("mrp_character", key)
	if v == nil then return fallback end
	return v
end

 
 
 

function MRP_Char.PremiumDesign(design) return isstring(design) and P.designs[design] or nil end

 
function MRP_Char.PremiumOf(id)
	local it = MRP_Char.DefaultItems and MRP_Char.DefaultItems[tonumber(id) or -1]
	return it and it.premium or nil
end

 
function MRP_Char.PremiumTwin(id)
	id = tonumber(id)
	local d = P.designs[MRP_Char.PremiumOf(id) or ""]
	if not d then return nil end
	return d.m == id and d.f or d.m
end

function MRP_Char.PremiumBrandName(brand)
	local b = P.brands[brand or ""]
	return b and b.name or tostring(brand)
end

 
function MRP_Char.PremiumProvisional(design)
	local d = P.designs[design or ""]
	if not d then return false end
	local m, f = MRP_Char.DefaultItems[d.m], MRP_Char.DefaultItems[d.f]
	return (m and m.provisoire or f and f.provisoire) and true or false
end

 
 
 

function MRP_Char.PremiumTier(design)
	local d = P.designs[design or ""]
	local k = d and P.kinds[d.kind]
	return k and k.tier or nil
end

 
function MRP_Char.PremiumTierPrice(tier)
	local def = MRP_Char.PremiumTierDefault[tier]
	if not def then return nil end
	local g = tonumber(setting("premium_price_" .. tier, def)) or def
	g = math.Clamp(g, MRP_Char.PremiumPriceBounds.min, MRP_Char.PremiumPriceBounds.max)
	return math.floor(g * 100 + 0.5) * 10000
end

 
function MRP_Char.PremiumBase(design)
	local tier = MRP_Char.PremiumTier(design)
	return tier and MRP_Char.PremiumTierPrice(tier) or nil
end

 
 
 
function MRP_Char.PremiumPrice(design)
	local base = MRP_Char.PremiumBase(design)
	if not base then return nil end
	if MRP_Shop and isfunction(MRP_Shop.GoldPrice) then return MRP_Shop.GoldPrice("premium", design, base) end
	return base
end

 
function MRP_Char.PremiumOff(kind)
	local def = MRP_Char.PremiumOffDefault[kind]
	if not def then return 0 end
	return math.Clamp(math.floor((tonumber(setting("premium_off_" .. kind, def)) or def) + 0.5), 0, 90)
end

 
 
 
function MRP_Char.PremiumPackPrice(sum, missing, offPct)
	if missing < 2 or offPct <= 0 then return sum, 0 end
	return math.floor(sum * (100 - offPct) / 100 / 10000) * 10000, offPct
end

 
 
 
 
 
function MRP_Char.PremiumParts(prices, total)
	local sum, out, acc = 0, {}, 0
	for _, p in ipairs(prices) do sum = sum + p end
	for i, p in ipairs(prices) do
		if i == #prices then
			out[i] = total - acc
		else
			out[i] = sum > 0 and math.floor(p * total / sum) or 0
			acc = acc + out[i]
		end
	end
	return out
end

 
 
 

function MRP_Char.PremiumApply(it)
	local d = P.designs[it.premium or ""]
	if not d then return end
	local k = P.kinds[d.kind]
	it.cur = "gold"
	it.gold = MRP_Char.PremiumBase(it.premium) or 0
	it.ultra = d.ultra == true
	it.creator = false
	it.hidden = false
	it.shop = true
	it.price = 0
	it.name = d.name
	it.type = d.type or (k and k.type) or it.type
end

 
 
 

function MRP_Char.PremiumOpen() return setting("premium_open", false) == true end

 
 
 
 
MRP_Char.PremiumSyncKey = "mrp_char.premium"

local function premiumState()
	if SERVER then return MRP_Char.PremiumState or {} end
	local t = MRP.Sync and MRP.Sync.Get and MRP.Sync.Get(MRP_Char.PremiumSyncKey)
	return istable(t) and t or {}
end

 
function MRP_Char.PremiumWithdrawn(design)
	local off = premiumState().off
	return istable(off) and off[design] == true or false
end

 
function MRP_Char.PremiumTesting(ply)
	return SERVER and IsValid(ply) and ply.mrpPremiumTest == true or false
end

 
 
 
 
 
function MRP_Char.PremiumOnSale(design, ply)
	local d = P.designs[design or ""]
	if not d then return false, "Pièce inconnue." end
	if d.retire then return false, "Cette pièce n'est plus en vente." end
	if MRP_Char.PremiumWithdrawn(design) then return false, "Cette pièce est retirée de la vente." end
	if not MRP_Char.PremiumTesting(ply) then
		if not MRP_Char.PremiumOpen() then return false, "La collection premium n'est pas encore ouverte." end
		if MRP_Char.PremiumProvisional(design) then return false, "Cette pièce arrive bientôt." end
	end
	if not MRP_Char.PremiumPrice(design) then return false, "Cette pièce est retirée de la vente." end
	return true
end

 
 
 

 
 
local function daysFromCivil(y, m, d)
	y = m <= 2 and y - 1 or y
	local era = math.floor(y / 400)
	local yoe = y - era * 400
	local mp = (m + 9) % 12
	local doy = math.floor((153 * mp + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end

local function civilFromDays(z)
	z = z + 719468
	local era = math.floor(z / 146097)
	local doe = z - era * 146097
	local yoe = math.floor((doe - math.floor(doe / 1460) + math.floor(doe / 36524) - math.floor(doe / 146096)) / 365)
	local y = yoe + era * 400
	local doy = doe - (365 * yoe + math.floor(yoe / 4) - math.floor(yoe / 100))
	local mp = math.floor((5 * doy + 2) / 153)
	local d = doy - math.floor((153 * mp + 2) / 5) + 1
	local m = mp < 10 and mp + 3 or mp - 9
	return m <= 2 and y + 1 or y, m, d
end

 
local function lastSunday(y, m)
	local nextFirst = m == 12 and daysFromCivil(y + 1, 1, 1) or daysFromCivil(y, m + 1, 1)
	local last = nextFirst - 1
	local wd = (last + 4) % 7    
	return (last - wd) * 86400 + 3600
end

 
function MRP_Char.ParisOffset(t)
	local y = civilFromDays(math.floor(t / 86400))
	return (t >= lastSunday(y, 3) and t < lastSunday(y, 10)) and 7200 or 3600
end

 
 
function MRP_Char.PremiumParseDate(s)
	if not isstring(s) then return nil end
	local d, m, y, h, mi = s:match("^%s*(%d%d?)/(%d%d?)/(%d%d%d%d)%s+(%d%d?)[:hH](%d%d)%s*$")
	if not d then
		d, m, y = s:match("^%s*(%d%d?)/(%d%d?)/(%d%d%d%d)%s*$")
		h, mi = 0, 0
	end
	d, m, y, h, mi = tonumber(d), tonumber(m), tonumber(y), tonumber(h), tonumber(mi)
	if not (d and m and y and h and mi) then return nil end
	if y < 2020 or y > 2100 or m < 1 or m > 12 or d < 1 or h > 23 or mi > 59 then return nil end
	local days = daysFromCivil(y, m, d)
	local cy, cm, cd = civilFromDays(days)
	if cy ~= y or cm ~= m or cd ~= d then return nil end    
	local wall = days * 86400 + h * 3600 + mi * 60
	 
	local t = wall - 7200
	if MRP_Char.ParisOffset(t) ~= 7200 then t = wall - 3600 end
	return t
end

 
function MRP_Char.PremiumFormatDate(t)
	t = math.floor(tonumber(t) or 0)
	local wall = t + MRP_Char.ParisOffset(t)
	local y, m, d = civilFromDays(math.floor(wall / 86400))
	local s = wall % 86400
	return ("%02d/%02d/%04d %02d:%02d"):format(d, m, y, math.floor(s / 3600), math.floor(s % 3600 / 60))
end

 
 
 
function MRP_Char.PremiumLaunch()
	local ens = setting("premium_launch_ensemble", P.launch.ensemble)
	if not P.ensembles[ens or ""] then return nil end
	local start = MRP_Char.PremiumParseDate(setting("premium_launch_start", ""))
	if not start then return nil end
	local days = math.Clamp(math.floor(tonumber(setting("premium_launch_days", P.launch.days or 14)) or 14), 1, 60)
	return { ensemble = ens, start = start, stop = start + days * 86400, off = MRP_Char.PremiumOff("launch") }
end

 
function MRP_Char.PremiumLaunchActive(now)
	local l = MRP_Char.PremiumLaunch()
	now = now or os.time()
	return (l and l.start <= now and now < l.stop) and l or nil
end

 
 
 

hook.Add("MRP.SettingChanged", "MRP_Char.Premium", function(addon, key)
	if addon ~= "mrp_character" or not isstring(key) or key:sub(1, 8) ~= "premium_" then return end
	if key:sub(1, 14) == "premium_price_" then MRP_Char.RebuildItems() end
	hook.Run("MRP_Char.PremiumChanged", key)
end)

MRP_Char.RebuildItems()


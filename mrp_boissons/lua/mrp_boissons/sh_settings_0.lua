-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/sh_settings.lua








local B = MRP_Boissons
local ID = "mrp_boissons"
B.SettingsID = ID

MRP.Settings.Addon(ID, "Boissons", "Boissons en main, ivresse et alcootest", "cocktail")

local function reg(def) MRP.Settings.Register(ID, def) end

reg({
	key = "sips", type = "number", default = 4, min = 1, max = 10, decimals = 0,
	label = "Gorgées par boisson",
	help = "Une boisson finie compte entière dans l'ivresse, répartie gorgée par gorgée.",
})

 
 
 
local boissonsDepart = {}
for _, d in ipairs(B.Drinks) do
	boissonsDepart[#boissonsDepart + 1] = { key = d.id, alcool = d.alcool or 0, vessie = d.vessie or 0 }
end

reg({
	key = "boissons", type = "rows", default = boissonsDepart, depart = true, maxrows = 32, maxkey = 32,
	label = "Alcool et vessie de chaque boisson",
	help = "Alcool : ce que compte la boisson entière, en verres de bière (les seuils d'ivresse se lisent dans la même unité), "
		.. "réparti sur les gorgées. Vessie : ce qu'elle ajoute à la barre d'urine, sur 100. Le prix se règle dans le catalogue "
		.. "de l'épicier. Une boisson absente de la liste garde ses valeurs d'origine.",
	addlabel = "Choisir une boisson…",
	options = CLIENT and function()
		local out = {}
		for _, d in ipairs(B.Drinks) do out[#out + 1] = { value = d.id, label = d.name } end
		return out
	end or nil,
	columns = {
		{ key = "alcool", label = "Alcool", type = "number", min = 0, max = 5, decimals = 1, default = 0, suffix = " verre(s)" },
		{ key = "vessie", label = "Vessie", type = "number", min = 0, max = 100, decimals = 0, default = 25 },
	},
})

MRP.Settings.Section(ID, "ivresse", "Ivresse", "En verres de bière. Chaque palier ajoute ses effets à ceux d'avant.")

reg({
	key = "tipsy", type = "number", default = 2, min = 0.5, max = 10, decimals = 1,
	label = "Pompette à partir de",
	help = "L'écran se trouble légèrement et la vue tangue un peu.",
})
reg({
	key = "drunk", type = "number", default = 4, min = 1, max = 10, decimals = 1,
	label = "Bourré à partir de",
	help = "Le joueur titube, parle de travers dans le chat local, et la voiture dérive.",
})
reg({
	key = "sick", type = "number", default = 6, min = 1.5, max = 10, decimals = 1,
	label = "Malaise à partir de",
	help = "Le joueur vomit puis s'effondre quelques secondes. Recommence s'il continue de boire.",
})
reg({
	key = "minutes", type = "number", default = 2, min = 0.5, max = 15, decimals = 1, suffix = " min",
	label = "Temps pour éliminer un verre",
	help = "L'ivresse retombe toute seule, d'un verre toutes les N minutes. Elle repart à zéro à la mort.",
})

MRP.Settings.Section(ID, "effets", "Effets", "Ce que l'alcool change pour le joueur.")

reg({ key = "walk", type = "bool", default = true, label = "Démarche titubante", help = "Bourré : le joueur dévie en marchant et sa visée tangue." })
reg({ key = "chat", type = "bool", default = true, label = "Chat local déformé", help = "Bourré : ce qu'il dit à voix haute se déforme. Commandes, OOC, radio et téléphone restent intacts." })
reg({ key = "drive", type = "bool", default = true, label = "Dérive au volant", help = "Bourré : la direction des véhicules dérive d'elle-même." })
reg({
	key = "drive_force", type = "number", default = 0.35, min = 0.05, max = 1, decimals = 2,
	label = "Force de la dérive au volant",
	help = "Part du braquage maximal ajoutée par l'ivresse, au palier de malaise.",
})
reg({ key = "sickness", type = "bool", default = true, label = "Malaise", help = "Au palier de malaise : vomit puis tombe au sol." })
reg({
	key = "down_time", type = "number", default = 8, min = 3, max = 60, decimals = 0, suffix = " s",
	label = "Durée au sol",
	help = "Secondes passées au sol après avoir vomi, avant de se relever (toujours ivre).",
})

MRP.Settings.Section(ID, "vessie", "Vessie et gênes", "Ce que boire coûte, pour rire. Aucune boisson ne donne d'avantage.")

reg({ key = "pee", type = "bool", default = true, label = "Uriner", help = "Chaque boisson remplit une barre d'urine ; touche {touche:@boissons_uriner} maintenue (U par défaut) pour se soulager où l'on veut." })
reg({ key = "overflow", type = "bool", default = true, label = "Vessie qui déborde", help = "Pleine, le joueur s'urine dessus : pantalon mouillé quelques minutes et flaque à ses pieds." })
reg({ key = "hiccup", type = "bool", default = true, label = "Hoquet", help = "Pompette et au-delà : un hoquet de temps en temps, que les autres entendent." })
reg({ key = "sleep", type = "bool", default = true, label = "S'endort au sol", help = "Après un malaise, il arrive qu'il s'endorme et ronfle avant de se relever." })
reg({ key = "hangover", type = "bool", default = true, label = "Gueule de bois", help = "Quand l'alcool retombe après une vraie cuite : image trop lumineuse et marche plus lente trois minutes." })
reg({ key = "aim", type = "bool", default = true, label = "Tir imprécis", help = "Bourré, les balles partent de travers." })
reg({ key = "phone", type = "bool", default = true, label = "Appel et SMS bourrés", help = "Bourré, son téléphone appelle parfois un contact au hasard ou lui envoie un SMS gênant (au plus un toutes les 4 minutes)." })
reg({
	key = "punch", type = "number", default = 10, min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Force des coups bourré",
	help = "Part des dégâts gardée par les coups de poing et de pied (mrp_combat) d'un joueur bourré.",
})

MRP.Settings.Section(ID, "police", "Alcootest", "Remis à chaque apparition aux métiers choisis, les forces de l'ordre par défaut.")

reg({ key = "breath", type = "bool", default = true, label = "Alcootest pour la police", help = "Visez une personne de près, clic gauche : trois secondes de souffle, le taux s'affiche." })
reg({
	key = "breath_jobs", type = "jobs", default = "", maxlen = 400,
	label = "Métiers qui reçoivent l'alcootest",
	help = "À chaque apparition. Vide : toutes les forces de l'ordre.",
})
reg({
	key = "gl_per_drink", type = "number", default = 0.25, min = 0.05, max = 1, decimals = 2, suffix = " g/L",
	label = "Taux par verre",
	help = "Ce qu'un verre de bière ajoute au taux affiché par l'alcootest.",
})
reg({
	key = "gl_limit", type = "number", default = 0.5, min = 0, max = 3, decimals = 2, suffix = " g/L",
	label = "Limite légale",
	help = "Au-delà, l'alcootest l'annonce positif.",
})

 

local function num(key, lo, hi)
	local v = tonumber(MRP.Settings.Get(ID, key))
	local def = MRP.Settings.Def(ID, key)
	if not v or v ~= v then v = def and def.default or lo end
	return math.Clamp(v, lo, hi)
end

function B.On(key) return MRP.Settings.Get(ID, key) ~= false end

function B.Sips() return math.floor(num("sips", 1, 10)) end
function B.Minutes() return num("minutes", 0.5, 15) end
function B.DownTime() return num("down_time", 3, 60) end
function B.DriveForce() return num("drive_force", 0.05, 1) end
function B.GLPerDrink() return num("gl_per_drink", 0.05, 1) end
function B.GLLimit() return num("gl_limit", 0, 3) end
function B.PunchFactor() return num("punch", 0, 100) / 100 end

 
 
 
local boissonsSource, boissons = false, {}

function B.DrinkValues(def)
	local rows = MRP.Settings.Get(ID, "boissons")

	if rows ~= boissonsSource then
		boissonsSource, boissons = rows, {}
		for _, r in ipairs(istable(rows) and rows or {}) do
			if istable(r) and isstring(r.key) then boissons[r.key] = r end
		end
	end

	local r = istable(def) and boissons[def.id]
	local alcool = r and tonumber(r.alcool) or (istable(def) and def.alcool) or 0
	local vessie = r and tonumber(r.vessie) or (istable(def) and def.vessie) or 0

	return math.Clamp(alcool, 0, 5), math.Clamp(vessie, 0, 100)
end

 
 
function B.AlcootestPour(ply)
	if not IsValid(ply) then return false end

	local raw = MRP.Settings.Get(ID, "breath_jobs")

	if not isstring(raw) or string.Trim(raw) == "" then
		return ply.isCP ~= nil and ply:isCP() == true
	end

	local job = ply.getJobTable and ply:getJobTable()
	local cmd = job and isstring(job.command) and string.lower(job.command)
	if not cmd then return false end

	for part in string.gmatch(string.lower(raw), "[^,;]+") do
		if string.Trim(part) == cmd then return true end
	end

	return false
end








local thresholds

 
hook.Add("MRP.SettingChanged", "MRP_Boissons.Seuils", function(addon)
	if addon == ID then thresholds = nil end
end)

function B.Thresholds()
	local t = thresholds
	if t then return t[1], t[2], t[3] end

	local tipsy = num("tipsy", 0.5, 10)
	local drunk = math.max(num("drunk", 1, 10), tipsy + 0.5)
	local sick = math.max(num("sick", 1.5, 10), drunk + 0.5)
	thresholds = { tipsy, drunk, sick }
	return tipsy, drunk, sick
end


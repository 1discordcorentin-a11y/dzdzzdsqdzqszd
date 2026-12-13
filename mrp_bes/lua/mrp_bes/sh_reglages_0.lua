-- oink.industries
-- lua source: addons/mrp_bes/lua/mrp_bes/sh_reglages.lua


















local B = MRP_BES
local ID = "mrp_bes"

local function setting(key, fallback)
	local value = MRP.Settings.Get(ID, key)
	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function bool(key, fallback)
	local value = setting(key, fallback)
	if value == nil then return fallback end

	return value == true
end

 
local function metiers(key, fallback)
	local liste = {}

	for cmd in string.gmatch(tostring(setting(key, fallback)), "[^,%s]+") do
		liste[#liste + 1] = string.lower(cmd)
	end

	return liste
end

 
 
 

 
function B.LogoURL()
	local url = string.Trim(tostring(setting("logo_url", "")))
	if url == "" or not MRP.ValidURL(url, 250) then return nil end

	return url
end

 
function B.NomArme(class)
	local liste = setting("noms", nil)

	if istable(liste) then
		for _, row in ipairs(liste) do
			if istable(row) and row.key == class and isstring(row.value) and row.value ~= "" then
				return row.value
			end
		end
	end

	local t = B.Armes and B.Armes[class]

	return t and t.name
end

 
 
 

 
 
 
function B.PoliciersEnVille()
	if MRP.Jobs and MRP.Jobs.PoliciersEnService then return MRP.Jobs.PoliciersEnService() end

	local n = 0

	for _, ply in player.Iterator() do
		if ply.isCP and ply:isCP() then n = n + 1 end
	end

	return n
end

 
function B.CrochetVehiculeMin()
	return math.floor(num("crochet_vehicule_police", 2, 0, 32))
end

 
 
 
 
hook.Add("canLockpick", "MRP_BES.CrochetVehiculePolice", function(ply, ent)
	if not IsValid(ent) or not (ent:IsVehicle() or ent.IsGlideVehicle) then return end

	local min = B.CrochetVehiculeMin()
	if min <= 0 or B.PoliciersEnVille() >= min then return end

	 
	if SERVER and IsValid(ply) and (ply.mrpCrochetRefus or 0) < CurTime() then
		ply.mrpCrochetRefus = CurTime() + 3
		MRP.NotifyPlayer(ply, "Trop peu de policiers en ville pour crocheter un véhicule.", "danger", 4)
	end

	return false
end)

 
 
 

 
 
 
 

local PORTEE_CROCHET = 4000  

function B.CrochetMenottes()
	return bool("crochet_menottes", true)
end

 
function B.MenottesCrochetables(ply, cible)
	if not IsValid(cible) or not cible:IsPlayer() or cible == ply or not cible:Alive() then return false end
	if not (MRP_Police and MRP_Police.EstMenotte and MRP_Police.EstMenotte(cible)) then return false end

	return B.CrochetMenottes()
end

hook.Add("canLockpick", "MRP_BES.CrochetMenottes", function(ply, ent, trace)
	if not IsValid(ent) or not ent:IsPlayer() then return end
	if not (MRP_Police and MRP_Police.EstMenotte and MRP_Police.EstMenotte(ent)) then return end
	if not B.MenottesCrochetables(ply, ent) then return false end

	 
	if MRP_Police.EstMenotte(ply) then return false end

	local pos = istable(trace) and trace.HitPos or ent:WorldSpaceCenter()
	if pos:DistToSqr(ply:GetShootPos()) > PORTEE_CROCHET then return false end

	return true
end)

 
 
 

 
function B.CrochetUsages()
	return math.floor(num("crochet_usages", 3, 0, 50))
end

function B.AppliquerReglages()
	local C = BES and BES.CONFIG
	if not C or not MRP or not MRP.Settings then return end

	C.Keys = C.Keys or {}
	C.Keys.DefaultToDoorKey = bool("cle_porte", false)
	C.Keys.ServerLogo = false  

	C.Lockpick = C.Lockpick or {}
	C.Lockpick.Time = num("crochet_duree", 10, 2, 120)
	C.Lockpick.ClickTime = num("crochet_clic", 2.5, 0.5, 10)
	C.Lockpick.ClicksReq = math.floor(num("crochet_coinces", 4, 1, 10))

	C.DoorRam = C.DoorRam or {}
	C.DoorRam.DoorHealth = math.floor(num("belier_porte", 100, 10, 2000))
	C.DoorRam.DamagePerHit = num("belier_coup", 15, 1, 500)
	C.DoorRam.DoorRegenTime = num("belier_reparation", 60, 5, 1800)
	C.DoorRam.InstantOpen = bool("belier_instantane", false)
	C.DoorRam.InstantAdmin = bool("belier_admin", false)

	C.Medkit = C.Medkit or {}
	C.Medkit.PlyHeal = math.floor(num("soin_autrui", 25, 1, 200))
	C.Medkit.SelfHeal = math.floor(num("soin_soi", 25, 1, 200))
	C.Medkit.HealTime = num("soin_duree", 4, 0.5, 30)
	C.Medkit.SelfHealTime = num("soin_soi_duree", 4, 0.5, 30)
	C.Medkit.SlowdownSelfHeal = bool("soin_ralenti", true)

	C.HandCuffs = C.HandCuffs or {}
	C.HandCuffs.CuffTime = num("menottes_duree", 2, 0.5, 15)
	C.HandCuffs.ShowHint = bool("menottes_aide", true)
	C.HandCuffs.JobBlacklist = metiers("menottes_exempts", "mrp_staff")

	C.HandCuffs.Blacklist = B.ArmesProtegees()

	C.Taser = C.Taser or {}
	C.Taser.JobBlacklist = metiers("taser_exempts", "mrp_staff")
end

 
function B.ArmesProtegees()
	local liste = setting("confisquer_exclus", nil)
	local out = {}

	if not istable(liste) then return { "dsr_keys" } end

	for _, row in ipairs(liste) do
		if istable(row) and isstring(row.key) and row.key ~= "" then out[#out + 1] = row.key end
	end

	return out
end

 
local METRE = 52.49

function B.TaserDuree()  return num("taser_duree", 5, 1, 30) end
function B.TaserPortee() return num("taser_portee", 4.7, 1, 20) * METRE end

 
 
function B.AppliquerNoms()
	if not B.Armes then return end

	for class in pairs(B.Armes) do
		local nom = B.NomArme(class)
		local swep = weapons.GetStored(class)

		if nom and swep then
			swep.PrintName = nom

			for _, wep in ipairs(ents.FindByClass(class)) do wep.PrintName = nom end
		end
	end
end

hook.Add("MRP.SettingChanged", "MRP_BES.Reglages", function(addon, key)
	if addon ~= ID then return end

	B.AppliquerReglages()

	if key == "noms" then B.AppliquerNoms() end
	if key == "logo_url" and CLIENT and B.PoserLogo then B.PoserLogo() end
end)

hook.Add("MRP.SettingsLoaded", "MRP_BES.Reglages", function() B.AppliquerReglages() end)

 
 
 

MRP.Settings.Addon(ID, "Clés, crochet et menottes",
	"Les outils de Brick's : image des clés, crochet, bélier, trousse de soins, menottes, taser", "key")

local function reg(def) MRP.Settings.Register(ID, def) end
local function section(id, label, help) MRP.Settings.Section(ID, id, label, help) end

section("cles", "Clés")

reg({
	key = "logo_url", type = "text", default = "", maxlen = 250,
	label = "Image gravée sur les clés",
	help = "Lien direct vers une image PNG ou JPEG (https://…), carrée de préférence : elle remplace le logo sur la tête des clés, " ..
		"en main comme au sol. Vide, ou lien illisible : le monogramme ModernlyRP. Chaque joueur la télécharge une fois, " ..
		"elle change tout de suite chez ceux qui sont connectés.",
})

reg({
	key = "cle_porte", type = "bool", default = false,
	label = "Sortir les clés en mode porte",
	help = "Les clés ont deux modes, véhicule et porte. Décoché : elles sortent en mode véhicule.",
})

section("crochet", "Crochet")

reg({
	key = "crochet_duree", type = "number", default = 10, min = 2, max = 120, decimals = 1,
	label = "Durée du crochetage (secondes)",
	help = "Le temps d'une porte ordinaire. Les véhicules (tuning) et la tente du labo de meth gardent leur propre durée.",
})

reg({
	key = "crochet_coinces", type = "number", default = 4, min = 1, max = 10, decimals = 0,
	label = "Nombre de fois où le crochet coince",
	help = "À chaque fois, il faut cliquer pour continuer.",
})

reg({
	key = "crochet_clic", type = "number", default = 2.5, min = 0.5, max = 10, decimals = 1,
	label = "Temps pour cliquer quand ça coince (secondes)",
	help = "Passé ce délai, le crochetage échoue.",
})

reg({
	key = "crochet_usages", type = "number", default = 3, min = 0, max = 50, decimals = 0,
	label = "Usages d'un crochet",
	help = "Crochetages réussis (portes, véhicules) avant que le crochet casse. Un échec ne l'use pas. "
		.. "Le joueur voit discrètement combien il en reste. 0 : il ne casse jamais.",
})

reg({
	key = "crochet_vehicule_police", type = "number", default = 2, min = 0, max = 32, decimals = 0,
	label = "Policiers en ville pour crocheter un véhicule",
	help = "En dessous de ce nombre, le crochet refuse les véhicules (les portes restent crochetables). "
		.. "0 : aucun minimum.",
})

reg({
	key = "crochet_menottes", type = "bool", default = true,
	label = "Crocheter les menottes d'un menotté",
	help = "Le crochet ouvre les menottes de la police, avec la même durée qu'une porte. "
		.. "Le crochetage use le crochet comme une porte.",
})

section("belier", "Bélier")

reg({
	key = "belier_porte", type = "number", default = 100, min = 10, max = 2000, decimals = 0,
	label = "Solidité d'une porte",
	help = "Les points qu'une porte encaisse avant de céder.",
})

reg({
	key = "belier_coup", type = "number", default = 15, min = 1, max = 500, decimals = 0,
	label = "Dégâts d'un coup parfait",
	help = "Un coup porté hors du centre de la piste compte moins.",
})

reg({
	key = "belier_reparation", type = "number", default = 60, min = 5, max = 1800, decimals = 0,
	label = "Remise en état de la porte (secondes)",
	help = "Le temps après lequel une porte enfoncée retrouve toute sa solidité.",
})

reg({
	key = "belier_instantane", type = "bool", default = false,
	label = "Ouvrir les portes d'un seul coup",
})

reg({
	key = "belier_admin", type = "bool", default = false,
	label = "Un seul coup pour les admins",
})

section("trousse", "Trousse de soins")

reg({
	key = "soin_autrui", type = "number", default = 25, min = 1, max = 200, decimals = 0,
	label = "Vie rendue à quelqu'un d'autre",
})

reg({
	key = "soin_duree", type = "number", default = 4, min = 0.5, max = 30, decimals = 1,
	label = "Durée du soin d'autrui (secondes)",
})

reg({
	key = "soin_soi", type = "number", default = 25, min = 1, max = 200, decimals = 0,
	label = "Vie rendue en se soignant soi-même",
})

reg({
	key = "soin_soi_duree", type = "number", default = 4, min = 0.5, max = 30, decimals = 1,
	label = "Durée du soin de soi (secondes)",
})

reg({
	key = "soin_ralenti", type = "bool", default = true,
	label = "Ralentir pendant qu'on se soigne",
})

section("menottes", "Menottes et taser")

reg({
	key = "menottes_duree", type = "number", default = 2, min = 0.5, max = 15, decimals = 1,
	label = "Durée du menottage (secondes)",
	help = "Les menottes de Brick's. Celles de la police (onglet Police) ont leur propre réglage.",
})

reg({
	key = "menottes_aide", type = "bool", default = true,
	label = "Afficher l'aide des menottes",
	help = "Les deux lignes en bas de l'écran quand on tient les menottes.",
})

reg({
	key = "menottes_exempts", type = "jobs", default = "mrp_staff", maxlen = 300,
	label = "Métiers qu'on ne peut pas menotter",
})

reg({
	key = "confisquer_exclus", type = "rows", default = { { key = "dsr_keys" } },
	maxrows = 32, maxkey = 64, lowerkey = true, columns = {},
	label = "Armes qu'on ne confisque jamais",
	help = "À la fouille d'un menotté (R avec les menottes), ces armes ne se confisquent pas. " ..
		"Les armes données par tous les métiers (clés, mains) et celles qu'on ne peut pas lâcher le sont toujours.",
	addlabel = "Choisir une arme…",
	options = CLIENT and function()
		local liste = {}

		for _, t in ipairs(weapons.GetList()) do
			local class = t.ClassName

			if isstring(class) then
				local nom = B.NomArme(class) or language.GetPhrase(t.PrintName or class)
				liste[#liste + 1] = { value = string.lower(class), label = ("%s (%s)"):format(nom, class) }
			end
		end

		table.SortByMember(liste, "label", true)

		return liste
	end or nil,
})

reg({
	key = "taser_duree", type = "number", default = 5, min = 1, max = 30, decimals = 1, suffix = " s",
	label = "Durée de la neutralisation au taser",
	help = "Le temps pendant lequel la personne touchée reste figée.",
})

reg({
	key = "taser_portee", type = "number", default = 4.7, min = 1, max = 20, decimals = 1, suffix = " m",
	label = "Portée du taser",
	help = "Au-delà, le coup part mais ne neutralise pas.",
})

reg({
	key = "taser_exempts", type = "jobs", default = "mrp_staff", maxlen = 300,
	label = "Métiers qu'on ne peut pas neutraliser au taser",
})

section("noms", "Noms des outils")

reg({
	key = "noms", type = "pairlist", default = {},
	maxrows = 16, maxkey = 64, maxlen = 32, lowerkey = true,
	label = "Renommer un outil",
	help = "Le nom affiché dans la roue des armes et au ramassage.",
	valuelabel = "Nom affiché",
	addlabel = "Choisir un outil…",
	options = CLIENT and function()
		local liste = {}

		for class, t in SortedPairs(B.Armes or {}) do
			liste[#liste + 1] = { value = class, label = t.name, suggest = t.name }
		end

		return liste
	end or nil,
})

B.AppliquerReglages()


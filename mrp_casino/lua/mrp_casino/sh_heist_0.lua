-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_heist.lua

























local C = MRP_Casino
local H = MRP_Heist

C.Heist = C.Heist or {}
local CH = C.Heist

CH.SYNC = "mrp_casino.heist"
CH.NET_CREW = "mrp_casino.HeistCrew"
CH.SETTINGS = "mrp_casino_heist"

CH.PHASE_IDLE     = 0
CH.PHASE_ACTIVE   = 1
CH.PHASE_COOLDOWN = 2

 
CH.GAME_LOCK  = 12    
CH.GAME_SAFE  = 13    

CH.MaxRobbers = 6








function CH.Clerk(ent)
	if not IsValid(ent) then ent = ents.FindByClass(C.Class.Cashier)[1] end

	local f = MRP.PNJ and MRP.PNJ.GenreDe and IsValid(ent) and MRP.PNJ.GenreDe(ent) == "f"

	if f then
		return { le = "la caissière", Le = "La caissière", il = "elle", Il = "Elle", lo = "la", e = "e" }
	end

	return { le = "le caissier", Le = "Le caissier", il = "il", Il = "Il", lo = "le", e = "" }
end

C.Class.HeistPoint = "mrp_casino_heistpoint"

 
 
 












CH.Kinds = {
	coffre  = { label = "Coffre de la salle de comptage", wall = false, max = 1 },
	 
	camera  = { label = "Caméra de surveillance", ceiling = true, max = 8 },
}

CH.KindOrder = { "coffre", "camera" }
CH.RequiredKinds = { "coffre" }

 
 
CH.Models = {
	coffre  = "models/modernlyrp/heist/rack.mdl",    
	camera  = H.Camera and H.Camera.Model,            
}

 
 
 

local function setting(key, fallback)
	local value = MRP.Settings.Get(CH.SETTINGS, key)
	if value == nil then return fallback end
	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))
	if not value or value ~= value then return fallback end
	return math.Clamp(value, min, max)
end

local function int(key, fallback, min, max)
	return math.floor(num(key, fallback, min, max))
end

function CH.Enabled()         return setting("enabled", true) == true end
function CH.MinPolice()       return int("min_police", 2, 0, 16) end
function CH.MinRobbers()      return int("min_robbers", 2, 1, CH.MaxRobbers) end
function CH.Cooldown()        return int("cooldown", 2400, 0, 14400) end
function CH.MaxDuration()     return int("max_duration", 900, 300, 2400) end
function CH.ResetDelay()      return int("reset_delay", 90, 20, 900) end
function CH.WantedTime()      return int("wanted_time", 600, 60, 3600) end
function CH.ZonePad()         return num("zone_pad", 300, 64, 2000) end
function CH.ClerkGrace()      return num("clerk_grace", 5, 1, 30) end
function CH.WitnessDelay()    return int("witness_delay", 45, 5, 300) end
function CH.SafeAlarmDelay()  return int("safe_alarm_delay", 20, 0, 180) end
 
function CH.AlertDeadline()   return int("alert_deadline", 60, 0, 600) end
 
function CH.CameraDetect()    return num("camera_detect", 3, 0.5, 30) end
function CH.SafeRounds()      return int("safe_rounds", 4, 1, 8) end
function CH.LootBundles()     return int("loot_bundles", 10, 1, H.MaxRackItems or 40) end
 
function CH.BagCapacity()     return int("bag_capacity", 5, 1, H.MaxBagWeight or 30) end
function CH.LootValue()       return int("loot_value", 3500, 0, 1000000) end
function CH.GrabTime()        return num("grab_time", 1.5, 0.3, 10) end
function CH.SeizeReward()     return int("seize_reward", 3000, 0, 1000000) end

 
 
 
function CH.Closed()
	local st = MRP.Sync and MRP.Sync.Get(CH.SYNC)

	return istable(st) and st.closed == true
end

if not MRP.Settings then return end

MRP.Settings.Addon(CH.SETTINGS, "Braquage du casino",
	"Les deux entrées, le coffre de la salle de comptage et ce qu'il rapporte.", "money")

local function reg(def) MRP.Settings.Register(CH.SETTINGS, def) end

local function seconds(key, default, min, max, label, help)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = 0, suffix = " s",
		label = label, help = help })
end

local function money(key, default, max, label, help)
	reg({ key = key, type = "number", default = default, min = 0, max = max, decimals = 0, suffix = " $",
		label = label, help = help })
end

 
 
MRP.Settings.PoseButton(CH.SETTINGS,
	"Le coffre de la salle de comptage (au sol) se pose, se déplace et se retire dans l'éditeur de pose ({touche:@mrp_pose}). "
		.. "Les caméras de surveillance, facultatives, s'accrochent au plafond. "
		.. "Le caissier ou la caissière est celui du casino, posé avec les jeux. Le coffre est requis. La porte de service est un "
		.. "digicode du site Casino et ses portes liées (onglet « Portes à digicode ») : le cracker l'ouvre.")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Braquage possible",
	help = "Décoché, le casino ne se braque plus. Un braquage en cours va à son terme. Les métiers de braqueur sont ceux de la banque.",
})

reg({ key = "min_police", type = "number", default = 2, min = 0, max = 16,
	label = "Policiers en service, au minimum" })

reg({ key = "min_robbers", type = "number", default = 2, min = 1, max = CH.MaxRobbers,
	label = "Braqueurs dans le casino, au minimum" })

seconds("cooldown", 2400, 0, 14400, "Recharge après un braquage",
	"Survit à un redémarrage du serveur.")

seconds("max_duration", 900, 300, 2400, "Durée maximale",
	"Écoulée, ce qui n'a pas été revendu ne vaut plus rien.")

seconds("reset_delay", 90, 20, 900, "Remise en état du coffre",
	"Après la fin, avant que le coffre se referme et se regarnisse.")

seconds("wanted_time", 600, 60, 3600, "Durée de l'avis de recherche",
	"Seuls les braqueurs vus à visage découvert par le personnel de caisse sont recherchés.")

seconds("clerk_grace", 5, 1, 30, "Caisse lâchée des yeux",
	"Au-delà, elle presse l'alarme silencieuse : la police arrive, les braqueurs n'en savent rien.")

seconds("witness_delay", 45, 5, 300, "Appel des clients (à la brutale)",
	"Les clients présents appellent la police au bout de ce délai. Compte à rebours visible des braqueurs.")

seconds("safe_alarm_delay", 20, 0, 180, "Capteur du coffre",
	"Entre l'ouverture du coffre et l'alerte de la police, si personne ne l'a déjà prévenue.")

reg({ key = "camera_detect", type = "number", default = 3, min = 0.5, max = 30, decimals = 1, suffix = " s",
	label = "Caméras : temps pour être repéré",
	help = "Tant que la police n'est pas prévenue, un braqueur qu'une caméra filme ce temps-là, masqué ou non, déclenche "
		.. "l'alerte silencieuse (l'œil sous le réticule se remplit). Abattre une caméra pendant le coup l'alerte aussi ; "
		.. "le brouilleur de drone les aveugle. Portée, champ et brouilleur : réglages des caméras du braquage de la banque. "
		.. "Sans caméra posée, rien ne change." })

seconds("alert_deadline", 60, 0, 600, "Alerte au plus tard",
	"En douceur (sans tenir la caisse), la police est prévenue en silence au plus tard ce délai après le début du coup, si rien ne l'a prévenue avant. Les braqueurs le savent dès le départ. 0 : jamais (seul le capteur du coffre alerte).")

reg({ key = "safe_rounds", type = "number", default = 4, min = 1, max = 8,
	label = "Coffre : manches de la combinaison",
	help = "Trois anneaux par manche. La progression est partagée : à plusieurs, on va plus vite." })

reg({ key = "loot_bundles", type = "number", default = 10, min = 1, max = H.MaxRackItems or 40,
	label = "Liasses dans le coffre",
	help = "Réparties en sacs de la contenance ci-dessous : 10 liasses en sacs de 5, un sac par braqueur à deux." })

reg({ key = "bag_capacity", type = "number", default = 5, min = 1, max = H.MaxBagWeight or 30, decimals = 0,
	label = "Liasses par sac",
	help = "Ce que tient un sac au casino. La banque et la bijouterie ont les leurs." })

money("loot_value", 3500, 1000000, "Valeur d'une liasse",
	"Créée par la ville à chaque braquage : le casino n'a pas de caisse réelle à vider. 10 × 3 500 $ = 35 000 $ au total.")

reg({ key = "grab_time", type = "number", default = 1.5, min = 0.3, max = 10, decimals = 1, suffix = " s",
	label = "Temps pour prendre une liasse" })

money("seize_reward", 3000, 1000000, "Prime de saisie",
	"Versée au policier qui saisit un sac de liasses du casino.")

reg({ key = "zone_pad", type = "number", default = 300, min = 64, max = 2000,
	label = "Marge autour du casino",
	help = "Le casino est la boîte qui englobe ses jeux, sa caisse et ses points, élargie de cette marge (en unités)." })

 
 
 
 
 
 

if H.RegisterPlacer then
	H.RegisterPlacer("casino", {
		title = "Casino",
		privilege = C.Privilege,
		tab = CH.SETTINGS,
		kinds = CH.Kinds, order = CH.KindOrder, models = CH.Models, required = CH.RequiredKinds,
		classes = { [C.Class.HeistPoint] = true, mrp_heist_camera = true },

		count = function(kind) return #CH.PointsOf(kind) end,
		points = function(kind) return CH.PointsOf(kind) end,
		add = function(kind, pos, ang, cb) CH.AddPoint(kind, pos, ang, cb) end,
		update = function(id, pos, ang, cb) CH.UpdatePoint(id, pos, ang, cb) end,
		remove = function(id, cb) CH.RemovePoint(id, cb) end,
		pointOfEntity = function(ent) return CH.PointOfEntity(ent) end,
	})
end


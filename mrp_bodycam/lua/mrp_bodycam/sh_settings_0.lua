-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/sh_settings.lua









local B = MRP_Bodycam

MRP.Settings.Addon("mrp_bodycam", "Bodycam",
	"La caméra de torse de la police : qui la porte, ce qu'elle garde.", "shield")

local function reg(def) MRP.Settings.Register("mrp_bodycam", def) end

 
 
 

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer les bodycams",
	help = "Décoché, aucune caméra ne s'allume, et celles qui tournent s'arrêtent en sauvegardant." })

reg({ key = "jobs", type = "jobs", default = "", maxlen = 240,
	label = "Métiers équipés",
	help = "Vide : tout métier de police (protection civile DarkRP)." })

reg({ key = "require_service", type = "bool", default = true,
	label = "En service seulement",
	help = "La caméra ne s'allume qu'en service (pris à l'armurerie), et s'arrête à la fin du service." })

 
 
 

reg({ key = "buffer_seconds", type = "number", default = 300, min = 60, max = 600, decimals = 0,
	label = "Durée gardée (s)",
	help = "Ce que contient un enregistrement figé : les dernières secondes avant l'arrêt." })










B.DEFAULT_RATE, B.DEFAULT_RADIUS, B.DEFAULT_MAX_ENTITIES = 5, 1200, 32

reg({ key = "rate", type = "number", default = B.DEFAULT_RATE, min = 5, max = 20, decimals = 0,
	label = "Relevés par seconde",
	help = "Plus haut, le replay est plus fluide, la mémoire du serveur plus chargée." })

reg({ key = "radius", type = "number", default = B.DEFAULT_RADIUS, min = 600, max = 5000, decimals = 0,
	label = "Rayon relevé (unités)",
	help = "Ce qui est plus loin du porteur n'apparaît pas dans l'enregistrement." })

reg({ key = "max_entities", type = "number", default = B.DEFAULT_MAX_ENTITIES, min = 8, max = 128, decimals = 0,
	label = "Entités par relevé",
	help = "Les plus proches d'abord. Borne la mémoire dans une scène très chargée." })

 
 
 

reg({ key = "export_concurrent", type = "number", default = 2, min = 1, max = 8, decimals = 0,
	label = "Exports simultanés (serveur)",
	help = "Chaque export occupe ~150 Ko/s en entrée puis ~120 Ko/s en sortie. Au-delà, les joueurs sont priés de réessayer." })

reg({ key = "export_cooldown", type = "number", default = 180, min = 0, max = 3600, decimals = 0,
	label = "Délai entre deux exports d'un joueur (s)" })

reg({ key = "export_daily", type = "number", default = 10, min = 1, max = 100, decimals = 0,
	label = "Exports par joueur et par jour" })

reg({ key = "keep_per_player", type = "number", default = 5, min = 1, max = 30, decimals = 0,
	label = "Enregistrements gardés par joueur",
	help = "Au-delà, le plus ancien est supprimé." })

 
 
 

reg({ key = "live_enabled", type = "bool", default = true,
	label = "Vue en direct au poste",
	help = "Les gradés voient, depuis le poste informatique du commissariat, la caméra d'un agent qui filme." })

reg({ key = "live_jobs", type = "jobs", default = "chief, commandantswat", maxlen = 240,
	label = "Métiers qui regardent",
	help = "Ceux qui voient, depuis le poste, la caméra d'un agent." })

reg({ key = "live_min_rank", type = "number", default = 0, min = 0, max = 20, decimals = 0,
	label = "Grade minimal pour regarder",
	help = "Rang jobrankssystem dans le métier ; 0 : tout le métier. Ignoré si jobrankssystem n'est pas installé." })

MRP.RegisterPrivilege("mrp_bodycam_live", "superadmin", "Regarder les bodycams en direct au poste sans en avoir le métier")

 
 
 










B.DEFAULT_QUALITIES = {
	{ key = "Basse",   largeur = 640, hauteur = 352, cadence = 6,  qualite = 75, debit = 2000 },
	{ key = "Moyenne", largeur = 640, hauteur = 352, cadence = 8,  qualite = 80, debit = 2500 },
	{ key = "Haute",   largeur = 848, hauteur = 480, cadence = 20, qualite = 90, debit = 4000 },
}
B.MAX_QUALITIES = 6

reg({
	key = "qualites", type = "rows", default = B.DEFAULT_QUALITIES, depart = true,
	maxrows = B.MAX_QUALITIES, maxkey = 24, allowfree = true,
	label = "Qualités d'enregistrement",
	help = "Ce que l'agent choisit, dans l'ordre (la première est l'enregistrement léger du menu Performances). Chaque image capturée coûte environ 20 ms chez l'agent, quelle que soit la taille : c'est la cadence qui fait perdre des FPS.",
	addlabel = "Ajouter une qualité…",
	keylabel = "Nom de la qualité, puis Entrée",
	options = CLIENT and function() return {} end or nil,
	columns = {
		{ key = "largeur", label = "Largeur (px)", type = "number", min = 256, max = 1280, decimals = 0, default = 640 },
		{ key = "hauteur", label = "Hauteur (px)", type = "number", min = 144, max = 720, decimals = 0, default = 352 },
		{ key = "cadence", label = "Images par seconde", type = "number", min = 4, max = 30, decimals = 0, default = 8 },
		{ key = "qualite", label = "Qualité de l'image (%)", type = "number", min = 30, max = 100, decimals = 0, default = 80 },
		{ key = "debit", label = "Débit (kbit/s)", type = "number", min = 500, max = 8000, decimals = 0, default = 2500 },
	},
})

 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_bodycam", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(math.floor(value), min, max)
end

function B.Enabled()         return setting("enabled", true) == true end
function B.RequireService()  return setting("require_service", true) == true end
function B.BufferSeconds()   return num("buffer_seconds", 300, 60, 600) end
function B.Rate()            return num("rate", B.DEFAULT_RATE, 5, 20) end
function B.Radius()          return num("radius", B.DEFAULT_RADIUS, 600, 5000) end
function B.MaxEntities()     return num("max_entities", B.DEFAULT_MAX_ENTITIES, 8, 128) end
function B.KeepPerPlayer()   return num("keep_per_player", 5, 1, 30) end

local Bound = MRP.Settings and MRP.Settings.Bound or function(v, d, lo, hi)
	v = tonumber(v)
	if not v or v ~= v then return d end
	return math.Clamp(v, lo, hi)
end

 
local function by16(v, d, lo, hi) return math.floor(Bound(v, d, lo, hi) / 16 + 0.5) * 16 end

 
 
 
 
function B.Quality(index)
	local rows = setting("qualites", nil)
	if not istable(rows) or #rows == 0 then rows = B.DEFAULT_QUALITIES end

	local r = rows[math.Clamp(math.floor(tonumber(index) or 2), 1, #rows)]

	return {
		label = r.key,
		w = by16(r.largeur, 640, 256, 1280),
		h = by16(r.hauteur, 352, 144, 720),
		fps = math.floor(Bound(r.cadence, 8, 4, 30)),
		quality = math.floor(Bound(r.qualite, 80, 30, 100)),
		bitrate = math.floor(Bound(r.debit, 2500, 500, 8000)),
	}
end
function B.ExportConcurrent() return num("export_concurrent", 2, 1, 8) end
function B.ExportCooldown()   return num("export_cooldown", 180, 0, 3600) end
function B.ExportDaily()      return num("export_daily", 10, 1, 100) end
function B.LiveEnabled()      return setting("live_enabled", true) == true end
function B.LiveMinRank()      return num("live_min_rank", 0, 0, 20) end

function B.JobCommand(ply) return IsValid(ply) and MRP.JobCommand(ply) or "" end

 
local function jobSet(raw) return MRP.JobSet(raw) end

 
 
function B.JobEquipped(ply)
	if not IsValid(ply) then return false end

	local allowed = jobSet(setting("jobs", ""))

	if next(allowed) then
		return allowed[B.JobCommand(ply)] == true
	end

	 
	if MRP_Police and MRP_Police.EstAgent then return MRP_Police.EstAgent(ply) == true end

	return ply.isCP ~= nil and ply:isCP() == true
end

 
 
 
 
function B.CanWear(ply)
	if not B.Enabled() then return false end
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if not B.JobEquipped(ply) then return false end
	if B.RequireService() and not B.OnDuty(ply) then return false end

	return true
end

 
 
 
function B.CanCommand(ply)
	if not B.LiveEnabled() or not IsValid(ply) then return false end
	if MRP.HasAccess(ply, "mrp_bodycam_live") then return true end
	if not jobSet(setting("live_jobs", "chief, commandantswat"))[B.JobCommand(ply)] then return false end

	local min = B.LiveMinRank()
	if min <= 0 or not ply.GetJobRank then return true end

	 
	 
	if MRP_JobRanks and MRP_JobRanks.Atteint then return MRP_JobRanks.Atteint(ply, min) end

	local ok, rank = pcall(ply.GetJobRank, ply)
	rank = ok and tonumber(rank) or nil

	return rank == nil or rank >= min
end


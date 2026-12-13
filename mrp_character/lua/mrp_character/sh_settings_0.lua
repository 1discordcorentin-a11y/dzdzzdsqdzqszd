-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_settings.lua











if not (MRP and MRP.Settings) then return end

MRP.Settings.Addon("mrp_character", "Personnages",
	"Création de personnages, garde-robe, boutiques de vêtements : les limites, l'argent de départ et les outils du staff.",
	"user")

local function register(def) MRP.Settings.Register("mrp_character", def) end

 
MRP.Settings.PoseButton("mrp_character",
	"Le PNJ « Changer de personnage », les vendeurs de vêtements et les boutiques au sol (cercles) se posent, se déplacent, changent de modèle ou de nom et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")
local D = MRP_Char.Config.Defaults

register({
	key = "players", type = "action",
	label = "Personnages des joueurs",
	help = "Les joueurs connectés (ou un SteamID64) : leurs personnages, leur argent, leur garde-robe "
		.. "(donner, retirer un vêtement) et le détail du modèle porté.",
	button = "Ouvrir", icon = "user", variant = "primary",
	onClick = CLIENT and function() RunConsoleCommand("mrp_char_admin") end or nil,
})

register({
	key = "textures_diag", type = "action",
	label = "Diagnostic des textures d'un joueur",
	help = "Un joueur voit les tenues grises ou des accessoires mal placés ? Choisissez-le : son jeu renvoie "
		.. "une image de son écran, une teinture recomposée chez lui et l'état des tenues qu'il voit, sans rien lui montrer. "
		.. "Enregistré aussi dans data/mrp_diag du serveur.",
	button = "Choisir le joueur", icon = "eye",
	onClick = CLIENT and function() MRP_Char.OpenTextureDiag() end or nil,
})

register({
	key = "editor", type = "action",
	label = "Catalogue des vêtements",
	help = "Nom, prix, type, mise en vente, proposé à la création, masqué : pour tout le serveur, "
		.. "sur un personnage, dans la fenêtre de la boutique.",
	button = "Ouvrir l'éditeur", icon = "edit",
	onClick = CLIENT and function() RunConsoleCommand("mrp_char_editor") end or nil,
})

register({
	key = "vendors", type = "action",
	label = "Boutiques de vêtements (vendeurs et zones)",
	help = "Chaque vendeur et chaque zone au sol, article par article : vendu ici ou non (un article "
		.. "hors vente activé ici devient une exclusivité), payé en argent ou en Gold, prix propre ; "
		.. "toute la boutique peut être réservée aux joueurs Ultra. Le vendeur choisit aussi sa tenue.",
	button = "Choisir une boutique", icon = "bag",
	onClick = CLIENT and function() RunConsoleCommand("mrp_char_vendors") end or nil,
})

register({
	key = "zone_open", type = "action",
	label = "Ouvrir la boutique ici",
	help = "Ouvre la boutique sur place, sans zone ni vendeur, pour essayer. Console : mrp_vetements ouvrir (poser et retirer y restent en secours).",
	button = "Ouvrir", icon = "bag",
	onClick = CLIENT and function() RunConsoleCommand("mrp_vetements", "ouvrir") end or nil,
})

 
 
 
register({
	key = "allow_undress", type = "bool", default = true,
	label = "Se déshabiller",
	help = "Les joueurs peuvent retirer leur haut ou leur bas : le corps en "
		.. "sous-vêtements apparaît à la place. Décoché, un emplacement retiré reprend sa pièce de base.",
})






register({
	key = "tint_pct", type = "number", default = 10, min = 0, max = 100, suffix = " %",
	label = "Prix d'une teinture : part du prix du vêtement",
	help = "Chaque changement de couleur d'un vêtement possédé (boutique et garde-robe) coûte cette part "
		.. "de son prix catalogue. Remettre la couleur d'origine est toujours gratuit.",
})

register({
	key = "tint_price", type = "number", default = 100, min = 0, max = 100000,
	label = "Prix d'une teinture : minimum",
	help = "Une teinture ne coûte jamais moins (vêtements bon marché, pièces vendues en Gold). "
		.. "0 avec une part à 0 : gratuite.",
})

 
 
 
 
function MRP_Char.TintPrice(it, ply)
	local get = MRP.Settings.Get
	local pct = math.Clamp(tonumber(get("mrp_character", "tint_pct")) or 10, 0, 100)
	local min = math.max(0, math.floor(tonumber(get("mrp_character", "tint_price")) or 0))
	local base = istable(it) and it.cur ~= "gold" and tonumber(it.price) or 0
	local price = math.max(min, math.floor(base * pct / 100 + 0.5))

	return MRP.UltraCosmeticPrice and MRP.UltraCosmeticPrice(ply, price) or price
end

register({
	key = "max_characters", type = "number", default = D.MaxCharacters, min = 1, max = 10,
	label = "Personnages par compte",
	help = "Personnages actifs par compte Steam ; les supprimés ne comptent pas. "
		.. "Le privilège mrp_character_unlimited lève la limite.",
})










register({
	key = "creation_delay_h", type = "number", default = D.CreationDelay / 3600, min = 0, max = 24 * 30,
	label = "Délai entre deux créations de personnage", suffix = " h",
	help = "Après une création, le compte attend ce temps avant d'en faire une autre. Supprimer un "
		.. "personnage ne remet pas le délai à zéro, mais un compte sans aucun personnage peut toujours en "
		.. "créer un. 0 : pas de délai. Le privilège "
		.. "mrp_character_unlimited n'a pas de délai.",
})

register({
	key = "switch_cooldown", type = "number", default = D.SwitchCooldown, min = 0, max = 3600,
	label = "Délai entre deux changements de personnage", suffix = " s",
	help = "Empêche de changer de personnage en boucle (fuir un contrôle, dédoubler une action).",
})








register({
	key = "cloison", type = "bool", default = D.Cloison,
	label = "Cloison entre personnages",
	help = "Coché : quitter un personnage (changement, suppression, déconnexion) retire du monde ce qu'il a "
		.. "posé, le changement attend 2 s après une dépense, et rien ne passe d'un personnage à l'autre du "
		.. "même compte (virements, comptes communs, organisations, liasses). Décoché : aucune de ces "
		.. "sécurités. L'inventaire, le niveau, les véhicules et la banque restent propres à chaque personnage.",
})

register({
	key = "start_money", type = "number", default = D.StartMoney, min = 0, max = 1000000,
	label = "Argent de départ", suffix = " $",
	help = "Ce que chaque nouveau personnage a en poche à sa création. Le startingmoney de "
		.. "DarkRP vaut 0 : c'est le seul argent de départ du serveur.",
})

register({
	key = "start_money_max", type = "number", default = D.StartMoneyMax, min = 1, max = 20,
	label = "Versements de départ par compte",
	help = "Au-delà, un personnage créé commence sans argent, jusqu'à ce que le plus ancien "
		.. "versement sorte de la durée ci-dessous. Empêche de supprimer et recréer en boucle.",
})

register({
	key = "start_money_days", type = "number", default = D.StartMoneyDays, min = 1, max = 365,
	label = "Sur une durée de", suffix = " j",
	help = "Fenêtre glissante des versements de départ, en jours.",
})

 
 
 






register({
	key = "creator_outfits", type = "action",
	label = "Créateur : tenues de départ",
	help = "Ouvre l'éditeur sur les vêtements proposés à la création. Cochez ou décochez « À la création » "
		.. "sur chaque vêtement ; le premier de chaque emplacement est la tenue par défaut.",
	button = "Choisir les tenues", icon = "clothes_top",
	onClick = CLIENT and function() RunConsoleCommand("mrp_char_editor", "creation") end or nil,
})

register({
	key = "creator_faces", type = "action",
	label = "Créateur : visages proposés",
	help = "Le portrait de chaque visage : cliquez pour le proposer ou le retirer de l'écran de création.",
	button = "Choisir les visages", icon = "user", variant = "primary",
	onClick = CLIENT and function() if MRP_Char.OpenFacePicker then MRP_Char.OpenFacePicker() end end or nil,
})

register({
	key = "creator_male", type = "bool", default = true,
	label = "Créateur : personnages masculins",
	help = "Les joueurs peuvent créer un homme. Un sexe sans aucun visage proposé est retiré de lui-même.",
})

register({
	key = "creator_female", type = "bool", default = true,
	label = "Créateur : personnages féminins",
})

register({
	key = "name_min", type = "number", default = D.NameMin, min = 1, max = 8,
	label = "Créateur : lettres au moins", suffix = " lettres",
	help = "Longueur minimale du prénom et du nom.",
})

register({
	key = "name_max", type = "number", default = D.NameMax, min = 4, max = 24,
	label = "Créateur : caractères au plus", suffix = " caractères",
	help = "Longueur maximale du prénom et du nom.",
})

 
 
 



















local function mots(mode, list)
	local out = {}
	for w in string.gmatch(list, "%S+") do out[#out + 1] = { key = w, mode = mode, actif = true } end
	return out
end

 
 
 
MRP_Char.NameBlacklistPreset = MRP_Char.NameBlacklistPreset or {}
do
	local P = MRP_Char.NameBlacklistPreset
	for k in pairs(P) do P[k] = nil end
	local groups = {
		 
		mots("contient", "admin administrateur moderateur moderatrice moderator owner fondateur fondatrice founder "
			.. "developpeur developer superviseur responsable helper modernly daykew"),
		mots("mot", "modo mod staff gerant operateur console serveur support"),
		 
		mots("contient", "connard connasse conasse salope salaud putain encule enculer batard enfoire abruti debile "
			.. "merde merdeux merdique couille branleur branleuse tapette tafiole tarlouze gouine trouduc sperme pouffiasse grognasse "
			.. "niquetamere ntamere fdp"),
		mots("mot", "con conne cons pute putes chier bite bites teub zizi chatte cul anus nique niquer ntm tg pd pede "
			.. "pedes bouffon mongol attarde cretin"),
		 
		mots("contient", "fuck fucker motherfucker bitch pussy whore bastard asshole wanker bullshit dumbass jackass "
			.. "dildo jizz"),
		mots("mot", "shit cunt cock slut fag twat retard ass cum tits boobs penis vagina porn porno sex sexe"),
		 
		mots("contient", "negre negresse nigger nigga bougnoule bougnoul youpin bamboula chinetoque niakoue faggot "
			.. "neonazi siegheil heilhitler whitepower daech daesh terroriste pedophile violeur"),
		mots("mot", "negro nazi nazis kkk bicot raton heil rape rapist pedo"),
		 
		mots("contient", "hitler himmler goebbels goering mengele eichmann mussolini staline stalin pinochet kadhafi "
			.. "gaddafi binladen benladen jongun zedong polpot dahmer landru fourniret dutroux breivik mesrine "
			.. "pabloescobar alcapone charlesmanson tedbundy"),
		mots("mot", "adolf"),
	}
	for _, g in ipairs(groups) do
		for _, row in ipairs(g) do P[#P + 1] = row end
	end
end

register({
	key = "nom_reserve_jours", type = "number", default = 30, min = 0, max = 365, suffix = " j",
	label = "Nom d'un personnage supprimé : réservé pendant",
	help = "Quand un personnage est supprimé, son nom reste réservé ce nombre de jours : un autre compte ne peut pas "
		.. "le prendre, le compte qui l'avait peut le reprendre tout de suite. 0 : le nom est libéré à la suppression.",
})

register({
	key = "noms_interdits", type = "rows", default = MRP_Char.NameBlacklistPreset, depart = true,
	maxrows = 512, maxkey = 32, lowerkey = true,
	label = "Noms interdits",
	help = "Un prénom ou un nom qui contient l'un de ces mots est refusé, à la création comme au renommage. "
		.. "Comparés sans accents ni majuscules, sur le prénom, le nom et les deux collés. « Mot entier » : "
		.. "seulement le mot seul (« con » refuse Con, pas Conrad). Le joueur n'apprend jamais quel mot a bloqué. "
		.. "Les personnages déjà créés qui enfreignent la liste apparaissent dans « Noms à revoir ».",
	addlabel = "Remettre un mot de la présélection…",
	allowfree = true,
	keylabel = "… ou écrire un mot à refuser, puis Entrée",
	options = CLIENT and function()
		local out = {}
		for _, r in ipairs(MRP_Char.NameBlacklistPreset or {}) do out[#out + 1] = { value = r.key, label = r.key } end
		return out
	end or nil,
	seed = function(key)
		for _, r in ipairs(MRP_Char.NameBlacklistPreset or {}) do
			if r.key == key then return { mode = r.mode, actif = true } end
		end
	end,
	columns = {
		{ key = "mode", label = "Compter", type = "choice", default = "contient",
			choices = { { value = "contient", label = "Contient le mot" }, { value = "mot", label = "Mot entier" } } },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

register({
	key = "names_review", type = "action",
	label = "Noms à revoir",
	help = "Les personnages existants dont le nom enfreint les règles d'aujourd'hui (liste noire, caractères, "
		.. "même nom qu'un autre) ; pour chacun, « Forcer un nouveau nom ». Privilège mrp_character_forcerename.",
	button = "Ouvrir la liste", icon = "warning",
	onClick = CLIENT and function() if MRP_Char.OpenNameReview then MRP_Char.OpenNameReview() end end or nil,
})

register({
	key = "force_rename_aim", type = "action",
	label = "Forcer un nouveau nom au joueur visé",
	help = "Le joueur visé (ou choisi dans la liste) doit choisir un nouveau nom avant de pouvoir rejouer : une "
		.. "fenêtre reprend l'étape du nom du créateur, avec votre motif. Marche aussi hors ligne depuis "
		.. "« Personnages des joueurs » : le nom lui sera demandé à son retour. En secours : !forcenom <joueur> [motif].",
	button = "Choisir le joueur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() if MRP_Char.ForceRenameAimed then MRP_Char.ForceRenameAimed() end end or nil,
})

for _, id in ipairs(MRP_Char.FaceOrder or {}) do
	local f = MRP_Char.Faces[id]
	register({
		key = "creator_face_" .. id, type = "bool", default = true, hidden = true,    
		label = ("Créateur : visage %s %s%s"):format(f.sex == "f" and "femme" or "homme", id:match("%d+$") or id,
			f.dark and " (peau foncée)" or ""),
		help = "Proposé à la création. Les personnages existants gardent leur visage.",
	})
end

 
function MRP_Char.FaceAllowed(face)
	local f = MRP_Char.Faces[face]
	if not f then return false end
	local get = MRP.Settings.Get
	if get("mrp_character", f.sex == "f" and "creator_female" or "creator_male") == false then return false end
	return get("mrp_character", "creator_face_" .. face) ~= false
end

 
 
 











local function jobKeepDefault(job)
	return not job.mrpUniform
end

register({
	key = "job_outfits", type = "action",
	label = "Métiers et tenues",
	help = "Métier par métier : garder la tenue du personnage, ou prendre l'uniforme du métier. "
		.. "Par défaut, tous les métiers gardent la tenue.",
	button = "Choisir", icon = "user", variant = "primary",
	onClick = CLIENT and function() if MRP_Char.OpenJobOutfits then MRP_Char.OpenJobOutfits() end end or nil,
})

function MRP_Char.RegisterJobSettings()
	if not istable(RPExtraTeams) or next(RPExtraTeams) == nil then return end
	for index, job in pairs(RPExtraTeams) do    
		if isstring(job.command) and job.command ~= "" then
			register({
				key = "job_keep_" .. job.command, type = "bool", default = jobKeepDefault(job), hidden = true,    
				label = ("Métier « %s » : garde le visage et la tenue"):format(job.name or job.command),
				help = "Coché : le joueur garde son personnage (visage, vêtements). Décoché : il prend le modèle "
					.. "du métier (jobs.lua), et sa tenue revient quand il le quitte.",
			})
			 
			 
			register({
				key = MRP_Char.JobOutfitKey and MRP_Char.JobOutfitKey(job.command) or ("job_tenue_" .. job.command),
				type = "text", default = "", maxlen = 2000, hidden = true,
				label = ("Métier « %s » : tenue imposée"):format(job.name or job.command),
				help = "Composée dans « Métiers et tenues » (Imposer ma tenue).",
			})
		end
	end
end

MRP_Char.RegisterJobSettings()
hook.Add("DarkRPFinishedLoading", "MRP_Char.JobSettings", function() MRP_Char.RegisterJobSettings() end)
hook.Add("InitPostEntity", "MRP_Char.JobSettings", function() MRP_Char.RegisterJobSettings() end)
 
for _, delay in ipairs({ 5, 30 }) do timer.Simple(delay, function() MRP_Char.RegisterJobSettings() end) end


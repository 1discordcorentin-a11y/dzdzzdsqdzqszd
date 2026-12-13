-- oink.industries
-- lua source: addons/mrp_afk/lua/mrp_afk/sh_settings.lua



















local A = MRP_AFK

A.NW = "MRP.AFKFarm"
A.ADDON = "mrp_afk"

 
function A.InFarm(ply)
	return IsValid(ply) and ply:GetNW2Bool(A.NW, false) or false
end

function A.Setting(key)
	return MRP.Settings.Get(A.ADDON, key)
end

 
 
 

A.Kinds = A.Kinds or {}

 
 
 
function A.AddKind(id, def)
	local k = A.Kinds[id] or {}

	for key, value in pairs(def) do k[key] = value end

	k.id = id
	k.order = k.order or 50
	A.Kinds[id] = k

	return k
end

local function money(n)
	if MRP.Money then return MRP.Money(n) end
	return tostring(n) .. " $"
end

A.AddKind("argent", {
	label = "Argent", icon = "money", order = 1,
	format = function(n) return money(n) end,
})

A.AddKind("xp", {
	label = "Expérience", icon = "star", order = 2,
	format = function(n) return string.Comma(n) .. " XP" end,
})

A.AddKind("passe", {
	label = "Passe de saison", icon = "sparkle", order = 3,
	format = function(n) return n .. (n > 1 and " points" or " point") end,
})

 
function A.SortedKinds()
	local out = {}

	for _, k in pairs(A.Kinds) do out[#out + 1] = k end
	table.sort(out, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.id < b.id
	end)

	return out
end

 
function A.UltraMult(ply)
	local m = math.Clamp(tonumber(A.Setting("ultra_mult")) or 1, 1, 3)
	if m <= 1 then return 1 end

	return (MRP.HasUltraAccess and MRP.HasUltraAccess(ply)) and m or 1
end

 
 
if istable(MRP_Level) and istable(MRP_Level.Sources) then
	MRP_Level.Sources.afk = MRP_Level.Sources.afk or { label = "AFK Farm", icon = "moon" }
end

 
 
 

local S = MRP.Settings

S.Addon(A.ADDON, "AFK Farm",
	"Un joueur absent, ou qui le choisit, est mis à l'écart : il ne fait plus rien, et touche un petit gain.", "moon")

local function reg(def) S.Register(A.ADDON, def) end

 
A.GainsDefaut = {
	{ key = "argent", montant = 200, toutes = 10, plafond = 0, ultra = true, actif = true },
	{ key = "xp",     montant = 50,  toutes = 10, plafond = 0, ultra = true, actif = true },
	{ key = "passe",  montant = 3,   toutes = 10, plafond = 0, ultra = true, actif = true },
}

S.Section(A.ADDON, "entree", "Entrer et sortir",
	"L'absence est détectée par Socle > Absence (délai sans geste). Le staff en poste, les joueurs recherchés, arrêtés, "
	.. "en cellule, menottés, à terre, en entretien ou dans un appartement n'y entrent jamais.")

reg({
	key = "enabled", type = "bool", default = true,
	label = "AFK Farm ouverte",
	help = "Coupée, personne n'y entre et ceux qui y sont reviennent aussitôt. Les absents suivent alors Socle > Absence.",
})

reg({
	key = "auto", type = "bool", default = true,
	label = "Y envoyer les absents",
	help = "Noté absent, le joueur y passe au lieu d'attendre la déconnexion. La première touche le fait revenir.",
})

reg({
	key = "volontaire", type = "bool", default = true,
	label = "Y entrer de soi-même",
	help = "Par le menu Échap ou /afk. Pour revenir, il faut maintenir « Reprendre ».",
})

reg({
	key = "combat_delai", type = "number", default = 120,
	min = 0, max = 900, decimals = 0, suffix = " s",
	label = "Pas d'entrée après un combat",
	help = "Qui a pris ou fait des dégâts depuis moins longtemps ne peut pas y entrer de lui-même. 0 : jamais bloqué.",
})

reg({
	key = "maintien", type = "number", default = 2,
	min = 1, max = 5, decimals = 1, suffix = " s",
	label = "Maintien de « Reprendre »",
})

reg({
	key = "retour_spawn", type = "bool", default = true,
	label = "Revenir au point d'apparition",
	help = "Éteint : le joueur revient là où il était, à une place libre.",
})

S.Section(A.ADDON, "nettoyage", "Ce qui est retiré en entrant",
	"Tout est fait à l'entrée, une fois. Les objets et les véhicules reviennent à la sortie.")

reg({
	key = "objets", type = "bool", default = true,
	label = "Mettre de côté ses objets",
	help = "Imprimantes, GrowOP, labo, caméras... mis de côté par la reprise après crash, et reposés tels quels à la sortie. "
		.. "Un objet attaqué dans les 10 dernières minutes reste en place.",
})

reg({
	key = "vehicules", type = "bool", default = true,
	label = "Rentrer ses véhicules au garage",
})

reg({
	key = "proprietes", type = "choice", default = "liberer",
	choices = {
		{ value = "liberer", label = "Libérées, remboursées au taux de sortie" },
		{ value = "garder", label = "Gardées, la taxe en pause" },
		{ value = "rien", label = "Rien ne change" },
	},
	label = "Ses propriétés",
	help = "Le taux de sortie est celui de Propriétés (comme une fin de session).",
})

reg({
	key = "props", type = "bool", default = true,
	label = "Retirer ses props",
	help = "Ils ne reviennent pas.",
})

reg({
	key = "metier", type = "bool", default = true,
	label = "Le rendre Citoyen",
	help = "Libère les places des métiers limités. À la sortie, il reprend son métier s'il reste de la place et qu'il y a droit.",
})

reg({
	key = "metiers_gardes", type = "jobs", default = "", maxlen = 600,
	label = "Métiers gardés",
	help = "Ces métiers ne sont pas retirés en entrant.",
})

S.Section(A.ADDON, "gains", "Gains",
	"Chaque ligne tombe à sa fréquence, comptée depuis l'entrée. Rien ne tombe avant le temps minimum. "
	.. "Salaire, épargne, grades, faim et temps de jeu sont en pause pendant l'AFK Farm.")

reg({
	key = "gains", type = "rows", default = A.GainsDefaut,
	maxrows = 16, maxkey = 32, lowerkey = true,
	label = "Gains de l'AFK Farm",
	help = "Plafond : le plus qu'une ligne verse en une fois dans l'AFK Farm (0 : sans plafond). "
		.. "« Bonus Ultra » applique le multiplicateur ci-dessous aux joueurs Ultra.",
	columns = {
		{ key = "montant", label = "Montant", type = "number", min = 0, max = 100000, decimals = 0, default = 0 },
		{ key = "toutes", label = "Toutes les", type = "number", min = 1, max = 120, decimals = 0, default = 10, suffix = " min" },
		{ key = "plafond", label = "Plafond", type = "number", min = 0, max = 10000000, decimals = 0, default = 0 },
		{ key = "ultra", label = "Bonus Ultra", type = "bool", default = true },
		{ key = "actif", label = "Active", type = "bool", default = true },
	},
	addlabel = "Ajouter un gain…",
	emptylabel = "Aucun gain : l'AFK Farm ne rapporte rien",
	options = CLIENT and function()
		local out = {}

		for _, k in ipairs(A.SortedKinds()) do out[#out + 1] = { value = k.id, label = k.label } end

		return out
	end or nil,
})

reg({
	key = "min_gain", type = "number", default = 5,
	min = 0, max = 60, decimals = 0, suffix = " min",
	label = "Temps minimum avant un gain",
	help = "Rien ne tombe avant. Évite les allers-retours.",
})

reg({
	key = "ultra_mult", type = "number", default = 1.5,
	min = 1, max = 3, decimals = 2, step = 0.05,
	label = "Bonus Ultra",
	help = "Multiplie les lignes « Bonus Ultra ». 1 : pas de bonus (il disparaît alors de la page Ultra).",
})

S.Section(A.ADDON, "deconnexion", "Déconnexion",
	"Dans l'AFK Farm, personne n'est déconnecté par Socle > Absence.")

reg({
	key = "kick_plein", type = "bool", default = true,
	label = "Libérer une place quand le serveur est plein",
	help = "Le plus ancien dans l'AFK Farm est déconnecté, un par minute au plus. "
		.. "Les groupes qui ont l'accès « mrp_afk_exempt » (XGUI, ModernlyRP) restent.",
})

reg({
	key = "kick_libres", type = "number", default = 2,
	min = 0, max = 16, decimals = 0, suffix = " places",
	label = "Plein à partir de",
	help = "Nombre de places libres ou moins.",
})

S.Section(A.ADDON, "ecran", "Écran",
	"Ce que voit le joueur pendant l'AFK Farm.")

reg({
	key = "jeu", type = "bool", default = true,
	label = "Petit jeu « Étincelles »",
	help = "On attrape au curseur les étincelles qui dérivent. Il ne rapporte rien ; le meilleur score reste chez le joueur.",
})

reg({
	key = "nouvelles", type = "bool", default = true,
	label = "Nouvelles du serveur",
	help = "Joueurs en ligne, heure en ville, annonce du staff (Menu Échap) et dernière nouveauté.",
})

reg({
	key = "voir", type = "action",
	label = "Voir l'écran",
	help = "Un aperçu, avec des chiffres inventés. Échap le ferme.",
	button = "Voir", icon = "eye", variant = "primary",
	onClick = CLIENT and function() if A.Preview then A.Preview() end end or nil,
})

reg({
	key = "tous_sortir", type = "action",
	label = "Faire revenir tout le monde",
	help = "Ceux qui sont dans l'AFK Farm reviennent aussitôt, avec leurs objets.",
	button = "Faire revenir", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		net.Start("mrp_afk.geste")
			net.WriteUInt(4, 3)
		net.SendToServer()
	end or nil,
})

 
 
function A.Rangements()
	local out = {}

	if A.Setting("objets") == true then out[#out + 1] = "vos objets (imprimantes, culture, caméras...), reposés au retour" end
	if A.Setting("vehicules") == true then out[#out + 1] = "vos véhicules, rentrés au garage" end

	local p = A.Setting("proprietes")
	if p == "liberer" then out[#out + 1] = "vos propriétés, libérées et remboursées au taux de sortie"
	elseif p == "garder" then out[#out + 1] = "la taxe de vos propriétés, mise en pause" end

	if A.Setting("props") == true then out[#out + 1] = "vos props, retirés pour de bon" end
	if A.Setting("metier") == true then out[#out + 1] = "votre métier, repris au retour s'il reste une place" end

	return out
end

 
 
 

function A.DeclareChatCommand()
	if not (DarkRP and DarkRP.declareChatCommand) then return end

	DarkRP.declareChatCommand({
		command = "afk",
		description = "Entrer dans l'AFK Farm, ou en revenir",
		delay = 1.5,
	})
end

hook.Add("loadCustomDarkRPItems", "mrp_afk.ChatCommand", function() A.DeclareChatCommand() end)
if DarkRP and DarkRP.declareChatCommand then A.DeclareChatCommand() end


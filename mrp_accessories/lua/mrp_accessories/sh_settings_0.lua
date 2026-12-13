-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/sh_settings.lua













local A = MRP_Accessories

A.PRIV_MANAGE = "mrp_accessories_manage"
A.PRIV_ALL = "mrp_accessories_all"

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(A.PRIV_MANAGE, "superadmin",
		"Éditer le catalogue d'accessoires, leurs placements et les profils de modèle")
	MRP.RegisterPrivilege(A.PRIV_ALL, "superadmin",
		"Porter tous les accessoires sans les acheter (si le réglage le permet)")
end

function A.Setting(key, fallback)
	if not (MRP and MRP.Settings) then return fallback end

	local v = MRP.Settings.Get("mrp_accessories", key)
	if v == nil then return fallback end

	return v
end

 
function A.AdjustLimits()
	local lim = {
		pos = math.min(A.Setting("adjust_pos", 3), A.HardMax.pos),
		ang = math.min(A.Setting("adjust_ang", 30), A.HardMax.ang),
		scaleMin = math.max(A.Setting("adjust_scale_min", 0.85), A.HardMax.scaleMin),
		scaleMax = math.min(A.Setting("adjust_scale_max", 1.2), A.HardMax.scaleMax),
	}

	if lim.scaleMin > 1 then lim.scaleMin = 1 end
	if lim.scaleMax < 1 then lim.scaleMax = 1 end

	return lim
end

 
function A.FreeAll(ply)
	if A.Setting("staff_free", false) ~= true then return false end

	return MRP.HasAccess and MRP.HasAccess(ply, A.PRIV_ALL) or false
end

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_accessories", "Accessoires",
	"Chapeaux, lunettes, masques, bijoux et sacs : la boutique, la garde-robe, et ce que ça coûte à dessiner.",
	"hat")

local function register(def) MRP.Settings.Register("mrp_accessories", def) end

register({
	key = "edit", type = "action",
	label = "Catalogue et placements",
	help = "Ouvre la boutique en mode édition : prix, noms, mise en vente, et placement de chaque "
		.. "accessoire sur un personnage, à l'œil. Le même éditeur règle les profils de modèle "
		.. "(un décalage pour tout un modèle de personnage).",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	onClick = CLIENT and function() RunConsoleCommand("mrp_accessories_edit") end or nil,
})

 
 
 
do
	local A = MRP_Accessories
	local depart = {}
	for _, id in ipairs(A.TierOrder) do depart[#depart + 1] = { key = id, prix = A.Tiers[id].money } end

	register({
		key = "paliers", type = "rows", default = depart, depart = true, maxrows = #A.TierOrder, maxkey = 16,
		label = "Prix des paliers",
		help = "Le prix en dollars d'un accessoire qui n'a pas son prix à lui dans l'éditeur. "
			.. "Le Gold se règle accessoire par accessoire, dans l'éditeur (0 : pas en Gold).",
		options = function()
			local out = {}
			for _, id in ipairs(A.TierOrder) do out[#out + 1] = { value = id, label = A.Tiers[id].name } end
			return out
		end,
		columns = {
			{ key = "prix", label = "Prix ($)", type = "number", min = 0, max = 1000000, decimals = 0, default = 5000 },
		},
	})
end

 
 
local function grantFlow(grant)
	local players = player.GetHumans()
	table.sort(players, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	if #players == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end

	local choices = {}
	for i, p in ipairs(players) do choices[i] = { label = MRP.NomStaff(p), icon = "user" } end

	MRP.Choose(grant and "Offrir à qui ?" or "Retirer à qui ?", choices, function(index)
		local target = players[index]
		if not IsValid(target) then return end

		local items = { { id = "all", name = grant and "Tous les accessoires" or "Tous ses accessoires" } }
		for _, item in ipairs(MRP_Accessories.List()) do items[#items + 1] = item end

		local labels = {}
		for i, item in ipairs(items) do labels[i] = { label = item.name or item.id, icon = "hat" } end

		MRP.Choose(grant and "Quel accessoire offrir ?" or "Quel accessoire retirer ?", labels, function(j)
			local item = items[j]
			if not item or not IsValid(target) then return end

			net.Start("mrp_accessories.AdminGrant")
				net.WriteUInt(target:UserID(), 32)
				MRP.Net.WriteString(item.id, MRP_Accessories.IdMax)
				net.WriteBool(grant)
			net.SendToServer()
		end)
	end)
end

register({
	key = "staff_grant", type = "action",
	label = "Offrir un accessoire à un joueur",
	help = "Il lui appartient à vie, comme s'il l'avait acheté (geste de mrp_accessories_grant).",
	button = "Choisir…", icon = "plus", variant = "secondary",
	onClick = CLIENT and function() grantFlow(true) end or nil,
})

register({
	key = "staff_revoke", type = "action",
	label = "Retirer un accessoire à un joueur",
	help = "Après un remboursement ou une erreur (geste de mrp_accessories_revoke).",
	button = "Choisir…", icon = "trash", variant = "danger",
	onClick = CLIENT and function() grantFlow(false) end or nil,
})

register({
	key = "enabled", type = "bool", default = true,
	label = "Afficher les accessoires",
	help = "Décoché, plus personne ne voit d'accessoire et la boutique ne vend plus. Rien n'est perdu : "
		.. "tout revient en recochant.",
})

register({
	key = "wardrobe", type = "bool", default = true,
	label = "Garde-robe partout",
	help = "La commande /accessoires ouvre la garde-robe n'importe où : on y porte, retire et ajuste "
		.. "ce qu'on possède déjà. Acheter demande toujours d'aller voir le vendeur.",
})

register({
	key = "in_clothes_shop", type = "bool", default = true,
	label = "Vendus dans les boutiques de vêtements",
	help = "Les catégories d'accessoires s'ajoutent en haut des boutiques de vêtements (vendeurs et "
		.. "zones) : on les essaie avec sa tenue et on les achète sur place. Décoché, ils ne se vendent "
		.. "plus que chez le vendeur d'accessoires.",
})

register({
	key = "draw_distance", type = "number", default = 1800, min = 300, max = 6000, decimals = 0,
	label = "Distance d'affichage",
	help = "Au-delà, un joueur n'a plus d'accessoire à l'écran des autres. C'est le premier réglage à "
		.. "baisser si le serveur est très peuplé.",
})

register({
	key = "detail_distance", type = "number", default = 650, min = 100, max = 4000, decimals = 0,
	label = "Distance des petites pièces",
	help = "Lunettes, montres, chaînes et gourmettes ne se dessinent plus au-delà : à cette distance "
		.. "elles tiennent en quelques pixels, et c'est la moitié des modèles dessinés.",
})

register({
	key = "adjust_pos", type = "number", default = 3, min = 0, max = A.HardMax.pos, decimals = 1,
	label = "Réglage fin : déplacement maximal",
	help = "En unités, dans chaque direction. Assez pour rattraper une tête un peu plus grande, pas "
		.. "assez pour porter un chapeau à côté de soi.",
})

register({
	key = "adjust_ang", type = "number", default = 30, min = 0, max = 90, decimals = 0,
	label = "Réglage fin : rotation maximale",
	help = "En degrés, sur chaque axe.",
})

register({
	key = "adjust_scale_min", type = "number", default = 0.85, min = A.HardMax.scaleMin, max = 1, decimals = 2,
	label = "Réglage fin : taille minimale",
})

register({
	key = "adjust_scale_max", type = "number", default = 1.2, min = 1, max = A.HardMax.scaleMax, decimals = 2,
	label = "Réglage fin : taille maximale",
})

register({
	key = "staff_free", type = "bool", default = false,
	label = "Le staff porte tout sans acheter",
	help = "Pour ceux qui ont le privilège mrp_accessories_all (superadmin par défaut). Décoché, le "
		.. "staff achète comme tout le monde.",
})


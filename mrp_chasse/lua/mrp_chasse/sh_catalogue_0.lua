-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_catalogue.lua




























local C = MRP_Chasse

C.Especes = C.Especes or {}
C.ParId = C.ParId or {}

 
 
 

local RARETES = {
	{ value = 1, label = "Commun" },
	{ value = 2, label = "Peu commun" },
	{ value = 3, label = "Rare" },
}

local PAS = {
	{ value = "auto", label = "Selon le gabarit" },
	{ value = "leger", label = "Pattes légères" },
	{ value = "sabots", label = "Sabots" },
	{ value = "lourd", label = "Pas lourds" },
	{ value = "aucun", label = "Aucun" },
}

C.SectionsGibier = {
	{ id = "identite", titre = "Identité", aide = "Ce que le joueur lit, et la place de la bête dans la chasse." },
	{ id = "gabarit", titre = "Gabarit", aide = "Poids et taille tirés au hasard entre les bornes : les grands sujets sont rares." },
	{ id = "modele", titre = "Modèle", aide = "Le modèle, sa taille en jeu et sa boîte de collision. « Calculer depuis le modèle » propose une boîte." },
	{ id = "animations", titre = "Animations", aide = "« Automatique » prend celle que le modèle déclare. Un modèle sans animation de marche glisse : à recompiler." },
	{ id = "milieu", titre = "Avec quelle arme", aide = "Où et quand elle vit se règle zone par zone (outil de tracé des zones) ; l'encyclopédie le reprend." },
	{ id = "comportement", titre = "Comportement", aide = "Toutes les bêtes fuient. Cocher ce qui s'y ajoute." },
	{ id = "sons", titre = "Sons", aide = "Chemins de sons séparés par des virgules, tirés au hasard. Vide : la bête se tait à ce moment-là." },
	{ id = "vente", titre = "Vente", aide = "Valeur d'une pièce = poids × prix du kilo + peau (déchirée : moins). Pelage rare : × le multiplicateur de l'onglet Chasse." },
}









C.Habitats = {
	{ id = "foret", nom = "Forêt" },
	{ id = "champ", nom = "Champs et prairies" },
	{ id = "eau", nom = "Bord de l'eau" },
	{ id = "rochers", nom = "Rochers et collines" },
}
C.HabitatParId = {}
for _, h in ipairs(C.Habitats) do C.HabitatParId[h.id] = h end

C.Moments = {
	{ id = "aube", nom = "Aube" },
	{ id = "jour", nom = "Jour" },
	{ id = "crepuscule", nom = "Crépuscule" },
	{ id = "nuit", nom = "Nuit" },
}
C.MomentParId = {}
for _, m in ipairs(C.Moments) do C.MomentParId[m.id] = m end

C.Calibres = { "Petit gibier", "Gibier moyen", "Gros gibier" }

local function F(section, def) def.section = section return def end

 
local function anim(key, label, etat)
	return F("animations", { key = key, type = "choice", default = "", label = label, sequences = true, etat = etat,
		choices = function() return C.ChoixSequences and C.ChoixSequences(etat) or { { value = "", label = "Automatique" } } end })
end

C.ChampsGibier = {
	F("identite", { key = "nom", type = "text", default = "Nouvelle bête", maxlen = 48, label = "Nom" }),
	F("identite", { key = "actif", type = "bool", default = true, label = "Chassable",
		help = "Coupé : elle n'apparaît plus, mais garde sa fiche, ses trophées et son carnet." }),
	F("identite", { key = "type", type = "choice", default = "petit", label = "Type",
		help = "Le type a servi à pré-remplir la fiche ; il range aussi la liste.",
		choices = function() local out = {} for _, t in ipairs(C.TypesGibier) do out[#out + 1] = { value = t.id, label = t.nom } end return out end }),
	F("identite", { key = "rarete", type = "choice", default = 1, label = "Rareté de référence", choices = RARETES,
		help = "Celle du carnet, des trophées et du catalogue. Dans chaque zone de chasse, la bête a la sienne (réglages de la zone)." }),
	F("identite", { key = "carnet", type = "bool", default = false, label = "Entre au carnet de chasse",
		help = "Abattue une première fois, elle s'inscrit au carnet (collection par personnage)." }),
	F("identite", { key = "trophee", type = "bool", default = false, label = "Tête en trophée",
		help = "Au couteau, un dernier coup prend la tête pour la salle des trophées. Peut naître albinos ou mélanique." }),
	F("identite", { key = "description", type = "text", default = "", maxlen = 160, label = "Description du carnet" }),

	F("gabarit", { key = "poids_min", type = "number", default = 1, min = 0.05, max = 1500, decimals = 2, label = "Poids minimal (kg)" }),
	F("gabarit", { key = "poids_max", type = "number", default = 3, min = 0.05, max = 1500, decimals = 2, label = "Poids maximal (kg)" }),
	F("gabarit", { key = "taille_min", type = "number", default = 30, min = 1, max = 500, label = "Taille minimale (cm au garrot, envergure d'un oiseau)" }),
	F("gabarit", { key = "taille_max", type = "number", default = 45, min = 1, max = 500, label = "Taille maximale (cm)" }),
	F("gabarit", { key = "cors_min", type = "number", default = 0, min = 0, max = 30, label = "Cors, au moins", help = "0 et 0 : pas de bois." }),
	F("gabarit", { key = "cors_max", type = "number", default = 0, min = 0, max = 30, label = "Cors, au plus" }),
	F("gabarit", { key = "place", type = "number", default = 1, min = 1, max = 8, label = "Places dans la gibecière" }),

	F("modele", { key = "modele", type = "text", default = "", maxlen = 160, label = "Modèle", picker = "modele",
		help = "Chemin du .mdl. « Choisir » liste les modèles d'animaux installés." }),
	F("modele", { key = "echelle", type = "number", default = 1, min = 0.05, max = 6, decimals = 2, label = "Échelle" }),
	F("modele", { key = "skin", type = "number", default = 0, min = 0, max = 31, label = "Skin" }),
	F("modele", { key = "bodygroups", type = "text", default = "", maxlen = 80, label = "Bodygroups",
		help = "Numéro=valeur, séparés par des virgules (ex. 1=2, 3=0). Vide : ceux du modèle." }),
	F("modele", { key = "hull_r", type = "number", default = 10, min = 2, max = 90, label = "Boîte : demi-largeur (unités)" }),
	F("modele", { key = "hull_h", type = "number", default = 16, min = 4, max = 160, label = "Boîte : hauteur (unités)" }),
	F("modele", { key = "cou", type = "number", default = 12, min = 0, max = 80, label = "Trophée : cou gardé derrière la tête (unités)" }),

	anim("anim_idle", "Repos", "idle"),
	anim("anim_walk", "Marche", "walk"),
	anim("anim_run", "Course", "run"),
	anim("anim_fly", "Vol", "fly"),
	anim("anim_attack", "Attaque", "attaque"),
	anim("anim_death", "Mort (sans ragdoll)", "mort"),

	F("milieu", { key = "arme", type = "choice", default = 1, label = "L'arme qui convient",
		help = "Elle n'apparaît que si un chasseur présent a acheté un fusil de cette catégorie (ou l'arbalète). Une autre catégorie, au-dessus ou au-dessous, abîme la peau (moitié de sa valeur par cran) ; l'arbalète ne l'abîme jamais.",
		choices = { { value = 1, label = "Petit gibier" }, { value = 2, label = "Gibier moyen" }, { value = 3, label = "Gros gibier" } } }),

	F("comportement", { key = "hp", type = "number", default = 30, min = 1, max = 3000, label = "Points de vie",
		help = "Le Browning nu fait 100 ; la tête compte double." }),
	F("comportement", { key = "marche", type = "number", default = 70, min = 5, max = 600, label = "Vitesse au pas (unités/s)" }),
	F("comportement", { key = "course", type = "number", default = 330, min = 10, max = 1200, label = "Vitesse de fuite (unités/s)" }),
	F("comportement", { key = "ouie", type = "number", default = 700, min = 50, max = 6000, label = "Ouïe (unités)",
		help = "Rayon d'alerte : moitié pour un chasseur accroupi, moins encore s'il ne bouge pas." }),
	F("comportement", { key = "vole", type = "bool", default = false, label = "Vole",
		help = "À l'alerte, elle s'envole (on peut la tirer en l'air) au lieu de courir." }),
	F("comportement", { key = "groupe_min", type = "number", default = 1, min = 1, max = 12, label = "En groupe : au moins" }),
	F("comportement", { key = "groupe_max", type = "number", default = 1, min = 1, max = 12, label = "En groupe : au plus",
		help = "Au-delà de 1 : elles apparaissent en harde et fuient ensemble." }),
	F("comportement", { key = "approche", type = "bool", default = false, label = "Curieuse : s'approche de la trompe",
		help = "Au lieu de seulement s'arrêter, elle fait quelques pas vers le son." }),
	F("comportement", { key = "charge", type = "bool", default = false, label = "Charge son tireur si elle est blessée" }),
	F("comportement", { key = "charge_degats", type = "number", default = 22, min = 0, max = 300, label = "Charge : dégâts d'un coup" }),
	F("comportement", { key = "charge_duree", type = "number", default = 9, min = 1, max = 60, label = "Charge : durée (s)" }),
	F("comportement", { key = "charge_portee", type = "number", default = 1800, min = 200, max = 8000, label = "Charge : lâche le tireur au-delà de (unités)" }),
	F("comportement", { key = "charge_cadence", type = "number", default = 1.6, min = 0.4, max = 10, decimals = 1, label = "Charge : entre deux coups (s)" }),

	F("sons", { key = "pas", type = "choice", default = "auto", label = "Pas", choices = PAS,
		help = "Le son suit le sol sous la bête (herbe, terre, gravier, bois, neige)." }),
	F("sons", { key = "cri_calme", type = "text", default = "", maxlen = 400, label = "Cris au calme", sound = true }),
	F("sons", { key = "cri_alerte", type = "text", default = "", maxlen = 400, label = "Cri d'alerte (elle détale)", sound = true }),
	F("sons", { key = "cri_blesse", type = "text", default = "", maxlen = 400, label = "Cri blessé", sound = true }),
	F("sons", { key = "cri_mort", type = "text", default = "", maxlen = 400, label = "Cri de mort", sound = true }),
	F("sons", { key = "cri_attaque", type = "text", default = "", maxlen = 400, label = "Cri d'attaque (charge)", sound = true }),

	F("vente", { key = "prix_kg", type = "number", default = 20, min = 0, max = 5000, decimals = 1, label = "Prix du kilo de viande ($)" }),
	F("vente", { key = "peau", type = "number", default = 50, min = 0, max = 50000, label = "Peau ou plumes ($)" }),
}

C.ChampParCle = {}
for _, f in ipairs(C.ChampsGibier) do C.ChampParCle[f.key] = f end

 
 
 

C.TypesGibier = {
	{ id = "petit", nom = "Petit gibier", valeurs = {
		rarete = 1, chance = 18, hp = 30, marche = 70, course = 330, ouie = 700, place = 1,
		poids_min = 1, poids_max = 3, taille_min = 30, taille_max = 45, hull_r = 10, hull_h = 16, cou = 8,
		prix_kg = 30, peau = 45, pas = "leger", arme = 1 } },
	{ id = "cervide", nom = "Cervidé", valeurs = {
		rarete = 2, chance = 10, hp = 90, marche = 80, course = 430, ouie = 1200, place = 2, trophee = true, carnet = true,
		poids_min = 20, poids_max = 60, taille_min = 60, taille_max = 90, hull_r = 16, hull_h = 44, cou = 16,
		groupe_min = 1, groupe_max = 3, prix_kg = 10, peau = 150, pas = "sabots", arme = 2 } },
	{ id = "predateur", nom = "Grand prédateur", valeurs = {
		rarete = 3, chance = 4, hp = 150, marche = 75, course = 420, ouie = 1300, place = 3, trophee = true, carnet = true,
		poids_min = 40, poids_max = 120, taille_min = 60, taille_max = 100, hull_r = 18, hull_h = 46, cou = 20,
		prix_kg = 6, peau = 500, pas = "lourd", arme = 3 } },
	{ id = "oiseau", nom = "Oiseau", valeurs = {
		rarete = 1, chance = 14, hp = 30, marche = 55, course = 160, ouie = 700, place = 1, vole = true,
		poids_min = 0.8, poids_max = 1.6, taille_min = 70, taille_max = 95, hull_r = 10, hull_h = 16, cou = 6,
		prix_kg = 60, peau = 40, pas = "aucun", arme = 1 } },
}

C.TypeParId = {}
for _, t in ipairs(C.TypesGibier) do C.TypeParId[t.id] = t end

 
function C.FicheNeuve(typeId, nom)
	local f = {}
	for _, ch in ipairs(C.ChampsGibier) do f[ch.key] = ch.default end
	local t = C.TypeParId[typeId] or C.TypesGibier[1]
	for k, v in pairs(t.valeurs) do f[k] = v end
	f.type = t.id
	if nom then f.nom = nom end
	return f
end

 
function C.ValeurChamp(key, v)
	local ch = C.ChampParCle[key]
	if not ch then return nil, "champ inconnu" end

	if ch.type == "bool" then
		if not isbool(v) then return nil, "oui ou non attendu" end
		return v
	elseif ch.type == "number" then
		v = tonumber(v)
		if not v or v ~= v then return nil, "nombre attendu" end
		local d = 10 ^ (ch.decimals or 0)
		return math.Clamp(math.Round(v * d) / d, ch.min, ch.max)
	elseif ch.type == "text" then
		if not isstring(v) then return nil, "texte attendu" end
		v = string.Trim(v):gsub("[%c]", "")
		return utf8.len(v) and v:sub(1, ch.maxlen or 160) or nil, "texte illisible"
	elseif ch.type == "choice" then
		if ch.sequences then
			if not isstring(v) or #v > 64 then return nil, "séquence attendue" end
			return v
		end
		local choices = isfunction(ch.choices) and ch.choices() or ch.choices
		for _, c in ipairs(choices or {}) do
			if c.value == v then return v end
		end
		return nil, "choix inconnu"
	end
	return nil, "type inconnu"
end

 
 
 

local function sons(s)
	local out = {}
	for p in string.gmatch(s or "", "[^,;]+") do
		p = string.Trim(p)
		if p ~= "" then out[#out + 1] = p end
	end
	return #out > 0 and out or nil
end

local function bodygroups(s)
	local out = {}
	for a, b in string.gmatch(s or "", "(%d+)%s*=%s*(%d+)") do out[tonumber(a)] = tonumber(b) end
	return next(out) and out or nil
end

local function ordonne(a, b) if a > b then return b, a end return a, b end

 
local function coches(f, prefixe, liste)
	local out = {}
	for _, x in ipairs(liste) do
		if f[prefixe .. x.id] == true then out[#out + 1] = x.id end
	end
	return #out > 0 and out or nil
end






function C.Plages()
	local T = MRP.Time
	if not (T and T.Bounds) then return nil end
	local lever, _, _, coucher = T.Bounds()
	return {
		aube = { (lever - 0.5) % 24, (lever + 2) % 24 },
		jour = { (lever + 2) % 24, (coucher - 2) % 24 },
		crepuscule = { (coucher - 2) % 24, (coucher + 1) % 24 },
		nuit = { (coucher + 1) % 24, (lever - 0.5) % 24 },
	}
end

local function dans(h, a, b)
	if a <= b then return h >= a and h < b end
	return h >= a or h < b
end

function C.Moment(h)
	local T = MRP.Time
	h = h or (T and T.Hours and T.Hours())
	local P = C.Plages()
	if not (h and P) then return nil end
	for _, m in ipairs(C.Moments) do
		local p = P[m.id]
		if dans(h, p[1], p[2]) then return m.id end
	end
	return "jour"
end

 
function C.MomentHeures(id)
	local P = C.Plages()
	local p = P and P[id]
	if not p then return "" end
	local function hm(x) return ("%02d:%02d"):format(math.floor(x) % 24, math.Round((x % 1) * 60) % 60) end
	return hm(p[1]) .. " - " .. hm(p[2])
end

function C.Compiler(id, f)
	local pmin, pmax = ordonne(f.poids_min or 1, f.poids_max or 1)
	local tmin, tmax = ordonne(f.taille_min or 30, f.taille_max or 30)
	local cmin, cmax = ordonne(f.cors_min or 0, f.cors_max or 0)
	local gmin, gmax = ordonne(f.groupe_min or 1, f.groupe_max or 1)

	return {
		id = id, fiche = f,
		nom = f.nom ~= "" and f.nom or id, actif = f.actif ~= false, type = f.type,
		rarete = tonumber(f.rarete) or 1, chance = f.chance or 0,
		collection = f.carnet and id or nil, trophee = f.trophee == true, description = f.description or "",
		poids = { pmin, pmax }, taille = { tmin, tmax }, cors = cmax > 0 and { cmin, cmax } or nil,
		place = math.floor(f.place or 1),
		modele = f.modele or "", echelle = f.echelle or 1, skin = math.floor(f.skin or 0), bodygroups = bodygroups(f.bodygroups),
		hull = { f.hull_r or 10, f.hull_h or 16 }, cou = f.cou or 12,
		anims = { idle = f.anim_idle, walk = f.anim_walk, run = f.anim_run, fly = f.anim_fly, attaque = f.anim_attack, mort = f.anim_death },
		hp = f.hp or 30, marche = f.marche or 70, course = f.course or 330, ouie = f.ouie or 700,
		oiseau = f.vole == true, groupe = { math.floor(gmin), math.floor(gmax) }, approche = f.approche == true,
		charge = f.charge == true and {
			degats = f.charge_degats or 22, duree = f.charge_duree or 9,
			portee = f.charge_portee or 1800, cadence = f.charge_cadence or 1.6,
		} or nil,
		pas = f.pas or "auto",
		cris = { calme = sons(f.cri_calme), alerte = sons(f.cri_alerte), blesse = sons(f.cri_blesse),
			mort = sons(f.cri_mort), attaque = sons(f.cri_attaque) },
		prix_kg = f.prix_kg or 0, peau = f.peau or 0,
		habitats = coches(f, "habitat_", C.Habitats), moments = coches(f, "moment_", C.Moments),
		arme = math.Clamp(math.floor(tonumber(f.arme) or 1), 1, 3),
	}
end







function C.AppliquerFiches(cat)
	table.Empty(C.Especes)
	table.Empty(C.ParId)
	for _, id in ipairs(cat.ordre or {}) do
		local f = cat.fiches and cat.fiches[id]
		if f then
			local e = C.Compiler(id, f)
			e.ordre = #C.Especes + 1
			C.Especes[e.ordre] = e
			C.ParId[id] = e
		end
	end
	hook.Run("MRP_Chasse.Catalogue")
end

 
 
 

local M = "models/modernlyrp/chasse/"
local S = "modernlyrp/chasse/"

local function fiche(typeId, t)
	local f = C.FicheNeuve(typeId)
	for k, v in pairs(t) do f[k] = v end
	return f
end

C.CatalogueDefaut = {
	ordre = { "lapin", "lievre", "ecureuil", "chien_prairie", "belette", "moufette", "opossum", "faisan", "canard",
		"chevreuil", "renard", "coyote", "lynx", "sanglier", "cerf", "loup", "puma", "ours", "phalanger", "couscous" },
	fiches = {
		lapin = fiche("petit", { nom = "Lapin à queue blanche", rarete = 1, chance = 22,
			description = "Le petit gibier le plus courant : il file par bonds au moindre bruit.",
			poids_min = 0.9, poids_max = 1.8, taille_min = 15, taille_max = 20, hp = 25, marche = 60, course = 380, ouie = 800,
			modele = M .. "lapin.mdl", echelle = 1, hull_r = 6, hull_h = 16, cou = 5, pas = "leger",
			cri_blesse = S .. "lapin_blesse_01.ogg", cri_mort = S .. "lapin_blesse_01.ogg",
			prix_kg = 35, peau = 40 }),
		lievre = fiche("petit", { nom = "Lièvre", rarete = 1, chance = 14,
			description = "Plus grand et plus rapide que le lapin, il compte sur ses jambes.",
			poids_min = 2.5, poids_max = 5, taille_min = 25, taille_max = 32, hp = 35, marche = 65, course = 460, ouie = 1000,
			modele = M .. "lievre.mdl", echelle = 1, hull_r = 8, hull_h = 22, cou = 6, pas = "leger",
			cri_blesse = S .. "lapin_blesse_01.ogg", cri_mort = S .. "lapin_blesse_01.ogg",
			prix_kg = 25, peau = 70 }),
		ecureuil = fiche("petit", { nom = "Écureuil gris", rarete = 1, chance = 16,
			description = "Partout dans les bois, et il le fait savoir quand on approche.",
			poids_min = 0.4, poids_max = 0.7, taille_min = 12, taille_max = 16, hp = 15, marche = 60, course = 360, ouie = 800,
			modele = M .. "ecureuil.mdl", echelle = 1, hull_r = 5, hull_h = 14, cou = 4, pas = "leger", groupe_min = 1, groupe_max = 2,
			cri_alerte = S .. "ecureuil_alerte_01.ogg", prix_kg = 0, peau = 35 }),
		chien_prairie = fiche("petit", { nom = "Chien de prairie", rarete = 1, chance = 12,
			description = "Toujours en bande : le premier qui vous voit prévient tous les autres.",
			poids_min = 0.7, poids_max = 1.4, taille_min = 10, taille_max = 14, hp = 15, marche = 50, course = 320, ouie = 900,
			modele = M .. "chien_prairie.mdl", echelle = 1, hull_r = 5, hull_h = 10, cou = 3, pas = "leger", groupe_min = 2, groupe_max = 4,
			cri_alerte = S .. "chien_prairie_alerte_01.ogg", prix_kg = 0, peau = 30 }),
		moufette = fiche("petit", { nom = "Moufette rayée", rarete = 1, chance = 8,
			description = "Lente et sûre d'elle. Ne la chassez pas pour sa viande.",
			poids_min = 2, poids_max = 4.5, taille_min = 15, taille_max = 20, hp = 30, marche = 50, course = 240, ouie = 600,
			modele = M .. "moufette.mdl", echelle = 1, hull_r = 8, hull_h = 14, cou = 6, pas = "leger",
			cri_alerte = S .. "moufette_alerte_01.ogg", prix_kg = 0, peau = 90 }),
		opossum = fiche("petit", { nom = "Opossum de Virginie", rarete = 1, chance = 10,
			description = "Nocturne et maladroit, il siffle plus qu'il ne court.",
			poids_min = 2, poids_max = 5, taille_min = 18, taille_max = 25, hp = 30, marche = 50, course = 240, ouie = 650,
			modele = M .. "opossum.mdl", echelle = 1, hull_r = 9, hull_h = 18, cou = 6, pas = "leger",
			cri_alerte = S .. "moufette_alerte_01.ogg", prix_kg = 8, peau = 45 }),
		belette = fiche("petit", { nom = "Belette à longue queue", rarete = 2, chance = 10, carnet = true,
			description = "Petite, vive et nerveuse : elle détale au moindre bruit. Sa fourrure se vend bien.",
			poids_min = 0.15, poids_max = 0.35, taille_min = 25, taille_max = 35, hp = 20, marche = 60, course = 400, ouie = 950,
			modele = "models/modernlyrp/chasse/belette.mdl", echelle = 1, hull_r = 6, hull_h = 10, cou = 4, pas = "leger",
			cri_alerte = "modernlyrp/chasse/belette_alerte_01.ogg", cri_blesse = "modernlyrp/chasse/belette_blesse_01.ogg",
			cri_mort = "modernlyrp/chasse/belette_blesse_01.ogg",
			prix_kg = 0, peau = 160 }),
		faisan = fiche("oiseau", { nom = "Faisan de Colchide", rarete = 1, chance = 18,
			poids_min = 0.9, poids_max = 1.6, taille_min = 70, taille_max = 90, hp = 30, marche = 55, course = 160, ouie = 650,
			modele = "models/crow.mdl", echelle = 1.25, hull_r = 10, hull_h = 18, prix_kg = 60, peau = 40 }),
		chevreuil = fiche("cervide", { nom = "Chevreuil", actif = false, rarete = 1, chance = 19, carnet = true, trophee = true,
			description = "Le plus courant des cervidés des bois de Rockford.",
			poids_min = 18, poids_max = 30, taille_min = 60, taille_max = 80, hp = 80, marche = 80, course = 420, ouie = 1100,
			place = 2, modele = "models/modernlyrp/chasse/chevreuil.mdl", echelle = 1, hull_r = 15, hull_h = 42, cou = 16, groupe_min = 1, groupe_max = 3,
			cri_calme = "deer/idle1.wav", cri_alerte = "modernlyrp/chasse/cervide_alerte_01.ogg",
			cri_mort = "modernlyrp/chasse/cervide_mort_01.ogg", prix_kg = 12, peau = 130 }),
		canard = fiche("oiseau", { nom = "Canard colvert", rarete = 2, chance = 9, vole = false,
			description = "Au bord de l'eau, en petit groupe. Il détale en se dandinant.",
			poids_min = 1.0, poids_max = 1.6, taille_min = 80, taille_max = 98, hp = 30, marche = 50, course = 260, ouie = 750,
			modele = M .. "canard.mdl", echelle = 1, hull_r = 8, hull_h = 18, cou = 6, pas = "leger", groupe_min = 1, groupe_max = 3,
			cri_calme = S .. "canard_calme_01.ogg", cri_alerte = S .. "canard_alerte_01.ogg",
			prix_kg = 70, peau = 65 }),
		renard = fiche("petit", { nom = "Renard roux", rarete = 2, chance = 8, carnet = true, trophee = true,
			description = "Méfiant, il entend de loin. Sa fourrure vaut cher.",
			poids_min = 5, poids_max = 8, taille_min = 35, taille_max = 45, hp = 50, marche = 75, course = 400, ouie = 1000,
			modele = M .. "renard.mdl", echelle = 1, hull_r = 11, hull_h = 22, cou = 10, pas = "leger",
			cri_alerte = S .. "renard_alerte_01.ogg", cri_mort = S .. "coyote_mort_01.ogg", prix_kg = 15, peau = 280 }),
		coyote = fiche("predateur", { nom = "Coyote", rarete = 2, chance = 7, place = 2,
			description = "Le rôdeur des champs : rusé, rapide, et jamais seul bien longtemps.",
			poids_min = 9, poids_max = 20, taille_min = 50, taille_max = 65, hp = 70, marche = 80, course = 440, ouie = 1200,
			modele = M .. "coyote.mdl", echelle = 1, hull_r = 13, hull_h = 34, cou = 12, pas = "leger", groupe_min = 1, groupe_max = 2,
			cri_alerte = S .. "coyote_alerte_01.ogg", cri_blesse = S .. "coyote_mort_01.ogg", cri_mort = S .. "coyote_mort_01.ogg",
			prix_kg = 3, peau = 260 }),
		lynx = fiche("predateur", { nom = "Lynx roux", rarete = 2, chance = 6,
			description = "Le chat des bois : discret, il s'efface au premier bruit.",
			poids_min = 7, poids_max = 14, taille_min = 45, taille_max = 60, hp = 60, marche = 70, course = 400, ouie = 1250,
			place = 1, modele = "models/modernlyrp/chasse/lynx_v2.mdl", echelle = 0.75, hull_r = 10, hull_h = 26, cou = 10, pas = "leger",
			anim_death = "die", cri_calme = S .. "lynx_calme_01.ogg", cri_alerte = S .. "lynx_alerte_01.ogg",
			cri_blesse = S .. "lynx_alerte_01.ogg",
			cri_mort = "modernlyrp/chasse/felin_mort_01.ogg",
			prix_kg = 10, peau = 380 }),
		sanglier = fiche("predateur", { nom = "Sanglier", rarete = 2, chance = 8,
			description = "Lourd et coriace : il faut souvent deux balles. Blessé, il charge.",
			poids_min = 50, poids_max = 90, taille_min = 65, taille_max = 85, hp = 140, marche = 70, course = 360, ouie = 900,
			place = 3, modele = M .. "sanglier.mdl", echelle = 1, hull_r = 16, hull_h = 40, cou = 16, groupe_min = 1, groupe_max = 3,
			charge = true, charge_degats = 18, charge_duree = 7, charge_portee = 1500, charge_cadence = 1.8,
			cri_calme = S .. "sanglier_calme_01.ogg", cri_alerte = S .. "sanglier_alerte_01.ogg",
			cri_blesse = S .. "sanglier_alerte_01.ogg", cri_attaque = S .. "sanglier_alerte_01.ogg", cri_mort = S .. "sanglier_mort_01.ogg",
			prix_kg = 6, peau = 180 }),
		cerf = fiche("cervide", { nom = "Cerf de Virginie", rarete = 3, chance = 6,
			description = "Le roi du bois et ses cors. Rare, il part au moindre bruit.",
			poids_min = 120, poids_max = 190, taille_min = 95, taille_max = 120, cors_min = 8, cors_max = 16,
			hp = 150, marche = 85, course = 450, ouie = 1400, place = 3, modele = "models/modernlyrp/chasse/cerf_v2.mdl", echelle = 1,
			hull_r = 20, hull_h = 60, cou = 18, groupe_min = 1, groupe_max = 2,
			cri_calme = "deer/idle1.wav", cri_alerte = "modernlyrp/chasse/cervide_alerte_01.ogg",
			cri_mort = "modernlyrp/chasse/cervide_mort_01.ogg", prix_kg = 5, peau = 330 }),
		loup = fiche("predateur", { nom = "Loup gris", rarete = 3, chance = 3, carnet = true, trophee = true,
			description = "Il chasse en meute. Blessé, il se retourne contre le tireur.",
			poids_min = 30, poids_max = 55, taille_min = 70, taille_max = 85, hp = 160, marche = 80, course = 450, ouie = 1400,
			place = 3, modele = M .. "loup.mdl", echelle = 1, hull_r = 20, hull_h = 54, cou = 18, pas = "leger", groupe_min = 1, groupe_max = 3,
			charge = true, charge_degats = 18, charge_duree = 8, charge_portee = 1800, charge_cadence = 1.4,
			cri_alerte = S .. "loup_alerte_01.ogg", cri_attaque = S .. "loup_alerte_01.ogg", cri_blesse = S .. "loup_mort_01.ogg",
			cri_mort = S .. "loup_mort_01.ogg", prix_kg = 3, peau = 520 }),
		puma = fiche("predateur", { nom = "Puma", rarete = 3, chance = 4,
			description = "Le grand félin des collines. Rare, et il ne se laisse pas approcher.",
			poids_min = 40, poids_max = 75, taille_min = 60, taille_max = 76, hp = 130, marche = 75, course = 460, ouie = 1350,
			place = 2, modele = "models/modernlyrp/chasse/puma_v2.mdl", echelle = 0.85, hull_r = 16, hull_h = 42, cou = 18, pas = "leger",
			anim_death = "die", cri_calme = "puma/idle1.wav", cri_alerte = "puma/attack1.wav",
			cri_mort = "modernlyrp/chasse/felin_mort_01.ogg",
			prix_kg = 6, peau = 560 }),
		ours = fiche("predateur", { nom = "Ours brun", rarete = 3, chance = 3,
			description = "Le plus grand trophée du comté. Blessé, il charge : visez juste.",
			poids_min = 140, poids_max = 300, taille_min = 90, taille_max = 115, hp = 320, marche = 65, course = 380, ouie = 1000,
			place = 4, modele = "models/modernlyrp/chasse/ours_v2.mdl", echelle = 1, hull_r = 26, hull_h = 62, cou = 24,
			charge = true, charge_degats = 22, charge_duree = 9, charge_portee = 1800, charge_cadence = 1.6,
			cri_calme = "bear/idle1.wav, bear/idle2.wav, bear/idle3.wav", cri_alerte = "bear/attack1.wav, bear/attack2.wav",
			cri_attaque = "bear/attack1.wav, bear/attack2.wav", cri_blesse = "bear/attack2.wav",
			cri_mort = "modernlyrp/chasse/ours_mort_01.ogg",
			prix_kg = 4, peau = 700 }),
		phalanger = fiche("petit", { nom = "Phalanger", actif = false, rarete = 2, chance = 6,
			description = "Un marsupial venu d'ailleurs : coupé tant que les bois de Rockford n'en ont pas.",
			poids_min = 1.5, poids_max = 3, taille_min = 12, taille_max = 16, hp = 20, marche = 55, course = 300, ouie = 700,
			modele = M .. "phalanger.mdl", echelle = 1, hull_r = 6, hull_h = 12, cou = 4, pas = "leger", prix_kg = 0, peau = 60 }),
		couscous = fiche("petit", { nom = "Couscous tacheté", actif = false, rarete = 3, chance = 3,
			description = "Un marsupial venu d'ailleurs : coupé tant que les bois de Rockford n'en ont pas.",
			poids_min = 2, poids_max = 4, taille_min = 14, taille_max = 18, hp = 20, marche = 50, course = 260, ouie = 650,
			modele = M .. "couscous.mdl", echelle = 1, hull_r = 7, hull_h = 12, cou = 4, pas = "leger", prix_kg = 0, peau = 90 }),
	},
}

 
C.CrisCalmeDefaut = {
	cerf = S .. "cerf_brame_01.ogg, deer/idle1.wav",
	loup = S .. "loup_hurlement_01.ogg",
	coyote = S .. "coyote_appel_01.ogg",
	renard = S .. "renard_appel_01.ogg",
	faisan = S .. "faisan_chant_01.ogg",
	ecureuil = S .. "ecureuil_alerte_01.ogg",
	chien_prairie = S .. "chien_prairie_alerte_01.ogg",
}
for id, c in pairs(C.CrisCalmeDefaut) do
	local f = C.CatalogueDefaut.fiches[id]
	if f then f.cri_calme = c end
end

 
C.MilieuxDefaut = {
	lapin = { h = { "champ" }, m = { "aube", "crepuscule" }, arme = 1 },
	lievre = { h = { "champ" }, m = { "aube", "crepuscule", "nuit" }, arme = 1 },
	ecureuil = { h = { "foret" }, m = { "jour" }, arme = 1 },
	chien_prairie = { h = { "champ" }, m = { "jour" }, arme = 1 },
	belette = { h = { "foret", "rochers" }, m = { "aube", "crepuscule" }, arme = 1 },
	moufette = { h = { "foret", "champ" }, m = { "crepuscule", "nuit" }, arme = 1 },
	opossum = { h = { "foret" }, m = { "nuit" }, arme = 1 },
	faisan = { h = { "champ" }, m = { "aube", "jour" }, arme = 1 },
	canard = { h = { "eau" }, m = { "aube", "jour" }, arme = 1 },
	chevreuil = { h = { "foret", "champ" }, m = { "aube", "crepuscule" }, arme = 2 },
	renard = { h = { "foret", "champ" }, m = { "crepuscule", "nuit" }, arme = 1 },
	coyote = { h = { "champ", "rochers" }, m = { "crepuscule", "nuit" }, arme = 2 },
	lynx = { h = { "foret", "rochers" }, m = { "crepuscule", "nuit" }, arme = 2 },
	sanglier = { h = { "foret" }, m = { "crepuscule", "nuit" }, arme = 2 },
	cerf = { h = { "foret" }, m = { "aube", "crepuscule" }, arme = 3 },
	loup = { h = { "foret", "rochers" }, m = { "crepuscule", "nuit" }, arme = 3 },
	puma = { h = { "rochers" }, m = { "crepuscule", "nuit" }, arme = 3 },
	ours = { h = { "foret" }, m = { "jour", "crepuscule" }, arme = 3 },
	phalanger = { h = { "foret" }, m = { "nuit" }, arme = 1 },
	couscous = { h = { "foret" }, m = { "nuit" }, arme = 1 },
}

 
function C.PoserMilieu(id, f)
	local m = C.MilieuxDefaut[id]
	if not (m and f) then return end
	for _, h in ipairs(m.h) do f["habitat_" .. h] = true end
	for _, x in ipairs(m.m) do f["moment_" .. x] = true end
	f.arme = m.arme
end
for id, f in pairs(C.CatalogueDefaut.fiches) do C.PoserMilieu(id, f) end

 
C.CarnetGold = { cerf = 0.01, puma = 0.01, ours = 0.02, albinos = 0.05, melanique = 0.05 }

 
if #C.Especes == 0 then C.AppliquerFiches(C.CatalogueDefaut) end

 
 
 

local ACTS = {
	idle = { ACT_IDLE },
	walk = { ACT_WALK },
	run = { ACT_RUN },
	fly = { ACT_FLY, ACT_GLIDE },
	attaque = { ACT_MELEE_ATTACK1, ACT_RANGE_ATTACK1 },
	mort = { ACT_DIESIMPLE, ACT_DIEFORWARD, ACT_DIEBACKWARD },
}
local NOMS = {
	idle = { "^idle", "^stand", "^graze", "^eat" },
	walk = { "^walk", "^trot" },
	run = { "^run", "^gallop", "^sprint", "^flee", "^hop" },
	fly = { "^fly", "^soar", "^glide", "^flap", "^takeoff" },
	attaque = { "^attack", "^bite", "^claw", "^swipe" },
	mort = { "^die", "^death", "^dead" },
}
C.EtatsAnimation = { "idle", "walk", "run", "fly", "attaque", "mort" }

local cache = {}

 
 
function C.Animation(ent, etat, e)
	local mdl = ent:GetModel()
	if not mdl then return nil end
	local impose = e and e.anims and e.anims[etat]
	local cle = mdl .. "|" .. etat .. "|" .. tostring(impose or "")
	local c = cache[cle]
	if c ~= nil then return c or nil end

	local found
	if impose and impose ~= "" then
		local s = ent:LookupSequence(impose)
		if s and s >= 0 then found = s end
	end
	if not found then
		for _, act in ipairs(ACTS[etat] or {}) do
			local s = ent:SelectWeightedSequence(act)
			if s and s >= 0 then found = s break end
		end
	end
	if not found then
		local list = ent:GetSequenceList() or {}
		for _, motif in ipairs(NOMS[etat] or {}) do
			for i = 0, #list do
				local n = list[i]
				if n and string.find(string.lower(n), motif) then found = i break end
			end
			if found then break end
		end
	end

	cache[cle] = found or false
	return found
end

 
function C.OublierAnimations() cache = {} end

 
function C.EspeceModel(e)
	local m = e and e.modele
	 
	 
	 
	if isstring(m) and m ~= "" and (util.IsValidModel(m) or (CLIENT and file.Exists(m, "GAME"))) then return m, true, e.echelle or 1 end
	return "models/props_junk/watermelon01.mdl", false, 1
end

 
function C.Habiller(ent, e)
	if not (IsValid(ent) and e) then return end
	if (e.skin or 0) > 0 then ent:SetSkin(e.skin) end
	for g, v in pairs(e.bodygroups or {}) do ent:SetBodygroup(g, v) end
end


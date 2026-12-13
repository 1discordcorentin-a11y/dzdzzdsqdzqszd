-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/mrp_jobs/20_services_publics.lua
























 





































































MRP     = MRP or {}
MRP.RPD = MRP.RPD or {}
MRP.EMS = MRP.EMS or {}
MRP.RFD = MRP.RFD or {}

 
local function serie(gabarit, numeros)
    local liste = {}

    for _, n in ipairs(numeros) do
        liste[#liste + 1] = string.format(gabarit, n)
    end

    return liste
end

local function fusion(...)
    local liste = {}

    for _, morceau in ipairs({ ... }) do
        for _, modele in ipairs(morceau) do liste[#liste + 1] = modele end
    end

    return liste
end

 
 
local CHICAGO = fusion(
    serie("models/player/icpd/cops/male_%02d_shortsleeved.mdl", { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }),
    serie("models/player/icpd/cops/female_%02d_shortsleeved.mdl", { 1, 2, 3, 4, 6, 7 })
)

MRP.RPD.Modeles = {
     
     
    patrouille = CHICAGO,
    chef       = CHICAGO,

     
     
     
     
     
     
    swat = {
        "models/mrp/character/uniformes/swat_homme_a_v1.mdl",
        "models/mrp/character/uniformes/swat_homme_b_v1.mdl",
        "models/mrp/character/uniformes/swat_femme_v1.mdl",
    },
}

 
 
MRP.EMS.Modeles = {
    "models/mrp/character/uniformes/ems_homme_v1.mdl",
    "models/mrp/character/uniformes/ems_femme_v1.mdl",
}

 
MRP.RFD.Modeles = fusion(
    serie("models/gta5/fire_homme_%02d.mdl", { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }),
    serie("models/gta5/fire_femme_%02d.mdl", { 1, 2, 3, 4, 5, 6 })
)





































MRP.Jobs.Declarer("TEAM_POLICE", {
    name = "Officier du R.P.D.",

    description = "Vous portez l'uniforme du Rockford Police Department. " ..
                  "Vous patrouillez, vous contrôlez, vous verbalisez et vous " ..
                  "arrêtez. Votre service se prend à l'armurerie du " ..
                  "commissariat, et vos galons se gagnent sur le terrain : " ..
                  "ce sont eux qui ouvrent le S.W.A.T. et le commandement.",

    model = MRP.RPD.Modeles.patrouille,

     
    weapons = { "dsr_taser" },

    salary     = 600,
    max        = 10,
    category   = "Forces de l'ordre",
    sortOrder  = 10,
    hasLicense = true,
    candemote  = false,

    mrp = {
        uniforme = true,
        police = true,
        palier = 2,
        note   = "600 → 750 $ avec les 10 grades de l'échelle 1 (+15/grade). " ..
                 "Équipement fourni, voir §4, l'équilibrage passe par les dépenses.",
    },
})





















MRP.Jobs.Declarer("TEAM_MOTARD", {
    name = "Motard du R.P.D.",

    description = "Vous êtes l'unité moto de la circulation du R.P.D. " ..
                  "Contrôles routiers, excès de vitesse, poursuites et " ..
                  "escortes : vous allez plus vite que tout le monde, mais " ..
                  "sans arme longue. Votre service se prend à l'armurerie.",

    model = MRP.RPD.Modeles.patrouille,

     
    weapons = { "dsr_taser" },

    salary     = 600,
    max        = 2,
    category   = "Forces de l'ordre",
    sortOrder  = 12,
    hasLicense = true,
    candemote  = false,

    mrp = {
        uniforme = true,
        police = true,
        grade  = { metier = "TEAM_POLICE", rang = 4 },
        palier = 2,
        note   = "600 $ + grades de l'échelle 1 (partagée avec le Policier) : 660 → 750 $. " ..
                 "Accès : Corporal comme Policier.",
    },
})
































MRP.Jobs.Declarer("TEAM_ACU", {
    name = "Agent de l'A.C.U.",

    description = "Vous êtes Detective à l'Anti-Crime Unit, la brigade " ..
                  "criminelle du R.P.D. Vous travaillez en civil : vous " ..
                  "enquêtez, vous filez les suspects et vous tombez sur les " ..
                  "réseaux au moment du flagrant délit. Votre service se " ..
                  "prend à l'armurerie, sans uniforme, et vos galons " ..
                  "s'appellent Detective I à III, Lieutenant, Captain.",

     
    model = MRP.Jobs.ModelesPersonnage,

     
     
    color = MRP.Jobs.CouleurCategorie("Citoyens"),

     
    weapons = { "dsr_taser" },

    salary     = 650,
    max        = 3,
    category   = "Forces de l'ordre",
    sortOrder  = 13,
    hasLicense = true,
    candemote  = false,

    mrp = {
        police = true,
        grade  = { metier = "TEAM_POLICE", rang = 4 },
        palier = 2,
        note   = "665 → 725 $ avec les 5 grades de l'échelle 23 (+15/grade). " ..
                 "En civil. Accès : Corporal comme Policier.",
    },
})




















MRP.Jobs.Declarer("TEAM_SWAT", {
    name = "Agent du S.W.A.T.",

    description = "Vous êtes l'unité d'intervention du R.P.D. " ..
                  "On ne vous appelle pas pour un contrôle routier : vous " ..
                  "entrez sur les braquages, les prises d'otage et les raids. " ..
                  "Votre protection et votre armement viennent de l'armurerie.",

    model = MRP.RPD.Modeles.swat,

     
    weapons = { "dsr_taser" },

    salary     = 700,
    max        = 4,
    category   = "Forces de l'ordre",
    sortOrder  = 14,
    hasLicense = true,
    candemote  = false,

    mrp = {
        uniforme = true,
        police = true,
        ultra  = true,
        niveau = 10,
        grade  = { metier = "TEAM_POLICE", rang = 5 },
        palier = 2,
        note   = "700 → 742 $ avec les 7 grades de l'échelle 6. Compensation " ..
                 "réelle = armure de grade + armes longues de l'armurerie, §4. Accès : Ultra, " ..
                 "niveau 10 et Sergeant I comme Policier.",
    },
})

















MRP.Jobs.Declarer("TEAM_COMMANDANT_SWAT", {
    name = "Commandant du S.W.A.T.",

    description = "Vous commandez le S.W.A.T. Vous décidez de l'entrée, " ..
                  "vous répartissez vos agents et vous les faites monter en " ..
                  "grade. Vous répondez de chaque intervention devant le " ..
                  "Chef de la police.",

    model = MRP.RPD.Modeles.swat,

     
    weapons = { "dsr_taser" },

    salary     = 850,
    max        = 1,
    category   = "Forces de l'ordre",
    sortOrder  = 16,
    hasLicense = true,
    candemote  = false,

    mrp = {
        uniforme = true,
        police = true,
        ultra  = true,
        niveau = 10,
        grade  = { metier = "TEAM_SWAT", rang = 7 },
        palier = 2,
        note   = "850 $. Accès : Ultra, niveau 10 et Team Leader comme Agent du SWAT.",
    },
})
















MRP.Jobs.Declarer("TEAM_CHIEF", {
    name = "Chef du R.P.D.",

    description = "Vous dirigez le R.P.D. Vous affectez vos officiers, vous " ..
                  "tranchez les demandes de vos agents, vous promouvez et " ..
                  "vous rétrogradez. " ..
                  "Vous êtes le seul à pouvoir engager la police sur une " ..
                  "opération, et le seul à en répondre devant le maire.",

    model = MRP.RPD.Modeles.chef,

     
    weapons = { "dsr_taser" },

    salary     = 900,
    max        = 1,
    category   = "Forces de l'ordre",
    sortOrder  = 20,
    hasLicense = true,
    candemote  = false,
    chief      = true,

    mrp = {
        uniforme = true,
        police = true,
        niveau = 15,
        grade  = { metier = "TEAM_POLICE", rang = 10 },
        palier = 2,
        note   = "18 000 $/h = 30 % d'un revenu P2, exception §5 : aucun " ..
                 "revenu annexe. Accès : niveau 15 et Commander comme Policier.",
    },
})































MRP.Jobs.Declarer("TEAM_MEDIC", {
    name = "Ambulancier des E.M.S.",

    description = "Vous êtes le service médical d'urgence de Rockford. " ..
                  "Vous relevez les blessés là où ils sont tombés, vous les " ..
                  "soignez, vous les transportez à l'hôpital et vous facturez " ..
                  "vos interventions. Vous soignez tout le monde sans " ..
                  "distinction, y compris ceux que la police recherche.",

    model = MRP.EMS.Modeles,

    weapons = { "dsr_medkit" },

    command    = "medic",
    salary     = 450,
    max        = 6,
    category   = "Secours",
    sortOrder  = 30,
    hasLicense = false,
    candemote  = false,
    medic      = true,

    mrp = {
        uniforme = true,
        palier = 2,
        note   = "465 → 525 $ avec les 5 grades de l'échelle 3 (+15/grade). " ..
                 "Revenu actif porté par mrp_medic (soins facturés).",
    },
})





















MRP.Jobs.Declarer("TEAM_CHEF_EMS", {
    name = "Chef des E.M.S.",

    description = "Vous dirigez les services médicaux d'urgence de Rockford. " ..
                  "Vous organisez la garde, vous intervenez sur les cas " ..
                  "graves et vous faites monter vos ambulanciers en grade. " ..
                  "Vous répondez du service devant le maire.",

    model = MRP.EMS.Modeles,

    weapons = { "dsr_medkit" },

    salary     = 650,
    max        = 1,
    category   = "Secours",
    sortOrder  = 32,
    hasLicense = false,
    candemote  = false,
    medic      = true,

    mrp = {
        uniforme = true,
        grade  = { metier = "TEAM_MEDIC", rang = 5 },
        palier = 2,
        note   = "650 $. Accès : Supervisor comme Ambulancier.",
    },
})


























MRP.Jobs.Declarer("TEAM_POMPIER", {
    name = "Pompier du R.F.D.",

    description = "Vous êtes pompier au Rockford Fire Department. " ..
                  "Les incendies se déclarent et se propagent dans toute la " ..
                  "ville : vous les repérez, vous sortez le camion et vous les " ..
                  "éteignez avant qu'ils ne gagnent le quartier. Chaque feu " ..
                  "éteint vous rapporte une prime.",

    model = MRP.RFD.Modeles,

    weapons = {
        "fire_extinguisher",
        "fire_axe",
        "fire_hose",
    },

    salary     = 450,
    max        = 4,
    category   = "Secours",
    sortOrder  = 40,
    hasLicense = false,
    candemote  = false,

    mrp = {
        uniforme = true,
        palier = 1,
        note   = "465 → 525 $ avec les 5 grades de l'échelle 10. Revenu actif : " ..
                 "primes d'extinction de mrp_incendie.",
    },
})


















MRP.Jobs.Declarer("TEAM_CHEF_RFD", {
    name = "Chef du R.F.D.",

    description = "Vous dirigez le Rockford Fire Department. Vous organisez " ..
                  "la garde, vous menez vos équipes sur les grands feux et " ..
                  "vous faites monter vos pompiers en grade. Vous répondez " ..
                  "du service devant le maire.",

    model = MRP.RFD.Modeles,

    weapons = {
        "fire_extinguisher",
        "fire_axe",
        "fire_hose",
    },

    salary     = 650,
    max        = 1,
    category   = "Secours",
    sortOrder  = 42,
    hasLicense = false,
    candemote  = false,

    mrp = {
        uniforme = true,
        grade  = { metier = "TEAM_POMPIER", rang = 5 },
        palier = 2,
        note   = "650 $. Accès : Captain comme Pompier.",
    },
})



















MRP.Jobs.Declarer("TEAM_MAYOR", {
    name = "Maire",

    description = "Vous dirigez la ville. Vous écrivez les lois, vous fixez " ..
                  "l'impôt, vous décrétez le couvre-feu et vous commandez la " ..
                  "police par l'intermédiaire de son chef. Vous n'avez aucun " ..
                  "autre revenu que votre traitement : le pouvoir est votre " ..
                  "seul salaire.",

     
    model = MRP.Jobs.ModelesPersonnage,

    salary     = 1200,
    max        = 1,
    category   = "Mairie",
    sortOrder  = 50,
    hasLicense = false,
    candemote  = false,
    mayor      = true,
    vote       = false,

    mrp = {
        f4raison = "Élu au guichet de la mairie",
        palier   = 3,
        note     = "24 000 $/h, salaire le plus élevé du serveur. Exception §5 " ..
                   "assumée : aucun revenu annexe. Élu par mrp_mairie, sans niveau.",
    },
})



























MRP.Jobs.Declarer("TEAM_GARDE_MAIRE", {
    name = "Garde du maire",

    description = "Vous assurez la protection rapprochée du maire. Vous " ..
                  "l'escortez, vous tenez la mairie et vous écartez ceux " ..
                  "qui s'approchent de trop près. Votre service se prend à " ..
                  "l'armurerie de la mairie, et vos galons vont de Garde " ..
                  "stagiaire à Chef de la garde.",

     
    model = MRP.Jobs.ModelesPersonnage,

     
    weapons = { "dsr_taser" },

    command    = "gardemaire",
    salary     = 550,
    max        = 3,
    category   = "Mairie",
    sortOrder  = 55,
    hasLicense = true,
    candemote  = false,

    mrp = {
        palier = 2,
        note   = "11 000 $/h, échelle 24 (5 grades). Costume imposé par " ..
                 "mrp_character, armurerie à profil « garde » (mrp_armory).",
    },
})














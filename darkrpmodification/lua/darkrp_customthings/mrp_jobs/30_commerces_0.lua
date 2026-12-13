-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/mrp_jobs/30_commerces.lua






















 



































MRP.Jobs.Declarer("TEAM_MINEUR", {
    name = "Mineur",

    description = "Vous extrayez le minerai, vous le raffinez et vous le " ..
                  "fondez en barres que vous revendez. Votre pioche progresse " ..
                  "avec vous : le bronze, l'argent puis l'or ne s'ouvrent " ..
                  "qu'aux mineurs expérimentés.",

     
    model = (function()
        local liste = {}

        for i = 1, 11 do liste[#liste + 1] = string.format("models/player/miner_homme_%02d.mdl", i) end
        for i = 1, 6 do liste[#liste + 1] = string.format("models/player/miner_femme_%02d.mdl", i) end

        return liste
    end)(),

     
     
    weapons = {},

    salary     = 200,
    max        = 4,
    category   = "Emplois",
    sortOrder  = 80,    
    hasLicense = false,

    mrp = {
        uniforme = true,
        palier = 1,
        note   = "Palier 1 à l'arrivée (7 000 $/h), palier 4 au niveau 10 (76 000 $/h). " ..
                 "Progression par le niveau de pioche, jamais par l'argent.",
    },
})



































MRP.Jobs.Declarer("TEAM_GUN", {
    name = "Armurier",

    description = "Vous êtes le seul commerce légal d'armes de la ville. " ..
                  "Vous achetez vos caisses en gros et vous les revendez à " ..
                  "l'unité, à qui vous voulez, la police comme les autres. " ..
                  "Ce que vos clients en font ne vous regarde pas.",

     
    model = MRP.Jobs.ModelesPersonnage,

    salary     = 450,
    max        = 2,
    category   = "Commerces",
    sortOrder  = 10,    
    hasLicense = true,

    mrp = {
        niveau = 5,
        palier = 2,
        note   = "Vit de sa marge, pas de sa paie. Globale TEAM_GUN imposée " ..
                 "par les shipments DarkRP et par police_armory.",
    },
})


 
 
 



























MRP.Jobs.Declarer("TEAM_MECANO", {
    name = "Mécanicien",

    description = "Vous réparez et vous personnalisez les véhicules de la ville. " ..
                  "Une carrosserie enfoncée, un moteur fatigué, une voiture à " ..
                  "préparer ou à repeindre : c'est vous qu'on vient voir, et " ..
                  "c'est vous qui fixez le prix de l'intervention.",

     
    model = MRP.Jobs.ModelesPersonnage,

    salary     = 350,
    max        = 3,
    category   = "Commerces",
    sortOrder  = 60,
    hasLicense = false,

    mrp = {
        palier = 1,
    },
})




















MRP.Jobs.Declarer("TEAM_DEPANNEUR", {
    name = "Dépanneur",
    command = "depanneur",

    description = "Vous allez chercher les véhicules en panne ou abandonnés. " ..
                  "Une panne au milieu du carrefour, une épave sur le bas-côté : " ..
                  "on vous appelle, vous sortez la dépanneuse au garage, vous " ..
                  "accrochez la voiture et vous la ramenez au mécanicien.",

     
    model = MRP.Jobs.ModelesPersonnage,

    salary     = 350,
    max        = 2,
    category   = "Commerces",
    sortOrder  = 40,
    hasLicense = false,

    mrp = {
        palier = 1,
    },
})



























MRP.Jobs.Declarer("TEAM_COOK", {
    name = "Cuisinier",

    description = "Vous nourrissez la ville. Vous montez votre cuisine, vous " ..
                  "commandez vos produits, vous découpez, vous cuisez et vous " ..
                  "dressez. Burgers, salades, pizzas : vos clients mangent ce " ..
                  "que vous servez, et tant qu'aucun cuisinier n'est en service, " ..
                  "personne n'a faim.",

     
    model = MRP.Jobs.ModelesPersonnage,

    weapons = {},

    command    = "cuisinier",
    salary     = 350,
    max        = 3,
    category   = "Commerces",
    sortOrder  = 30,
    hasLicense = false,
    cook       = true,

    mrp = {
        palier = 1,
        note   = "Ligne « junior » §5. Revenu actif : plats et primes PNJ " ..
                 "de mrp_cooking (§11.11). cook = true est lu par mrp_cooking.",
    },
})


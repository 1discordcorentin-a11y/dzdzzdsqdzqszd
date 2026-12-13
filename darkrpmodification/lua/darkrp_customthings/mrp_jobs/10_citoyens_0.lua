-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/mrp_jobs/10_citoyens.lua






















 





















MRP.Jobs.Declarer("TEAM_CITOYEN", {
    name = "Citoyen",

    description = "Vous êtes un habitant ordinaire de la ville. " ..
                  "Aucun rôle ne vous est imposé : vous êtes libre de monter " ..
                  "un commerce, de chercher un emploi ou de mal tourner.",

     
    model = MRP.Jobs.ModelesPersonnage,

     
     
    salary     = 0,
    max        = 0,
    category   = "Citoyens",
    sortOrder  = 1,
    candemote  = false,
    hasLicense = false,

    mrp = {
        defaut = true,
        palier = 0,
        note   = "Sans salaire depuis le 26/10/2026 : le Citoyen vit de son activité (ECONOMIE.md).",
    },
})

 
 


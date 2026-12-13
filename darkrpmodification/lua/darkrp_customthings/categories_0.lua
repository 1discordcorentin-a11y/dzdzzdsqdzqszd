-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/categories.lua





























 
 
 
include("darkrp_customthings/mrp_jobs/_categories.lua")

for _, categorie in ipairs(MRP.Jobs.Categories) do
    DarkRP.createCategory{
        name          = categorie.nom,
        categorises   = "jobs",
        startExpanded = categorie.ouverte and true or false,
        color         = categorie.couleur,
        sortOrder     = categorie.ordre,
        canSee        = categorie.visible,
    }
end



























local BOUTIQUE = {
     
    { nom = "Commerce",          kinds = { "entities" },                         ordre = 10, couleur = Color(77, 157, 253) },
    { nom = "Sécurité",          kinds = { "entities", "weapons", "shipments" }, ordre = 20, couleur = Color(245, 162, 125) },
    { nom = "Vidéosurveillance", kinds = { "entities" },                         ordre = 25, couleur = Color(0, 100, 253) },
    { nom = "Santé",             kinds = { "entities", "weapons" },              ordre = 30, couleur = Color(111, 190, 120) },
    { nom = "Communication",     kinds = { "weapons" },                          ordre = 35, couleur = Color(237, 107, 82) },

     
    { nom = "Bûcheron",          kinds = { "entities" },                         ordre = 42, couleur = Color(150, 110, 70) },
    { nom = "Cuisinier",         kinds = { "entities" },                         ordre = 43, couleur = Color(245, 162, 125) },

     
    { nom = "Imprimantes",       kinds = { "entities" },                         ordre = 60, couleur = Color(237, 107, 82) },
    { nom = "Cannabis",          kinds = { "entities" },                         ordre = 61, couleur = Color(111, 150, 97) },
    { nom = "Méthamphétamine",   kinds = { "entities" },                         ordre = 62, couleur = Color(0, 125, 255) },
    { nom = "Fentanyl",          kinds = { "entities" },                         ordre = 63, couleur = Color(160, 120, 200) },
    { nom = "Matériel illégal",  kinds = { "entities", "weapons", "shipments" }, ordre = 69, couleur = Color(237, 107, 82) },
}

for _, c in ipairs(BOUTIQUE) do
    for _, kind in ipairs(c.kinds) do
        DarkRP.createCategory{
            name          = c.nom,
            categorises   = kind,
            startExpanded = true,
            color         = c.couleur,
            sortOrder     = c.ordre,
            canSee        = function(ply) return true end,
        }
    end
end


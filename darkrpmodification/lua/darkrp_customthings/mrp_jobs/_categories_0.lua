-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/mrp_jobs/_categories.lua


































MRP = MRP or {}
MRP.Jobs = MRP.Jobs or {}









MRP.Jobs.Categories = {
    





















    {
        nom     = "Citoyens",
        ordre   = 10,
        couleur = Color(135, 214, 250),
        ouverte = true,
    },
    {
         
         
         
        nom     = "Forces de l'ordre",
        ordre   = 20,
        couleur = Color(0, 100, 253),
        ouverte = true,
    },
    {
         
         
        nom     = "Secours",
        ordre   = 22,
        couleur = Color(237, 107, 82),
        ouverte = true,
    },
    {
        nom     = "Mairie",
        ordre   = 24,
        couleur = Color(77, 157, 253),
        ouverte = true,
    },
    {
         
         
         
        nom     = "Emplois",
        ordre   = 30,
        couleur = Color(245, 162, 125),
        ouverte = true,
    },
    {
        nom     = "Commerces",
        ordre   = 40,
        couleur = Color(0, 168, 245),
        ouverte = true,
    },
    {
        nom     = "Organisations",
        ordre   = 50,
        couleur = Color(141, 138, 253),
        ouverte = false,
    },
    {
        nom     = "Premium",
        ordre   = 80,
        couleur = Color(141, 138, 253),
        ouverte = false,
    },
    {
         
         
        nom     = "Autres",
        ordre   = 90,
        couleur = Color(90, 100, 120),
        ouverte = false,
    },
}

 
MRP.Jobs.CategorieParNom = {}

for _, categorie in ipairs(MRP.Jobs.Categories) do
    MRP.Jobs.CategorieParNom[categorie.nom] = categorie
end








function MRP.Jobs.CouleurCategorie(nom)
    local categorie = MRP.Jobs.CategorieParNom[nom]

    if not categorie then return Color(135, 214, 250) end

    local c = categorie.couleur

    return Color(c.r, c.g, c.b, 255)
end


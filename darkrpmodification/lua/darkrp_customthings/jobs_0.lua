-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua




































local DOSSIER = "darkrp_customthings/mrp_jobs/"












local OUTILLAGE = {
    "_categories.lua",
    "_framework.lua",
    "_retraits.lua",
}

for _, fichier in ipairs(OUTILLAGE) do
    if SERVER then AddCSLuaFile(DOSSIER .. fichier) end

    include(DOSSIER .. fichier)
end










local fichiers = file.Find(DOSSIER .. "*.lua", "LUA")

table.sort(fichiers)

for _, fichier in ipairs(fichiers) do
     
    if string.StartWith(fichier, "_") then continue end

    if SERVER then AddCSLuaFile(DOSSIER .. fichier) end

    include(DOSSIER .. fichier)
end







MRP.Jobs.Finaliser()




















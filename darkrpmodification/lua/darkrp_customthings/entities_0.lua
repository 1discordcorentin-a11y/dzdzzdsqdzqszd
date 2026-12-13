-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/entities.lua




































 
 
 
 
 
 
 
local function retirerParCommande(cmd)
    if not DarkRPEntities then return false end

    for i, ent in pairs(DarkRPEntities) do
        if istable(ent) and ent.cmd == cmd then
            DarkRP.removeEntity(i)
            return true
        end
    end

    return false
end

for _, cmd in ipairs({ "buytent", "buyequipment" }) do
    retirerParCommande(cmd)
end

local function monte(classe, arme)
    return function()
        if arme then return weapons.GetStored(classe) ~= nil end
        return scripted_ents.GetStored(classe) ~= nil
    end
end

if TEAM_CITOYEN then
     
     
     
     
    DarkRP.createEntity("Tablette de culture", {
        ent         = "zgo2_multitool",
        model       = "models/zerochain/props_growop2/zgo2_tablet.mdl",
        price       = 2500,  
        max         = 1,
        cmd         = "buytablettegrowop",
        category    = "Cannabis",
        customCheck = monte("zgo2_multitool", true),
        spawn       = function(ply)
            local arme = ply:Give("zgo2_multitool")
            ply:SelectWeapon("zgo2_multitool")
            return arme
        end,
    })

     
     
     
    hook.Add("canBuyCustomEntity", "mrp_tablette_growop", function(ply, item)
        if istable(item) and item.cmd == "buytablettegrowop" and IsValid(ply) and ply:HasWeapon("zgo2_multitool") then
            return false, false, "Vous avez déjà une tablette de culture."
        end
    end)

     
     
     
    DarkRP.createEntity("Kit de tente", {
        ent         = "zmlab2_tent",
        model       = "models/zerochain/props_methlab/zmlab2_tentkit.mdl",
        price       = 2000,
        max         = 1,
        cmd         = "buytentemeth",
        allowTools  = true,
        category    = "Méthamphétamine",
        customCheck = monte("zmlab2_tent"),
    })

    DarkRP.createEntity("Caisse d'équipement", {
        ent         = "zmlab2_equipment",
        model       = "models/zerochain/props_methlab/zmlab2_chest.mdl",
        price       = 2000,
        max         = 1,
        cmd         = "buyequipementmeth",
        category    = "Méthamphétamine",
        customCheck = monte("zmlab2_equipment"),
    })

     
    DarkRP.createEntity("Palette", {
        ent         = "zmlab2_item_palette",
        model       = "models/zerochain/props_methlab/zmlab2_palette.mdl",
        price       = 10000,  
        max         = 1,
        cmd         = "buypalettemeth",
        category    = "Méthamphétamine",
        customCheck = monte("zmlab2_item_palette"),
    })

     
    DarkRP.createEntity("Brise-glace automatique", {
        ent         = "zmlab2_item_autobreaker",
        model       = "models/zerochain/props_methlab/zmlab2_autobreaker.mdl",
        price       = 60000,  
        max         = 1,
        cmd         = "buybriseglacemeth",
        category    = "Méthamphétamine",
        customCheck = monte("zmlab2_item_autobreaker"),
    })

     
     
    DarkRP.createEntity("Plaque de congélateur", {
        ent         = "zmlab2_item_frezzertray",
        model       = "models/zerochain/props_methlab/zmlab2_frezzer_tray.mdl",
        price       = 2000,  
        max         = 6,
        cmd         = "buyplaquemeth",
        category    = "Méthamphétamine",
        customCheck = monte("zmlab2_item_frezzertray"),
    })
end


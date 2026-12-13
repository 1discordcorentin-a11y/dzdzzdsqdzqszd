-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/doorgroups.lua


































local function groupe(nom, ...)
    local equipes = {}

    for _, globale in ipairs({ ... }) do
        local t = _G[globale]
        if isnumber(t) then equipes[#equipes + 1] = t end
    end

    if #equipes > 0 then AddDoorGroup(nom, unpack(equipes)) end
end

groupe("R.P.D. - Rockford Police Department",
    "TEAM_POLICE", "TEAM_MOTARD", "TEAM_ACU", "TEAM_CHIEF", "TEAM_SWAT", "TEAM_COMMANDANT_SWAT")

groupe("S.W.A.T. - Special Weapons and Tactics",
    "TEAM_SWAT", "TEAM_COMMANDANT_SWAT", "TEAM_CHIEF")

groupe("E.M.S. - Emergency Medical Services", "TEAM_MEDIC", "TEAM_CHEF_EMS")

groupe("R.F.D. - Rockford Fire Department", "TEAM_POMPIER", "TEAM_CHEF_RFD")

groupe("Mairie de Rockford", "TEAM_MAYOR", "TEAM_GARDE_MAIRE")


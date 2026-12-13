-- oink.industries
-- lua source: addons/mrp_chasse/lua/autorun/mrp_chasse.lua
AddCSLuaFile()
















MRP_Chasse = MRP_Chasse or {}

 
 
game.AddAmmoType({ name = "mrp_chasse_cartouche", dmgtype = DMG_BULLET, tracer = TRACER_NONE, maxcarry = 500 })  
if CLIENT then language.Add("mrp_chasse_cartouche_ammo", "Munitions de chasse") end

local EARLY = { "sh_config.lua", "sh_catalogue.lua", "sh_job.lua" }
local SHARED = { "sh_fusil.lua", "sh_settings.lua", "sh_metiers.lua", "sh_depecage.lua" }
local SERVER_FILES = { "sv_catalogue.lua", "sv_core.lua", "sv_zones.lua", "sv_animals.lua", "sv_hunt.lua", "sv_jumelles.lua", "sv_fusil.lua",
	"sv_depecage.lua", "sv_tableau.lua", "sv_trade.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_core.lua", "cl_zones.lua", "cl_fx.lua", "cl_hud.lua", "cl_visee.lua", "cl_etabli.lua",
	"cl_depecage.lua", "cl_trophees.lua", "cl_catalogue.lua", "cl_encyclopedie.lua", "cl_prise.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_chasse/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_chasse/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_chasse/" .. f) end

	 
	 
end

for _, f in ipairs(EARLY) do include("mrp_chasse/" .. f) end

local function boot()
	if MRP_Chasse.Booted then return end

	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_chasse] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_chasse/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_chasse/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_chasse/" .. f) end
	end

	MRP_Chasse.Booted = true
	MsgC(Color(122, 98, 64), "[mrp_chasse] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Chasse.Boot", boot)
end


-- oink.industries
-- lua source: addons/mrp_basket/lua/autorun/mrp_basket.lua


























AddCSLuaFile()

MRP_Basket = MRP_Basket or {}
MRP_Basket.Version = "1.0.0"

local SHARED = { "sh_geo.lua", "sh_config.lua", "sh_sim.lua", "sh_regles.lua", "sh_settings.lua" }
local CLIENT_FILES = { "cl_rendu.lua", "cl_jeu.lua" }
local SERVER_FILES = { "sv_paniers.lua", "sv_partie.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_basket/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_basket/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end
	if not istable(MRP) or not MRP.Settings or not MRP.Net then
		MsgC(Color(255, 179, 64), "[mrp_basket] mrp_core introuvable : basket non chargé.\n")
		return
	end
	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_basket/" .. f) end
	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_basket/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_basket/" .. f) end
	end
end

if istable(MRP) and MRP.Settings and MRP.Net then
	boot()
else
	hook.Add("Initialize", "MRP_Basket.Boot", boot)
end


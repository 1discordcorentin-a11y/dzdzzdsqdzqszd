-- oink.industries
-- lua source: addons/mrp_btp/lua/autorun/mrp_btp.lua
AddCSLuaFile()
















MRP_BTP = MRP_BTP or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua", "sh_dealer.lua", "sh_tools.lua" }
local SERVER_FILES = { "sv_util.lua", "sv_fx.lua", "sv_orders.lua", "sv_dalle.lua", "sv_engins.lua", "sv_terrasse.lua", "sv_mur.lua", "sv_ferraille.lua", "sv_tranchee.lua", "sv_prefa.lua", "sv_place.lua", "sv_tools.lua" }
local CLIENT_FILES = { "cl_plates.lua", "cl_hud.lua", "cl_dalle.lua", "cl_terrasse.lua", "cl_mur.lua", "cl_ferraille.lua", "cl_tranchee.lua", "cl_prefa.lua", "cl_tableau.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_btp/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_btp/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_btp/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_btp/" .. f) end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_btp] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_btp/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_btp/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_btp/" .. f) end
	end

	MRP_BTP.Booted = true
	MsgC(Color(245, 162, 125), "[mrp_btp] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_BTP.Boot", boot)
end


-- oink.industries
-- lua source: addons/mrp_boissons/lua/autorun/mrp_boissons.lua
AddCSLuaFile()

















MRP_Boissons = MRP_Boissons or {}

local SHARED = { "sh_config.lua", "sh_settings.lua", "sh_ivresse.lua", "sh_fluide.lua", "sh_pose.lua" }
local SERVER_FILES = { "sv_ivresse.lua", "sv_urine.lua", "sv_malaise.lua", "sv_effets.lua", "sv_genes.lua", "sv_telephone.lua", "sv_alcootest.lua" }
local CLIENT_FILES = { "cl_ivresse.lua", "cl_fluide.lua", "cl_demarche.lua", "cl_input.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_boissons/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_boissons/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		MsgC(Color(255, 179, 64), "[mrp_boissons] mrp_core introuvable : boissons non chargées.\n")
		return
	end

	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_boissons/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_boissons/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_boissons/" .. f) end
	end
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Boissons.Boot", boot)
end


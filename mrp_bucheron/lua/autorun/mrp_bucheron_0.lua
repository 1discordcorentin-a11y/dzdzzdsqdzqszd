-- oink.industries
-- lua source: addons/mrp_bucheron/lua/autorun/mrp_bucheron.lua
AddCSLuaFile()















MRP_Bucheron = MRP_Bucheron or {}

local EARLY = { "sh_config.lua", "sh_job.lua" }
local SHARED = { "sh_settings.lua", "sh_carnet.lua", "sh_actions.lua", "sh_darkrp.lua", "sh_tool.lua", "sh_bureau.lua" }
local SERVER_FILES = { "sv_tasks.lua", "sv_trees.lua", "sv_fell.lua", "sv_mill.lua", "sv_cargo.lua", "sv_buyer.lua", "sv_depot.lua", "sv_net.lua" }
local CLIENT_FILES = { "cl_core.lua", "cl_fell.lua", "cl_visuals.lua", "cl_plates.lua", "cl_fx.lua" }

if SERVER then
	for _, f in ipairs(EARLY) do AddCSLuaFile("mrp_bucheron/" .. f) end
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_bucheron/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_bucheron/" .. f) end
end

for _, f in ipairs(EARLY) do include("mrp_bucheron/" .. f) end

 
 
 
local function load(f)
	if CLIENT and not file.Exists("mrp_bucheron/" .. f, "LUA") then return end
	include("mrp_bucheron/" .. f)
end

local function boot()
	if not MRP or not MRP.Settings then
		if SERVER then MsgC(Color(255, 90, 90), "[mrp_bucheron] mrp_core introuvable : addon non chargé.\n") end
		return
	end

	for _, f in ipairs(SHARED) do load(f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_bucheron/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do load(f) end
	end

	MRP_Bucheron.Booted = true
	MsgC(Color(168, 112, 62), "[mrp_bucheron] chargé.\n")
end

if MRP and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Bucheron.Boot", boot)
end


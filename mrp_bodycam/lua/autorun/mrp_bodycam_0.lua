-- oink.industries
-- lua source: addons/mrp_bodycam/lua/autorun/mrp_bodycam.lua
AddCSLuaFile()













MRP_Bodycam = MRP_Bodycam or {}

local SHARED = {
	"sh_config.lua",     
	"sh_settings.lua",   
	"sh_service.lua",    
	"sh_reader.lua",     
}
local SERVER_FILES = {
	"sv_service.lua",    
	"sv_writer.lua",     
	"sv_recorder.lua",   
	"sv_bodycam.lua",    
	"sv_viewer.lua",     
	"sv_export.lua",     
	"sv_live.lua",       
}
local CLIENT_FILES = {
	"cl_bodycam.lua",    
	"cl_wear.lua",       
	"cl_record.lua",     
	"cl_replay.lua",     
	"cl_viewer.lua",     
	"cl_export.lua",     
	"cl_live.lua",       
}

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_bodycam/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_bodycam/" .. f) end
end







local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		ErrorNoHalt("[mrp_bodycam] mrp_core absent : addon non chargé\n")
		return
	end

	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_bodycam/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_bodycam/" .. f) end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_bodycam/" .. f) end
	end
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Bodycam.Boot", boot)
end


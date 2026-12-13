-- oink.industries
-- lua source: addons/mrp_accessories/lua/autorun/mrp_accessories.lua
AddCSLuaFile()




































MRP_Accessories = MRP_Accessories or {}
MRP_Accessories.Version = "1.2.0"

local SHARED_FILES = {
	"sh_config.lua",     
	"sh_catalog.lua",    
	"sh_settings.lua",   
	"sh_type.lua",       
}

local SERVER_FILES = {
	"sv_data.lua",       
	"sv_shop.lua",       
	"sv_admin.lua",      
}

local CLIENT_FILES = {
	"cl_render.lua",     
	"cl_state.lua",      
	"cl_preview.lua",    
	"cl_shop.lua",       
	"cl_adjust.lua",     
	"cl_quick.lua",      
}

if SERVER then
	AddCSLuaFile("mrp_accessories/sh_items.lua")
	AddCSLuaFile("mrp_accessories/sh_bases.lua")
	 
	if file.Exists("mrp_accessories/cl_fit.lua", "LUA") then AddCSLuaFile("mrp_accessories/cl_fit.lua") end

	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_accessories/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_accessories/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) then
		MsgC(Color(255, 179, 64),
			"[mrp_accessories] mrp_core introuvable : boutique d'accessoires non chargée.\n")

		return
	end

	loaded = true

	for _, f in ipairs(SHARED_FILES) do include("mrp_accessories/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_accessories/" .. f) end

		print(("[mrp_accessories] %d accessoires au catalogue (v%s)")
			:format(#MRP_Accessories.List(), MRP_Accessories.Version))

		return
	end

	for _, f in ipairs(CLIENT_FILES) do include("mrp_accessories/" .. f) end
end

if istable(MRP) then boot() end

hook.Add("Initialize", "MRP_Accessories.Boot", boot)

 
 
hook.Add("InitPostEntity", "MRP_Accessories.BootLate", boot)


-- oink.industries
-- lua source: addons/mrp_character/lua/autorun/mrp_character.lua











AddCSLuaFile()

MRP_Char = MRP_Char or {}

local SHARED = { "sh_config.lua", "sh_faces.lua", "sh_settings.lua", "sh_catalog.lua", "sh_c3_data.lua", "sh_uniformes_data.lua", "sh_c3.lua", "sh_premium_data.lua", "sh_neutral.lua", "sh_items.lua", "sh_premium.lua", "sh_apply.lua", "sh_char.lua", "sh_jobface.lua" }
local SERVER_FILES = { "sv_db.lua", "sv_characters.lua", "sv_cloison.lua", "sv_wardrobe.lua", "sv_premium.lua", "sv_tint.lua", "sv_outfits.lua", "sv_net.lua", "sv_admin.lua", "sv_source.lua" }
local CLIENT_FILES = { "cl_tint.lua", "cl_char.lua", "cl_preview.lua", "cl_screen.lua", "cl_shop.lua", "cl_admin.lua" }

 
 
 
local LATE = { ["sh_premium_data.lua"] = true, ["sh_premium.lua"] = true,
	["sh_c3_data.lua"] = true, ["sh_c3.lua"] = true,      
	["sh_uniformes_data.lua"] = true }                     

 
 
if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_character/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_character/" .. f) end
end

local function load()
	for _, f in ipairs(SHARED) do
		if SERVER or not LATE[f] or file.Exists("mrp_character/" .. f, "LUA") then include("mrp_character/" .. f) end
	end
	for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do include("mrp_character/" .. f) end
end

if MRP and MRP.DB ~= nil or (CLIENT and MRP) then
	load()
else
	hook.Add("Initialize", "MRP_Char.Load", load)
end


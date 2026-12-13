-- oink.industries
-- lua source: addons/mrp_chat/lua/autorun/mrp_chat.lua
AddCSLuaFile()

















MRP_Chat = MRP_Chat or {}
MRP_Chat.Version = "1.0.0"

local SHARED = {
	"sh_config.lua",     
}

local CLIENT_FILES = {
	"cl_prefs.lua",      
	"cl_parse.lua",      
	"cl_log.lua",        
	"cl_complete.lua",   
	"cl_entry.lua",      
	"cl_hear.lua",       
	"cl_chat.lua",       
}

local SERVER_FILES = {
	"sv_chat.lua",       
}

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_chat/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_chat/" .. f) end
end







local function boot()
	if not istable(MRP) or not MRP.Settings then
		MsgC(Color(255, 179, 64), "[mrp_chat] mrp_core introuvable : tchat non charge.\n")
		return
	end

	for _, f in ipairs(SHARED) do include("mrp_chat/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_chat/" .. f) end

		print(("[mrp_chat] tchat v%s pret (%d fichier(s) client)")
			:format(MRP_Chat.Version, #SHARED + #CLIENT_FILES))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_chat/" .. f) end
	end
end

if istable(MRP) and MRP.Settings and GAMEMODE then
	boot()
else
	hook.Add("Initialize", "MRP_Chat.Boot", boot)
end


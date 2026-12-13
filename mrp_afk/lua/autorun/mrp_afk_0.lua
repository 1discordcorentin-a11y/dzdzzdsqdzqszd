-- oink.industries
-- lua source: addons/mrp_afk/lua/autorun/mrp_afk.lua


















AddCSLuaFile()

MRP_AFK = MRP_AFK or {}
MRP_AFK.Version = "0.1.0"

local SHARED = {
	"mrp_afk/sh_settings.lua",    
}

local SERVER_FILES = {
	"mrp_afk/sv_afk.lua",         
}

local CLIENT_FILES = {
	"mrp_afk/cl_etincelles.lua",  
	"mrp_afk/cl_ecran.lua",       
	"mrp_afk/cl_pause.lua",       
}

if SERVER then
	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

local function boot()
	if MRP_AFK.Booted and not MRP_AFK.Reloading then return end

	if not istable(MRP) or not MRP.Net or not MRP.Settings then
		MsgC(Color(255, 90, 90), "[mrp_afk] mrp_core introuvable : AFK Farm non chargée.\n")
		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		 
		 
		for _, path in ipairs(CLIENT_FILES) do
			if file.Exists(path, "LUA") then include(path) end
		end
	end

	MRP_AFK.Booted = true

	MsgC(Color(237, 107, 82), ("[mrp_afk] v%s chargé.\n"):format(MRP_AFK.Version))
end

if istable(MRP) and MRP.Net and MRP.Settings then
	 
	MRP_AFK.Reloading = true
	boot()
	MRP_AFK.Reloading = nil
else
	hook.Add("Initialize", "mrp_afk.Boot", boot)
end


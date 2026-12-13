-- oink.industries
-- lua source: addons/mrp_admin/lua/autorun/mrp_admin.lua













































AddCSLuaFile()

MRP_Admin = MRP_Admin or {}
MRP_Admin.Version = "3.6.1"

 
 
 
local MOD = "mrp_admin/sh_mod.lua"
local MOD_SERVER = "mrp_admin/sv_mod.lua"

local SHARED = {
	"mrp_admin/sh_duty.lua",      
	"mrp_admin/sh_settings.lua",  
	"mrp_admin/sh_warns.lua",     
	"mrp_admin/sh_sreport.lua",   
	"mrp_admin/menu/sh_menu.lua",  
}

local SERVER_FILES = {
	"mrp_admin/sv_data.lua",      
	"mrp_admin/sv_discord.lua",   
	"mrp_admin/sv_duty.lua",      
	"mrp_admin/sv_forcelock.lua",  
	"mrp_admin/sv_portes.lua",    
	"mrp_admin/sv_immunite.lua",  
	"mrp_admin/sv_physgun.lua",   
	"mrp_admin/sv_undermap.lua",  
	"mrp_admin/sv_teleport.lua",  
	"mrp_admin/sv_net.lua",       
	"mrp_admin/sv_warns.lua",     
	"mrp_admin/sv_rembourser.lua",  
	"mrp_admin/menu/sv_menu.lua",  
	"mrp_admin/menu/sv_menu_joueurs.lua",  
	"mrp_admin/menu/sv_menu_sanctions.lua",  
	"mrp_admin/menu/sv_menu_personnages.lua",  
	"mrp_admin/menu/sv_menu_economie.lua",  
	"mrp_admin/menu/sv_menu_progression.lua",  
	"mrp_admin/menu/sv_menu_biens.lua",  
	"mrp_admin/menu/sv_integrations.lua",  
	"mrp_admin/menu/sv_menu_equipe.lua",  
	"mrp_admin/menu/sv_menu_serveur.lua",  
	"mrp_admin/menu/sv_menu_droits.lua",  
}

local CLIENT_FILES = {
	"mrp_admin/cl_state.lua",     
	"mrp_admin/cl_vision.lua",    
	"mrp_admin/cl_quick.lua",     
	"mrp_admin/cl_warns.lua",     
	"mrp_admin/cl_liens.lua",     
	"mrp_admin/cl_target.lua",    
	"mrp_admin/cl_rembourser.lua",  
	"mrp_admin/menu/cl_menu.lua",  
	"mrp_admin/menu/cl_menu_joueurs.lua",  
	"mrp_admin/menu/cl_menu_pages.lua",  
	"mrp_admin/menu/cl_menu_sanctions.lua",  
	"mrp_admin/menu/cl_menu_equipe.lua",  
	"mrp_admin/menu/cl_menu_droits.lua",  
	"mrp_admin/cl_context.lua",   
	"mrp_admin/cl_compat.lua",    
}

if SERVER then
	AddCSLuaFile("mrp_admin/sh_job.lua")
	AddCSLuaFile(MOD)

	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

include("mrp_admin/sh_job.lua")

local function boot()
	if MRP_Admin.Booted and not MRP_Admin.Reloading then return end

	if not istable(MRP) or not MRP.Net then
		MsgC(Color(255, 90, 90), "[mrp_admin] mrp_core introuvable : prise de poste non chargée.\n")
		return
	end

	include(MOD)

	if not MRP_Admin.Mod.Ready() then
		MsgC(Color(255, 90, 90), ("[mrp_admin] mod admin (%s) introuvable : mrp_admin s'appuie dessus, rien n'est chargé.\n")
			:format(MRP_Admin.Mod.Name))
		return
	end

	if SERVER then include(MOD_SERVER) end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		 
		 
		for _, path in ipairs(CLIENT_FILES) do
			if file.Exists(path, "LUA") then include(path) end
		end
	end

	MRP_Admin.Booted = true

	 
	 
	 
	if MRP_Admin.Menu then hook.Run("MRP_Admin.MenuReady", MRP_Admin.Menu) end

	MsgC(Color(237, 107, 82), ("[mrp_admin] v%s chargé (mod admin : %s).\n"):format(MRP_Admin.Version, MRP_Admin.Mod.Name))
end

if istable(MRP) and MRP.Net then
	 
	MRP_Admin.Reloading = true
	boot()
	MRP_Admin.Reloading = nil
else
	hook.Add("Initialize", "mrp_admin.Boot", boot)
end


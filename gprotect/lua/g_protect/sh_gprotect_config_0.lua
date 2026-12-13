-- oink.industries
-- lua source: addons/gprotect/lua/g_protect/sh_gprotect_config.lua
gProtect = gProtect or {}
gProtect.config = gProtect.config or {}

gProtect.config.Prefix = ""  

gProtect.config.FrameSize = {x = 720, y = 530}

gProtect.config.SelectedLanguage = "fr"  

gProtect.config.StorageType = "sql_local"  

gProtect.config.EnableOwnershipHUD = true

gProtect.config.IgnoreEntitiesHUD = {  
	["mg_viewmodel"] = true,
    ["viewmodel"] = true
}

gProtect.config.DisableOwnershipRayDetection = false  

gProtect.config.DisableBuddySystem = false

gProtect.config.HideToolsInSpawnMenu = true  

gProtect.config.Permissions = {
	["gProtect_Settings"] = {  
		["owner"] = true,
		["superadmin"] = true
	},
	["gProtect_StaffNotifications"] = {  
		["owner"] = true,
		["superadmin"] = true
	},
	["gProtect_DashboardAccess"] = {  
		["owner"] = true,
		["superadmin"] = true
	}
}

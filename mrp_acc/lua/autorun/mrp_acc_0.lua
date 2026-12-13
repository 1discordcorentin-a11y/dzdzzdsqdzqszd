-- oink.industries
-- lua source: addons/mrp_acc/lua/autorun/mrp_acc.lua



















AddCSLuaFile()

MRP_ACC = MRP_ACC or {}

if SERVER then
	 
	 
	 
	if ACC2 then
		AddCSLuaFile("mrp_acc/sh_config.lua")
		AddCSLuaFile("mrp_acc/sh_facemap.lua")
		AddCSLuaFile("mrp_acc/sh_visage.lua")
		AddCSLuaFile("mrp_acc/cl_catalogue.lua")
		AddCSLuaFile("mrp_acc/vgui/cl_preview.lua")
		AddCSLuaFile("mrp_acc/vgui/cl_action.lua")
		AddCSLuaFile("mrp_acc/vgui/cl_tile.lua")
		AddCSLuaFile("mrp_acc/vgui/cl_figure.lua")
		AddCSLuaFile("mrp_acc/vgui/cl_config_controls.lua")
		AddCSLuaFile("mrp_acc/cl_config.lua")
		AddCSLuaFile("mrp_acc/cl_shell.lua")
		AddCSLuaFile("mrp_acc/cl_select.lua")
		AddCSLuaFile("mrp_acc/cl_create.lua")
		AddCSLuaFile("mrp_acc/cl_skin.lua")
		AddCSLuaFile("mrp_acc/cl_apercu.lua")
		AddCSLuaFile("mrp_acc/cl_welcome.lua")
	end

	include("mrp_acc/sh_config.lua")
	include("mrp_acc/sh_facemap.lua")
	include("mrp_acc/sh_visage.lua")
	include("mrp_acc/sv_fix.lua")
	include("mrp_acc/sv_visage.lua")
	return
end

 
 
 
if not ACC2 then return end

include("mrp_acc/sh_config.lua")
include("mrp_acc/sh_facemap.lua")
include("mrp_acc/sh_visage.lua")

include("mrp_acc/cl_catalogue.lua")
include("mrp_acc/vgui/cl_preview.lua")
include("mrp_acc/vgui/cl_action.lua")
include("mrp_acc/vgui/cl_tile.lua")
include("mrp_acc/vgui/cl_figure.lua")
include("mrp_acc/cl_shell.lua")
include("mrp_acc/cl_select.lua")
include("mrp_acc/cl_create.lua")
include("mrp_acc/cl_apercu.lua")
include("mrp_acc/cl_skin.lua")
include("mrp_acc/vgui/cl_config_controls.lua")
include("mrp_acc/cl_config.lua")
include("mrp_acc/cl_welcome.lua")


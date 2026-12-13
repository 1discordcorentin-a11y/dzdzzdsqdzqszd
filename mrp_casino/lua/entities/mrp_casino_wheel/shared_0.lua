-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_wheel/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Roue de la fortune"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

 
 
ENT.Model = "models/modernlyrp/casino/royalace_wheel_stand.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "SpinStart")     
	self:NetworkVar("Float", 1, "FromAngle")
	self:NetworkVar("Float", 2, "ToAngle")       
	self:NetworkVar("Int", 0, "Segment")
	self:NetworkVar("Int", 1, "Prize")           
	self:NetworkVar("Entity", 0, "Spinner")
	self:NetworkVar("String", 0, "LastName")
end


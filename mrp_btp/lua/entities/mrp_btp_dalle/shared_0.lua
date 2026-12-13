-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_dalle/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Dalle de chantier"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.MRPBTPKind = "dalle"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "Tiles")       
	self:NetworkVar("Int", 3, "Lit")         
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Float", 1, "Progress")  
	self:NetworkVar("Float", 2, "PouredAt")  
	self:NetworkVar("String", 0, "Letter")
end


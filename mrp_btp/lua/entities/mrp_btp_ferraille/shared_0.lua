-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_ferraille/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fers en attente"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.MRPBTPKind = "ferraille"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "Cut")         
	self:NetworkVar("Int", 3, "Lit")         
	self:NetworkVar("Int", 4, "Seed")        
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Float", 1, "Progress")
	self:NetworkVar("String", 0, "Letter")
end


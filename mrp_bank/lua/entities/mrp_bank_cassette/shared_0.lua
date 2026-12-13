-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_cassette/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cassette de billets"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
 
 
 
ENT.MRPWorldNoOcclude = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Entity", 0, "Banker")
	self:NetworkVar("Float", 0, "Expires")
	self:NetworkVar("Float", 1, "CrackEnds")
	self:NetworkVar("Float", 2, "CrackStart")
end


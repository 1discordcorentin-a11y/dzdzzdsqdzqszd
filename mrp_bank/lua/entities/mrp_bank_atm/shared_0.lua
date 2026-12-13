-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_atm/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Distributeur"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "User")           
	self:NetworkVar("Int", 0, "Status")            
	self:NetworkVar("Float", 0, "StatusUntil")     
	self:NetworkVar("Float", 1, "StatusSince")
end


-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_counter/shared.lua















ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Guichet de la banque"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

 
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "BankerHere")
end


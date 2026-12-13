-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_slot/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Machine à sous"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

 
 
ENT.Model = "models/modernlyrp/casino/royalace_slot.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Gambler")
end


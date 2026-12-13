-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_heistpoint/shared.lua










ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Casino : point du braquage"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("Float", 0, "Progress")
	self:NetworkVar("Bool", 0, "Open")
	self:NetworkVar("Int", 0, "Stock")
end


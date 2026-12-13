-- oink.industries
-- lua source: addons/mrp_chasse/lua/entities/mrp_chasse_animal/shared.lua
ENT.Type = "nextbot"
ENT.Base = "base_nextbot"
ENT.PrintName = "Gibier"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Espece")
	self:NetworkVar("String", 1, "Pelage")
	self:NetworkVar("Float", 0, "Poids")
	self:NetworkVar("Bool", 0, "Blesse")
end


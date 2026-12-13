-- oink.industries
-- lua source: addons/mrp_chasse/lua/entities/mrp_chasse_carcasse/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gibier abattu"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Espece")
	self:NetworkVar("String", 1, "Pelage")
	self:NetworkVar("Float", 0, "Poids")
	self:NetworkVar("Float", 1, "Libre")       
	self:NetworkVar("Float", 2, "Qualite")     
	self:NetworkVar("Int", 0, "Taille")
	self:NetworkVar("Int", 1, "Cors")
	self:NetworkVar("Int", 2, "Etape")        
	self:NetworkVar("Int", 3, "Coups")        
	self:NetworkVar("Int", 4, "CoupsMax")
	self:NetworkVar("Entity", 0, "Tireur")
	self:NetworkVar("Entity", 1, "Preleveur")  
end


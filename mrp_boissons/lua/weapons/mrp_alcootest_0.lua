-- oink.industries
-- lua source: addons/mrp_boissons/lua/weapons/mrp_alcootest.lua
AddCSLuaFile()










SWEP.Base = "mrp_boisson_base"
SWEP.PrintName = "Alcootest"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.WorldModel = "models/modernlyrp/boissons/alcootest.mdl"

 
local LOOK = { model = "models/modernlyrp/boissons/alcootest.mdl", scale = 0.75, gripAt = 2.6 }   

function SWEP:DrinkDef() return LOOK end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	self:SetCheersAt(CurTime())
	if SERVER and MRP_Boissons and MRP_Boissons.StartBreath then
		MRP_Boissons.StartBreath(self:GetOwner(), self)
	end
end

function SWEP:SecondaryAttack() end

if SERVER then
	function SWEP:OnDrop() self:Remove() end
	return
end

function SWEP:DrawHUD()
	if not MRP or not MRP.Draw or not MRP_Boissons then return end
	local x, y = ScrW() / 2, ScrH() - MRP.SH(111)
	local done = LocalPlayer():GetNW2Float(MRP_Boissons.NW_BREATH, 0)
	local text, hint
	if done > CurTime() then
		local left = math.max(0, done - CurTime())
		text = ("Souffle en cours... %d s"):format(math.ceil(left))
		hint = "Restez près de la personne, alcootest en main"
	else
		text = "Alcootest"
		hint = "Clic gauche sur une personne, de près"
	end
	MRP.Draw.TextShadow(text, MRP.Font.HudTitle, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	MRP.Draw.TextShadow(hint, MRP.Font.HudText, x, y + MRP.LineHeight("HudTitle"), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
end


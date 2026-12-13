-- oink.industries
-- lua source: addons/mrp_accessories/lua/weapons/mrp_masque_gaz/shared.lua















SWEP.PrintName = "Masque à gaz"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : mettre ou retirer le masque."

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 8

SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/gasmask/gasmask.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

 
SWEP.MaskId = "gasmask"

 
SWEP.GestureTime = 1.1
SWEP.ON_AT = 0.6

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "GestureAt")
	self:NetworkVar("Bool", 0, "GestureOn")  
end

function SWEP:IsWorn()
	local owner = self:GetOwner()
	return IsValid(owner) and owner:GetNW2String("MRPAccLent", "") == self.MaskId
end

 
function SWEP:GestureProgress()
	local p = (CurTime() - self:GetGestureAt()) / self.GestureTime
	if p >= 0 and p <= 1 then return p end
end

function SWEP:Initialize()
	self:SetHoldType("slam")
	self:SetGestureAt(-10)
end

function SWEP:Deploy()
	self:SetHoldType(self:IsWorn() and "normal" or "slam")
	return true
end

function SWEP:PrimaryAttack()
	if self:GestureProgress() then return end

	local on = not self:IsWorn()

	self:SetNextPrimaryFire(CurTime() + self.GestureTime + 0.2)
	self:SetGestureOn(on)
	self:SetGestureAt(CurTime())

	if SERVER then self:StartGesture(on) end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end


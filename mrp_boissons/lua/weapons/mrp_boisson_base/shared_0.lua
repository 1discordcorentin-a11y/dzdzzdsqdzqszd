-- oink.industries
-- lua source: addons/mrp_boissons/lua/weapons/mrp_boisson_base/shared.lua


















SWEP.PrintName = "Boisson"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
 
 
SWEP.WorldModel = "models/modernlyrp/boissons/soda.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "slam"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function B() return MRP_Boissons end

function SWEP:SipTime() return B() and B().SipTime or 1.4 end
function SWEP:CheersTime() return B() and B().CheersTime or 1.1 end

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Sips")
	self:NetworkVar("Float", 0, "SipAt")
	self:NetworkVar("Float", 1, "CheersAt")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER and B() and B().Sips then
		self.MRP_SipsTotal = B().Sips()
		self:SetSips(self.MRP_SipsTotal)
	end
end

function SWEP:DrinkDef()
	return B() and B().ByClass and B().ByClass[self:GetClass()]
end

function SWEP:PrimaryAttack()
	if self:GetSips() <= 0 then return end
	local t = self:SipTime()
	self:SetNextPrimaryFire(CurTime() + t + 0.2)
	self:SetNextSecondaryFire(CurTime() + t + 0.2)
	self:SetSipAt(CurTime())
	if SERVER and B() and B().Sip then B().Sip(self:GetOwner(), self) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 2.5)
	self:SetNextPrimaryFire(CurTime() + self:CheersTime())
	self:SetCheersAt(CurTime())
	if SERVER and B() and B().Cheers then B().Cheers(self:GetOwner(), self) end
end

function SWEP:Reload() end
function SWEP:ShouldDropOnDie() return false end


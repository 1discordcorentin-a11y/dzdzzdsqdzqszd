-- oink.industries
-- lua source: addons/mrp_bes/lua/autorun/mrp_bes.lua




























AddCSLuaFile()

MRP_BES = MRP_BES or {}
MRP_BES.Version = "0.6.0"

if SERVER then
	AddCSLuaFile("mrp_bes/sh_textes.lua")
	AddCSLuaFile("mrp_bes/sh_reglages.lua")
	AddCSLuaFile("mrp_bes/cl_hud.lua")
	AddCSLuaFile("mrp_bes/cl_menus.lua")

	resource.AddFile("materials/mrp_bes/cle_logo.png")
end

 
 
 
if BES and BES.CONFIG and BES.CONFIG.Keys then
	BES.CONFIG.Keys.ServerLogo = false
end

include("mrp_bes/sh_textes.lua")

 
function MRP_BES.AuDemarrage(id, fn)
	local function run() if BES and weapons.GetStored("dsr_handcuffs") then fn() end end

	hook.Add("Initialize", "MRP_BES." .. id, function() run() end)
	hook.Add("InitPostEntity", "MRP_BES." .. id, function() run() end)

	run()
end











local TROUSSE = "dsr_medkit"
local avertis = {}

local function aTerre(ply)
	return IsValid(ply) and ply:IsPlayer() and MRP_Medic and MRP_Medic.IsDown and MRP_Medic.IsDown(ply) or false
end

local function refuser(wep)
	local cible, owner = wep:GetTarget(), wep:GetOwner()
	wep:ResetHealing()

	if SERVER and IsValid(owner) and MRP and MRP.NotifyPlayer and (avertis[owner] or 0) < CurTime() then
		avertis[owner] = CurTime() + 2
		MRP.NotifyPlayer(owner, "Il est à terre : la trousse ne suffit pas, il faut le relever.", "info", 3)
	end

	return cible
end

function MRP_BES.PoserTrousse()
	local swep = weapons.GetStored(TROUSSE)
	if not swep or swep.mrpTrousse then return end
	swep.mrpTrousse = true

	local primaire, fin = swep.PrimaryAttack, swep.FinishHealing

	swep.PrimaryAttack = function(self, ...)
		primaire(self, ...)

		local cible = self:GetTarget()
		if IsValid(cible) and cible ~= self:GetOwner() and aTerre(cible) then refuser(self) end
	end

	swep.FinishHealing = function(self, ...)
		if aTerre(self:GetTarget()) then refuser(self) return end

		return fin(self, ...)
	end
end

if SERVER then
	hook.Add("PlayerDisconnected", "MRP_BES.Trousse", function(ply) avertis[ply] = nil end)
end









local TASER = "dsr_taser"

function MRP_BES.PoserTaser()
	local swep = weapons.GetStored(TASER)
	if not swep or swep.mrpTaser then return end
	swep.mrpTaser = true

	swep.PrimaryAttack = function(self)
		if self:Clip1() <= 0 then return end

		local owner = self:GetOwner()
		if not IsValid(owner) then return end

		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_1)
		self:TakePrimaryAmmo(1)

		owner:LagCompensation(true)
		local tr = util.TraceLine(util.GetPlayerTrace(owner))
		owner:LagCompensation(false)

		local effectdata = EffectData()
		effectdata:SetOrigin(tr.HitPos)
		effectdata:SetStart(owner:GetShootPos())
		effectdata:SetAttachment(1)
		effectdata:SetEntity(self)
		util.Effect("ToolTracer", effectdata)

		self:EmitSound("npc/turret_floor/shoot1.wav", 100, 100)

		local cible = tr.Entity
		if not (IsValid(cible) and cible:IsPlayer() and not cible:GetNWBool("BES_TASERED", false)) then return end

		local portee = MRP_BES.TaserPortee and MRP_BES.TaserPortee() or 245
		if cible:GetPos():DistToSqr(self:GetPos()) >= portee * portee then return end

		local job = RPExtraTeams[cible:Team() or 1] or {}
		local exempts = BES and BES.CONFIG and BES.CONFIG.Taser and BES.CONFIG.Taser.JobBlacklist or {}
		if table.HasValue(exempts, job.command or "ERROR") then return end

		local uid = cible:UserID()

		timer.Create("BES_TIMER_TASER_" .. uid, 1, 0, function()
			if IsValid(cible) and cible:GetNWBool("BES_TASERED", false) then
				cible:DoCustomAnimEvent(PLAYERANIMEVENT_CUSTOM_GESTURE, table.Random({ 117, 119, 124 }))
			else
				timer.Remove("BES_TIMER_TASER_" .. uid)
			end
		end)

		if not SERVER then return end

		cible:EmitSound("bes_taser")
		cible:SetNWBool("BES_TASERED", true)
		cible:Freeze(true)

		local duree = MRP_BES.TaserDuree and MRP_BES.TaserDuree() or 5

		timer.Create("MRP_BES.Taser." .. uid, duree, 1, function()
			if IsValid(cible) and cible:GetNWBool("BES_TASERED", false) then
				cible:Freeze(false)
				cible:SetNWBool("BES_TASERED", false)
				cible:StopSound("bes_taser")
			end
		end)
	end
end

local function poserTout()
	for _, id in ipairs({ "Textes", "HUD", "Menus", "Serveur", "Trousse", "Taser" }) do
		local fn = MRP_BES["Poser" .. id]
		if fn then MRP_BES.AuDemarrage(id, fn) end
	end
end

 
 
 
local reglages = false

local function chargerReglages()
	if reglages or not (MRP and MRP.Settings and MRP.Settings.Register) then return end
	reglages = true

	 
	 
	if not file.Exists("mrp_bes/sh_reglages.lua", "LUA") then return end

	include("mrp_bes/sh_reglages.lua")
end

chargerReglages()
hook.Add("Initialize", "MRP_BES.Reglages", function() chargerReglages() end)

if SERVER then
	include("mrp_bes/sv_serveur.lua")
	poserTout()
else
	 
	 
	 
	 
	 
	local charges = false

	local function chargerClient()
		if charges or not (MRP and MRP.Draw) then return end
		charges = true

		include("mrp_bes/cl_hud.lua")
		include("mrp_bes/cl_menus.lua")
		poserTout()
	end

	chargerClient()
	hook.Add("Initialize", "MRP_BES.Client", function() chargerClient() end)
end


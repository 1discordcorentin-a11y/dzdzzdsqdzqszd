-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_heistpoint/cl_init.lua
include("shared.lua")






local ICONS = { coffre = "lock", service = "key" }

local function plateText(ent)
	local C = MRP_Casino
	local H = MRP_Heist

	if not (C and C.Heist and H and H.IsRobberJob) then return nil end
	if not H.IsRobberJob(LocalPlayer()) then return nil end

	if ent:GetKind() == "service" then
		return "{touche:+use} avec un crochet", "default"
	end

	if ent:GetOpen() then
		local n = ent:GetStock()

		if n <= 0 then return "Vide", "default" end

		return ("%d liasse%s : tenir %s, sac en main"):format(n, n > 1 and "s" or "", MRP.Keys.Bind("+use")), "success"
	end

	local p = ent:GetProgress()

	if p > 0 then return ("Combinaison : %d %%"):format(math.floor(p * 100)), "warning" end

	return MRP.Keys.Bind("+use") .. " pour chercher la combinaison", "default"
end

function ENT:Initialize()
	self.mrpAttached = false
end

function ENT:Think()
	local want = plateText(self) ~= nil

	if want and not self.mrpAttached then
		self.mrpAttached = true

		MRP.World.Attach(self, {
			icon = ICONS[self:GetKind()] or "info",
			offset = 8,
			maxDist = 220,
			update = function(plate, ent)
				local CH = MRP_Casino and MRP_Casino.Heist
				local def = CH and CH.Kinds and CH.Kinds[ent:GetKind()]

				plate.title = def and def.label or "Casino"
				plate.subtitle, plate.tone = plateText(ent)

				local p = ent:GetProgress()
				plate.progress = (ent:GetKind() == "coffre" and not ent:GetOpen() and p > 0 and p < 1) and p or nil
			end,
		})
	elseif not want and self.mrpAttached then
		self.mrpAttached = false
		MRP.World.Detach(self)
	end

	self:SetNextClientThink(CurTime() + 0.25)

	return true
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end

function ENT:Draw()
	self:DrawModel()
end


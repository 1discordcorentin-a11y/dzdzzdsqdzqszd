-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_acheteur/cl_init.lua
include("shared.lua")

local B = MRP_Bucheron

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "buyer") end
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end


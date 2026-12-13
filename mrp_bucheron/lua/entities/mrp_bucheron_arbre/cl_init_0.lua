-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_arbre/cl_init.lua
include("shared.lua")

local B = MRP_Bucheron

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "tree") end
end

function ENT:Draw()
	if B and B.DrawTree then B.DrawTree(self) else self:DrawModel() end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end


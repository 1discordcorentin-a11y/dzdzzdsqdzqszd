-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_ferraille/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "ferraille") end
	 
	self:SetRenderBounds(Vector(-20, -80, -15), Vector(20, 80, 90))
end

function ENT:Draw()
	self:DrawModel()
	if B and B.DrawFers then B.DrawFers(self) end
end

function ENT:DrawTranslucent()
	if B and B.DrawFersMarks then B.DrawFersMarks(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end


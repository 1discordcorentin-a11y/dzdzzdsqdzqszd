-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_decharge/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "decharge") end

	 
	 
	local r = 1600
	self:SetRenderBounds(Vector(-r, -r, -250), Vector(r, r, 100))
end

 
function ENT:Draw() end

function ENT:DrawTranslucent()
	if B and B.DrawDecharge then B.DrawDecharge(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
end


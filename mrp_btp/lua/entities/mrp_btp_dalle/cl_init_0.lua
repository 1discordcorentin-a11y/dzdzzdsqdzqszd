-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_dalle/cl_init.lua
include("shared.lua")

local B = MRP_BTP

function ENT:Initialize()
	if B and B.AttachPlate then B.AttachPlate(self, "dalle") end
end

 
 
function ENT:Draw()
	if B and B.DrawDalle then B.DrawDalle(self) end
end

function ENT:DrawTranslucent()
	if B and B.DrawDalleOverlay then B.DrawDalleOverlay(self) end
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	if B and B.DalleCleanup then B.DalleCleanup(self) end
end


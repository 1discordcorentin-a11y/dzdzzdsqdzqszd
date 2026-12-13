-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_wheel/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if MRP_Casino and MRP_Casino.WheelInit then MRP_Casino.WheelInit(self) end
end

function ENT:Draw()
	if MRP_Casino and MRP_Casino.WheelDraw then return MRP_Casino.WheelDraw(self) end
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP_Casino and MRP_Casino.WheelRemove then MRP_Casino.WheelRemove(self) end
end


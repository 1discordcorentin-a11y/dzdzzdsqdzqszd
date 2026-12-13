-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_slot/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if MRP_Casino and MRP_Casino.SlotInit then MRP_Casino.SlotInit(self) end
end

function ENT:Draw()
	if MRP_Casino and MRP_Casino.SlotDraw then return MRP_Casino.SlotDraw(self) end
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP_Casino and MRP_Casino.SlotRemove then MRP_Casino.SlotRemove(self) end
end


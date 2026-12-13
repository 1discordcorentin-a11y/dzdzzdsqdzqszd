-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_cashier/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if MRP_Casino and MRP_Casino.AttachCashier then MRP_Casino.AttachCashier(self) end
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end


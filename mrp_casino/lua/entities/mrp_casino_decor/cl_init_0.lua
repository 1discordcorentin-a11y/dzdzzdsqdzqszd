-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_decor/cl_init.lua
include("shared.lua")

function ENT:Draw()
	if MRP_Casino and MRP_Casino.DecorDraw then return MRP_Casino.DecorDraw(self) end
	self:DrawModel()
end


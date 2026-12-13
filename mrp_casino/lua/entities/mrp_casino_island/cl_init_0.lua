-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_island/cl_init.lua
include("shared.lua")

function ENT:Draw()
	if MRP_Casino and MRP_Casino.IslandDraw then return MRP_Casino.IslandDraw(self) end
	self:DrawModel()
end


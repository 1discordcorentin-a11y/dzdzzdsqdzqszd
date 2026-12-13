-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_roulette/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	 
	self:SetRenderBounds(self:OBBMins(), self:OBBMaxs() + Vector(0, 0, 12))
	if MRP_Casino and MRP_Casino.RoulInit then MRP_Casino.RoulInit(self) end
end

function ENT:Draw()
	if MRP_Casino and MRP_Casino.RoulDraw then return MRP_Casino.RoulDraw(self) end
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP_Casino and MRP_Casino.RoulRemove then MRP_Casino.RoulRemove(self) end
end


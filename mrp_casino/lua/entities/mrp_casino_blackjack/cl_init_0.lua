-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_blackjack/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	 
	self:SetRenderBounds(self:OBBMins(), self:OBBMaxs() + Vector(0, 0, 12))
end

function ENT:Draw()
	if MRP_Casino and MRP_Casino.BJDraw then return MRP_Casino.BJDraw(self) end
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP_Casino and MRP_Casino.BJRemove then MRP_Casino.BJRemove(self) end
end


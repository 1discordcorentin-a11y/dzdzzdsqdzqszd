-- oink.industries
-- lua source: addons/mrp_casino/lua/entities/mrp_casino_holdem/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self:SetRenderBounds(self:OBBMins(), self:OBBMaxs() + Vector(0, 0, 12))
	if MRP_Casino and MRP_Casino.PokerInit then MRP_Casino.PokerInit(self) end
end

function ENT:Draw()
	if MRP_Casino and MRP_Casino.PokerDraw then return MRP_Casino.PokerDraw(self) end
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP_Casino and MRP_Casino.PokerRemove then MRP_Casino.PokerRemove(self) end
end


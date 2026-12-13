-- oink.industries
-- lua source: addons/mrp_basket/lua/entities/mrp_basket_panier/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	if MRP_Basket and MRP_Basket.ClInit then MRP_Basket.ClInit(self) end
end

function ENT:Draw()
	if MRP_Basket and MRP_Basket.Draw then return MRP_Basket.Draw(self) end
	self:DrawModel()
end

function ENT:OnRemove(fullUpdate)
	if MRP_Basket and MRP_Basket.ClRemove then MRP_Basket.ClRemove(self, fullUpdate) end
end


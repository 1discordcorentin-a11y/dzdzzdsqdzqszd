-- oink.industries
-- lua source: addons/mrp_chasse/lua/entities/mrp_chasse_animal/cl_init.lua
include("shared.lua")

 
 
function ENT:Draw()
	self:DrawModel()
end

 
 
 
 
 
function ENT:FireAnimationEvent()
	return true
end


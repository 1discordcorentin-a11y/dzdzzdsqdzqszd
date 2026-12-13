-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_counter/cl_init.lua
include("shared.lua")







function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "bank",
		title = "Banque",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

 
function ENT:UpdatePlate(plate)
	if self:GetBankerHere() then
		plate.tone = "success"
		plate.subtitle = "Banquier présent"
	else
		plate.tone = "warning"
		plate.subtitle = "Aucun banquier - appelez-en un"
	end
end

function ENT:Draw(flags)
	self:DrawModel(flags)
end


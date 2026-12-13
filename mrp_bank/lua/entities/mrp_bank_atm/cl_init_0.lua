-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_atm/cl_init.lua
include("shared.lua")

function ENT:Draw(flags)
	self:DrawModel(flags)

	if MRP_Bank and MRP_Bank.DrawATM then MRP_Bank.DrawATM(self) end
end


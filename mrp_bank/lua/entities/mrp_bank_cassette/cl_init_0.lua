-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_cassette/cl_init.lua
include("shared.lua")

function ENT:Draw(flags)
	self:DrawModel(flags)

	if MRP_Bank and MRP_Bank.DrawCassette then MRP_Bank.DrawCassette(self) end
end


-- oink.industries
-- lua source: addons/advanced_duplicator_2_773402917/lua/entities/gmod_contr_spawner/cl_init.lua
include( "shared.lua" )

function ENT:Draw(flags)
	self.BaseClass.Draw(self, flags)
	self.Entity:DrawModel(flags)
end


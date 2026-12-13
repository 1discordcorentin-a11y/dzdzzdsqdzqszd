-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/sh_service.lua














local B = MRP_Bodycam

function B.OnDuty(ply)
	if not IsValid(ply) then return false end

	return MRP.EnService(ply, ply:GetNWBool(B.NW_SERVICE, false))
end


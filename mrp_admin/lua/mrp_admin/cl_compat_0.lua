-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_compat.lua









local A = MRP_Admin

hook.Add("MRP.HidePlayer", "MRP_Admin.Cloak", function(ply)
	if A.IsCloaked(ply) and not A.SeesCloaked(LocalPlayer()) then return true end
end)


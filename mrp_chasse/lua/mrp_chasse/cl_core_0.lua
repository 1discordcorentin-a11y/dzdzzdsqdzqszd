-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_core.lua








local C = MRP_Chasse
local UP = Vector(0, 0, 1)

 
local SYNC = "mrp_chasse.zones"
C.ZonesClient = C.ZonesClient or {}

local function recevoir(t)
	local out = {}
	for _, z in ipairs(istable(t) and t or {}) do
		if istable(z.pts) and #z.pts >= 3 then
			z.especes = istable(z.especes) and z.especes or {}
			out[#out + 1] = C.CompilerZone(z)
		end
	end
	C.ZonesClient = out
	hook.Run("MRP_Chasse.Zones", out)
end

if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange(SYNC, "mrp_chasse.core", recevoir)
	if MRP.Sync.Has(SYNC) then recevoir(MRP.Sync.Get(SYNC)) end
end

function C.ClientZones() return C.ZonesClient end

function C.ClientZoneAt(pos)
	local best
	for _, z in ipairs(C.ZonesClient) do
		if C.DansZone(z, pos) and (not best or z.aire < best.aire) then best = z end
	end
	return best
end

 
function C.ClientPeutTirer(ply)
	if not IsValid(ply) or not ply:Alive() then return false end
	if not C.Enabled() or not C.IsHunter(ply) then return false end
	if ply:GetNW2Float("mrp_chasse.suspendu", 0) > CurTime() then return false end
	return C.ClientZoneAt(ply:GetPos()) ~= nil
end

 
 
 

 
 
 
hook.Remove("PostDrawTranslucentRenderables", "MRP_Chasse.Bord")


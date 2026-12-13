-- oink.industries
-- lua source: addons/mrp_chasse/lua/entities/mrp_chasse_carcasse/cl_init.lua
include("shared.lua")

local C = MRP_Chasse

local function fmtKg(v)
	return (v < 10 and string.format("%.2f", v) or string.format("%.1f", v)):gsub("%.", ",") .. " kg"
end

function ENT:Initialize()
	if not (MRP and MRP.World) then return end

	MRP.World.Attach(self, {
		icon = "target",
		maxDist = 220,
		update = function(plate, ent)
			if not (C and C.Lisible and C.Lisible(ent)) then return end
			local e = C.ParId[ent:GetEspece()]
			local pel = C and C.Pelages[ent:GetPelage()]
			plate.title = e and (e.nom .. (pel and (" " .. pel.nom) or "")) or "Gibier"

			local bits = { fmtKg(ent:GetPoids()) }
			if ent:GetCors() > 0 then bits[#bits + 1] = ent:GetCors() .. " cors" end

			local E = C and C.Etape or {}
			local etape = ent:GetEtape()
			if etape == E.PEAU then
				local max = math.max(ent:GetCoupsMax(), 1)
				plate.progress = math.Clamp(ent:GetCoups() / max, 0, 1)
				plate.progressLabel = ("Peau - %d %% intacte"):format(math.Round(ent:GetQualite() * 100))
				plate.tone = ent:GetQualite() < 0.6 and "warning" or "info"
			elseif etape == E.TETE then
				plate.progress = nil
				plate.progressLabel = nil
				bits[#bits + 1] = "Un coup de couteau : la tête"
				plate.tone = "info"
			elseif etape == E.FINIE then
				plate.progress = nil
				plate.progressLabel = nil
				bits[#bits + 1] = "Dépecée"
				plate.tone = "default"
			else
				plate.progress = nil
				plate.progressLabel = nil
				bits[#bits + 1] = "Au couteau : saigner, puis dépecer"
				plate.tone = pel and "warning" or "default"
			end

			plate.subtitle = table.concat(bits, " - ")
		end,
	})
end

 
function ENT:FireAnimationEvent()
	return true
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end


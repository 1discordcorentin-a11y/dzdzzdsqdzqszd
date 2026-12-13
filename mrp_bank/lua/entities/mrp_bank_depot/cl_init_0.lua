-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_depot/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	MRP.World.Attach(self, {
		icon = "bank",
		title = "Dépôt Brinks",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

 
function ENT:UpdatePlate(plate)
	local list = MRP_Bank.MissionsCL and MRP_Bank.MissionsCL() or {}

	 
	if #list == 0 and GetGlobal2Int("MRPBankVaultNeed", 0) > 0 then
		list = { { title = "Coffre de la banque", need = GetGlobal2Int("MRPBankVaultNeed", 0),
			done = GetGlobal2Int("MRPBankVaultDone", 0), deadline = GetGlobal2Float("MRPBankVaultDeadline", 0) } }
	end

	local m = list[1]

	if not m then
		plate.tone = "default"
		plate.subtitle = "Cassettes des distributeurs"
		return
	end

	local left = (m.deadline or 0) - CurTime()
	local more = #list > 1 and (" (+%d)"):format(#list - 1) or ""

	plate.tone = "warning"
	plate.subtitle = left > 0
		and ("%s : %d / %d sacs, encore %s%s"):format(m.title or "Mission", m.done or 0, m.need or 0, MRP.Clock(left), more)
		or ("%s : %d / %d sacs, en retard%s"):format(m.title or "Mission", m.done or 0, m.need or 0, more)
end


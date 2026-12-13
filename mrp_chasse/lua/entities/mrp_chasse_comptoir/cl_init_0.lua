-- oink.industries
-- lua source: addons/mrp_chasse/lua/entities/mrp_chasse_comptoir/cl_init.lua
include("shared.lua")

local C = MRP_Chasse

local function send(ent, what)
	net.Start("mrp_chasse.Comptoir")
		net.WriteEntity(ent)
		net.WriteUInt(what, 3)
	net.SendToServer()
end

function ENT:Initialize()
	if not (MRP and MRP.World) then return end

	MRP.World.Attach(self, {
		title = "Comptoir du gibier",
		icon = "money",
		speed = 9,
		 
		 
		 
		actions = {
			{ label = "Vendre la gibecière", icon = "money", tone = "success",
			  enabled = function() return LocalPlayer():GetNW2Int("mrp_chasse.places", 0) > 0 end,
			  why = function() return "Votre gibecière est vide : allez chasser !" end,
			  onUse = function(ent) send(ent, 1) end },
		},
		update = function(plate)
			local lp = LocalPlayer()
			local n = lp:GetNW2Int("mrp_chasse.places", 0)
			if n > 0 then
				plate.subtitle = ("Gibecière : %d place%s, %s"):format(n, n > 1 and "s" or "", MRP.Money(lp:GetNW2Int("mrp_chasse.valeur", 0)))
				plate.actions[1].label = "Vendre la gibecière - " .. MRP.Money(lp:GetNW2Int("mrp_chasse.valeur", 0))
			else
				plate.subtitle = "Viande et peaux rachetées au poids"
				plate.actions[1].label = "Vendre la gibecière"
			end
		end,
	})
end

function ENT:Draw() self:DrawModel() end

function ENT:OnRemove()
	if MRP and MRP.World then MRP.World.Detach(self) end
end


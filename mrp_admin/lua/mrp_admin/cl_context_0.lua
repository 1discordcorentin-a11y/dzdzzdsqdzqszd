-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_context.lua






















local A = MRP_Admin

 
 
local function confirmEndDuty()
	if not MRP.Confirm then return A.SendDuty(2) end

	MRP.Confirm("Quitter ton poste ?",
		"Tu repasses sur ton personnage, sans les outils du poste.",
		function()
			if A.IsOnDuty(LocalPlayer()) then A.SendDuty(2) end
		end,
		{ confirmLabel = "Quitter le poste", cancelLabel = "Rester en poste" })
end

local function menuOpen()
	return A.Menu ~= nil and A.Menu.CanOpen ~= nil and A.Menu.CanOpen()
end

local function provide()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_admin.duty", {
		label = "Mon poste",
		icon = "eye",
		order = 90,
		canSee = function(ply) return A.IsStaff(ply) end,
		run = function()
			if A.IsOnDuty(LocalPlayer()) then confirmEndDuty() else A.SendDuty(1) end
		end,
		pills = function(ply)
			local onDuty = A.IsOnDuty(ply)

			return {
				{ label = "Prise de poste", icon = "shield", disabled = onDuty,
					run = function() A.SendDuty(1) end },
				{ label = "Fin de poste", icon = "logout", disabled = not onDuty,
					run = confirmEndDuty },
				{ label = "Paramètres", icon = "settings",
					run = function() A.OpenQuickSettings() end },
			}
		end,
	})

	MRP_Context.Provide("mrp_admin.links", {
		label = "Administration",
		icon = "shield",
		order = 91,
		canSee = function() return menuOpen() end,
		run = function() A.Menu.Open() end,
		pills = function()
			local Menu = A.Menu

			if not Menu or not Menu.Actions or not Menu.RaccourcisRoue then return {} end

			local pills = {}

			 
			 
			for _, a in ipairs(Menu.Actions(Menu.RaccourcisRoue())) do
				pills[#pills + 1] = { label = a.label, icon = a.icon, run = a.run }
			end

			return pills
		end,
	})

	 
	 
	MRP_Context.Unprovide("mrp_admin.panel")
end

 
hook.Add("Initialize", "MRP_Admin.Context", function() timer.Simple(0, provide) end)
provide()


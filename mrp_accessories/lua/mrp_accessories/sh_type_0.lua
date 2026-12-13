-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/sh_type.lua









local A = MRP_Accessories

local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(A.VendorType, {
		label = "Accessoires",
		icon = "hat",
		defaultTitle = "Boutique d'accessoires",
		model = "models/player/group01/female_02.mdl",
		robbable = true,

		rob = {
			duration = 60,
			rewardMin = 2500,
			rewardMax = 7000,
			bags = 3,
			crime = "Braquage d'une boutique d'accessoires",
		},

		onOpen = SERVER and function(ply, npc, entry)
			A.OpenFor(ply, "shop")
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_accessories", register)


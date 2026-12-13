-- oink.industries
-- lua source: addons/mrp_bank/lua/autorun/mrp_bank.lua














AddCSLuaFile()

MRP_Bank = MRP_Bank or {}
MRP_Bank.Version = "1.1.3"

local SHARED = {
	"mrp_bank/sh_config.lua",
	"mrp_bank/sh_settings.lua",
	"mrp_bank/sh_util.lua",
	"mrp_bank/sh_models.lua",
	"mrp_bank/sh_vault.lua",
}

local SERVER_FILES = {
	"mrp_bank/sv_store.lua",
	"mrp_bank/sv_identity.lua",
	"mrp_bank/sv_ledger.lua",
	"mrp_bank/sv_holder.lua",
	"mrp_bank/sv_cards.lua",
	"mrp_bank/sv_savings.lua",
	"mrp_bank/sv_atm.lua",
	"mrp_bank/sv_session.lua",
	"mrp_bank/sv_joint.lua",
	"mrp_bank/sv_hack.lua",
	"mrp_bank/sv_terminal.lua",
	"mrp_bank/sv_search.lua",
	"mrp_bank/sv_loans.lua",
	"mrp_bank/sv_points.lua",
	"mrp_bank/sv_convoy.lua",
	"mrp_bank/sv_missions.lua",
	"mrp_bank/sv_badge.lua",
	"mrp_bank/sv_pay.lua",
	"mrp_bank/sv_counter.lua",
	"mrp_bank/sv_salary.lua",
	"mrp_bank/sv_net.lua",
	"mrp_bank/sv_admin.lua",
	"mrp_bank/sv_gold.lua",
	"mrp_bank/sv_compat.lua",
	"mrp_bank/sv_remote.lua",
}

local CLIENT_FILES = {
	"mrp_bank/cl_state.lua",
	"mrp_bank/cl_screen.lua",
	"mrp_bank/cl_pages.lua",
	"mrp_bank/cl_interact.lua",
	"mrp_bank/cl_atm.lua",
	"mrp_bank/cl_terminal.lua",
	"mrp_bank/cl_search.lua",
	"mrp_bank/cl_counter.lua",
	"mrp_bank/cl_convoy.lua",
	"mrp_bank/cl_admin.lua",
	"mrp_bank/cl_compat.lua",
}

if SERVER then
	AddCSLuaFile("mrp_bank/sh_darkrp.lua")

	for _, path in ipairs(SHARED) do AddCSLuaFile(path) end
	for _, path in ipairs(CLIENT_FILES) do AddCSLuaFile(path) end
end

 
 
 
hook.Add("loadCustomDarkRPItems", "MRP_Bank.Items", function()
	include("mrp_bank/sh_darkrp.lua")
end)

local function boot()
	if not MRP or not MRP.Net then
		if SERVER then
			MsgC(Color(255, 90, 90), "[mrp_bank] mrp_core introuvable : banque non chargee.\n")
		end

		return
	end

	for _, path in ipairs(SHARED) do include(path) end

	if SERVER then
		for _, path in ipairs(SERVER_FILES) do include(path) end
	else
		for _, path in ipairs(CLIENT_FILES) do include(path) end
	end

	MRP_Bank.Booted = true

	hook.Run("MRP_Bank.Loaded")

	MsgC(Color(77, 157, 253), ("[mrp_bank] v%s chargee.\n"):format(MRP_Bank.Version))
end

if MRP and MRP.Net then
	boot()
else
	hook.Add("Initialize", "MRP_Bank.Boot", boot)
end


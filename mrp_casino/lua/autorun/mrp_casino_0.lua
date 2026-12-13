-- oink.industries
-- lua source: addons/mrp_casino/lua/autorun/mrp_casino.lua
AddCSLuaFile()














MRP_Casino = MRP_Casino or {}

local SHARED = { "sh_config.lua", "sh_settings.lua", "sh_tables.lua", "sh_slot.lua", "sh_cards.lua", "sh_roulette.lua", "sh_poker.lua" }
local SERVER_FILES = { "sv_wallet.lua", "sv_place.lua", "sv_cashier.lua", "sv_croupier.lua", "sv_seats.lua", "sv_slot.lua",
	"sv_blackjack.lua", "sv_roulette.lua", "sv_holdem.lua", "sv_poker.lua", "sv_wheel.lua", "sv_admin.lua" }
local CLIENT_FILES = { "cl_state.lua", "cl_draw.lua", "cl_view.lua", "cl_chips.lua", "cl_cards.lua",
	"cl_cashier.lua", "cl_croupier.lua", "cl_slot.lua", "cl_blackjack.lua", "cl_roulette.lua", "cl_poker.lua",
	"cl_wheel.lua", "cl_decor.lua", "cl_music.lua", "cl_admin.lua" }

if SERVER then
	AddCSLuaFile("mrp_casino/sh_heist.lua")
	AddCSLuaFile("mrp_casino/sh_heist_guide.lua")
	AddCSLuaFile("mrp_casino/cl_heist.lua")
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_casino/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_casino/" .. f) end
end

local loaded = false

local function boot()
	if loaded then return end

	if not istable(MRP) or not MRP.Settings then
		MsgC(Color(255, 179, 64), "[mrp_casino] mrp_core introuvable : casino non chargé.\n")
		return
	end

	loaded = true

	for _, f in ipairs(SHARED) do include("mrp_casino/" .. f) end

	 
	 
	local H = MRP_Heist
	local heist

	if SERVER then
		heist = H and H.RegisterHoldable and H.RegisterBagSource and H.RegisterGame and H.Identify and true or false
	else
		heist = H and H.RegisterGameLook and H.DrawObjective and true or false
	end

	if heist then
		include("mrp_casino/sh_heist.lua")
		include("mrp_casino/sh_heist_guide.lua")    
	end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_casino/" .. f) end
		if heist then include("mrp_casino/sv_heist.lua") end
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_casino/" .. f) end
		if heist then include("mrp_casino/cl_heist.lua") end
	end

	if not heist then
		MsgC(Color(255, 179, 64), "[mrp_casino] mrp_heist absent : le casino ne se braque pas.\n")
	end
end

if istable(MRP) and MRP.Settings then
	boot()
else
	hook.Add("Initialize", "MRP_Casino.Boot", boot)
end

 
 
 


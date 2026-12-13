-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_config.lua





MRP_Char.Config = MRP_Char.Config or {}
local C = MRP_Char.Config



















 
 
C.TintPalette = {
	0xFFFFFF, 0xC8C8C8, 0x7A7A7A, 0x2B2B2B, 0xD8C3A5, 0x8B5E3C, 0xC0392B, 0xE67E22,
	0xF1C40F, 0x27AE60, 0x16A085, 0x2980B9, 0x34495E, 0x8E44AD, 0xE84393, 0x6D214F,
}

 
 
 
C.Height = { Min = 150, Max = 190, Default = { m = 178, f = 165 }, UnitCm = 2.5, Native = { m = 72.2, f = 69.5 } }

C.Defaults = {
	MaxCharacters = 3,
	CreationDelay = 24 * 3600,
	StartMoney = 40000,
	StartMoneyMax = 3,
	StartMoneyDays = 30,
	SwitchCooldown = 10,
	Cloison = false,
	NameMin = 2,
	NameMax = 16,
}

 
C.SettingKeys = {
	MaxCharacters = { "max_characters" },
	CreationDelay = { "creation_delay_h", function(h) return math.max(0, tonumber(h) or 0) * 3600 end },
	Cloison = { "cloison" },
	StartMoney = { "start_money" },
	StartMoneyMax = { "start_money_max" },
	StartMoneyDays = { "start_money_days" },
	SwitchCooldown = { "switch_cooldown" },
	NameMin = { "name_min" },
	NameMax = { "name_max" },
}

 
 
for k in pairs(C.Defaults) do rawset(C, k, nil) end
setmetatable(C, { __index = function(_, k)
	local s = C.SettingKeys[k]
	if s and MRP and MRP.Settings and MRP.Settings.Def("mrp_character", s[1]) then
		local v = MRP.Settings.Get("mrp_character", s[1])
		if v ~= nil then return s[2] and s[2](v) or v end
	end
	return C.Defaults[k]
end })

 
 


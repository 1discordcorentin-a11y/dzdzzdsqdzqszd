-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_uniformes_data.lua
 
 
MRP_Char.Uniformes = {
	["models/mrp/character/uniformes/ems_homme_v1.mdl"] = {
		visage = 6,
		faces = { male_01 = 0, male_02 = 1, male_03 = 2, male_04 = 3, male_05 = 4, male_06 = 5, male_07 = 6, male_08 = 7, male_09 = 8, male_10 = 9, male_11 = 10 },
		peau = {
			[1] = { male_02 = "ems/arms_homme_02", male_03 = "ems/arms_homme_03", male_04 = "ems/arms_homme_04", male_05 = "ems/arms_homme_05", male_06 = "ems/arms_homme_06", male_07 = "ems/arms_homme_07", male_08 = "ems/arms_homme_08", male_09 = "ems/arms_homme_09", male_10 = "ems/arms_homme_10", male_11 = "ems/arms_homme_11" },
		},
		ancien = {
			["models/gammex/ems/ems_01.mdl"] = "male_01",
			["models/gammex/ems/ems_02.mdl"] = "male_02",
			["models/gammex/ems/ems_03.mdl"] = "male_03",
			["models/gammex/ems/ems_04.mdl"] = "male_04",
			["models/gammex/ems/ems_05.mdl"] = "male_05",
			["models/gammex/ems/ems_06.mdl"] = "male_06",
			["models/gammex/ems/ems_07.mdl"] = "male_07",
			["models/gammex/ems/ems_08.mdl"] = "male_08",
			["models/gammex/ems/ems_09.mdl"] = "male_09",
			["models/gammex/ems/ems_10.mdl"] = "male_10",
			["models/gammex/ems/ems_11.mdl"] = "male_11",
		},
		pack = { male_01 = "01", male_02 = "02", male_03 = "03", male_04 = "04", male_05 = "05", male_06 = "06", male_07 = "07", male_08 = "08", male_09 = "09", male_10 = "10", male_11 = "11" },
	},
	["models/mrp/character/uniformes/ems_femme_v1.mdl"] = {
		visage = 6,
		faces = { female_01 = 0, female_02 = 1, female_03 = 2, female_04 = 3, female_06 = 4 },
		peau = {
			[1] = { female_02 = "ems/arms_femme_02", female_03 = "ems/arms_femme_03", female_04 = "ems/arms_femme_04", female_06 = "ems/arms_femme_05" },
		},
		ancien = {
			["models/gammex/ems/ems_femme_01.mdl"] = "female_01",
			["models/gammex/ems/ems_femme_02.mdl"] = "female_02",
			["models/gammex/ems/ems_femme_03.mdl"] = "female_03",
			["models/gammex/ems/ems_femme_04.mdl"] = "female_04",
			["models/gammex/ems/ems_femme_05.mdl"] = "female_06",
		},
		pack = { female_01 = "01", female_02 = "02", female_03 = "03", female_04 = "04", female_06 = "05" },
	},
	["models/mrp/character/uniformes/swat_femme_v1.mdl"] = {
		visage = 17,
		faces = { female_01 = 0, female_02 = 1, female_03 = 2, female_04 = 3, female_06 = 4, female_07 = 5 },
		peau = {
			[22] = { female_02 = "models/rpd_swat/citizens/arms_femme_02", female_03 = "models/rpd_swat/citizens/arms_femme_03", female_04 = "models/rpd_swat/citizens/arms_femme_04", female_06 = "models/rpd_swat/citizens/arms_femme_06", female_07 = "models/rpd_swat/citizens/arms_femme_05" },
		},
		ancien = {
			["models/rpd_swat/rpd_swat_femme_01.mdl"] = "female_01",
			["models/rpd_swat/rpd_swat_femme_02.mdl"] = "female_02",
			["models/rpd_swat/rpd_swat_femme_03.mdl"] = "female_03",
			["models/rpd_swat/rpd_swat_femme_04.mdl"] = "female_04",
			["models/rpd_swat/rpd_swat_femme_05.mdl"] = "female_07",
			["models/rpd_swat/rpd_swat_femme_06.mdl"] = "female_06",
		},
		pack = { female_01 = "01", female_02 = "02", female_03 = "03", female_04 = "04", female_07 = "05", female_06 = "06" },
	},
	["models/mrp/character/uniformes/swat_homme_a_v1.mdl"] = {
		visage = 17,
		faces = { male_01 = 0, male_02 = 1, male_03 = 2, male_04 = 3, male_05 = 4, male_06 = 5 },
		peau = {
			[22] = { male_02 = "models/rpd_swat/citizens/arms_homme_02", male_03 = "models/rpd_swat/citizens/arms_homme_03", male_04 = "models/rpd_swat/citizens/arms_homme_04", male_05 = "models/rpd_swat/citizens/arms_homme_05", male_06 = "models/rpd_swat/citizens/arms_homme_06" },
		},
		ancien = {
			["models/rpd_swat/rpd_swat_homme_01.mdl"] = "male_01",
			["models/rpd_swat/rpd_swat_homme_02.mdl"] = "male_02",
			["models/rpd_swat/rpd_swat_homme_03.mdl"] = "male_03",
			["models/rpd_swat/rpd_swat_homme_04.mdl"] = "male_04",
			["models/rpd_swat/rpd_swat_homme_05.mdl"] = "male_05",
			["models/rpd_swat/rpd_swat_homme_06.mdl"] = "male_06",
		},
		coiffe = { "male_02", "male_03", "male_04", "male_05", "male_06" },
		pack = { male_01 = "01", male_02 = "02", male_03 = "03", male_04 = "04", male_05 = "05", male_06 = "06" },
	},
	["models/mrp/character/uniformes/swat_homme_b_v1.mdl"] = {
		visage = 17,
		faces = { male_07 = 0, male_08 = 1, male_09 = 2, male_10 = 3, male_11 = 4 },
		peau = {
			[22] = { male_08 = "models/rpd_swat/citizens/arms_homme_08", male_09 = "models/rpd_swat/citizens/arms_homme_09", male_10 = "models/rpd_swat/citizens/arms_homme_10", male_11 = "models/rpd_swat/citizens/arms_homme_11" },
		},
		ancien = {
			["models/rpd_swat/rpd_swat_homme_07.mdl"] = "male_07",
			["models/rpd_swat/rpd_swat_homme_08.mdl"] = "male_08",
			["models/rpd_swat/rpd_swat_homme_09.mdl"] = "male_09",
			["models/rpd_swat/rpd_swat_homme_10.mdl"] = "male_10",
			["models/rpd_swat/rpd_swat_homme_11.mdl"] = "male_11",
		},
		coiffe = { "male_08", "male_09", "male_10", "male_11" },
		pack = { male_07 = "07", male_08 = "08", male_09 = "09", male_10 = "10", male_11 = "11" },
	},
}


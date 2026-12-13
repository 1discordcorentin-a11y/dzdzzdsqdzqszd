-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_faces.lua






MRP_Char.Faces = {
	female_01 = { sex = "f", dark = false, model = "models/mrp/character/essai/female_01_e18.mdl" },
	female_02 = { sex = "f", dark = false, model = "models/mrp/character/essai/female_02_e18.mdl" },
	female_03 = { sex = "f", dark = true, model = "models/mrp/character/essai/female_03_e18.mdl" },
	female_04 = { sex = "f", dark = false, model = "models/mrp/character/essai/female_04_e18.mdl" },
	female_06 = { sex = "f", dark = false, model = "models/mrp/character/essai/female_06_e18.mdl" },
	female_07 = { sex = "f", dark = true, model = "models/mrp/character/essai/female_07_e18.mdl" },
	male_01 = { sex = "m", dark = true, model = "models/mrp/character/essai/male_01_e19.mdl" },
	male_02 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_02_e19.mdl" },
	male_03 = { sex = "m", dark = true, model = "models/mrp/character/essai/male_03_e19.mdl" },
	male_04 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_04_e19.mdl" },
	male_05 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_05_e19.mdl" },
	male_06 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_06_e19.mdl" },
	male_07 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_07_e19.mdl" },
	male_08 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_08_e19.mdl" },
	male_09 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_09_e19.mdl" },
	male_10 = { sex = "m", dark = false, model = "models/mrp/character/essai/male_10_e19.mdl" },
	male_11 = { sex = "m", dark = true, model = "models/mrp/character/essai/male_11_e19.mdl" },
}

 
MRP_Char.FaceOrder = {}
for id in pairs(MRP_Char.Faces) do MRP_Char.FaceOrder[#MRP_Char.FaceOrder + 1] = id end
table.sort(MRP_Char.FaceOrder)


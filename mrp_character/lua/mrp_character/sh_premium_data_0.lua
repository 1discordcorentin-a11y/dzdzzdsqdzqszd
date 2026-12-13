-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_premium_data.lua






MRP_Char.PremiumData = {
	brands = {
		nike = { name = "Nike", order = 1 },
		jordan = { name = "Jordan", order = 2 },
		adidas = { name = "Adidas", order = 3 },
		underarmour = { name = "Under Armour", order = 4 },
		champion = { name = "Champion", order = 5 },
		tnf = { name = "The North Face", order = 6 },
		lacoste = { name = "Lacoste", order = 7 },
		ralphlauren = { name = "Ralph Lauren", order = 8 },
		stoneisland = { name = "Stone Island", order = 9 },
		moncler = { name = "Moncler", order = 10 },
		carhartt = { name = "Carhartt", order = 11 },
		supreme = { name = "Supreme", order = 12 },
	},
	kinds = {
		cargo = { tier = 3, type = "pantalons" },
		coupevent = { tier = 3, type = "vestes" },
		doudoune = { tier = 3, type = "manteaux" },
		gilet = { tier = 2, type = "vestes" },
		jean = { tier = 3, type = "jeans" },
		jogging = { tier = 2, type = "joggings" },
		maillot = { tier = 1, type = "maillots" },
		pantalon = { tier = 3, type = "pantalons" },
		polo = { tier = 1, type = "polos" },
		pull = { tier = 2, type = "sweats" },
		short = { tier = 1, type = "shorts" },
		survetement = { tier = 2, type = "joggings" },
		sweat = { tier = 2, type = "sweats" },
		tshirt = { tier = 1, type = "tshirts" },
		veste = { tier = 3, type = "vestes" },
		veste_survetement = { tier = 2, type = "vestes" },
	},
	ensembles = {
		nike_techfleece = { name = "Ensemble Nike Tech Fleece", brand = "nike", order = 1, designs = { "nike_techfleece_haut", "nike_techfleece_bas" } },
		jordan_basket = { name = "Ensemble Jordan basket", brand = "jordan", order = 2, designs = { "jordan_basket_haut", "jordan_basket_bas" } },
		adidas_firebird = { name = "Ensemble Adidas Firebird", brand = "adidas", order = 3, designs = { "adidas_firebird_haut", "adidas_firebird_bas" } },
		underarmour_rival = { name = "Ensemble Under Armour Rival", brand = "underarmour", order = 4, designs = { "underarmour_rival_haut", "underarmour_rival_bas" } },
		champion_reverseweave = { name = "Ensemble Champion Reverse Weave", brand = "champion", order = 5, designs = { "champion_reverseweave_haut", "champion_reverseweave_bas" } },
		lacoste_survetement = { name = "Survêtement Lacoste", brand = "lacoste", order = 6, designs = { "lacoste_survetement_haut", "lacoste_survetement_bas" } },
		stoneisland_olive = { name = "Ensemble Stone Island olive", brand = "stoneisland", order = 7, designs = { "stoneisland_badge_haut", "stoneisland_cargo_bas" } },
		carhartt_brun = { name = "Ensemble Carhartt brun", brand = "carhartt", order = 8, designs = { "carhartt_detroit_haut", "carhartt_doubleknee_bas" } },
		supreme_boxlogo = { name = "Ensemble Supreme Box Logo", brand = "supreme", order = 9, designs = { "supreme_boxlogo_haut", "supreme_boxlogo_bas" } },
	},
	launch = { ensemble = "nike_techfleece", days = 14 },
	designs = {
		nike_techfleece_haut = { brand = "nike", name = "Sweat zippé à capuche Nike Tech Fleece", slot = "haut", kind = "sweat", type = "sweats", ultra = false, ensemble = "nike_techfleece", color = "Gris chiné", order = 1, m = 5001, f = 5002, arms = { m = "L", f = "L" } },
		nike_windrunner_haut = { brand = "nike", name = "Coupe-vent Nike Windrunner", slot = "haut", kind = "coupevent", type = "vestes", ultra = false, color = "Noir et blanc", order = 2, m = 5003, f = 5004, arms = { m = "L", f = "L" } },
		jordan_basket_haut = { brand = "jordan", name = "Maillot de basket Jordan", slot = "haut", kind = "maillot", type = "maillots", ultra = false, ensemble = "jordan_basket", color = "Rouge", order = 3, m = 5005, f = 5006, arms = { m = "S", f = "S" } },
		adidas_firebird_haut = { brand = "adidas", name = "Veste de survêtement Adidas Firebird", slot = "haut", kind = "veste_survetement", type = "vestes", ultra = false, ensemble = "adidas_firebird", color = "Noir, trois bandes blanches", order = 4, m = 5007, f = 5008, arms = { m = "L", f = "L" } },
		adidas_trefoil_haut = { brand = "adidas", name = "T-shirt Adidas Trefoil", slot = "haut", kind = "tshirt", type = "tshirts", ultra = false, color = "Blanc", order = 5, m = 5009, f = 5010, arms = { m = "S", f = "S" } },
		underarmour_tech_haut = { brand = "underarmour", name = "T-shirt Under Armour Tech", slot = "haut", kind = "tshirt", type = "tshirts", ultra = false, color = "Noir", order = 6, m = 5011, f = 5012, arms = { m = "S", f = "S" } },
		underarmour_rival_haut = { brand = "underarmour", name = "Sweat à capuche Under Armour Rival Fleece", slot = "haut", kind = "sweat", type = "sweats", ultra = false, ensemble = "underarmour_rival", color = "Gris anthracite", order = 7, m = 5013, f = 5014, arms = { m = "L", f = "L" } },
		champion_reverseweave_haut = { brand = "champion", name = "Sweat col rond Champion Reverse Weave", slot = "haut", kind = "sweat", type = "sweats", ultra = false, ensemble = "champion_reverseweave", color = "Gris chiné", order = 8, m = 5015, f = 5016, arms = { m = "L", f = "L" } },
		tnf_nuptse_haut = { brand = "tnf", name = "Doudoune The North Face Nuptse 1996", slot = "haut", kind = "doudoune", type = "manteaux", ultra = false, color = "Noir et jaune", order = 9, m = 5017, f = 5018, arms = { m = "L", f = "L" } },
		tnf_denali_haut = { brand = "tnf", name = "Veste polaire The North Face Denali", slot = "haut", kind = "veste", type = "vestes", ultra = false, color = "Noir et gris", order = 10, m = 5019, f = 5020, arms = { m = "L", f = "L" } },
		lacoste_polo_haut = { brand = "lacoste", name = "Polo Lacoste L.12.12", slot = "haut", kind = "polo", type = "polos", ultra = false, color = "Blanc", order = 11, m = 5021, f = 5022, arms = { m = "S", f = "S" } },
		lacoste_survetement_haut = { brand = "lacoste", name = "Veste de survêtement Lacoste", slot = "haut", kind = "veste_survetement", type = "vestes", ultra = false, ensemble = "lacoste_survetement", color = "Marine", order = 12, m = 5023, f = 5024, arms = { m = "L", f = "L" } },
		ralphlauren_torsade_haut = { brand = "ralphlauren", name = "Pull torsadé col rond Ralph Lauren", slot = "haut", kind = "pull", type = "sweats", ultra = false, color = "Marine", order = 13, m = 5025, f = 5026, arms = { m = "L", f = "L" } },
		stoneisland_badge_haut = { brand = "stoneisland", name = "Sweat col rond à badge Stone Island", slot = "haut", kind = "sweat", type = "sweats", ultra = true, ensemble = "stoneisland_olive", color = "Olive", order = 14, m = 5027, f = 5028, arms = { m = "L", f = "L" } },
		moncler_maya_haut = { brand = "moncler", name = "Doudoune Moncler Maya", slot = "haut", kind = "doudoune", type = "manteaux", ultra = true, color = "Noir brillant", order = 15, m = 5029, f = 5030, arms = { m = "L", f = "L" } },
		moncler_gilet_haut = { brand = "moncler", name = "Gilet doudoune sans manches Moncler", slot = "haut", kind = "gilet", type = "manteaux", ultra = true, color = "Marine", order = 16, m = 5031, f = 5032, arms = { m = "S", f = "S" } },
		carhartt_detroit_haut = { brand = "carhartt", name = "Veste de travail Carhartt Detroit", slot = "haut", kind = "veste", type = "vestes", ultra = false, ensemble = "carhartt_brun", color = "Brun", order = 17, m = 5033, f = 5034, arms = { m = "L", f = "L" } },
		carhartt_duckvest_haut = { brand = "carhartt", name = "Gilet de travail Carhartt Duck Vest", slot = "haut", kind = "gilet", type = "vestes", ultra = false, color = "Noir", order = 18, m = 5035, f = 5036, arms = { m = "S", f = "S" } },
		supreme_boxlogo_haut = { brand = "supreme", name = "Sweat à capuche Supreme Box Logo", slot = "haut", kind = "sweat", type = "sweats", ultra = true, ensemble = "supreme_boxlogo", color = "Gris, logo rouge", order = 19, m = 5037, f = 5038, arms = { m = "L", f = "L" } },
		supreme_boxlogotee_haut = { brand = "supreme", name = "T-shirt Supreme Box Logo", slot = "haut", kind = "tshirt", type = "tshirts", ultra = false, color = "Blanc", order = 20, m = 5039, f = 5040, arms = { m = "S", f = "S" } },
		nike_techfleece_bas = { brand = "nike", name = "Jogging resserré Nike Tech Fleece", slot = "bas", kind = "jogging", type = "joggings", ultra = false, ensemble = "nike_techfleece", color = "Gris chiné", order = 21, m = 5041, f = 5042 },
		nike_drifit_bas = { brand = "nike", name = "Short de sport Nike Dri-FIT", slot = "bas", kind = "short", type = "shorts", ultra = false, color = "Noir", order = 22, m = 5043, f = 5044 },
		jordan_basket_bas = { brand = "jordan", name = "Short de basket Jordan", slot = "bas", kind = "short", type = "shorts", ultra = false, ensemble = "jordan_basket", color = "Rouge", order = 23, m = 5045, f = 5046 },
		jordan_essentials_bas = { brand = "jordan", name = "Jogging resserré Jordan Essentials", slot = "bas", kind = "jogging", type = "joggings", ultra = false, color = "Noir", order = 24, m = 5047, f = 5048 },
		adidas_firebird_bas = { brand = "adidas", name = "Pantalon de survêtement Adidas Firebird", slot = "bas", kind = "survetement", type = "joggings", ultra = false, ensemble = "adidas_firebird", color = "Noir, trois bandes", order = 25, m = 5049, f = 5050 },
		adidas_3bandes_bas = { brand = "adidas", name = "Short Adidas trois bandes", slot = "bas", kind = "short", type = "shorts", ultra = false, color = "Noir", order = 26, m = 5051, f = 5052 },
		underarmour_rival_bas = { brand = "underarmour", name = "Jogging resserré Under Armour Rival Fleece", slot = "bas", kind = "jogging", type = "joggings", ultra = false, ensemble = "underarmour_rival", color = "Gris anthracite", order = 27, m = 5053, f = 5054 },
		champion_reverseweave_bas = { brand = "champion", name = "Jogging Champion Reverse Weave", slot = "bas", kind = "jogging", type = "joggings", ultra = false, ensemble = "champion_reverseweave", color = "Gris chiné", order = 28, m = 5055, f = 5056 },
		champion_molleton_bas = { brand = "champion", name = "Short molleton Champion", slot = "bas", kind = "short", type = "shorts", ultra = false, color = "Gris chiné", order = 29, m = 5057, f = 5058 },
		tnf_cargo_bas = { brand = "tnf", name = "Pantalon cargo The North Face", slot = "bas", kind = "cargo", type = "pantalons", ultra = false, color = "Noir", order = 30, m = 5059, f = 5060 },
		tnf_jogging_bas = { brand = "tnf", name = "Jogging resserré The North Face", slot = "bas", kind = "jogging", type = "joggings", ultra = false, color = "Noir", order = 31, m = 5061, f = 5062 },
		lacoste_survetement_bas = { brand = "lacoste", name = "Pantalon de survêtement Lacoste", slot = "bas", kind = "survetement", type = "joggings", ultra = false, ensemble = "lacoste_survetement", color = "Marine", order = 32, m = 5063, f = 5064 },
		ralphlauren_jean_bas = { brand = "ralphlauren", name = "Jean droit Ralph Lauren", slot = "bas", kind = "jean", type = "jeans", ultra = false, color = "Bleu brut", order = 33, m = 5065, f = 5066 },
		stoneisland_cargo_bas = { brand = "stoneisland", name = "Cargo à badge Stone Island", slot = "bas", kind = "cargo", type = "pantalons", ultra = true, ensemble = "stoneisland_olive", color = "Olive", order = 34, m = 5067, f = 5068 },
		stoneisland_jean_bas = { brand = "stoneisland", name = "Jean Stone Island", slot = "bas", kind = "jean", type = "jeans", ultra = true, color = "Bleu délavé", order = 35, m = 5069, f = 5070 },
		moncler_survetement_bas = { brand = "moncler", name = "Pantalon de survêtement Moncler à bandes tricolores", slot = "bas", kind = "survetement", type = "joggings", ultra = true, color = "Marine", order = 36, m = 5071, f = 5072 },
		carhartt_doubleknee_bas = { brand = "carhartt", name = "Pantalon de travail Carhartt Double Knee", slot = "bas", kind = "pantalon", type = "pantalons", ultra = false, ensemble = "carhartt_brun", color = "Brun", order = 37, m = 5073, f = 5074 },
		carhartt_cargo_bas = { brand = "carhartt", name = "Cargo Carhartt", slot = "bas", kind = "cargo", type = "pantalons", ultra = false, color = "Noir", order = 38, m = 5075, f = 5076 },
		supreme_boxlogo_bas = { brand = "supreme", name = "Jogging Supreme Box Logo", slot = "bas", kind = "jogging", type = "joggings", ultra = false, ensemble = "supreme_boxlogo", color = "Gris", order = 39, m = 5077, f = 5078 },
		supreme_camo_bas = { brand = "supreme", name = "Cargo camouflage Supreme", slot = "bas", kind = "cargo", type = "pantalons", ultra = true, color = "Camouflage", order = 40, m = 5079, f = 5080 },
	},
}

 
 
MRP_Char.DefaultItems = MRP_Char.DefaultItems or {}
MRP_Char.DefaultItems[5001] = { id = 5001, sex = "m", slot = "haut", piece = "unzippedhoodie_1", color = 1, type = "sweats", name = "Sweat zippé à capuche Nike Tech Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_techfleece_haut", provisoire = true }
MRP_Char.DefaultItems[5002] = { id = 5002, sex = "f", slot = "haut", piece = "hoodiezipped_1", color = 1, type = "sweats", name = "Sweat zippé à capuche Nike Tech Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_techfleece_haut", provisoire = true }
MRP_Char.DefaultItems[5003] = { id = 5003, sex = "m", slot = "haut", piece = "sgm_t211", color = 1, type = "vestes", name = "Coupe-vent Nike Windrunner", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_windrunner_haut", provisoire = true }
MRP_Char.DefaultItems[5004] = { id = 5004, sex = "f", slot = "haut", piece = "zipperhoodie_w_1", color = 1, type = "vestes", name = "Coupe-vent Nike Windrunner", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_windrunner_haut", provisoire = true }
MRP_Char.DefaultItems[5005] = { id = 5005, sex = "m", slot = "haut", piece = "sgm_t052", color = 1, type = "maillots", name = "Maillot de basket Jordan", price = 0, creator = false, cur = "gold", gold = 0, premium = "jordan_basket_haut", provisoire = true }
MRP_Char.DefaultItems[5006] = { id = 5006, sex = "f", slot = "haut", piece = "sgf_t031", color = 1, type = "maillots", name = "Maillot de basket Jordan", price = 0, creator = false, cur = "gold", gold = 0, premium = "jordan_basket_haut", provisoire = true }
MRP_Char.DefaultItems[5007] = { id = 5007, sex = "m", slot = "haut", piece = "sgm_t211", color = 2, type = "vestes", name = "Veste de survêtement Adidas Firebird", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_firebird_haut", provisoire = true }
MRP_Char.DefaultItems[5008] = { id = 5008, sex = "f", slot = "haut", piece = "zipperhoodie_w_1", color = 4, type = "vestes", name = "Veste de survêtement Adidas Firebird", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_firebird_haut", provisoire = true }
MRP_Char.DefaultItems[5009] = { id = 5009, sex = "m", slot = "haut", piece = "sgm_t032", color = 1, type = "tshirts", name = "T-shirt Adidas Trefoil", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_trefoil_haut", provisoire = true }
MRP_Char.DefaultItems[5010] = { id = 5010, sex = "f", slot = "haut", piece = "sgf_t031", color = 2, type = "tshirts", name = "T-shirt Adidas Trefoil", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_trefoil_haut", provisoire = true }
MRP_Char.DefaultItems[5011] = { id = 5011, sex = "m", slot = "haut", piece = "baseballltee_1", color = 1, type = "tshirts", name = "T-shirt Under Armour Tech", price = 0, creator = false, cur = "gold", gold = 0, premium = "underarmour_tech_haut", provisoire = true }
MRP_Char.DefaultItems[5012] = { id = 5012, sex = "f", slot = "haut", piece = "sgf_t031", color = 3, type = "tshirts", name = "T-shirt Under Armour Tech", price = 0, creator = false, cur = "gold", gold = 0, premium = "underarmour_tech_haut", provisoire = true }
MRP_Char.DefaultItems[5013] = { id = 5013, sex = "m", slot = "haut", piece = "hoodie_1", color = 1, type = "sweats", name = "Sweat à capuche Under Armour Rival Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "underarmour_rival_haut", provisoire = true }
MRP_Char.DefaultItems[5014] = { id = 5014, sex = "f", slot = "haut", piece = "hoodie_1", color = 1, type = "sweats", name = "Sweat à capuche Under Armour Rival Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "underarmour_rival_haut", provisoire = true }
MRP_Char.DefaultItems[5015] = { id = 5015, sex = "m", slot = "haut", piece = "sgm_t080", color = 1, type = "sweats", name = "Sweat col rond Champion Reverse Weave", price = 0, creator = false, cur = "gold", gold = 0, premium = "champion_reverseweave_haut", provisoire = true }
MRP_Char.DefaultItems[5016] = { id = 5016, sex = "f", slot = "haut", piece = "hoodie_1", color = 2, type = "sweats", name = "Sweat col rond Champion Reverse Weave", price = 0, creator = false, cur = "gold", gold = 0, premium = "champion_reverseweave_haut", provisoire = true }
MRP_Char.DefaultItems[5017] = { id = 5017, sex = "m", slot = "haut", piece = "puffer_1", color = 1, type = "manteaux", name = "Doudoune The North Face Nuptse 1996", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_nuptse_haut", provisoire = true }
MRP_Char.DefaultItems[5018] = { id = 5018, sex = "f", slot = "haut", piece = "parka_1", color = 1, type = "manteaux", name = "Doudoune The North Face Nuptse 1996", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_nuptse_haut", provisoire = true }
MRP_Char.DefaultItems[5019] = { id = 5019, sex = "m", slot = "haut", piece = "sgm_t023", color = 1, type = "vestes", name = "Veste polaire The North Face Denali", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_denali_haut", provisoire = true }
MRP_Char.DefaultItems[5020] = { id = 5020, sex = "f", slot = "haut", piece = "sgf_t002", color = 1, type = "vestes", name = "Veste polaire The North Face Denali", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_denali_haut", provisoire = true }
MRP_Char.DefaultItems[5021] = { id = 5021, sex = "m", slot = "haut", piece = "sgm_t051", color = 1, type = "polos", name = "Polo Lacoste L.12.12", price = 0, creator = false, cur = "gold", gold = 0, premium = "lacoste_polo_haut", provisoire = true }
MRP_Char.DefaultItems[5022] = { id = 5022, sex = "f", slot = "haut", piece = "sgf_t024", color = 1, type = "polos", name = "Polo Lacoste L.12.12", price = 0, creator = false, cur = "gold", gold = 0, premium = "lacoste_polo_haut", provisoire = true }
MRP_Char.DefaultItems[5023] = { id = 5023, sex = "m", slot = "haut", piece = "sgm_t023", color = 2, type = "vestes", name = "Veste de survêtement Lacoste", price = 0, creator = false, cur = "gold", gold = 0, premium = "lacoste_survetement_haut", provisoire = true }
MRP_Char.DefaultItems[5024] = { id = 5024, sex = "f", slot = "haut", piece = "zipperhoodie_w_1", color = 4, type = "vestes", name = "Veste de survêtement Lacoste", price = 0, creator = false, cur = "gold", gold = 0, premium = "lacoste_survetement_haut", provisoire = true }
MRP_Char.DefaultItems[5025] = { id = 5025, sex = "m", slot = "haut", piece = "sgm_t212", color = 1, type = "sweats", name = "Pull torsadé col rond Ralph Lauren", price = 0, creator = false, cur = "gold", gold = 0, premium = "ralphlauren_torsade_haut", provisoire = true }
MRP_Char.DefaultItems[5026] = { id = 5026, sex = "f", slot = "haut", piece = "hoodie_1", color = 4, type = "sweats", name = "Pull torsadé col rond Ralph Lauren", price = 0, creator = false, cur = "gold", gold = 0, premium = "ralphlauren_torsade_haut", provisoire = true }
MRP_Char.DefaultItems[5027] = { id = 5027, sex = "m", slot = "haut", piece = "sgm_t080", color = 2, type = "sweats", name = "Sweat col rond à badge Stone Island", price = 0, creator = false, cur = "gold", gold = 0, premium = "stoneisland_badge_haut", provisoire = true }
MRP_Char.DefaultItems[5028] = { id = 5028, sex = "f", slot = "haut", piece = "hoodie_1", color = 5, type = "sweats", name = "Sweat col rond à badge Stone Island", price = 0, creator = false, cur = "gold", gold = 0, premium = "stoneisland_badge_haut", provisoire = true }
MRP_Char.DefaultItems[5029] = { id = 5029, sex = "m", slot = "haut", piece = "puffer_1", color = 2, type = "manteaux", name = "Doudoune Moncler Maya", price = 0, creator = false, cur = "gold", gold = 0, premium = "moncler_maya_haut", provisoire = true }
MRP_Char.DefaultItems[5030] = { id = 5030, sex = "f", slot = "haut", piece = "parka_1", color = 6, type = "manteaux", name = "Doudoune Moncler Maya", price = 0, creator = false, cur = "gold", gold = 0, premium = "moncler_maya_haut", provisoire = true }
MRP_Char.DefaultItems[5031] = { id = 5031, sex = "m", slot = "haut", piece = "sgm_t088", color = 1, type = "manteaux", name = "Gilet doudoune sans manches Moncler", price = 0, creator = false, cur = "gold", gold = 0, premium = "moncler_gilet_haut", provisoire = true }
MRP_Char.DefaultItems[5032] = { id = 5032, sex = "f", slot = "haut", piece = "sgf_t019", color = 1, type = "manteaux", name = "Gilet doudoune sans manches Moncler", price = 0, creator = false, cur = "gold", gold = 0, premium = "moncler_gilet_haut", provisoire = true }
MRP_Char.DefaultItems[5033] = { id = 5033, sex = "m", slot = "haut", piece = "sgm_t134", color = 1, type = "vestes", name = "Veste de travail Carhartt Detroit", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_detroit_haut", provisoire = true }
MRP_Char.DefaultItems[5034] = { id = 5034, sex = "f", slot = "haut", piece = "sgf_t002", color = 2, type = "vestes", name = "Veste de travail Carhartt Detroit", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_detroit_haut", provisoire = true }
MRP_Char.DefaultItems[5035] = { id = 5035, sex = "m", slot = "haut", piece = "sgm_t088", color = 2, type = "vestes", name = "Gilet de travail Carhartt Duck Vest", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_duckvest_haut", provisoire = true }
MRP_Char.DefaultItems[5036] = { id = 5036, sex = "f", slot = "haut", piece = "sgf_t019", color = 3, type = "vestes", name = "Gilet de travail Carhartt Duck Vest", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_duckvest_haut", provisoire = true }
MRP_Char.DefaultItems[5037] = { id = 5037, sex = "m", slot = "haut", piece = "hoodie_1", color = 2, type = "sweats", name = "Sweat à capuche Supreme Box Logo", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_boxlogo_haut", provisoire = true }
MRP_Char.DefaultItems[5038] = { id = 5038, sex = "f", slot = "haut", piece = "hoodie_1", color = 6, type = "sweats", name = "Sweat à capuche Supreme Box Logo", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_boxlogo_haut", provisoire = true }
MRP_Char.DefaultItems[5039] = { id = 5039, sex = "m", slot = "haut", piece = "sgm_t073", color = 1, type = "tshirts", name = "T-shirt Supreme Box Logo", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_boxlogotee_haut", provisoire = true }
MRP_Char.DefaultItems[5040] = { id = 5040, sex = "f", slot = "haut", piece = "sgf_t031", color = 1, type = "tshirts", name = "T-shirt Supreme Box Logo", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_boxlogotee_haut", provisoire = true }
MRP_Char.DefaultItems[5041] = { id = 5041, sex = "m", slot = "bas", piece = "cheapsweatpants_1", color = 1, type = "joggings", name = "Jogging resserré Nike Tech Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_techfleece_bas", provisoire = true }
MRP_Char.DefaultItems[5042] = { id = 5042, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 1, type = "joggings", name = "Jogging resserré Nike Tech Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_techfleece_bas", provisoire = true }
MRP_Char.DefaultItems[5043] = { id = 5043, sex = "m", slot = "bas", piece = "sgm_p054", color = 1, type = "shorts", name = "Short de sport Nike Dri-FIT", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_drifit_bas", provisoire = true, shoes = true }
MRP_Char.DefaultItems[5044] = { id = 5044, sex = "f", slot = "bas", piece = "highshorts_w_1", color = 1, type = "shorts", name = "Short de sport Nike Dri-FIT", price = 0, creator = false, cur = "gold", gold = 0, premium = "nike_drifit_bas", provisoire = true }
MRP_Char.DefaultItems[5045] = { id = 5045, sex = "m", slot = "bas", piece = "sgm_p054", color = 2, type = "shorts", name = "Short de basket Jordan", price = 0, creator = false, cur = "gold", gold = 0, premium = "jordan_basket_bas", provisoire = true, shoes = true }
MRP_Char.DefaultItems[5046] = { id = 5046, sex = "f", slot = "bas", piece = "highshorts_w_1", color = 3, type = "shorts", name = "Short de basket Jordan", price = 0, creator = false, cur = "gold", gold = 0, premium = "jordan_basket_bas", provisoire = true }
MRP_Char.DefaultItems[5047] = { id = 5047, sex = "m", slot = "bas", piece = "cheapsweatpants_1", color = 2, type = "joggings", name = "Jogging resserré Jordan Essentials", price = 0, creator = false, cur = "gold", gold = 0, premium = "jordan_essentials_bas", provisoire = true }
MRP_Char.DefaultItems[5048] = { id = 5048, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 2, type = "joggings", name = "Jogging resserré Jordan Essentials", price = 0, creator = false, cur = "gold", gold = 0, premium = "jordan_essentials_bas", provisoire = true }
MRP_Char.DefaultItems[5049] = { id = 5049, sex = "m", slot = "bas", piece = "sgm_p038", color = 1, type = "joggings", name = "Pantalon de survêtement Adidas Firebird", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_firebird_bas", provisoire = true }
MRP_Char.DefaultItems[5050] = { id = 5050, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 3, type = "joggings", name = "Pantalon de survêtement Adidas Firebird", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_firebird_bas", provisoire = true }
MRP_Char.DefaultItems[5051] = { id = 5051, sex = "m", slot = "bas", piece = "sgm_p054", color = 3, type = "shorts", name = "Short Adidas trois bandes", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_3bandes_bas", provisoire = true, shoes = true }
MRP_Char.DefaultItems[5052] = { id = 5052, sex = "f", slot = "bas", piece = "highshorts_w_1", color = 1, type = "shorts", name = "Short Adidas trois bandes", price = 0, creator = false, cur = "gold", gold = 0, premium = "adidas_3bandes_bas", provisoire = true }
MRP_Char.DefaultItems[5053] = { id = 5053, sex = "m", slot = "bas", piece = "cheapsweatpants_1", color = 3, type = "joggings", name = "Jogging resserré Under Armour Rival Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "underarmour_rival_bas", provisoire = true }
MRP_Char.DefaultItems[5054] = { id = 5054, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 4, type = "joggings", name = "Jogging resserré Under Armour Rival Fleece", price = 0, creator = false, cur = "gold", gold = 0, premium = "underarmour_rival_bas", provisoire = true }
MRP_Char.DefaultItems[5055] = { id = 5055, sex = "m", slot = "bas", piece = "sgm_p038", color = 2, type = "joggings", name = "Jogging Champion Reverse Weave", price = 0, creator = false, cur = "gold", gold = 0, premium = "champion_reverseweave_bas", provisoire = true }
MRP_Char.DefaultItems[5056] = { id = 5056, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 5, type = "joggings", name = "Jogging Champion Reverse Weave", price = 0, creator = false, cur = "gold", gold = 0, premium = "champion_reverseweave_bas", provisoire = true }
MRP_Char.DefaultItems[5057] = { id = 5057, sex = "m", slot = "bas", piece = "sgm_p075", color = 1, type = "shorts", name = "Short molleton Champion", price = 0, creator = false, cur = "gold", gold = 0, premium = "champion_molleton_bas", provisoire = true, shoes = true }
MRP_Char.DefaultItems[5058] = { id = 5058, sex = "f", slot = "bas", piece = "highshorts_w_1", color = 3, type = "shorts", name = "Short molleton Champion", price = 0, creator = false, cur = "gold", gold = 0, premium = "champion_molleton_bas", provisoire = true }
MRP_Char.DefaultItems[5059] = { id = 5059, sex = "m", slot = "bas", piece = "sgm_p035", color = 1, type = "pantalons", name = "Pantalon cargo The North Face", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_cargo_bas", provisoire = true }
MRP_Char.DefaultItems[5060] = { id = 5060, sex = "f", slot = "bas", piece = "canvaspants_w_1", color = 5, type = "pantalons", name = "Pantalon cargo The North Face", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_cargo_bas", provisoire = true }
MRP_Char.DefaultItems[5061] = { id = 5061, sex = "m", slot = "bas", piece = "cheapsweatpants_1", color = 1, type = "joggings", name = "Jogging resserré The North Face", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_jogging_bas", provisoire = true }
MRP_Char.DefaultItems[5062] = { id = 5062, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 1, type = "joggings", name = "Jogging resserré The North Face", price = 0, creator = false, cur = "gold", gold = 0, premium = "tnf_jogging_bas", provisoire = true }
MRP_Char.DefaultItems[5063] = { id = 5063, sex = "m", slot = "bas", piece = "sgm_p038", color = 1, type = "joggings", name = "Pantalon de survêtement Lacoste", price = 0, creator = false, cur = "gold", gold = 0, premium = "lacoste_survetement_bas", provisoire = true }
MRP_Char.DefaultItems[5064] = { id = 5064, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 2, type = "joggings", name = "Pantalon de survêtement Lacoste", price = 0, creator = false, cur = "gold", gold = 0, premium = "lacoste_survetement_bas", provisoire = true }
MRP_Char.DefaultItems[5065] = { id = 5065, sex = "m", slot = "bas", piece = "jeansbelt_1", color = 1, type = "jeans", name = "Jean droit Ralph Lauren", price = 0, creator = false, cur = "gold", gold = 0, premium = "ralphlauren_jean_bas", provisoire = true }
MRP_Char.DefaultItems[5066] = { id = 5066, sex = "f", slot = "bas", piece = "skinnyjeans_w_1", color = 1, type = "jeans", name = "Jean droit Ralph Lauren", price = 0, creator = false, cur = "gold", gold = 0, premium = "ralphlauren_jean_bas", provisoire = true }
MRP_Char.DefaultItems[5067] = { id = 5067, sex = "m", slot = "bas", piece = "sgm_p035", color = 2, type = "pantalons", name = "Cargo à badge Stone Island", price = 0, creator = false, cur = "gold", gold = 0, premium = "stoneisland_cargo_bas", provisoire = true }
MRP_Char.DefaultItems[5068] = { id = 5068, sex = "f", slot = "bas", piece = "canvaspants_w_1", color = 6, type = "pantalons", name = "Cargo à badge Stone Island", price = 0, creator = false, cur = "gold", gold = 0, premium = "stoneisland_cargo_bas", provisoire = true }
MRP_Char.DefaultItems[5069] = { id = 5069, sex = "m", slot = "bas", piece = "jeansskinny_b_1", color = 1, type = "jeans", name = "Jean Stone Island", price = 0, creator = false, cur = "gold", gold = 0, premium = "stoneisland_jean_bas", provisoire = true }
MRP_Char.DefaultItems[5070] = { id = 5070, sex = "f", slot = "bas", piece = "loosejeans_1", color = 2, type = "jeans", name = "Jean Stone Island", price = 0, creator = false, cur = "gold", gold = 0, premium = "stoneisland_jean_bas", provisoire = true }
MRP_Char.DefaultItems[5071] = { id = 5071, sex = "m", slot = "bas", piece = "sgm_p038", color = 2, type = "joggings", name = "Pantalon de survêtement Moncler à bandes tricolores", price = 0, creator = false, cur = "gold", gold = 0, premium = "moncler_survetement_bas", provisoire = true }
MRP_Char.DefaultItems[5072] = { id = 5072, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 3, type = "joggings", name = "Pantalon de survêtement Moncler à bandes tricolores", price = 0, creator = false, cur = "gold", gold = 0, premium = "moncler_survetement_bas", provisoire = true }
MRP_Char.DefaultItems[5073] = { id = 5073, sex = "m", slot = "bas", piece = "sgm_p035", color = 3, type = "pantalons", name = "Pantalon de travail Carhartt Double Knee", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_doubleknee_bas", provisoire = true }
MRP_Char.DefaultItems[5074] = { id = 5074, sex = "f", slot = "bas", piece = "canvaspants_w_1", color = 5, type = "pantalons", name = "Pantalon de travail Carhartt Double Knee", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_doubleknee_bas", provisoire = true }
MRP_Char.DefaultItems[5075] = { id = 5075, sex = "m", slot = "bas", piece = "sgm_p035", color = 1, type = "pantalons", name = "Cargo Carhartt", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_cargo_bas", provisoire = true }
MRP_Char.DefaultItems[5076] = { id = 5076, sex = "f", slot = "bas", piece = "canvaspants_w_1", color = 6, type = "pantalons", name = "Cargo Carhartt", price = 0, creator = false, cur = "gold", gold = 0, premium = "carhartt_cargo_bas", provisoire = true }
MRP_Char.DefaultItems[5077] = { id = 5077, sex = "m", slot = "bas", piece = "cheapsweatpants_1", color = 2, type = "joggings", name = "Jogging Supreme Box Logo", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_boxlogo_bas", provisoire = true }
MRP_Char.DefaultItems[5078] = { id = 5078, sex = "f", slot = "bas", piece = "sweatpantsrolled_w_1", color = 4, type = "joggings", name = "Jogging Supreme Box Logo", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_boxlogo_bas", provisoire = true }
MRP_Char.DefaultItems[5079] = { id = 5079, sex = "m", slot = "bas", piece = "sgm_p035", color = 3, type = "pantalons", name = "Cargo camouflage Supreme", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_camo_bas", provisoire = true }
MRP_Char.DefaultItems[5080] = { id = 5080, sex = "f", slot = "bas", piece = "canvaspants_w_1", color = 5, type = "pantalons", name = "Cargo camouflage Supreme", price = 0, creator = false, cur = "gold", gold = 0, premium = "supreme_camo_bas", provisoire = true }


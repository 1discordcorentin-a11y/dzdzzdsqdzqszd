-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/sh_config.lua





















local B = MRP_Boissons

 
 
 
 
 
B.HandScale = 0.75

B.Drinks = B.Drinks or {}
table.Empty(B.Drinks)

local function drink(d) B.Drinks[#B.Drinks + 1] = d end

drink({
	id = "biere", class = "mrp_boisson_biere", name = "Bière",
	model = "models/modernlyrp/boissons/biere.mdl", scale = B.HandScale, gripAt = 3.4,
	alcool = 1, vessie = 30, tint = Color(240, 180, 70),
	toast = "lève sa bière : santé !",
})
drink({
	id = "soda", class = "mrp_boisson_soda", name = "Soda",
	model = "models/modernlyrp/boissons/soda.mdl", scale = B.HandScale, gripAt = 2.9,
	alcool = 0, vessie = 25, tint = Color(200, 40, 40),
	toast = "lève sa canette : santé !",
})
drink({
	id = "eau", class = "mrp_boisson_eau", name = "Eau",
	model = "models/modernlyrp/boissons/eau.mdl", scale = B.HandScale, gripAt = 3.7, emptyBody = { 1, 1 },
	alcool = 0, vessie = 30, tint = Color(140, 200, 255),
	toast = "lève sa bouteille d'eau : santé !",
})
drink({
	id = "cafe", class = "mrp_boisson_cafe", name = "Café",
	model = "models/modernlyrp/boissons/cafe.mdl", scale = B.HandScale, gripAt = 2.6,
	alcool = 0, vessie = 20, tint = Color(120, 80, 50),
	toast = "lève sa tasse de café : santé !",
})








local BAR = "models/mark2580/gtav/barstuff/"

drink({
	id = "sunrise", class = "mrp_boisson_sunrise", name = "Tequila Sunrise",
	model = BAR .. "TequSunrise.mdl", scale = 0.7, gripAt = 3,
	alcool = 1, vessie = 25, tint = Color(255, 150, 60),
	toast = "lève son Tequila Sunrise : santé !",
})
drink({
	id = "cosmo", class = "mrp_boisson_cosmo", name = "Cosmopolitan",
	model = BAR .. "Cocktail.mdl", scale = 0.5, gripAt = 1.5,
	alcool = 1, vessie = 25, tint = Color(255, 90, 150),
	toast = "lève son Cosmopolitan : santé !",
})
drink({
	id = "champagne", class = "mrp_boisson_champagne", name = "Champagne",
	model = BAR .. "champ_flute.mdl", scale = 0.65, gripAt = -3,
	alcool = 1, vessie = 25, tint = Color(255, 225, 140),
	toast = "lève sa coupe de champagne : santé !",
})
drink({
	id = "whisky", class = "mrp_boisson_whisky", name = "Whisky",
	model = BAR .. "glass_11.mdl", scale = 0.9, gripAt = 0,
	alcool = 2, vessie = 50, tint = Color(200, 120, 40),
	toast = "lève son verre de whisky : santé !",
})

B.ByID = B.ByID or {}
B.ByClass = B.ByClass or {}
table.Empty(B.ByID)
table.Empty(B.ByClass)
for _, d in ipairs(B.Drinks) do
	B.ByID[d.id] = d
	B.ByClass[d.class] = d
end

B.AlcootestClass = "mrp_alcootest"

 
B.MaxLevel = 10           
B.SipTime = 1.4           
B.CheersTime = 1.1        
B.CheersReach = 220       
B.EmptyLife = 30          
B.BreathTime = 3          
B.BreathReach = 90        
B.MalaiseCooldown = 60    

B.NW_LEVEL = "MRP_Alc"        
B.NW_TIME = "MRP_AlcT"
B.NW_DOWN = "MRP_AlcDown"     
B.NW_BREATH = "MRP_AlcBreath"  

 

B.BladderMax = 100
B.CocktailBladder = 25    
B.PeeDrain = 12           
B.PeeMin = 5              
B.PeeSpeed = 230          
B.VomitSpeed = 170
B.Gravity = 600           
B.OverflowTime = 6        
B.WetTime = 300           
B.SplashedTime = 6        
B.HangoverTime = 180      
B.CopNotifyReach = 900    
B.VomitSpurts = { 0.0, 1.15 }   
B.VomitSpurtLen = 0.8

B.NW_BLADDER = "MRP_Vessie"
B.NW_PEE = "MRP_Pipi"           
B.NW_LEAK = "MRP_PipiFuite"     
B.NW_VOMIT = "MRP_Vomi"         
B.NW_WET = "MRP_Mouille"        
B.NW_HANGOVER = "MRP_GueuleBois"  
B.NW_ASLEEP = "MRP_Dort"        
B.NW_SPLASHED = "MRP_Arrose"    
B.NW_SPLASH_KIND = "MRP_ArroseQuoi"  

B.Sounds = {
	pee = "modernlyrp/boissons/jet_urine_01.wav",
	vomit = "modernlyrp/boissons/vomi_01.ogg",
	hiccup = { "modernlyrp/boissons/hoquet_01.ogg", "modernlyrp/boissons/hoquet_02.ogg" },
	snore = "modernlyrp/boissons/ronflement_01.ogg",
}

B.CombatClass = "mrp_combat_main"


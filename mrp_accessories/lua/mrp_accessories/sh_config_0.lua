-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/sh_config.lua









local A = MRP_Accessories

 
 
A.Packs = {
	 
	 
	{ workshop = "551144079",  name = "GTA IV Bike Helmets",    probe = "models/dean/gtaiv/helmet.mdl" },
	 
	 
	{ workshop = "148215278",  name = "GMod Tower Accessories", probe = "models/gmod_tower/aviators.mdl" },
	{ workshop = "572310302",  name = "GTA V Giant Accessories", probe = "models/sal/acc/armor01.mdl" },
}
A.PackById = {}
for _, p in ipairs(A.Packs) do A.PackById[p.workshop] = p end

 
 
 
local packSeen = {}
function A.PackMounted(id)
	if not id then return true end
	if packSeen[id] then return true end

	local p = A.PackById[id]
	local ok = p ~= nil and file.Exists(p.probe, "GAME")
	if ok then packSeen[id] = true end

	return ok
end
A.VendorType = "accessories"







A.Slots = { "head", "eyes", "face", "neck", "wrist_l", "wrist_r", "torso", "back" }
A.SlotIndex = {}
for i, s in ipairs(A.Slots) do A.SlotIndex[s] = i end

A.SlotNames = {
	head = "Tête", eyes = "Yeux", face = "Visage", neck = "Cou",
	wrist_l = "Poignet gauche", wrist_r = "Poignet droit", torso = "Torse", back = "Dos",
}






A.Categories = {
	{ id = "head",  name = "Chapeaux", icon = "hat",    focus = { bone = "ValveBiped.Bip01_Head1", dist = 34, up = 3 } },
	{ id = "eyes",  name = "Lunettes", icon = "eye",    focus = { bone = "ValveBiped.Bip01_Head1", dist = 24, up = 2 } },
	{ id = "face",  name = "Masques",  icon = "smiley", focus = { bone = "ValveBiped.Bip01_Head1", dist = 32, up = 1 } },
	{ id = "jewel", name = "Bijoux et écharpes",   icon = "star",   focus = { bone = "ValveBiped.Bip01_Spine4", dist = 44, up = 2 } },
	{ id = "torso", name = "Gilets",   icon = "shield", focus = { bone = "ValveBiped.Bip01_Spine2", dist = 62, up = 2 } },
	{ id = "back",  name = "Dos",      icon = "bag",    focus = { bone = "ValveBiped.Bip01_Spine2", dist = 66, up = 2, yaw = 180 } },
	{ id = "fun",   name = "Déguisements", icon = "sparkle", focus = { bone = "ValveBiped.Bip01_Head1", dist = 40, up = 2 } },
}
A.CategoryById = {}
for _, c in ipairs(A.Categories) do A.CategoryById[c.id] = c end

 
A.SlotFocus = {
	wrist_l = { bone = "ValveBiped.Bip01_L_Hand", dist = 26, up = 0, yaw = -60 },
	wrist_r = { bone = "ValveBiped.Bip01_R_Hand", dist = 26, up = 0, yaw = 60 },
	 
	 
	back    = { bone = "ValveBiped.Bip01_Spine2", dist = 66, up = 2, yaw = 180 },
	torso   = { bone = "ValveBiped.Bip01_Spine2", dist = 62, up = 2 },
}

A.FullBody = { dist = 118, up = 0 }







A.QuickDefault = {
	balaclava = true,         
	balaclava_hood = true,    
	bicycle_armor = true,     
	moto_helmet = true,       
}











A.Tiers = {
	commune   = { name = "Commune",   rarity = 1, money = 5000,  gold = 100000 },
	populaire = { name = "Populaire", rarity = 3, money = 15000, gold = 200000 },
	exclusive = { name = "Exclusive", rarity = 5, money = 30000, gold = 300000 },
}
A.TierOrder = { "commune", "populaire", "exclusive" }









A.GoldDepart = {
	anima = true,           
	gingerbrad = true,      
	cluckinballs = true,    
	animm = true,           
	killer228 = true,       
	smailface = true,       
	hallowen = true,        
}











A.AdjustKeys = { "f", "l", "u", "p", "y", "r", "s" }
A.AdjustStep = { f = 0.01, l = 0.01, u = 0.01, p = 0.1, y = 0.1, r = 0.1, s = 0.001 }
A.HardMax = { pos = 40, ang = 180, scaleMin = 0.5, scaleMax = 1.6 }  

A.NameMax = 40        
A.IdMax = 48          
A.ModelMax = 160      
A.MaxItems = 256      

 
function A.NeutralAdjust()
	return { f = 0, l = 0, u = 0, p = 0, y = 0, r = 0, s = 1 }
end

function A.IsNeutral(adj)
	if not adj then return true end

	return adj.f == 0 and adj.l == 0 and adj.u == 0 and adj.p == 0
		and adj.y == 0 and adj.r == 0 and adj.s == 1
end






function A.ClampAdjust(adj, lim)
	lim = lim or A.HardMax

	local out = A.NeutralAdjust()
	if not istable(adj) then return out end

	local function num(v, d)
		v = tonumber(v)
		if not v or v ~= v or v == math.huge or v == -math.huge then return d end
		return v
	end

	for _, k in ipairs({ "f", "l", "u" }) do
		out[k] = math.Clamp(num(adj[k], 0), -lim.pos, lim.pos)
	end

	for _, k in ipairs({ "p", "y", "r" }) do
		out[k] = math.Clamp(num(adj[k], 0), -lim.ang, lim.ang)
	end

	out.s = math.Clamp(num(adj.s, 1), lim.scaleMin, lim.scaleMax)

	 
	for k, step in pairs(A.AdjustStep) do
		out[k] = math.Round(out[k] / step) * step
	end

	return out
end

function A.WriteAdjust(adj)
	adj = adj or A.NeutralAdjust()

	for _, k in ipairs(A.AdjustKeys) do
		local v = k == "s" and (adj.s - 1) or adj[k]
		net.WriteInt(math.Clamp(math.Round(v / A.AdjustStep[k]), -32767, 32767), 16)
	end
end

function A.ReadAdjust()
	local adj = {}

	for _, k in ipairs(A.AdjustKeys) do
		local v = net.ReadInt(16) * A.AdjustStep[k]
		adj[k] = k == "s" and (1 + v) or v
	end

	return adj
end

 
function A.ValidId(id)
	return isstring(id) and #id > 0 and #id <= A.IdMax and id:match("^[%w_%.%-]+$") ~= nil
end

 
function A.ValidModelPath(path)
	return isstring(path) and #path <= A.ModelMax
		and path:match("^models/[%w_%./%-]+%.mdl$") ~= nil
		and not path:find("..", 1, true)
end


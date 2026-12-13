-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_items.lua







 
 
 
MRP_Char.Slots = { "haut", "dessous", "bas" }
MRP_Char.SlotLabel = { haut = "Haut", dessous = "Sous-couche", bas = "Pantalons" }
MRP_Char.Required = { haut = true, bas = true }
 
 
 
MRP_Char.CreatorSkip = { dessous = true }
MRP_Char.CartMax = 12           

 
 
 
 
 
 

MRP_Char.Overrides = MRP_Char.Overrides or {}
MRP_Char.MaxNameChars = 48
MRP_Char.MaxPrice = 1000000
MRP_Char.MaxGold = 100 * 1000000         









MRP_Char.ItemDefaults = { cur = "money", gold = 0, ultra = false }

 
local FIELDS = {
	name = function(v)
		if not isstring(v) then return nil end
		v = MRP.CleanLine and MRP.CleanLine(v, MRP_Char.MaxNameChars) or string.Trim(v)
		local n = utf8.len(v) or #v
		return (n >= 2 and n <= MRP_Char.MaxNameChars) and v or nil
	end,
	price = function(v)
		v = tonumber(v)
		if not v or v ~= v then return nil end
		return math.Clamp(math.floor(v), 0, MRP_Char.MaxPrice)
	end,
	type = function(v) return isstring(v) and MRP_Char.TypeLabel and MRP_Char.TypeLabel[v] and v or nil end,
	shop = function(v) if isbool(v) then return v end end,
	cur = function(v) return (v == "money" or v == "gold") and v or nil end,
	gold = function(v)
		v = tonumber(v)
		if not v or v ~= v then return nil end
		return math.Clamp(math.floor(v), 0, MRP_Char.MaxGold)
	end,
	ultra = function(v) if isbool(v) then return v end end,
	creator = function(v) if isbool(v) then return v end end,
	hidden = function(v) if isbool(v) then return v end end,
}
MRP_Char.OverrideFields = FIELDS

 
function MRP_Char.CleanOverride(o)
	if not istable(o) then return nil end
	local out, any = {}, false
	for k, check in pairs(FIELDS) do
		if o[k] ~= nil then
			local v = check(o[k])
			if v ~= nil then out[k] = v any = true end
		end
	end
	return any and out or nil
end

function MRP_Char.RebuildItems()
	local all, live = {}, {}
	for id, def in pairs(MRP_Char.DefaultItems or {}) do
		local it = table.Copy(def)
		for k, v in pairs(MRP_Char.ItemDefaults) do if it[k] == nil then it[k] = v end end
		if it.premium then
			 
			 
			 
			if MRP_Char.PremiumApply then MRP_Char.PremiumApply(it) end
			it.hidden = false
		else
			it.hidden = false
			local o = MRP_Char.Overrides[id]
			if o then
				for k in pairs(FIELDS) do if o[k] ~= nil then it[k] = o[k] end end
				it.edited = true
			end
		end
		all[id] = it
		if not it.hidden then live[id] = it end
	end
	MRP_Char.AllItems, MRP_Char.Items = all, live
	hook.Run("MRP_Char.ItemsChanged")
end

 
function MRP_Char.SetOverrides(tbl)
	local clean = {}
	for id, o in pairs(istable(tbl) and tbl or {}) do
		id = tonumber(id)
		o = MRP_Char.CleanOverride(o)
		if id and o and MRP_Char.DefaultItems[id] then clean[id] = o end
	end
	MRP_Char.Overrides = clean
	MRP_Char.RebuildItems()
end


 
MRP_Char.Types = {
	{ id = "tshirts",   label = "T-shirts" },
	{ id = "polos",     label = "Polos" },
	{ id = "maillots",  label = "Maillots de sport" },
	{ id = "chemises",  label = "Chemises" },
	{ id = "sweats",    label = "Sweats et pulls" },
	{ id = "vestes",    label = "Vestes" },
	{ id = "blousons",  label = "Blousons et cuirs" },
	{ id = "costumes",  label = "Costumes" },
	{ id = "manteaux",  label = "Manteaux" },
	{ id = "jeans",     label = "Jeans" },
	{ id = "pantalons", label = "Pantalons" },
	{ id = "habilles",  label = "Pantalons habillés" },
	{ id = "joggings",  label = "Joggings" },
	{ id = "shorts",    label = "Shorts" },
	{ id = "leggings",  label = "Leggings" },
	{ id = "jupes",     label = "Jupes" },
}
MRP_Char.TypeLabel = {}
for i, t in ipairs(MRP_Char.Types) do MRP_Char.TypeLabel[t.id] = t.label t.order = i end

 
MRP_Char.SetOverrides(MRP_Char.Overrides)

 
 
function MRP_Char.TextKeys(t)
	local out = {}
	for k, v in pairs(istable(t) and t or {}) do out[tostring(k)] = v end
	return out
end

 
function MRP_Char.Item(id, all)
	return (all and MRP_Char.AllItems or MRP_Char.Items)[tonumber(id) or -1]
end

 
 
 
function MRP_Char.ItemsFor(sex, slot, filter, all)
	local out = {}
	for _, it in pairs(all and MRP_Char.AllItems or MRP_Char.Items) do
		if it.sex == sex and it.slot == slot and (not filter or filter(it)) then out[#out + 1] = it end
	end
	 
	 
	local order, base = {}, {}
	for _, t in ipairs(MRP_Char.Types) do order[t.id] = t.order end
	for _, it in ipairs(out) do base[it] = string.lower((string.gsub(it.name, " %d+$", ""))) end
	table.sort(out, function(a, b)
		local oa, ob = order[a.type] or 99, order[b.type] or 99
		if oa ~= ob then return oa < ob end
		if base[a] ~= base[b] then return base[a] < base[b] end
		return a.id < b.id
	end)
	return out
end

 
function MRP_Char.CreatorItems(sex, slot)
	return MRP_Char.ItemsFor(sex, slot, function(it) return it.creator end)
end

 
function MRP_Char.BaseItem(sex, slot)
	local list = MRP_Char.CreatorItems(sex, slot)
	if #list == 0 then list = MRP_Char.ItemsFor(sex, slot) end
	return list[1]
end

 
 
 
 
 
function MRP_Char.CleanStarterOutfit(sex, outfit)
	local out, why = {}, nil
	for _, slot in ipairs(MRP_Char.Slots) do
		local it = istable(outfit) and not MRP_Char.CreatorSkip[slot] and MRP_Char.Item(outfit[slot])
		if it and (it.sex ~= sex or it.slot ~= slot or not it.creator) then
			why = why or ("Article %d refusé pour « %s »."):format(it.id, MRP_Char.SlotLabel[slot])
			it = nil
		end
		if not it and MRP_Char.Required[slot] then it = MRP_Char.BaseItem(sex, slot) end
		out[slot] = it and it.id or nil
	end
	return out, why
end


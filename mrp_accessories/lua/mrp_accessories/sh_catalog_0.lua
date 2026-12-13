-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/sh_catalog.lua

























local A = MRP_Accessories

A.SyncKey = "mrp_accessories.catalog"

local DEFAULTS = include("mrp_accessories/sh_items.lua") or {}
A.Bases = include("mrp_accessories/sh_bases.lua") or {}

A.Defaults = {}
for i, item in ipairs(DEFAULTS) do
	item.order = i
	A.Defaults[item.id] = item
end

 
A.Overrides = A.Overrides or { items = {}, profiles = {} }

local list, byId = {}, {}

 
 
 

 
 
local EDITABLE = {
	name = true, cat = true, slot = true, enabled = true, money = true, gold = true,
	quick = true, hidesFace = true, bone = true, pos = true, ang = true, scale = true,
}

local function copy(t)
	local c = {}
	for k, v in pairs(t) do
		if isvector(v) then c[k] = Vector(v) elseif isangle(v) then c[k] = Angle(v)
		elseif istable(v) then c[k] = table.Copy(v) else c[k] = v end
	end
	return c
end

 
function A.TierMoney(tierId)
	local rows = MRP.Settings and MRP.Settings.Get("mrp_accessories", "paliers")

	for _, r in ipairs(istable(rows) and rows or {}) do
		if r.key == tierId then return math.max(0, math.floor(tonumber(r.prix) or 0)) end
	end

	local tier = A.Tiers[tierId or ""] or A.Tiers.commune
	return tier.money
end

 
 
local function tierPrices(item)
	return A.TierMoney(A.Tiers[item.tier or ""] and item.tier or "commune"), nil
end

 
function A.Rebuild()
	local items = A.Overrides.items or {}

	list, byId = {}, {}

	local function add(base, over)
		local item = copy(base)

		item.money, item.gold = tierPrices(item)
		item.quick = A.QuickDefault[item.id] == true

		if over then
			for k, v in pairs(over) do
				if EDITABLE[k] then item[k] = v end
			end
		end

		if item.enabled == nil then item.enabled = true end

		 
		 
		if item.hidesFace == nil then
			item.hidesFace = false
			for _, s in ipairs(A.SlotsOf(item)) do
				if s == "face" then item.hidesFace = true break end
			end
		end

		 
		 
		item.pivot = item.pivot or Vector(0, 0, 0)
		item.size = item.size or 14
		item.icon = item.icon or Angle(0, 180, 0)
		item.skins = math.max(1, tonumber(item.skins) or 1)

		list[#list + 1] = item
		byId[item.id] = item
	end

	 
	 
	 
	 
	for _, base in ipairs(DEFAULTS) do
		local over = items[base.id]
		if not (over and over.deleted) and A.PackMounted(base.pack) then add(base, over) end
	end

	 
	local extra = {}
	for id, over in pairs(items) do
		if over.custom and not A.Defaults[id] and not over.deleted then extra[#extra + 1] = id end
	end
	table.sort(extra)

	for i, id in ipairs(extra) do
		local over = items[id]
		add({ id = id, order = 1000 + i, custom = true, tier = "commune",
			name = over.name or id, cat = over.cat or "head", slot = over.slot or "head",
			model = over.model, skins = over.skins, bonemerge = over.bonemerge,
			bone = over.bone or "ValveBiped.Bip01_Head1", pos = Vector(0, 0, 0), ang = Angle(0, 0, 0), scale = 1,
		}, over)
	end

	table.sort(list, function(a, b) return a.order < b.order end)

	hook.Run("MRP_Accessories.CatalogChanged")
end

 
hook.Add("MRP.SettingChanged", "MRP_Accessories.Paliers", function(addon, key)
	if addon == "mrp_accessories" and key == "paliers" then A.Rebuild() end
end)

function A.List() return list end
function A.Get(id) return byId[id] end

 
function A.SlotsOf(item)
	local out = { item.slot }
	for _, s in ipairs(item.also or {}) do
		if s ~= item.slot and A.SlotIndex[s] then out[#out + 1] = s end
	end
	return out
end

 
 
 
 
function A.Price(item, currency)
	if not item or item.enabled == false then return nil end

	 
	 
	local v
	if currency == "gold" then v = item.gold else v = item.money end
	v = math.floor(tonumber(v) or 0)

	if v <= 0 then return nil end
	if currency == "gold" and not (MRP_Gold and MRP_Gold.Format) then return nil end

	 
	 
	if currency == "gold" and MRP_Shop and MRP_Shop.GoldPrice then
		return MRP_Shop.GoldPrice("accessories", item.id, v)
	end

	return v
end

 
 
 
 
function A.PriceFor(ply, item, currency)
	local v = A.Price(item, currency)

	if v and currency == "money" and MRP.UltraCosmeticPrice then v = MRP.UltraCosmeticPrice(ply, v) end

	return v
end

 
function A.Profile(model, slot)
	if not isstring(model) then return nil end

	local p = (A.Overrides.profiles or {})[string.lower(model)]

	return p and p[slot] or nil
end

 
 
 
 

local function finite(v)
	v = tonumber(v)
	return v and v == v and v ~= math.huge and v ~= -math.huge and v or nil
end

local function vecOf(t, lim)
	if isvector(t) then t = { t.x, t.y, t.z } end
	if not istable(t) then return nil end

	local x, y, z = finite(t[1] or t.x), finite(t[2] or t.y), finite(t[3] or t.z)
	if not (x and y and z) then return nil end

	return Vector(math.Clamp(x, -lim, lim), math.Clamp(y, -lim, lim), math.Clamp(z, -lim, lim))
end

local function angOf(t)
	if isangle(t) then t = { t.p, t.y, t.r } end
	if not istable(t) then return nil end

	local p, y, r = finite(t[1] or t.p), finite(t[2] or t.y), finite(t[3] or t.r)
	if not (p and y and r) then return nil end

	return Angle(math.NormalizeAngle(p), math.NormalizeAngle(y), math.NormalizeAngle(r))
end

 
 
 
function A.SanitizeOverride(id, raw)
	if not A.ValidId(id) or not istable(raw) then return nil, "réglage illisible" end

	local base = A.Defaults[id]
	local out = {}

	if raw.deleted == true then
		 
		if base then return nil, "un accessoire de départ se retire de la vente, il ne se supprime pas" end
		return { deleted = true, custom = true }
	end

	if raw.name ~= nil then
		local name = MRP.CleanLine and MRP.CleanLine(tostring(raw.name), A.NameMax) or string.sub(tostring(raw.name), 1, A.NameMax)
		if name ~= "" then out.name = name end
	end

	if raw.cat ~= nil then
		if not A.CategoryById[raw.cat] then return nil, "catégorie inconnue" end
		out.cat = raw.cat
	end

	if raw.slot ~= nil then
		if not A.SlotIndex[raw.slot] then return nil, "emplacement inconnu" end
		out.slot = raw.slot
	end

	if raw.enabled ~= nil then out.enabled = raw.enabled == true end
	if raw.quick ~= nil then out.quick = raw.quick == true end
	if raw.hidesFace ~= nil then out.hidesFace = raw.hidesFace == true end

	for _, cur in ipairs({ "money", "gold" }) do
		if raw[cur] ~= nil then
			local v = finite(raw[cur])
			if not v then return nil, "prix illisible" end
			out[cur] = math.Clamp(math.floor(v), 0, cur == "gold" and 100 * 1e6 or 1e9)
		end
	end

	if raw.bone ~= nil then
		if not isstring(raw.bone) or not raw.bone:match("^ValveBiped%.[%w_]+$") or #raw.bone > 64 then
			return nil, "os invalide"
		end
		out.bone = raw.bone
	end

	if raw.pos ~= nil then out.pos = vecOf(raw.pos, 80) if not out.pos then return nil, "position illisible" end end
	if raw.ang ~= nil then out.ang = angOf(raw.ang) if not out.ang then return nil, "angle illisible" end end

	if raw.scale ~= nil then
		local s = finite(raw.scale)
		if not s then return nil, "échelle illisible" end
		out.scale = math.Clamp(s, 0.2, 3)
	end

	 
	if not base then
		if not A.ValidModelPath(raw.model) then return nil, "chemin de modèle invalide" end

		out.custom = true
		out.model = string.lower(raw.model)
		out.bonemerge = raw.bonemerge == true or nil
		out.skins = math.Clamp(math.floor(finite(raw.skins) or 1), 1, 64)
		out.name = out.name or id
		out.cat = out.cat or "head"
		out.slot = out.slot or "head"
	end

	return out
end

 
function A.SanitizeProfile(raw)
	if not istable(raw) then return nil end

	local out, n = {}, 0

	for slot, adj in pairs(raw) do
		if A.SlotIndex[slot] then
			local c = A.ClampAdjust(adj, A.HardMax)
			if not A.IsNeutral(c) then out[slot] = c n = n + 1 end
		end
	end

	return out, n
end

 
 
 





function A.PackOverrides(over)
	local out = { items = {}, profiles = over.profiles or {} }

	for id, t in pairs(over.items or {}) do
		local c = {}
		for k, v in pairs(t) do
			if isvector(v) then c[k] = { v.x, v.y, v.z }
			elseif isangle(v) then c[k] = { v.p, v.y, v.r }
			else c[k] = v end
		end
		out.items[id] = c
	end

	return out
end

function A.UnpackOverrides(raw)
	local out = { items = {}, profiles = {} }
	if not istable(raw) then return out end

	for id, t in pairs(raw.items or {}) do
		if istable(t) then
			local c = table.Copy(t)
			if istable(c.pos) then c.pos = Vector(c.pos[1] or 0, c.pos[2] or 0, c.pos[3] or 0) end
			if istable(c.ang) then c.ang = Angle(c.ang[1] or 0, c.ang[2] or 0, c.ang[3] or 0) end
			out.items[id] = c
		end
	end

	for model, p in pairs(raw.profiles or {}) do
		if isstring(model) and istable(p) then out.profiles[model] = p end
	end

	return out
end

if CLIENT then
	local function apply(raw)
		A.Overrides = A.UnpackOverrides(raw)
		A.Rebuild()
	end

	MRP.Sync.OnChange(A.SyncKey, "MRP_Accessories.Catalog", apply)

	local cur = MRP.Sync.Get(A.SyncKey)
	if cur then A.Overrides = A.UnpackOverrides(cur) end
end

A.Rebuild()










A.GasMasks = A.GasMasks or { gasmask = true }

if CLIENT then
	function A.WearsGasMask(ply)
		if not IsValid(ply) then return false end

		local set = A.Worn and A.Worn[ply]
		for _, e in ipairs(set and set.entries or {}) do
			if A.GasMasks[e.id] then return true end
		end
		return false
	end
end


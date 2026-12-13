-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_apply.lua




















 
MRP_Char.BodySlots = { haut = { "corps_torse" }, bas = { "corps_jambes", "corps_pieds" } }
MRP_Char.NoDraw = "models/mrp/character/mrp_nodraw"

 
function MRP_Char.HasBody(sex, slot)
	local cat = MRP_Char.Catalog[sex]
	local cs = MRP_Char.BodySlots[slot] and MRP_Char.BodySlots[slot][1]
	return cat and cs and cat.slots[cs] and cat.slots[cs].pieces[cs] ~= nil or false
end

 
function MRP_Char.CanBeBare(sex, slot)
	if not MRP_Char.BodySlots[slot] or not MRP_Char.HasBody(sex, slot) then return false end
	local allow = MRP.Settings and MRP.Settings.Get("mrp_character", "allow_undress")
	return allow ~= false
end

 
 
 













MRP_Char.TintPrefix = "!mrpct_"

 
function MRP_Char.LayerTexture(it, k, tone)
	local cat = MRP_Char.Catalog[it.sex]
	local piece = cat and cat.slots[it.slot] and cat.slots[it.slot].pieces[it.piece]
	local layer = piece and piece.layers[k]
	local c = layer and (layer.colors[it.color] or layer.colors[1])
	return c and c[tone] or nil
end

local ONE_ZONE = { 0xC8C8C8 }

 
function MRP_Char.LayerZones(it, k, tone)
	local path = MRP_Char.LayerTexture(it, k, tone)
	local n = path and MRP_Char.Neutral and MRP_Char.Neutral[path]
	return n and n.zones or ONE_ZONE
end

 
function MRP_Char.TintName(id, k, tone, colors, nz)
	local parts = {}
	for z = 1, nz do
		local c = tonumber(colors[z])
		parts[z] = c and ("%06x"):format(bit.band(math.floor(c), 0xFFFFFF)) or "x"
	end
	return ("!mrpct_v9_%d_%d_%s_%s"):format(id, k, tone, table.concat(parts, "-"))
end

 
function MRP_Char.LayerCount(it)
	local cat = MRP_Char.Catalog[it.sex]
	local piece = cat and cat.slots[it.slot] and cat.slots[it.slot].pieces[it.piece]
	return piece and #piece.layers or 0
end











MRP_Char.InnerTops = {
	 
	 
	 
	m = {},
	f = {},
}
MRP_Char.InnerLayer = 2
 
 
MRP_Char.InnerArms = { m = {}, f = {} }

 
function MRP_Char.InnerTop(sex, piece)
	local t = piece and MRP_Char.InnerTops[sex]
	return t and t[piece] or nil
end

 
function MRP_Char.TakesUnder(sex, piece)
	local cat = MRP_Char.Catalog[sex]
	if not piece or not cat then return false end
	if table.HasValue(cat.openTops or {}, piece) then return true end
	return MRP_Char.InnerTop(sex, piece) ~= nil and next(cat.slots.dessous and cat.slots.dessous.pieces or {}) ~= nil
end

local function family(name)
	return (name:gsub("__.*$", ""):gsub("_%d+$", ""):gsub("_[bw]$", ""))
end

 
 
 
 
 
 
 
 
 
function MRP_Char.Resolve(face, outfit, all, tints, toneFace)
	if MRP_Char.UseC3 then MRP_Char.UseC3() end       
	local f = MRP_Char.Faces[face]
	if not f then return nil end
	local cat = MRP_Char.Catalog[f.sex]
	local fm = MRP_Char.FaceMat[face]
	 
	 
	local tf = toneFace and MRP_Char.Faces[toneFace]
	if not tf or tf.sex ~= f.sex or tf.model ~= f.model then tf = f end
	local tone = tf.dark and "b" or "w"
	outfit = outfit or {}

	local chosen = {}
	for _, slot in ipairs(MRP_Char.Slots) do
		local bare = tonumber(outfit[slot]) == 0 and MRP_Char.CanBeBare(f.sex, slot)
		local it = not bare and MRP_Char.Item(outfit[slot], all) or nil
		if it and (it.sex ~= f.sex or it.slot ~= slot) then it = nil end
		if not it and not bare and MRP_Char.Required[slot] then it = MRP_Char.BaseItem(f.sex, slot) end
		chosen[slot] = it
	end

	 
	local basPiece = chosen.bas and cat.slots.bas.pieces[chosen.bas.piece]
	local fixed = basPiece and basPiece.chaussures

	 
	local top = chosen.haut and chosen.haut.piece
	local inner = MRP_Char.InnerTop(f.sex, top)
	local open = top and table.HasValue(cat.openTops, top)
	if chosen.dessous and not MRP_Char.TakesUnder(f.sex, top) then chosen.dessous = nil end
	 
	 
	 
	if not chosen.dessous and (open or inner == "remplace") and MRP_Char.TakesUnder(f.sex, top) then
		chosen.dessous = MRP_Char.BaseItem(f.sex, "dessous")
	end
	 
	local hideInner = inner and chosen.dessous and MRP_Char.InnerLayer or nil

	 
	local shownPiece = {}
	for slot, it in pairs(chosen) do shownPiece[slot] = it.piece end
	if fixed and fixed.bas then shownPiece.bas = fixed.bas end

	local res = { model = f.model, bodygroups = {}, sub = {}, nmat = fm.nmat, shown = chosen }
	for _, slot in ipairs(MRP_Char.Slots) do
		local sdef = cat.slots[slot]
		local pname = shownPiece[slot]
		local piece = pname and sdef.pieces[pname]
		res.bodygroups[sdef.bodygroup] = piece and piece.index or 0
		if piece then
			local it = chosen[slot]
			for k, layer in ipairs(piece.layers) do
				 
				 
				local c = layer.colors[it.color] or layer.colors[1]
				local mat = fm[slot .. "_" .. k]
				local tint = tints and tints[it.id] and tints[it.id][k]
				if mat and slot == "haut" and k == hideInner then
					res.sub[mat] = MRP_Char.NoDraw
				elseif c and mat then
					res.sub[mat] = istable(tint) and next(tint)
						and MRP_Char.TintName(it.id, k, tone, tint, #MRP_Char.LayerZones(it, k, tone)) or c[tone]
				end
			end
		end
	end

	 
	local sshoe = cat.slots.chaussures
	if sshoe then
		local shoe = fixed and sshoe.pieces[fixed.piece]
		res.bodygroups[sshoe.bodygroup] = shoe and shoe.index or 0
		local layer = shoe and shoe.layers[1]
		local c = layer and (layer.colors[fixed.color] or layer.colors[1])
		if c and fm.chaussures_1 then res.sub[fm.chaussures_1] = c[tone] end
	end
	 
	if fixed and fixed.sansPied then
		for key, i in pairs(fm) do
			if isstring(key) and key:sub(1, 10) == "peau_pied_" then res.sub[i] = MRP_Char.NoDraw end
		end
	end

	 
	 
	local mains = cat.slots.mains
	local want = top and cat.handsForTop[top]
	if hideInner and MRP_Char.InnerArms[f.sex] and MRP_Char.InnerArms[f.sex][top] then want = MRP_Char.InnerArms[f.sex][top] end
	local idx = 0
	if want and want ~= "" then
		for pname, p in pairs(mains.pieces) do
			if family(pname) == family(want) then idx = p.index break end
		end
	elseif not top and not MRP_Char.HasBody(f.sex, "haut") then
		for pname, p in pairs(mains.pieces) do
			if pname:match("^hands") or pname:match("^female_hands") then idx = p.index break end
		end
	end
	 
	 
	res.bodygroups[mains.bodygroup] = idx

	 
	for slot, parts in pairs(MRP_Char.BodySlots) do
		for _, cs in ipairs(parts) do
			local sdef = cat.slots[cs]
			local p = sdef and sdef.pieces[cs]
			if p then res.bodygroups[sdef.bodygroup] = chosen[slot] and 0 or p.index end
		end
	end
	 
	 
	 
	local wd = cat.slots.corps_taille
	if wd and wd.pieces.corps_taille then
		local gap = chosen.haut and chosen.bas and cat.gaps
			and cat.gaps[chosen.haut.piece .. "|" .. chosen.bas.piece]
		res.bodygroups[wd.bodygroup] = gap and wd.pieces.corps_taille.index or 0
	end
	 
	 
	if f.teteBG then
		res.bodygroups[f.teteBG] = f.tete
		if tf.mainsRemap then
			local mb = cat.slots.mains.bodygroup
			res.bodygroups[mb] = tf.mainsRemap[res.bodygroups[mb]] or res.bodygroups[mb]
		end
	end
	for i, mat in pairs(tf.skins or {}) do
		if res.sub[i] == nil then res.sub[i] = mat end
	end
	return res
end

 
 
 
 
 
 
 
function MRP_Char.ToneFace(ent, face)
	local t = hook.Run("MRP_Char.Teint", ent, face)
	local f, tf = MRP_Char.Faces[face], isstring(t) and MRP_Char.Faces[t]
	return (f and tf and tf.sex == f.sex) and t or face
end

function MRP_Char.Apply(ent, face, outfit, all, tints)
	if not IsValid(ent) then return false end
	local r = MRP_Char.Resolve(face, outfit, all, tints, MRP_Char.ToneFace(ent, face))
	if not r then return false end
	 
	 
	hook.Run("MRP_Char.Habille", ent, face, r)
	if ent:GetModel() ~= r.model then ent:SetModel(r.model) end
	for i = 0, r.nmat - 1 do
		local want = r.sub[i] or ""
		if CLIENT and want:sub(1, 7) == MRP_Char.TintPrefix then MRP_Char.EnsureTint(want) end
		if ent:GetSubMaterial(i) ~= want then ent:SetSubMaterial(i, want) end
	end
	for bg, idx in pairs(r.bodygroups) do
		if ent:GetBodygroup(bg) ~= idx then ent:SetBodygroup(bg, idx) end
	end
	return true, r
end

 
 
 
function MRP_Char.CanDressKind(kind)
	return istable(kind) and kind.category == "npc" and istable(kind.look) and kind.look.policy == "player"
		and kind.id ~= "vendor." .. tostring(MRP_Char.VendorType or "clothes")
end

if CLIENT then
	hook.Add("MRP.Pose.CanDress", "MRP_Char", function(_, kind)
		if MRP_Char.CanDressKind(kind) then return true end
	end)
end


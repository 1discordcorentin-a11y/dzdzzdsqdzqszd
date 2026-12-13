-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_c3.lua

















local function skinMaterial(name)
	return name:find("^mrp_peau_") ~= nil or name:find("^mrp_sousvet_") ~= nil
end

function MRP_Char.UseC3()
	 
	 
	 
	local C3 = hook.Run("MRP_Char.ModeleUnique", MRP_Char.C3) or MRP_Char.C3
	if not C3 or not MRP_Char.Faces then return end
	MRP_Char.FaceMat = MRP_Char.FaceMat or {}
	for id, f in pairs(MRP_Char.Faces) do
		local S = C3[f.sex]
		 
		 
		if S and S.visages[id] and f.c3 ~= S.model then
			f.legacyModel = f.legacyModel or f.model
			f.model = S.model
			f.tete, f.teteBG = S.visages[id], S.tete
			f.skins = {}
			local fm = { nmat = S.nmat }
			for name, i in pairs(S.mats) do
				local own = name:gsub("_" .. S.base .. "_", "_" .. id .. "_")
				if skinMaterial(name) then f.skins[i] = "models/mrp/character/" .. own end
				fm[own:sub(5)] = i
			end
			MRP_Char.FaceMat[id] = fm
			f.mainsRemap = (S.hands1 and not f.dark) and { [1] = S.hands1 } or nil
			f.heads = S.tetes[id]
			f.c3 = S.model
		end
		 
		 
		if f.c3 then
			f.c3seen = f.c3seen or {}
			f.c3seen[string.lower(f.c3)] = true
		end
	end
end

 
 
 
 
 
 
 

local legacyUniform     

 
function MRP_Char.UniformLegacy(model)
	if not MRP_Char.Uniformes then return nil end
	if not legacyUniform then
		legacyUniform = {}
		for m, U in pairs(MRP_Char.Uniformes) do
			for old, face in pairs(U.ancien or {}) do legacyUniform[old] = { model = m, face = face } end
		end
	end
	return legacyUniform[string.lower(model or "")]
end

 
function MRP_Char.UniformOf(model)
	return MRP_Char.Uniformes and MRP_Char.Uniformes[string.lower(model or "")] or nil
end

 
 
 
 
function MRP_Char.ApplyUniformFace(ent, face)
	local U = IsValid(ent) and MRP_Char.UniformOf(ent:GetModel())
	if not U or not U.faces[face] then return false end
	ent:SetBodygroup(U.visage, U.faces[face])
	 
	local tone = MRP_Char.ToneFace and MRP_Char.ToneFace(ent, face) or face
	for idx, mats in pairs(U.peau or {}) do ent:SetSubMaterial(idx, mats[tone] or mats[face] or "") end
	 
	 
	for _, f in ipairs(U.coiffe or {}) do
		local id = ent:GetFlexIDByName("coiffe_" .. f)
		if id then ent:SetFlexWeight(id, f == face and 1 or 0) end
	end
	return true
end

 
 
function MRP_Char.FaceOfEntity(ent)
	if not IsValid(ent) then return nil end
	local model = ent:GetModel()
	local old = MRP_Char.UniformLegacy(model)
	if old then return old.face end
	local U = MRP_Char.UniformOf(model)
	if U then
		local opt = ent:GetBodygroup(U.visage)
		for id, o in pairs(U.faces) do if o == opt then return id end end
		return nil
	end
	return MRP_Char.FaceOfLook(model, function(bg) return ent:GetBodygroup(bg) end)
end

 
 
 
 
function MRP_Char.FaceOfLook(model, bodygroup)
	model = isstring(model) and string.lower(model) or nil
	if not model then return nil end
	MRP_Char.UseC3()
	local function option(bg)
		if isfunction(bodygroup) then return bodygroup(bg) end
		if istable(bodygroup) then return tonumber(bodygroup[bg] or bodygroup[tostring(bg)]) or 0 end
		return 0
	end
	for id, f in pairs(MRP_Char.Faces) do
		if isstring(f.legacyModel) and string.lower(f.legacyModel) == model then return id end
	end
	for id, f in pairs(MRP_Char.Faces) do
		if (isstring(f.model) and string.lower(f.model) == model) or (f.c3seen and f.c3seen[model]) then
			if not f.teteBG or option(f.teteBG) == f.tete then return id end
		end
	end
end

if CLIENT then
	







	local suivis = MRP_Char.CoiffeSuivis or setmetatable({}, { __mode = "k" })
	MRP_Char.CoiffeSuivis = suivis
	local ids = {}       

	local function poser(ent)
		local model = ent:GetModel()
		local U = MRP_Char.UniformOf(model)
		if not U or not U.coiffe then return false end
		local map = ids[model]
		if not map then
			map = {}
			for _, f in ipairs(U.coiffe) do map[f] = ent:GetFlexIDByName("coiffe_" .. f) end
			ids[model] = map
		end
		local opt, face = ent:GetBodygroup(U.visage), nil
		for f, o in pairs(U.faces) do if o == opt then face = f end end
		for f, id in pairs(map) do
			local w = f == face and 1 or 0
			if ent:GetFlexWeight(id) ~= w then ent:SetFlexWeight(id, w) end
		end
		return true
	end
	MRP_Char.PoserCoiffe = poser

	hook.Add("OnEntityCreated", "MRP_Char.Coiffe", function(ent)
		if IsValid(ent) and not ent:IsPlayer() then suivis[ent] = true end
	end)

	timer.Create("MRP_Char.Coiffe", 0.25, 0, function()
		if not MRP_Char.Uniformes then return end
		for _, p in player.Iterator() do
			if IsValid(p) then poser(p) end
		end
		for ent in pairs(suivis) do
			 
			 
			if not IsValid(ent) then
				suivis[ent] = nil
			elseif not poser(ent) then
				ent.mrpCoiffeEssais = (ent.mrpCoiffeEssais or 0) + 1
				if ent.mrpCoiffeEssais > 8 then suivis[ent] = nil end
			end
		end
	end)
end

MRP_Char.UseC3()


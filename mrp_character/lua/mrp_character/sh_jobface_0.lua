-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_jobface.lua



















MRP_Char.JobFace = MRP_Char.JobFace or {}
local JF = MRP_Char.JobFace

local texCache = {}     
local faceOfCache = {}  
local signatures        
local teamCache = {}    

 
 
 
 
 
function JF.Textures(model)
	model = string.lower(model or "")
	local hit = texCache[model]
	if hit ~= nil then return hit or nil end
	local f = file.Open(model, "rb", "GAME")
	if not f then texCache[model] = false return nil end
	local out = {}
	local ok = pcall(function()
		if f:Read(4) ~= "IDST" then error("pas un modèle") end
		f:Seek(204)
		local count, offset = f:ReadLong(), f:ReadLong()
		if count < 0 or count > 512 then error("en-tête invalide") end
		for i = 0, count - 1 do
			local base = offset + i * 64
			f:Seek(base)
			f:Seek(base + f:ReadLong())
			local chars = {}
			for _ = 1, 128 do
				local b = f:ReadByte()
				if not b or b == 0 then break end
				chars[#chars + 1] = string.char(b)
			end
			local name = string.lower(table.concat(chars)):match("([^/\\]+)$")
			if name then out[name] = true end
		end
	end)
	f:Close()
	texCache[model] = ok and out or false
	return ok and out or nil
end

local function buildSignatures()
	local seen, count = {}, {}
	if MRP_Char.UseC3 then MRP_Char.UseC3() end
	for id, face in pairs(MRP_Char.Faces or {}) do
		 
		 
		local t
		if face.heads then
			t = {}
			for _, name in ipairs(face.heads) do t[name] = true end
		else
			t = JF.Textures(face.model)
		end
		if t then
			seen[id] = t
			for name in pairs(t) do count[name] = (count[name] or 0) + 1 end
		end
	end
	signatures = {}
	for id, t in pairs(seen) do
		local sig = {}
		for name in pairs(t) do
			if count[name] == 1 and name:sub(1, 4) ~= "mrp_" then sig[name] = true end
		end
		if next(sig) then signatures[id] = sig end
	end
end

 
 
function JF.FaceOf(model)
	model = string.lower(model or "")
	local hit = faceOfCache[model]
	if hit ~= nil then return hit or nil end
	if not signatures then buildSignatures() end
	local t = JF.Textures(model)
	local best, bestN, tie = nil, 0, false
	if t then
		for id, sig in pairs(signatures) do
			local n = 0
			for name in pairs(sig) do if t[name] then n = n + 1 end end
			if n > bestN then best, bestN, tie = id, n, false
			elseif n == bestN and n > 0 then tie = true end
		end
	end
	if tie then best = nil end
	faceOfCache[model] = best or false
	return best
end

local function jobModels(job)
	if istable(job.model) then return job.model end
	if isstring(job.model) then return { job.model } end
	return {}
end

 
 
 
function JF.ForTeam(teamNr)
	local job = RPExtraTeams and RPExtraTeams[teamNr]
	if not job then return nil end
	local list = jobModels(job)
	local sig = table.concat(list, "|")
	local c = teamCache[teamNr]
	if c and c.sig == sig then return c end
	c = { faces = {}, models = #list, sig = sig }
	for _, m in ipairs(list) do
		 
		 
		local U = MRP_Char.UniformOf and MRP_Char.UniformOf(m)
		local old = not U and MRP_Char.UniformLegacy and MRP_Char.UniformLegacy(m)
		if U then
			for id in pairs(U.faces) do
				if not c.faces[id] then c.faces[id] = string.lower(m) end
			end
		elseif old then
			if not c.faces[old.face] then c.faces[old.face] = old.model end
		else
			local id = JF.FaceOf(m)
			if id and not c.faces[id] then c.faces[id] = m end
		end
	end
	teamCache[teamNr] = c
	return c
end

 
 
function JF.Missing(teamNr)
	local c = JF.ForTeam(teamNr)
	if not c then return {} end
	local out = {}
	for _, id in ipairs(MRP_Char.FaceOrder or {}) do
		if not c.faces[id] then out[#out + 1] = id end
	end
	return out
end

 
 
 
 
 
 
function JF.ModelFor(teamNr, face)
	local c = JF.ForTeam(teamNr)
	local f = MRP_Char.Faces and MRP_Char.Faces[face]
	if not c or not f or not next(c.faces) then return nil end
	if c.faces[face] then return c.faces[face], true, face end
	for pass = 1, 2 do
		for _, id in ipairs(MRP_Char.FaceOrder or {}) do
			local o = MRP_Char.Faces[id]
			if c.faces[id] and o.sex == f.sex and (pass == 2 or o.dark == f.dark) then
				return c.faces[id], false, id
			end
		end
	end
	return nil
end

 
 
 
 
 
 
function MRP_Char.IsCivil(ply, teamNr)
	local t = teamNr or ply:Team()
	local job = RPExtraTeams and RPExtraTeams[t]
	 
	local key = job and job.command and ("job_keep_" .. job.command)
	if key and MRP.Settings and MRP.Settings.Def("mrp_character", key) then
		local v = MRP.Settings.Get("mrp_character", key)
		if v ~= nil then return v == true end
	end
	 
	return not (job and job.mrpUniform)
end

 
 
 


















local parsed = {}    

function MRP_Char.JobOutfitKey(command) return "job_tenue_" .. command end

 
function MRP_Char.JobOutfitAll(teamNr)
	local job = RPExtraTeams and RPExtraTeams[teamNr]
	if not job or not isstring(job.command) or job.command == "" then return nil end
	local key = MRP_Char.JobOutfitKey(job.command)
	if not (MRP.Settings and MRP.Settings.Def("mrp_character", key)) then return nil end
	local raw = MRP.Settings.Get("mrp_character", key)
	if not isstring(raw) or raw == "" then return nil end
	if parsed[raw] == nil then parsed[raw] = util.JSONToTable(raw) or false end
	return parsed[raw] or nil
end

local function sexOfPlayer(ply)
	local face
	if SERVER then
		face = ply.mrpChar and ply.mrpChar.face
	elseif ply == LocalPlayer() then
		face = MRP_Char.Worn and MRP_Char.Worn.face
	end
	local f = face and MRP_Char.Faces and MRP_Char.Faces[face]
	return f and f.sex or nil
end

 
 
 
 
 
function MRP_Char.JobOutfit(ply, teamNr)
	if not IsValid(ply) then return nil end
	teamNr = teamNr or ply:Team()
	if not MRP_Char.IsCivil(ply, teamNr) then return nil end
	local all = MRP_Char.JobOutfitAll(teamNr)
	local sex = all and sexOfPlayer(ply)
	local d = sex and all[sex]
	if not istable(d) then return nil end
	local raw = d.tints
	if SERVER and MRP_Char.CleanOutfitData then d = MRP_Char.CleanOutfitData(d, sex) end
	if d then d.tints = MRP_Char.CleanJobTints(raw, d) end
	return d
end

 
 
 
 
function MRP_Char.CleanJobTints(tints, d)
	if not istable(tints) or not istable(d) then return nil end
	local out
	for _, slot in ipairs(MRP_Char.Slots) do
		local id = tonumber(d[slot])
		local it = id and MRP_Char.Item(id)
		local t = it and (tints[id] or tints[tostring(id)])
		if istable(t) then
			local n, layers = MRP_Char.LayerCount(it), nil
			for k, zones in pairs(t) do
				k = tonumber(k)
				if k and k >= 1 and k <= n and k == math.floor(k) and istable(zones) then
					local nz, z2 = #MRP_Char.LayerZones(it, k, "w"), nil
					for z, v in pairs(zones) do
						z, v = tonumber(z), tonumber(v)
						if z and v and z >= 1 and z <= nz and z == math.floor(z) then
							z2 = z2 or {}
							z2[z] = bit.band(math.floor(v), 0xFFFFFF)
						end
					end
					if z2 then layers = layers or {} layers[k] = z2 end
				end
			end
			if layers then out = out or {} out[it.id] = layers end
		end
	end
	return out
end

 
 
 
function MRP_Char.DressedTints(tints, imposed)
	if not istable(imposed) then return tints end
	local out = table.Copy(tints or {})
	local own = istable(imposed.tints) and imposed.tints or {}
	for _, slot in ipairs(MRP_Char.Slots) do
		local id = tonumber(imposed[slot])
		if id then out[id] = own[id] end
	end
	return out
end

 
function MRP_Char.KeepsOutfit(ply, teamNr)
	return MRP_Char.IsCivil(ply, teamNr) and MRP_Char.JobOutfit(ply, teamNr) == nil
end

 
 
 
 
function MRP_Char.DressedOutfit(outfit, imposed)
	if not istable(imposed) then return outfit end
	local out = table.Copy(outfit or {})
	for _, slot in ipairs(MRP_Char.Slots) do
		local id = tonumber(imposed[slot])
		if id then
			out[slot] = id
		elseif slot == "dessous" and tonumber(imposed.haut) then
			out[slot] = nil
		end
	end
	return out
end

if CLIENT then
	 
	 
	 
	 
	 
	 
	function JF.LookFor(teamNr)
		local w = MRP_Char.Worn
		if not w or not w.has or not w.face or not (MRP_Char.Faces or {})[w.face] then return nil end
		if MRP_Char.IsCivil(LocalPlayer(), teamNr) then
			local imposed = MRP_Char.JobOutfit(LocalPlayer(), teamNr)
			return { face = w.face, outfit = MRP_Char.DressedOutfit(w.outfit or {}, imposed), tints = MRP_Char.DressedTints(w.tints, imposed) }
		end
		local model, _, face = JF.ModelFor(teamNr, w.face)
		return model and { model = model, face = face } or nil
	end

	 
	 
	 
	 
	 
	 
	hook.Add("MRP.Look", "MRP_Char", function(ply, teamNr)
		if ply ~= LocalPlayer() then return end
		local l = JF.LookFor(teamNr or ply:Team())
		if not l then return end
		if l.model then
			local uni = MRP_Char.UniformOf and MRP_Char.UniformOf(l.model)
			return { key = l.model .. (uni and (":" .. tostring(l.face)) or ""), model = l.model, skin = 0,
				bodygroups = string.rep("0", 32),
				apply = uni and function(ent) MRP_Char.ApplyUniformFace(ent, l.face) end or nil }
		end
		local r = MRP_Char.Resolve(l.face, l.outfit, nil, l.tints)
		if not r then return end
		return {
			key = "char:" .. l.face .. ":" .. util.CRC(util.TableToJSON({ l.outfit, l.tints or {} }) or ""),
			model = r.model, skin = 0, bodygroups = string.rep("0", 32),
			apply = function(ent) MRP_Char.Apply(ent, l.face, l.outfit, nil, l.tints) end,
		}
	end)
end

 
function JF.Reset()
	texCache, faceOfCache, teamCache, signatures = {}, {}, {}, nil
end


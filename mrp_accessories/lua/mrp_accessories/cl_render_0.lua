-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/cl_render.lua






























local A = MRP_Accessories

 
A.Worn = A.Worn or {}
A.CatalogRev = (A.CatalogRev or 0) + 1

hook.Add("MRP_Accessories.CatalogChanged", "MRP_Accessories.Render", function()
	A.CatalogRev = A.CatalogRev + 1
end)

local cvShow = CreateClientConVar("mrp_accessories_show", "1", true, false,
	"Afficher les accessoires des autres joueurs (1) ou non (0)", 0, 1)
local cvDist = CreateClientConVar("mrp_accessories_distance", "1", true, false,
	"Part de la distance d'affichage du serveur (0.25 à 1)", 0.25, 1)

 
local SMALL_SLOTS = { eyes = true, neck = true, wrist_l = true, wrist_r = true }

 
 
 

local pool = {}

local function shared(model)
	local ent = pool[model]
	if IsValid(ent) then return ent end

	ent = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end

	ent:SetNoDraw(true)
	ent:DrawShadow(false)
	pool[model] = ent

	return ent
end

A.SharedModel = shared

 
for _, ent in pairs(A.Pool or {}) do if IsValid(ent) then ent:Remove() end end
A.Pool = pool

 
 
 

local DEFAULT_BASIS = { f = Vector(1, 0, 0), l = Vector(0, 1, 0), u = Vector(0, 0, 1) }

function A.Basis(bone)
	return A.Bases[bone] or DEFAULT_BASIS
end










A.Fit = file.Exists("mrp_accessories/cl_fit.lua", "LUA") and include("mrp_accessories/cl_fit.lua") or {}

 
function A.FitFor(face, id)
	local f = face and A.Fit[face]
	return f and f[id] or nil
end

 
 
local function faceOf(ent)
	if not (MRP_Char and MRP_Char.FaceOfEntity) then return nil end

	local face = MRP_Char.FaceOfEntity(ent)
	if not face then return nil end

	local U = MRP_Char.UniformOf and MRP_Char.UniformOf(ent:GetModel())
	local F = MRP_Char.Faces and MRP_Char.Faces[face]

	return face, U and U.visage or F and F.teteBG or nil
end

 
function A.CombineAdjust(a, b)
	local out = A.NeutralAdjust()

	for _, adj in ipairs({ a or false, b or false }) do
		if adj then
			out.f, out.l, out.u = out.f + (adj.f or 0), out.l + (adj.l or 0), out.u + (adj.u or 0)
			out.p, out.y, out.r = out.p + (adj.p or 0), out.y + (adj.y or 0), out.r + (adj.r or 0)
			out.s = out.s * (adj.s or 1)
		end
	end

	return out
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function A.ComposeLocal(item, adj)
	local pos = item.pos or Vector()
	local ang = item.ang or Angle()
	local s0 = item.scale or 1
	local c = item.pivot or Vector()

	adj = adj or A.NeutralAdjust()

	local M0 = Matrix()
	M0:SetAngles(ang)

	local P = M0 * (c * s0) + pos

	local b = A.Basis(item.bone)
	local d = b.f * adj.f + b.l * adj.l + b.u * adj.u

	local Bf = Matrix({
		{ b.f.x, b.l.x, b.u.x, 0 },
		{ b.f.y, b.l.y, b.u.y, 0 },
		{ b.f.z, b.l.z, b.u.z, 0 },
		{ 0, 0, 0, 1 },
	})

	local R = Matrix()
	R:SetAngles(Angle(adj.p, adj.y, adj.r))

	local Rf = Bf * R * Bf:GetTransposed() * M0
	local s = s0 * adj.s

	Rf:SetTranslation(P + d - Rf * (c * s))

	return Rf, s
end










local function scaleOf(ent)
	if ent:IsRagdoll() and MRP.Ragdoll and MRP.Ragdoll.ScaleOf then return MRP.Ragdoll.ScaleOf(ent) end
	return ent:GetModelScale() or 1
end

local function build(set, ent)
	local model = ent:GetModel() or ""
	local escale = scaleOf(ent)

	set.model, set.escale, set.rev = model, escale, A.CatalogRev
	set.bones = {}

	local face, faceBG = faceOf(ent)
	set.faceBG = faceBG
	set.faceOpt = faceBG and ent:GetBodygroup(faceBG) or nil

	for _, e in ipairs(set.entries) do
		local item = A.Get(e.id)

		 
		if item and e.override then item = setmetatable(e.override, { __index = item }) end

		e.item = item
		e.skip = not item or not item.model

		if item and item.model then
			e.small = SMALL_SLOTS[item.slot] == true
			e.bonemerge = item.bonemerge == true

			if not e.bonemerge then
				local adj = A.CombineAdjust(A.CombineAdjust(A.FitFor(face, e.id), A.Profile(model, item.slot)), e.adj)
				local lm, s = A.ComposeLocal(item, adj)

				e.lm = lm
				e.scale = s * escale
				e.sm = e.sm or Matrix()
				e.sm:Identity()
				e.sm:Scale(Vector(e.scale, e.scale, e.scale))
				e.bone = item.bone
			end
		end
	end
end

local W = Matrix()

local function removeMerged(set)
	for _, e in ipairs(set.entries or {}) do
		if IsValid(e.merged) then e.merged:Remove() end
		e.merged = nil
	end
end

A.RemoveMerged = removeMerged





function A.DrawSet(ent, set, detail, noMerge)
	if not set or not set.entries[1] then return end

	if set.model ~= ent:GetModel() or set.rev ~= A.CatalogRev or set.escale ~= scaleOf(ent)
		or (set.faceBG and ent:GetBodygroup(set.faceBG) ~= set.faceOpt) then
		build(set, ent)
	end

	for _, e in ipairs(set.entries) do
		if e.skip or (e.small and not detail) then continue end

		local item = e.item

		if e.bonemerge then
			if noMerge then continue end

			local m = e.merged
			if not IsValid(m) or m:GetParent() ~= ent then
				if IsValid(m) then m:Remove() end

				m = ClientsideModel(item.model, RENDERGROUP_OPAQUE)
				if not IsValid(m) then e.skip = true continue end

				m:SetNoDraw(true)
				m:SetParent(ent)
				m:AddEffects(EF_BONEMERGE)
				e.merged = m
			end

			m:SetSkin(e.skin or 0)
			m:DrawModel()

			continue
		end

		local bone = set.bones[e.bone]
		if bone == nil then
			bone = ent:LookupBone(e.bone) or false
			set.bones[e.bone] = bone
		end
		if not bone then continue end

		local bm = ent:GetBoneMatrix(bone)
		if not bm then continue end

		local c = shared(item.model)
		if not c then continue end

		W:Set(bm)
		W:Mul(e.lm)

		c:SetPos(W:GetTranslation())
		c:SetAngles(W:GetAngles())
		c:SetSkin(e.skin or 0)
		c:EnableMatrix("RenderMultiply", e.sm)

		 
		 
		c:InvalidateBoneCache()
		c:SetupBones()
		c:DrawModel()
	end
end

 
 
 

local drawDist2, detailDist2, enabled = 1800 ^ 2, 650 ^ 2, true
local nextRead = 0

local function readSettings()
	local now = RealTime()
	if now < nextRead then return end
	nextRead = now + 1

	local k = math.Clamp(cvDist:GetFloat(), 0.25, 1)

	enabled = A.Setting("enabled", true) ~= false
	drawDist2 = (A.Setting("draw_distance", 1800) * k) ^ 2
	detailDist2 = math.min(A.Setting("detail_distance", 650) * k, math.sqrt(drawDist2)) ^ 2
end

local SHADOW = STUDIO_SHADOWDEPTHTEXTURE or 0x40000000
local SSAO = STUDIO_SSAODEPTHTEXTURE or 0x80000000

 
 
local drawing = false

hook.Add("PostPlayerDraw", "MRP_Accessories.Draw", function(ply, flags)
	if drawing then return end

	local set = A.Worn[ply]
	if not set then return end

	if flags and bit.band(flags, SHADOW + SSAO) ~= 0 then return end

	readSettings()
	if not enabled then return end

	local isLocal = ply == LocalPlayer()
	if not isLocal and not cvShow:GetBool() then return end

	 
	if ply:GetColor().a < 20 or ply:GetNoDraw() then return end

	local d2 = EyePos():DistToSqr(ply:GetPos())
	if d2 > drawDist2 then return end

	drawing = true
	local ok, err = pcall(A.DrawSet, ply, set, isLocal or d2 < detailDist2)
	drawing = false

	if not ok then ErrorNoHalt("[mrp_accessories] " .. tostring(err) .. "\n") end
end)






hook.Add("MRP.RagdollPostDraw", "MRP_Accessories.Ragdoll", function(rag, flags)
	if flags and bit.band(flags, SHADOW + SSAO) ~= 0 then return end

	readSettings()
	if not enabled then return end

	local owner = MRP.Ragdoll.OwnerOf(rag)
	local set = owner and A.Worn[owner]
	if not set then return end

	local d2 = EyePos():DistToSqr(rag:GetPos())
	if d2 > drawDist2 then return end

	 
	rag.mrpAccSet = rag.mrpAccSet or { entries = {} }

	if rag.mrpAccSrc ~= set then
		rag.mrpAccSrc = set
		rag.mrpAccSet.entries = {}
		for i, e in ipairs(set.entries) do
			rag.mrpAccSet.entries[i] = { id = e.id, skin = e.skin, adj = e.adj }
		end
		rag.mrpAccSet.model = nil
	end

	local ok, err = pcall(A.DrawSet, rag, rag.mrpAccSet, d2 < detailDist2, true)
	if not ok then ErrorNoHalt("[mrp_accessories] " .. tostring(err) .. "\n") end
end)

 
function A.SetWorn(ply, entries)
	local old = A.Worn[ply]
	if old then removeMerged(old) end

	if not entries or not entries[1] then
		A.Worn[ply] = nil
		return
	end

	A.Worn[ply] = { entries = entries }
end

hook.Add("EntityRemoved", "MRP_Accessories.Cleanup", function(ent, fullUpdate)
	if fullUpdate then return end

	local set = A.Worn[ent]
	if set then
		removeMerged(set)
		A.Worn[ent] = nil
	end
end)

 
timer.Create("MRP_Accessories.Sweep", 30, 0, function()
	for ply, set in pairs(A.Worn) do
		if not IsValid(ply) then
			removeMerged(set)
			A.Worn[ply] = nil
		end
	end
end)


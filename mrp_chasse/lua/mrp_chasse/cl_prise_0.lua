-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_prise.lua
























local C = MRP_Chasse
C.Prise = C.Prise or {}
local P = C.Prise

P.Modele = "models/weapons/c_arms.mdl"

local DOIGTS = { "1", "2", "3", "4" }

 
local function lesOs(vm, s)
	local cache = vm.mrpPriseOs
	if cache and cache[s] then return cache[s] end
	local function id(n) return vm:LookupBone("ValveBiped.Bip01_" .. s .. "_" .. n) end
	local o = { bras = id("UpperArm"), avant = id("Forearm"), main = id("Hand"), doigts = {} }
	if not (o.bras and o.avant and o.main) then return nil end
	local tousDoigts = {}
	for k = 0, 4 do
		local chaine = {}
		for _, suf in ipairs({ "", "1", "2" }) do
			local b = id("Finger" .. k .. suf)
			if b then chaine[#chaine + 1] = b tousDoigts[#tousDoigts + 1] = b end
		end
		o.doigts[k] = chaine
	end
	o.sousMain = { o.main }
	for _, b in ipairs(tousDoigts) do o.sousMain[#o.sousMain + 1] = b end
	o.sousAvant = { o.avant }
	for _, b in ipairs(o.sousMain) do o.sousAvant[#o.sousAvant + 1] = b end
	o.sousBras = { o.bras }
	for _, b in ipairs(o.sousAvant) do o.sousBras[#o.sousBras + 1] = b end
	vm.mrpPriseOs = vm.mrpPriseOs or {}
	vm.mrpPriseOs[s] = o
	return o
end

 
local function tourner(vm, ids, pivot, a)
	local T = Matrix()
	T:Translate(pivot)
	T:Rotate(a)
	T:Translate(-pivot)
	for i = 1, #ids do
		local m = vm:GetBoneMatrix(ids[i])
		if m then vm:SetBoneMatrix(ids[i], T * m) end
	end
end

 
local function arc(a, b)
	a = a:GetNormalized()
	b = b:GetNormalized()
	local axe = a:Cross(b)
	local s = axe:Length()
	if s < 1e-5 then return nil end
	axe:Mul(1 / s)
	local r = Angle(0, 0, 0)
	r:RotateAroundAxis(axe, math.deg(math.atan2(s, a:Dot(b))))
	return r
end

local function pos(vm, id) local m = vm:GetBoneMatrix(id) return m and m:GetTranslation() end









local function bras(vm, s, c)
	local o = lesOs(vm, s)
	if not o then return end
	local S, E0, W0 = pos(vm, o.bras), pos(vm, o.avant), pos(vm, o.main)
	if not (S and E0 and W0) then return end
	local L1, L2 = S:Distance(E0), E0:Distance(W0)

	 
	local T = c.poignet
	local v = T - S
	local d = math.Clamp(v:Length(), math.abs(L1 - L2) + 0.01, L1 + L2 - 0.01)
	local u = v:GetNormalized()
	T = S + u * d
	local cosA = math.Clamp((L1 * L1 + d * d - L2 * L2) / (2 * L1 * d), -1, 1)
	local q = c.coude - u * c.coude:Dot(u)
	if q:LengthSqr() < 1e-6 then q = Vector(0, 0, -1) end
	q:Normalize()
	local E = S + u * (L1 * cosA) + q * (L1 * math.sqrt(1 - cosA * cosA))

	 
	local r = arc(E0 - S, E - S)
	if r then tourner(vm, o.sousBras, S, r) end
	local W1 = pos(vm, o.main)
	r = arc(W1 - E, T - E)
	if r then tourner(vm, o.sousAvant, E, r) end

	 
	 
	local mf, mh = vm:GetBoneMatrix(o.avant), vm:GetBoneMatrix(o.main)
	if mf and mh then
		local axe = (T - E):GetNormalized()
		local function plat(x) local p = x - axe * x:Dot(axe) return p:GetNormalized() end
		local a1, a2 = plat(mf:GetAngles():Up()), plat(c.ang:Up())
		local ang = math.deg(math.atan2(a1:Cross(a2):Dot(axe), a1:Dot(a2)))
		local rt = Angle(0, 0, 0)
		rt:RotateAroundAxis(axe, ang * 0.5)
		tourner(vm, o.sousAvant, E, rt)
		mh = vm:GetBoneMatrix(o.main)
	end

	 
	if mh then
		local cur = mh:GetAngles()
		local Mc, Mt = Matrix(), Matrix()
		Mc:SetAngles(cur)
		Mt:SetAngles(c.ang)
		local delta = Mt * Mc:GetInverseTR()
		tourner(vm, o.sousMain, T, delta:GetAngles())
	end

	 
	local ouv = c.doigts
	if ouv then
		local up = c.ang:Up()
		for k = 1, 4 do
			local chaine = o.doigts[k]
			for j = 1, #chaine do
				local deg = ouv[j] or 0
				if deg ~= 0 then
					local sub = {}
					for jj = j, #chaine do sub[#sub + 1] = chaine[jj] end
					local rr = Angle(0, 0, 0)
					rr:RotateAroundAxis(up, deg)
					tourner(vm, sub, pos(vm, chaine[j]), rr)
				end
			end
		end
		local pouce = c.pouce
		if pouce then
			local chaine = o.doigts[0]
			for j = 1, #chaine do
				local deg = pouce[j] or 0
				if deg ~= 0 then
					local m = vm:GetBoneMatrix(chaine[j])
					local sub = {}
					for jj = j, #chaine do sub[#sub + 1] = chaine[jj] end
					local rr = Angle(0, 0, 0)
					rr:RotateAroundAxis(m:GetAngles():Up(), deg)
					tourner(vm, sub, m:GetTranslation(), rr)
				end
			end
		end
	end
end








function P.Main(objPos, objAng, prise, gauche)
	local centre = LocalToWorld(prise.centre, angle_zero, objPos, objAng)
	local function dir(v) local w = LocalToWorld(v, angle_zero, vector_origin, objAng) return w:GetNormalized() end
	local up = dir(prise.phalanges)
	if gauche then up = -up end
	local f = dir(prise.doigts)
	f = (f - up * f:Dot(up)):GetNormalized()
	local ang = f:AngleEx(up)
	local poignet = centre - ang:Forward() * (prise.a or 3) - ang:Right() * (prise.b or 1)
	return poignet, ang
end

 
 
 
local function present(vm)
	local fn = vm.mrpPriseFn
	if not fn then return false end
	local cbs = vm.GetCallbacks and vm:GetCallbacks("BuildBonePositions")
	if not istable(cbs) then return vm.mrpPriseMdl == vm:GetModel() end
	for _, v in pairs(cbs) do
		if v == fn or (istable(v) and (v.Function == fn or v[1] == fn)) then return true end
	end
	return false
end

local function rappel(ent)
	if ent:GetModel() ~= P.Modele then return end
	local lp = LocalPlayer()
	local wep = IsValid(lp) and lp:GetActiveWeapon()
	if not (IsValid(wep) and wep.PriseMains) then return end
	local ok, cibles = pcall(wep.PriseMains, wep, ent)
	if not (ok and cibles) then return end
	if cibles.L then bras(ent, "L", cibles.L) end
	if cibles.R then bras(ent, "R", cibles.R) end
end

function P.Brancher(vm)
	if not IsValid(vm) or present(vm) then return end
	vm.mrpPriseMdl = vm:GetModel()
	vm.mrpPriseOs = nil
	vm.mrpPriseFn = function(ent) return rappel(ent) end
	vm.mrpPriseCb = vm:AddCallback("BuildBonePositions", vm.mrpPriseFn)
end

















function P.Visage(owner, point, decalage, angRel)
	local id = owner:LookupAttachment("eyes")
	local att = id and id > 0 and owner:GetAttachment(id)
	local yeux = att and att.Pos
	if not yeux then
		local b = owner:LookupBone("ValveBiped.Bip01_Head1")
		local m = b and owner:GetBoneMatrix(b)
		if not m then return nil end
		yeux = m:GetTranslation() + Vector(0, 0, 3)
	end
	local ea = owner:EyeAngles()
	local base = Angle(ea.p, ea.y, 0)
	local _, ang = LocalToWorld(vector_origin, angRel, vector_origin, base)
	local cible = LocalToWorld(decalage, angle_zero, yeux, base)
	return cible - LocalToWorld(point, angle_zero, vector_origin, ang), ang
end

function P.Monde(owner, milieu, angRel, aim, seule)
	local bl, br = owner:LookupBone("ValveBiped.Bip01_L_Hand"), owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local ml, mr = bl and owner:GetBoneMatrix(bl), br and owner:GetBoneMatrix(br)
	if not (ml and mr) then return nil end
	 
	local pl = ml:GetTranslation() + ml:GetAngles():Forward() * 3
	local pr = mr:GetTranslation() + mr:GetAngles():Forward() * 3
	local ea = owner:EyeAngles()
	local base = aim and Angle(ea.p, ea.y, 0) or Angle(0, ea.y, 0)
	local _, ang = LocalToWorld(vector_origin, angRel, vector_origin, base)
	 
	local tenu = seule == "R" and pr or (seule == "L" and pl) or (pl + pr) * 0.5
	local pos = tenu - LocalToWorld(milieu, angle_zero, vector_origin, ang)
	return pos, ang
end


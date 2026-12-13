-- oink.industries
-- lua source: addons/mrp_basket/lua/mrp_basket/cl_rendu.lua














local B = MRP_Basket
local C, G, Rg = B.Config, B.Geo, B.Regles
local E = { LIBRE = 0, ATTENTE = 1, TIR = 2, VOL = 3, FIN = 4 }
B.E = E
local EVT = { [0] = "sol", "cercle", "panneau", "poteau", "mur", "filet" }
local FPS = B.SimConst.FPS
local Q = 8

B.Cl = B.Cl or {}

local function etat(idx)
	local s = B.Cl[idx]
	if not s then
		s = { version = -1, etat = E.LIBRE, joueurs = {}, tour = 1, tirs = { 0, 0 }, paniers = { 0, 0 }, hist = { {}, {} },
			message = "", tir = -1 }
		B.Cl[idx] = s
	end
	return s
end
B.ClEtat = etat

 
 
 

local sonOk = {}
local function son(liste, wpos, vol, pitch)
	local path = istable(liste) and liste[math.random(#liste)] or liste
	if not path then return end
	if sonOk[path] == nil then sonOk[path] = file.Exists("sound/" .. path, "GAME") end
	if not sonOk[path] then return end
	sound.Play(path, wpos, 72, pitch or 100, math.Clamp(vol or 1, 0.05, 1))
end
B.Son = son

 
 
 

net.Receive("mrp_basket.Etat", function()
	local idx = net.ReadUInt(16)
	local s = etat(idx)
	local avant = s.etat
	s.version = net.ReadUInt(31)
	s.etat = net.ReadUInt(3)
	local p1, p2 = net.ReadEntity(), net.ReadEntity()
	s.joueurs = { IsValid(p1) and p1 or nil, IsValid(p2) and p2 or nil }
	s.solo = net.ReadBool()
	s.tour = net.ReadUInt(2)
	for j = 1, 2 do
		s.tirs[j] = net.ReadUInt(4)
		s.paniers[j] = net.ReadUInt(4)
		s.hist[j] = Rg.DeBits(net.ReadUInt(Rg.TIRS), s.tirs[j])
	end
	s.echeance = CurTime() + net.ReadFloat()
	local gagnant = net.ReadUInt(2)
	s.gagnant = gagnant > 0 and gagnant or nil
	local message = MRP.Net.ReadString(160)
	if message ~= s.message then
		s.message = message
		s.msgT = RealTime()
	end
	local tir = net.ReadUInt(16)
	if net.ReadBool() then
		local age = net.ReadFloat()
		local slot = net.ReadUInt(2)
		local panier = net.ReadBool()
		local n = net.ReadUInt(8)
		local frames = {}
		for i = 1, n do frames[i] = Vector(net.ReadInt(16) / Q, net.ReadInt(16) / Q, net.ReadInt(16) / Q) end
		local ne = net.ReadUInt(5)
		local evts = {}
		for i = 1, ne do evts[i] = { net.ReadUInt(10) / 100, EVT[net.ReadUInt(3)] or "sol", net.ReadUInt(10) } end
		 
		if tir ~= s.tir or not s.vol then
			s.vol = { t0 = RealTime() - age, frames = frames, evts = evts, panier = panier, slot = slot, ie = 1 }
			 
			while s.vol.evts[s.vol.ie] and s.vol.evts[s.vol.ie][1] < age - 0.1 do s.vol.ie = s.vol.ie + 1 end
			local tireur = s.joueurs[slot]
			if age < 0.5 and IsValid(tireur) and tireur ~= LocalPlayer() then
				tireur:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true)
			end
		end
	elseif s.etat ~= E.VOL then
		s.vol = nil
	end
	s.tir = tir
	hook.Run("MRP_Basket.Etat", idx, s, avant)
end)

 
 
 

local function csBallon()
	local cs = B.BallonCS
	if IsValid(cs) then return cs end
	 
	if not file.Exists(C.ModelBallon, "GAME") then return nil end
	cs = ClientsideModel(C.ModelBallon, RENDERGROUP_OTHER)
	if not IsValid(cs) then return nil end
	cs:SetNoDraw(true)
	B.BallonCS = cs
	return cs
end

local matSecours = Material("models/debug/debugwhite")

 
function B.DessinBallon(wpos, wang)
	local cs = csBallon()
	if cs then
		cs:SetPos(wpos)
		cs:SetAngles(wang or angle_zero)
		cs:SetupBones()
		cs:DrawModel()
		return
	end
	render.SetMaterial(matSecours)
	render.DrawSphere(wpos, G.BALL_R, 14, 10, B.Teintes.Ballon)
end

 
function B.MainDe(ply)
	if not IsValid(ply) then return nil end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		local a = ply:EyeAngles()
		local leve = B.Leve and B.Leve() or 0
		return ply:EyePos() + a:Forward() * (17 + leve * 3) + a:Right() * (4 - leve * 3) - a:Up() * (10 - leve * 7), a
	end
	local id = ply:LookupAttachment("anim_attachment_RH")
	if id and id > 0 then
		local at = ply:GetAttachment(id)
		if at then return at.Pos + ply:GetForward() * 4 + Vector(0, 0, 2), ply:GetAngles() end
	end
	return ply:GetPos() + ply:GetForward() * 14 + Vector(0, 0, 40), ply:GetAngles()
end

 
local function enVol(v, t)
	local f = v.frames
	local n = #f
	if n == 0 then return nil end
	local u = t * FPS
	local i = math.floor(u) + 1
	if i >= n then return f[n], vector_origin, true end
	local a, b = f[i], f[i + 1]
	local k = u - (i - 1)
	return a + (b - a) * k, (b - a) * FPS, false
end

local REPOS = Vector(15, 12, G.BALL_R)

local function dessinPanier(ent, s)
	local t
	local v = s.vol
	if v then
		t = RealTime() - v.t0
		local p, vel, fini = enVol(v, t)
		if p then
			 
			while v.evts[v.ie] and v.evts[v.ie][1] <= t do
				local e = v.evts[v.ie]
				v.ie = v.ie + 1
				local f = math.Clamp(e[3] / 300, 0.15, 1)
				local w = ent:LocalToWorld(p)
				if e[2] == "sol" or e[2] == "mur" then son(B.Sons.Sol, w, f, math.random(96, 108))
				elseif e[2] == "cercle" or e[2] == "poteau" then son(B.Sons.Cercle, w, f, math.random(98, 112))
				elseif e[2] == "panneau" then son(B.Sons.Panneau, w, f, math.random(92, 104))
				elseif e[2] == "filet" then son(B.Sons.Filet, w, 0.6, math.random(110, 125)) end
				if e[2] == "filet" then
					B.Filet(ent, vel, true)
					B.Gerbe(ent)
				elseif e[2] == "cercle" then
					B.Filet(ent, vel, false)
				end
			end
			 
			if not fini and vel:LengthSqr() > 1 then
				v.rot = (v.rot or 0) + FrameTime() * vel:Length() * 4.5
				v.axe = ent:LocalToWorld(vel:Cross(Vector(0, 0, 1)):GetNormalized()) - ent:GetPos()
			end
			local a = Angle(0, 0, 0)
			if v.axe then a:RotateAroundAxis(v.axe, -(v.rot or 0)) end
			B.DessinBallon(ent:LocalToWorld(p), a)
			return
		end
	end
	if s.etat == E.ATTENTE or s.etat == E.TIR then
		local p = s.joueurs[s.etat == E.ATTENTE and 1 or s.tour]
		if IsValid(p) and p:Alive() then
			if p == LocalPlayer() and B.Vise and not B.Vise(ent) then
				 
			else
				local pos, ang = B.MainDe(p)
				if pos then return B.DessinBallon(pos, ang) end
			end
		end
	end
	B.DessinBallon(ent:LocalToWorld(REPOS), ent:GetAngles())
end

hook.Add("PostDrawOpaqueRenderables", "MRP_Basket.Ballons", function(depth, sky)
	if depth or sky then return end
	local eye = EyePos()
	for idx, s in pairs(B.Cl) do
		local ent = Entity(idx)
		if IsValid(ent) and ent:GetClass() == C.Class and eye:DistToSqr(ent:GetPos()) < 3000 * 3000 then
			dessinPanier(ent, s)
		end
	end
end)

 
 
 
 
 

local TRAINEE_N, TRAINEE_PAS = 18, 0.014       
local TRAINEE_FIN = 0.35                        

local function trainee(ent, s)
	local v = s.vol
	if not v then return end
	local t = RealTime() - v.t0
	if t <= 0 then return end
	 
	if v.tContact == nil then
		v.tContact = v.evts[1] and v.evts[1][1] or false
	end
	local a = 1
	if v.tContact and t > v.tContact then
		a = 1 - (t - v.tContact) / TRAINEE_FIN
		if a <= 0 then return end
	end
	local pts = {}
	for k = 0, TRAINEE_N do
		local tk = t - k * TRAINEE_PAS
		if tk < 0 then break end
		local p, _, fini = enVol(v, tk)
		if not p or (fini and k == 0) then return end
		pts[#pts + 1] = ent:LocalToWorld(p)
	end
	local n = #pts
	if n < 2 then return end
	local B_ = MRP.Brand or {}
	local tete, queue = B_.Peach or color_white, B_.Coral or color_white
	render.SetColorMaterial()
	render.StartBeam(n)
	for i, p in ipairs(pts) do
		local u = (i - 1) / (n - 1)                   
		local c = Color(Lerp(u, tete.r, queue.r), Lerp(u, tete.g, queue.g), Lerp(u, tete.b, queue.b), 170 * a * (1 - u) ^ 1.4)
		render.AddBeam(p, G.BALL_R * 1.5 * (1 - u * 0.85), u, c)
	end
	render.EndBeam()
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Basket.Trainee", function(depth, sky)
	if depth or sky then return end
	local eye = EyePos()
	for idx, s in pairs(B.Cl) do
		if s.vol then
			local ent = Entity(idx)
			if IsValid(ent) and ent:GetClass() == C.Class and eye:DistToSqr(ent:GetPos()) < 3000 * 3000 then trainee(ent, s) end
		end
	end
end)

 
 
 
 
 
 

 
function B.Filet(ent, vel, panier)
	local A = ent.bskFilet
	if not panier and A and A.panier and RealTime() - A.t0 < 1.2 then return end     
	local d = vel and Vector(vel.x, vel.y, 0) or Vector(1, 0, 0)
	if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
	d:Normalize()
	ent.bskFilet = { t0 = RealTime(), panier = panier, dx = d.x, dy = d.y, amp = panier and 7 or 3 }
end

 
function B.Gerbe(ent)
	if not (MRP.Fx and MRP.Fx.Burst and MRP.Brand) then return end
	local pos = ent:LocalToWorld(Vector(G.RIM_X, 0, G.RIM_Z - 4))
	local up = ent:GetUp()
	MRP.Fx.Burst(pos, "eclats", { n = 10, force = 0.75, normale = up, couleur = MRP.Brand.Peach })
	MRP.Fx.Burst(pos, "eclats", { n = 10, force = 0.75, normale = up, couleur = MRP.Brand.Coral })
end

local ECHELLE_1, ANGLE_0 = Vector(1, 1, 1), Angle(0, 0, 0)

local function animerFilet(ent)
	local A = ent.bskFilet
	if not A then return end
	if A.os == nil then A.os = ent:LookupBone("filet") or false end
	if not A.os then
		ent.bskFilet = nil
		return
	end
	local u = RealTime() - A.t0
	if u > 1.8 then
		ent:ManipulateBoneScale(A.os, ECHELLE_1)
		ent:ManipulateBoneAngles(A.os, ANGLE_0)
		ent.bskFilet = nil
		return
	end
	 
	local e = 0
	if A.panier then
		e = u < 0.15 and (u / 0.15) or (math.exp(-(u - 0.15) * 4.5) * math.cos((u - 0.15) * 15))
		e = e * 0.3
	end
	ent:ManipulateBoneScale(A.os, Vector(1 - e * 0.25, 1 - e * 0.25, 1 + e))
	 
	local b = A.amp * math.exp(-u * 3) * math.sin(u * 11)
	ent:ManipulateBoneAngles(A.os, Angle(b * A.dx, 0, -b * A.dy))
end

 
 
 

 
local function dessinSecours(ent)
	local T = B.Teintes
	local a, p = ent:GetAngles(), ent:GetPos()
	render.SetMaterial(matSecours)
	render.DrawBox(p, a, Vector(-G.POLE_R, -G.POLE_R, 0), Vector(G.POLE_R, G.POLE_R, G.ARM_Z), T.Vert, T.Vert)
	render.DrawBox(p, a, Vector(-G.POLE_R, -G.POLE_R, G.ARM_Z - G.POLE_R), Vector(G.BX - G.BOARD_T, G.POLE_R, G.ARM_Z + G.POLE_R), T.Vert, T.Vert)
	render.DrawBox(p, a, Vector(G.BX - G.BOARD_T, -G.BOARD_W2, G.BOARD_Z0), Vector(G.BX, G.BOARD_W2, G.BOARD_Z1), T.Blanc, T.Blanc)
	render.SetColorMaterial()
	local prev
	for i = 0, 24 do
		local an = i / 24 * math.pi * 2
		local q = ent:LocalToWorld(Vector(G.RIM_X + math.cos(an) * G.RIM_R, math.sin(an) * G.RIM_R, G.RIM_Z))
		if prev then render.DrawBeam(prev, q, G.RIM_T * 2, 0, 1, T.Orange) end
		prev = q
	end
end

function B.Draw(ent)
	local ok = B.PanierOk
	if ok == nil then
		ok = file.Exists(C.ModelPanier, "GAME")
		B.PanierOk = ok
	end
	if ok and ent:GetModel() == C.ModelPanier then
		animerFilet(ent)
		ent:DrawModel()
	else
		dessinSecours(ent)
	end

	local idx = ent:EntIndex()
	local s = B.Cl[idx]
	if not s or s.version ~= ent:GetVersion() then
		if RealTime() > (B.ClAsk and B.ClAsk[idx] or 0) then
			B.ClAsk = B.ClAsk or {}
			B.ClAsk[idx] = RealTime() + 1.5
			net.Start("mrp_basket.Demande")
				net.WriteEntity(ent)
			net.SendToServer()
		end
	end
end

function B.ClInit(ent)
	ent:SetRenderBounds(Vector(-20, -40, -5), Vector(90, 40, 160))
	etat(ent:EntIndex())
	if B.Plaque then B.Plaque(ent) end
end

function B.ClRemove(ent, fullUpdate)
	if fullUpdate then return end
	B.Cl[ent:EntIndex()] = nil
end

 
if IsValid(B.BallonCS) then B.BallonCS:Remove() end
B.BallonCS, B.PanierOk = nil, nil


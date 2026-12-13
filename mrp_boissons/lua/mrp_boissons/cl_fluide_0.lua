-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/cl_fluide.lua



























local B = MRP_Boissons

local DRAW_DIST = 1600
local MAX_JETS = 5
local SAMPLE = 1 / 30

local LOOK = {
	pee = {
		core = Color(255, 214, 60, 200), glint = Color(255, 240, 150, 255),
		width0 = 0.55, width1 = 1.1, breakAt = 0.42, maxAge = 1.3,
		drop = 0.9, splash = Color(255, 220, 90), puddle = Color(230, 190, 40, 120),
	},
	vomit = {
		core = Color(170, 165, 55, 235), glint = Color(205, 195, 110, 255),
		width0 = 2.2, width1 = 3.6, breakAt = 0.3, maxAge = 1.0,
		drop = 2.2, splash = Color(160, 150, 50), puddle = Color(140, 135, 40, 160),
	},
}

local matRefract = Material("effects/water_warp01")
local matGlint = Material("sprites/light_glow02_add")
local matDrop = Material("effects/blood_core")
local matPuddle = Material("effects/splashwake1")
local matColor = Material("color")

 

 
local jets = {}
local puddles = {}    
local emitter

local function wantedKind(ply)
	if B.IsPeeing(ply) then return "pee" end
	if B.IsVomiting(ply) then return "vomit" end
end

 
 
 
 
 
local function sourceOf(ply, kind)
	if ply == LocalPlayer() and GetViewEntity() == ply and not ply:ShouldDrawLocalPlayer() then
		return B.JetOrigin(ply, kind)
	end
	if kind == "vomit" then
		local id = ply:LookupBone("ValveBiped.Bip01_Head1")
		local m = id and ply:GetBoneMatrix(id)
		if m then
			local fwd = Angle(0, ply:EyeAngles().y, 0):Forward()
			return m:GetTranslation() + fwd * 5 - Vector(0, 0, 3)
		end
	else
		local id = ply:LookupBone("ValveBiped.Bip01_Pelvis")
		local m = id and ply:GetBoneMatrix(id)
		if m then
			local fwd = Angle(0, ply:EyeAngles().y, 0):Forward()
			local s = ply:GetModelScale()
			return m:GetTranslation() + fwd * (6.5 * s) - Vector(0, 0, 2.5 * s)
		end
	end
	return B.JetOrigin(ply, kind)
end

 

local function getEmitter()
	if not emitter or not emitter:IsValid() then emitter = ParticleEmitter(vector_origin) end
	return emitter
end

local function splash(kind, pos, normal, look, budget)
	local em = getEmitter()
	if not em then return end
	for i = 1, budget do
		local p = em:Add(matDrop, pos + normal * 0.5)
		if p then
			local dir = (normal * math.Rand(0.6, 1.2) + VectorRand() * 0.8):GetNormalized()
			p:SetVelocity(dir * math.Rand(30, kind == "vomit" and 110 or 80))
			p:SetGravity(Vector(0, 0, -B.Gravity))
			p:SetDieTime(math.Rand(0.25, 0.55))
			p:SetStartAlpha(220)
			p:SetEndAlpha(0)
			local s = kind == "vomit" and math.Rand(0.8, 1.8) or math.Rand(0.35, 0.8)
			p:SetStartSize(s)
			p:SetEndSize(s * 0.4)
			p:SetColor(look.splash.r, look.splash.g, look.splash.b)
			p:SetCollide(true)
			p:SetBounce(0.25)
		end
	end
	 
	if math.random() < 0.35 then
		local p = em:Add("particle/particle_smokegrenade", pos + normal * 2)
		if p then
			p:SetVelocity(normal * 12 + VectorRand() * 6)
			p:SetDieTime(0.6)
			p:SetStartAlpha(kind == "vomit" and 30 or 18)
			p:SetEndAlpha(0)
			p:SetStartSize(2)
			p:SetEndSize(7)
			p:SetColor(look.splash.r, look.splash.g, look.splash.b)
			p:SetAirResistance(60)
		end
	end
end

local function addPuddle(pos, normal, look)
	if normal.z < 0.6 then return end
	 
	for _, pd in ipairs(puddles) do
		if pd.pos:DistToSqr(pos) < 100 then
			pd.size = math.min(pd.size + 0.35, 26)
			pd.born = CurTime()
			return
		end
	end
	if #puddles >= 14 then table.remove(puddles, 1) end
	puddles[#puddles + 1] = { pos = pos + normal * 0.3, normal = normal, born = CurTime(), size = 4, col = look.puddle }
end

 

local function stopSound(j)
	if j.sound then j.sound:Stop() j.sound = nil end
end

local trOut = {}
local trData = { output = trOut, mask = MASK_SHOT_HULL }








local SCAN = 0.1
local candidates, nextScan = {}, 0
local active, keep = {}, {}

local function nearer(a, b) return a.d < b.d end

 
local function mayJet(ply, now, vomitEnd)
	if ply:GetNW2Bool(B.NW_PEE, false) then return true end
	local t = now - ply:GetNW2Float(B.NW_VOMIT, -100)
	return t >= -1 and t <= vomitEnd
end

local function rescan(now)
	local vomitEnd = 0
	for _, start in ipairs(B.VomitSpurts) do vomitEnd = math.max(vomitEnd, start + B.VomitSpurtLen) end

	for ply in pairs(candidates) do candidates[ply] = nil end
	for _, ply in player.Iterator() do
		if mayJet(ply, now, vomitEnd) then candidates[ply] = true end
	end
end

hook.Add("Think", "MRP_Boissons.Jets", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local now = CurTime()
	local eye = EyePos()

	local rt = RealTime()
	if rt >= nextScan then
		nextScan = rt + SCAN
		rescan(now)
	end

	 
	local count = 0
	for ply in pairs(candidates) do
		if IsValid(ply) and not ply:IsDormant() and ply:Alive() then
			local kind = wantedKind(ply)
			local d = kind and ply:GetPos():DistToSqr(eye)
			if d and d < DRAW_DIST * DRAW_DIST then
				count = count + 1
				local a = active[count] or {}
				active[count] = a
				a.ply, a.kind, a.d = ply, kind, d
			end
		end
	end
	for i = #active, count + 1, -1 do active[i] = nil end
	if count > 1 then table.sort(active, nearer) end

	for ply in pairs(keep) do keep[ply] = nil end
	for i = 1, math.min(#active, MAX_JETS) do
		local a = active[i]
		local j = jets[a.ply]
		if not j or j.kind ~= a.kind then
			if j then stopSound(j) end
			j = { samples = {}, nextSample = 0, kind = a.kind }
			jets[a.ply] = j
		end
		keep[a.ply] = true

		if now >= j.nextSample then
			j.nextSample = now + SAMPLE
			local o = sourceOf(a.ply, a.kind)
			table.insert(j.samples, 1, { t = now, o = o, v = B.JetVelocity(a.ply, a.kind, now) })
		end

		if a.kind == "pee" then
			if not j.sound then
				j.sound = CreateSound(a.ply, B.Sounds.pee)
				j.sound:PlayEx(0.55, 100)
			end
			local left = math.Clamp(B.Bladder(a.ply) / 15, 0.3, 1)
			j.sound:ChangePitch(88 + 22 * left, 0.1)
			j.sound:ChangeVolume(0.25 + 0.35 * left, 0.1)
		end
	end

	 
	for ply, j in pairs(jets) do
		if not keep[ply] then
			stopSound(j)
			j.ended = j.ended or now
			if not IsValid(ply) or now - j.ended > LOOK[j.kind].maxAge then jets[ply] = nil end
		else
			j.ended = nil
		end
	end

	 
	for ply, j in pairs(jets) do
		local look = LOOK[j.kind]
		local s = j.samples
		while #s > 0 and now - s[#s].t > look.maxAge do s[#s] = nil end

		local pts, n = j.pts or {}, 0
		local hit
		local near = IsValid(ply) and ply:GetPos():DistToSqr(eye) < 700 * 700
		local prev
		for i = 1, #s do
			local smp = s[i]
			local p = B.JetPoint(smp.o, smp.v, now - smp.t)
			 
			if prev and (near or i % 3 == 0 or i == #s) then
				trData.start, trData.endpos, trData.filter = prev, p, ply
				util.TraceLine(trData)
				if trOut.Hit then
					n = n + 1
					pts[n] = { pos = trOut.HitPos, age = now - smp.t }
					hit = { pos = trOut.HitPos, normal = trOut.HitNormal }
					break
				end
			end
			if not prev or near or i % 3 == 0 then prev = p end
			n = n + 1
			pts[n] = { pos = p, age = now - smp.t }
		end
		for k = n + 1, #pts do pts[k] = nil end
		j.pts = pts

		if hit and not j.ended then
			j.splashAcc = (j.splashAcc or 0) + FrameTime() * (j.kind == "vomit" and 60 or 35)
			local budget = math.floor(j.splashAcc)
			if budget > 0 then
				j.splashAcc = j.splashAcc - budget
				splash(j.kind, hit.pos, hit.normal, look, math.min(budget, 4))
			end
			if (j.nextPuddle or 0) < now then
				j.nextPuddle = now + 0.25
				addPuddle(hit.pos, hit.normal, look)
			end
		end
	end
end)

 

local function drawJet(j)
	local pts = j.pts
	if not pts or #pts < 2 then return end
	local look = LOOK[j.kind]
	local now = RealTime()

	 
	local cut = #pts
	for i = 1, #pts do
		if pts[i].age > look.breakAt then cut = i break end
	end

	if cut >= 2 then
		local function ribbon(mat, col, widen)
			render.SetMaterial(mat)
			render.StartBeam(cut)
			for i = 1, cut do
				local f = (i - 1) / math.max(cut - 1, 1)
				local w = Lerp(f, look.width0, look.width1) * widen
				 
				w = w * (1 + 0.18 * math.sin(now * 23 + i * 1.7))
				render.AddBeam(pts[i].pos, w, f * 2 - now * 6, col)
			end
			render.EndBeam()
		end
		ribbon(matColor, look.core, 1)
		render.UpdateRefractTexture()
		ribbon(matRefract, color_white, 2.2)
	end

	 
	render.SetMaterial(matDrop)
	for i = cut, #pts do
		local p = pts[i]
		local jitter = Vector(math.sin(i * 12.9 + now * 7), math.cos(i * 7.3 + now * 5), 0) * (p.age * 2.2)
		render.DrawSprite(p.pos + jitter, look.drop, look.drop, look.core)
	end
	render.SetMaterial(matGlint)
	for i = 2, #pts, 3 do
		local a = 0.5 + 0.5 * math.sin(now * 19 + i * 2.1)
		local c = look.glint
		render.DrawSprite(pts[i].pos, look.drop * 2.2, look.drop * 2.2, Color(c.r, c.g, c.b, 90 * a))
	end
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Boissons.Jets", function(depth, sky)
	if depth or sky then return end

	for _, j in pairs(jets) do drawJet(j) end

	 
	local now = CurTime()
	if #puddles > 0 then
		render.SetMaterial(matPuddle)
		for i = #puddles, 1, -1 do
			local pd = puddles[i]
			local age = now - pd.born
			if age > 40 then
				table.remove(puddles, i)
			else
				local a = math.Clamp(1 - age / 40, 0, 1)
				local c = pd.col
				local grow = pd.size * (1 + math.min(age, 3) * 0.12)
				render.DrawQuadEasy(pd.pos, pd.normal, grow, grow, Color(c.r, c.g, c.b, c.a * a), (pd.born * 57) % 360)
			end
		end
	end
end)

 

hook.Add("RenderScreenspaceEffects", "MRP_Boissons.Arrose", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local untilT = lp:GetNW2Float(B.NW_SPLASHED, 0)
	local left = untilT - CurTime()
	if left <= 0 then return end
	local k = math.Clamp(left / B.SplashedTime, 0, 1)
	local vomit = lp:GetNW2String(B.NW_SPLASH_KIND, "pee") == "vomit"
	DrawMaterialOverlay("effects/water_warp01", 0.06 * k)
	DrawColorModify({
		["$pp_colour_addr"] = (vomit and 0.02 or 0.06) * k,
		["$pp_colour_addg"] = (vomit and 0.05 or 0.05) * k,
		["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = 0,
		["$pp_colour_contrast"] = 1,
		["$pp_colour_colour"] = 1 - 0.15 * k,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
end)

hook.Add("ShutDown", "MRP_Boissons.Jets", function()
	for _, j in pairs(jets) do stopSound(j) end
end)


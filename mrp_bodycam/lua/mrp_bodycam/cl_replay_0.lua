-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_replay.lua


















local B = MRP_Bodycam

local Replay = {}
Replay.__index = Replay
B.Replay = Replay

local band, Lerp, LerpVector, LerpAngle = bit.band, Lerp, LerpVector, LerpAngle

 
 
 

 
 
function Replay.Load(data)
	local f, why = B.ReadFile(data)
	if not f then return nil, why end

	local self = setmetatable({
		head = f,
		frames = {},
		events = {},
		models = {},     
		weapons = {},    
		ragdolls = {},   
		cursor = 1,
		eventCursor = 1,
	}, Replay)

	for i, raw in ipairs(f.blocks) do
		local block, err = B.ReadBlock(raw, f.version)
		if not block then return nil, "bloc " .. i .. " : " .. tostring(err) end

		for _, fr in ipairs(block.frames) do
			fr.byIndex = {}
			for _, st in ipairs(fr.ents) do
				st.desc = block.descs[st.index]
				fr.byIndex[st.index] = st

				if st.flags and band(st.flags, B.Flag.WEARER) ~= 0 then
					self.wearer = self.wearer or st.index
				end
			end
			self.frames[#self.frames + 1] = fr
		end

		for _, ev in ipairs(block.events) do self.events[#self.events + 1] = ev end
	end

	if #self.frames == 0 then return nil, "enregistrement vide" end

	table.sort(self.events, function(a, b) return a.t < b.t end)

	self.first = self.frames[1].t
	self.duration = self.frames[#self.frames].t - self.first

	return self
end

function Replay:Duration() return self.duration end

 
function Replay:WallTime(ms)
	return self.head.wall + (self.head.wallMs + self.first + ms) / 1000
end

 
 
 

local function applyDesc(m, d)
	m.mrpDesc = d
	m:SetSkin(d.skin or 0)
	for g, v in pairs(d.bodygroups or {}) do m:SetBodygroup(g, v) end
	m:SetMaterial(d.material or "")
	m:SetSubMaterial()
	for i, sm in pairs(d.submaterials or {}) do m:SetSubMaterial(i, sm) end
	m:SetColor(d.color or color_white)

	 
	local pc = d.playerColor
	m.GetPlayerColor = pc and function() return pc end or nil
	m:SetRenderMode(d.color and d.color.a < 255 and RENDERMODE_TRANSCOLOR or RENDERMODE_NORMAL)
end

function Replay:Model(st)
	local d = st.desc
	local m = self.models[st.index]

	 
	if m and (not IsValid(m) or m.mrpModel ~= d.model) then
		if IsValid(m) then m:Remove() end
		m = nil
	end

	if not m then
		 
		 
		if not d.model or not file.Exists(d.model, "GAME") then return nil end

		m = ClientsideModel(d.model, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end

		m.mrpModel = d.model
		self.models[st.index] = m
	end

	if m.mrpDesc ~= d then applyDesc(m, d) end

	return m
end







function Replay:Weapon(index, owner, model)
	local w = self.weapons[index]

	if not model then
		if IsValid(w) then w.mrpShow = false end
		return
	end

	if w and (not IsValid(w) or w.mrpModel ~= model) then
		if IsValid(w) then w:Remove() end
		w = nil
	end

	if not w then
		if not file.Exists(model, "GAME") then return end

		w = ClientsideModel(model, RENDERGROUP_OPAQUE)
		if not IsValid(w) then return end

		w.mrpModel = model
		w:SetParent(owner)
		w:AddEffects(EF_BONEMERGE)
		w:SetNoDraw(true)
		self.weapons[index] = w
	end

	w.mrpShow = not owner:GetNoDraw()
end

 
function Replay:DrawWeapons()
	for _, w in pairs(self.weapons) do
		if IsValid(w) and w.mrpShow then
			local owner = w:GetParent()
			if IsValid(owner) then
				owner:SetupBones()
				w:DrawModel()
			end
		end
	end
end

 
 
 

 
function Replay:Locate(ms)
	local frames = self.frames
	local t = self.first + ms
	local i = math.Clamp(self.cursor, 1, #frames)

	while i > 1 and frames[i].t > t do i = i - 1 end
	while i < #frames and frames[i + 1].t <= t do i = i + 1 end

	self.cursor = i

	local a, b = frames[i], frames[i + 1]
	if not b or b.t <= a.t then return a, nil, 0 end

	return a, b, math.Clamp((t - a.t) / (b.t - a.t), 0, 1)
end

local function lerpCycle(c1, c2, k)
	if c2 < c1 then c2 = c2 + 1 end   
	return (c1 + (c2 - c1) * k) % 1
end

function Replay:Update(ms)
	local a, b, k = self:Locate(ms)
	local seen = {}

	for _, st in ipairs(a.ents) do
		local m = self:Model(st)

		if m then
			local nx = b and b.byIndex[st.index]
			if nx and nx.desc ~= st.desc and nx.desc.model ~= st.desc.model then nx = nil end

			seen[st.index] = true

			m:SetPos(nx and LerpVector(k, st.pos, nx.pos) or st.pos)
			m:SetAngles(nx and LerpAngle(k, st.ang, nx.ang) or st.ang)

			if st.seq then
				 
				 
				m:FrameAdvance(RealFrameTime())
				if m:GetSequence() ~= st.seq then m:ResetSequence(st.seq) end
				m:SetCycle(nx and nx.seq == st.seq and lerpCycle(st.cycle, nx.cycle, k) or st.cycle)
			end

			if st.pose then
				for p, name in ipairs(B.Pose) do
					local id = m:LookupPoseParameter(name)
					if id and id >= 0 then
						local v = st.pose[p]
						if nx and nx.pose then v = Lerp(k, v, nx.pose[p]) end
						local mn, mx = m:GetPoseParameterRange(id)
						m:SetPoseParameter(name, mn + v * (mx - mn))
					end
				end
			end

			m:InvalidateBoneCache()

			 
			 
			local dead = st.flags and band(st.flags, B.Flag.ALIVE) == 0
			m:SetNoDraw(dead or false)
			m.mrpVel = nx and (nx.pos - st.pos) / math.max((b.t - a.t) / 1000, 0.05) or m.mrpVel

			if st.desc.kind == B.Kind.PLAYER then
				self:Weapon(st.index, m, not dead and st.weapon or nil)
			end

			if st.index == self.wearer then
				self.wearerState = st
				self.wearerNext = nx
				self.wearerK = k
			end
		end
	end

	for index, m in pairs(self.models) do
		if not seen[index] and IsValid(m) then
			m:SetNoDraw(true)
			local w = self.weapons[index]
			if IsValid(w) then w.mrpShow = false end
		end
	end

	self.now = ms
end

 
 
 

 
 
 
 
function Replay:Camera()
	local st = self.wearerState
	local m = st and self.models[st.index]
	if not IsValid(m) then return nil end

	local eye = st.eye
	if self.wearerNext and self.wearerNext.eye then eye = LerpAngle(self.wearerK, st.eye, self.wearerNext.eye) end

	m:SetupBones()
	local bone = m:LookupBone(B.ChestBone)
	local mat = bone and m:GetBoneMatrix(bone)
	local pos = mat and LocalToWorld(B.ChestLocalPos, B.ChestLocalAng, mat:GetTranslation(), mat:GetAngles())
		or (m:GetPos() + Vector(0, 0, 50))

	local flat = Angle(0, eye.y, 0)
	return pos + flat:Up() * B.ViewUp + flat:Right() * B.ChestRight,
		Angle(eye.p * B.ChestPitch, eye.y + B.ChestYaw, 0)
end

 
function Replay:Center()
	local st = self.wearerState
	return st and st.pos or self.frames[1].ents[1].pos
end

 
 
 

 
 
function Replay:SeekSounds(ms)
	local t = self.first + ms

	for i = #self.ragdolls, 1, -1 do
		local r = self.ragdolls[i]
		if r.t > t then
			if IsValid(r.ent) then r.ent:Remove() end
			table.remove(self.ragdolls, i)
		end
	end
	local lo, hi = 1, #self.events + 1

	while lo < hi do
		local mid = math.floor((lo + hi) / 2)
		if self.events[mid].t <= t then lo = mid + 1 else hi = mid end
	end

	self.eventCursor = lo
end

 
function Replay:Sounds(ms)
	local t = self.first + ms
	local ev = self.events[self.eventCursor]

	while ev and ev.t <= t do
		if ev.type == B.Event.SOUND and ev.sound then
			sound.Play(ev.sound, ev.pos, math.Clamp(ev.level, 60, 140), math.Clamp(ev.pitch, 30, 255), ev.volume)
		elseif ev.type == B.Event.ANIM then
			self:Gesture(ev.ent, ev.event)
		elseif ev.type == B.Event.DEATH then
			self:Ragdoll(ev.ent, ev.t)
		end

		self.eventCursor = self.eventCursor + 1
		ev = self.events[self.eventCursor]
	end
end

 
 
 

 
 
local function holdType(m)
	local name = m:GetSequenceName(m:GetSequence()) or ""
	return string.match(name, "_([%a%d]+)$")
end

local GESTURE = {
	[PLAYERANIMEVENT_ATTACK_PRIMARY or 0] = "range_",
	[PLAYERANIMEVENT_RELOAD or 3] = "reload_",
}

local function muzzle(w)
	if not IsValid(w) then return end

	local id = w:LookupAttachment("muzzle")
	if not id or id <= 0 then id = w:LookupAttachment("1") end
	local att = id and id > 0 and w:GetAttachment(id)
	local pos = att and att.Pos or w:GetPos()

	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetAngles(att and att.Ang or w:GetAngles())
	ed:SetEntity(w)
	ed:SetAttachment(id or 1)
	ed:SetScale(1)
	util.Effect("MuzzleEffect", ed, true, true)

	local light = DynamicLight(w:EntIndex() + 4096)
	if light then
		light.pos = pos
		light.r, light.g, light.b = 255, 190, 110
		light.brightness = 3
		light.decay = 2500
		light.size = 220
		light.dietime = CurTime() + 0.06
	end
end

function Replay:Gesture(index, event)
	local m = self.models[index]
	if not IsValid(m) or m:GetNoDraw() then return end

	if event == (PLAYERANIMEVENT_ATTACK_PRIMARY or 0) then
		local w = self.weapons[index]
		if IsValid(w) and w.mrpShow then muzzle(w) end
	end

	local prefix = GESTURE[event]
	local ht = prefix and holdType(m)
	if not ht then return end

	local seq = m:LookupSequence(prefix .. ht)
	if seq and seq > 0 then
		pcall(m.AddVCDSequenceToGestureSlot, m, GESTURE_SLOT_ATTACK_AND_RELOAD, seq, 0, true)
	end
end

 
function Replay:Ragdoll(index, t)
	local m = self.models[index]
	if not IsValid(m) then return end

	local rag = ClientsideRagdoll(m:GetModel())
	if not IsValid(rag) then return end

	 
	 
	rag:SetNoDraw(false)
	rag:DrawShadow(true)

	local d = m.mrpDesc
	if d then
		rag:SetSkin(d.skin or 0)
		for g, v in pairs(d.bodygroups or {}) do rag:SetBodygroup(g, v) end
		for i, sm in pairs(d.submaterials or {}) do rag:SetSubMaterial(i, sm) end
		local pc = d.playerColor
		rag.GetPlayerColor = pc and function() return pc end or nil
	end

	m:SetupBones()
	local vel = m.mrpVel or vector_origin

	for i = 0, rag:GetPhysicsObjectCount() - 1 do
		local phys = rag:GetPhysicsObjectNum(i)
		local bone = rag:TranslatePhysBoneToBone(i)
		local mat = bone and m:GetBoneMatrix(bone)
		if IsValid(phys) and mat then
			phys:SetPos(mat:GetTranslation())
			phys:SetAngles(mat:GetAngles())
			phys:Wake()
			phys:SetVelocity(vel)
		end
	end

	m:SetNoDraw(true)
	local w = self.weapons[index]
	if IsValid(w) then w.mrpShow = false end

	self.ragdolls[#self.ragdolls + 1] = { ent = rag, t = t }
end

function Replay:Destroy()
	for _, r in ipairs(self.ragdolls) do if IsValid(r.ent) then r.ent:Remove() end end
	self.ragdolls = {}
	for _, m in pairs(self.weapons) do if IsValid(m) then m:Remove() end end
	for _, m in pairs(self.models) do if IsValid(m) then m:Remove() end end
	self.models, self.weapons = {}, {}
end


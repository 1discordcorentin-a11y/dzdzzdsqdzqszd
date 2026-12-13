-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/sh_reader.lua











local B = MRP_Bodycam

local byte, sub = string.byte, string.sub

local R = {}
R.__index = R

function B.Reader(data)
	return setmetatable({ data = data, pos = 1, len = #data, bad = false }, R)
end

function R:need(n)
	if self.bad or self.pos + n - 1 > self.len then
		self.bad = true
		return false
	end
	return true
end

function R:u8()
	if not self:need(1) then return 0 end
	local v = byte(self.data, self.pos)
	self.pos = self.pos + 1
	return v
end

function R:u16()
	if not self:need(2) then return 0 end
	local a, b = byte(self.data, self.pos, self.pos + 1)
	self.pos = self.pos + 2
	return a + b * 256
end

function R:u24()
	if not self:need(3) then return 0 end
	local a, b, c = byte(self.data, self.pos, self.pos + 2)
	self.pos = self.pos + 3
	return a + b * 256 + c * 65536
end

function R:s24()
	return self:u24() - 8388608
end

function R:u32()
	if not self:need(4) then return 0 end
	local a, b, c, d = byte(self.data, self.pos, self.pos + 3)
	self.pos = self.pos + 4
	return a + b * 256 + c * 65536 + d * 16777216
end

function R:raw(n)
	if not self:need(n) then return "" end
	local s = sub(self.data, self.pos, self.pos + n - 1)
	self.pos = self.pos + n
	return s
end

function R:str()
	return self:raw(self:u8())
end

function R:pos3()
	return Vector(self:s24() / 8, self:s24() / 8, self:s24() / 8)
end

function R:angle()
	return self:u16() * 360 / 65536
end

function R:ang()
	return Angle(self:angle(), self:angle(), self:angle())
end

 
 
 

 
 
 
function B.ReadFile(data)
	local r = B.Reader(data or "")

	if r:raw(#B.Magic) ~= B.Magic then return nil, "signature absente" end

	local version = r:u8()
	if version < 1 or version > B.FormatVersion then return nil, "version " .. version .. " inconnue" end

	local out = {
		version = version,
		sid64  = r:str(),
		nick   = r:str(),
		wall   = r:u32(),
		wallMs = r:u16(),
		rate   = r:u8(),
		radius = r:u16(),
		blocks = {},
	}

	local count = r:u32()
	if count > 100000 then return nil, "nombre de blocs aberrant" end

	for i = 1, count do
		local n = r:u32()
		out.blocks[i] = r:raw(n)
		if r.bad then return nil, "bloc " .. i .. " tronqué" end
	end

	return out
end

 
 
 

 
 
 
 
 
 
function B.ReadBlock(compressed, version, maxFrames)
	version = version or B.FormatVersion

	local raw = util.Decompress(compressed or "")
	if not raw or raw == "" then return nil, "décompression impossible" end

	local r = B.Reader(raw)
	local block = { start = r:u32(), strings = {}, descs = {}, frames = {}, events = {} }

	local function s(i) return i ~= 65535 and block.strings[i + 1] or nil end

	for i = 1, r:u16() do block.strings[i] = r:str() end

	for _ = 1, r:u16() do
		local d = {
			index = r:u16(),
			kind  = r:u8(),
		}
		d.model = s(r:u16())
		d.skin = r:u8()
		d.material = s(r:u16())
		d.color = Color(r:u8(), r:u8(), r:u8(), r:u8())

		d.bodygroups = {}
		for g = 1, r:u8() do d.bodygroups[g - 1] = r:u8() end

		if version >= 3 then
			d.submaterials = {}
			for _ = 1, r:u8() do
				local i = r:u8()
				d.submaterials[i] = s(r:u16())
			end
			if r:u8() == 1 then d.playerColor = Vector(r:u8() / 255, r:u8() / 255, r:u8() / 255) end
		end

		if d.kind == B.Kind.PLAYER then
			d.sid64 = r:str()
			d.nick = r:str()
		end

		block.descs[d.index] = d
	end

	for f = 1, r:u8() do
		if maxFrames and f > maxFrames then return block end

		local frame = { t = block.start + r:u16(), ents = {} }

		for e = 1, r:u8() do
			local index = r:u16()
			local d = block.descs[index]
			if not d then return nil, "entité " .. index .. " non décrite" end

			local st = { index = index, pos = r:pos3(), ang = r:ang() }

			if d.kind == B.Kind.PLAYER then
				st.seq = r:u16()
				st.cycle = r:u8() / 255
				st.flags = r:u8()
				st.pose = {}
				for p = 1, #B.Pose do st.pose[p] = r:u8() / 255 end
				st.eye = Angle(r:angle(), r:angle(), 0)
				st.weapon = s(r:u16())
				st.voiceRange = version >= 2 and r:u16() or 0
			elseif d.kind == B.Kind.NPC or version >= 3 then
				st.seq = r:u16()
				st.cycle = r:u8() / 255
			end

			frame.ents[e] = st
		end

		block.frames[f] = frame
	end

	for e = 1, r:u16() do
		local ev = { type = r:u8() }
		ev.t = block.start + r:u16()

		if ev.type == B.Event.SOUND then
			ev.sound = s(r:u16())
			ev.pos = r:pos3()
			ev.level = r:u8()
			ev.pitch = r:u8()
			ev.volume = r:u8() / 255
			ev.ent = r:u16()
		elseif ev.type == B.Event.ANIM then
			ev.ent = r:u16()
			ev.event = r:u8()
			ev.data = r:u16()
		elseif ev.type == B.Event.DEATH then
			ev.ent = r:u16()
		elseif ev.type == B.Event.RADIO then
			ev.on = r:u8() == 1
			ev.sid = r:str()
		else
			return nil, "événement " .. ev.type .. " inconnu"
		end

		block.events[e] = ev
	end

	if r.bad then return nil, "bloc tronqué" end
	if r.pos <= r.len then return nil, (r.len - r.pos + 1) .. " octets en trop" end

	return block
end

 
 
 

 
 
function B.ReadVoice(data)
	local r = B.Reader(data or "")

	if r:raw(5) ~= "MRPBV" then return nil, "signature absente" end
	if r:u8() ~= 1 then return nil, "version inconnue" end

	local out = { wall = r:u32(), wallMs = r:u16(), players = {} }

	for _ = 1, r:u16() do
		local sid = r:str()
		local count = r:u32()
		if count > 200000 then return nil, "nombre de paquets aberrant" end

		local list = {}
		for i = 1, count do
			local t = r:u32()
			list[i] = { t = t, data = r:raw(r:u16()) }
		end

		if r.bad then return nil, "fichier tronqué" end
		out.players[sid] = list
	end

	return out
end


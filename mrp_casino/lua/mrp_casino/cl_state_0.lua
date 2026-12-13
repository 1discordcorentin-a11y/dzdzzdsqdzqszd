-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_state.lua











local C = MRP_Casino

C.Me = C.Me or { loaded = false, chips = 0 }
C.Spins = C.Spins or {}
C.Tables = C.Tables or {}

net.Receive(C.NET.Wallet, function()
	local before = C.Me.chips
	C.Me.loaded = net.ReadBool()
	C.Me.chips = net.ReadDouble()
	hook.Run("MRP_Casino.Wallet", C.Me.chips, before)
end)

function C.Pot()
	local s = MRP.Sync.Get(C.SYNC_JACKPOT)
	return s and s.pot or 0
end

 
function C.SoundPath(name)
	local path = C.Sounds[name]
	if istable(path) then path = path[math.random(#path)] end
	return path
end

 
function C.Sound(name, ent, level, pitch, volume)
	local path = C.SoundPath(name)
	if not path then return end

	if IsValid(ent) then
		ent:EmitSound(path, level or 70, pitch or 100, volume or 1)
	else
		surface.PlaySound(path)
	end
end

 
 
 

net.Receive(C.NET.SlotSpin, function()
	local ent = net.ReadEntity()
	local bet = net.ReadUInt(32)
	local stops = {}
	for r = 1, C.Slot.REELS do stops[r] = net.ReadUInt(8) end
	local win = net.ReadDouble()
	local jackpot = net.ReadBool()

	if not IsValid(ent) then return end

	local prev = C.Spins[ent]

	C.Spins[ent] = {
		start = RealTime(),
		from = prev and prev.stops or { 1, 1, 1 },
		stops = stops,
		bet = bet,
		win = win,
		jackpot = jackpot,
	}

	hook.Run("MRP_Casino.Spin", ent, C.Spins[ent])
end)

 
 
 

net.Receive(C.NET.BJState, function()
	local ent = net.ReadEntity()
	local snap = MRP.Net.ReadTable(32000)
	if not IsValid(ent) or not istable(snap) then return end

	local prev = C.Tables[ent]
	snap.received = RealTime()
	 
	C.Tables[ent] = snap

	hook.Run("MRP_Casino.BJState", ent, snap, prev)
end)

hook.Add("EntityRemoved", "MRP_Casino.State", function(ent)
	C.Spins[ent] = nil
	C.Tables[ent] = nil
end)


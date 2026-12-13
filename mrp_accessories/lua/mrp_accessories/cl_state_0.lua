-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/cl_state.lua








local A = MRP_Accessories








local HAT = "accessories_hat.png"

MRP.IconImage("hat", MRP.IconFile("hat", file.Exists("materials/modernlyrp/icons/" .. HAT, "GAME") and HAT or "user.png"))

local NET = {
	Open = "mrp_accessories.Open", Mine = "mrp_accessories.Mine",
	Worn = "mrp_accessories.Worn", WornAll = "mrp_accessories.WornAll",
	Buy = "mrp_accessories.Buy", Wear = "mrp_accessories.Wear",
	Remove = "mrp_accessories.Remove", Adjust = "mrp_accessories.Adjust",
	Ready = "mrp_accessories.Ready",
	AdminItem = "mrp_accessories.AdminItem", AdminProfile = "mrp_accessories.AdminProfile",
}
A.NET = NET

 
A.Mine = A.Mine or { loaded = false, free = false, character = false, owned = {}, adjust = {} }

local function readWorn()
	local ply = net.ReadPlayer()
	local n = net.ReadUInt(4)
	local entries = {}

	for i = 1, n do
		entries[i] = { id = net.ReadString(), skin = net.ReadUInt(6), adj = A.ReadAdjust() }
	end

	if IsValid(ply) then
		A.SetWorn(ply, entries)
		hook.Run("MRP_Accessories.WornChanged", ply)
	end
end

net.Receive(NET.Worn, readWorn)

net.Receive(NET.WornAll, function()
	for ply, set in pairs(A.Worn) do A.RemoveMerged(set) end
	A.Worn = {}

	for _ = 1, net.ReadUInt(8) do readWorn() end
end)

net.Receive(NET.Mine, function()
	local mine = { owned = {}, adjust = {} }

	mine.loaded = net.ReadBool()
	mine.free = net.ReadBool()
	mine.character = net.ReadBool()

	for _ = 1, net.ReadUInt(10) do mine.owned[net.ReadString()] = true end

	for _ = 1, net.ReadUInt(10) do
		local id = net.ReadString()
		mine.adjust[id] = A.ReadAdjust()
	end

	A.Mine = mine

	hook.Run("MRP_Accessories.MineChanged")
end)

net.Receive(NET.Open, function()
	local mode = net.ReadString()

	if mode == "close" then
		if A.CloseShop then A.CloseShop() end
		return
	end

	 
	if mode == "ended" then
		if A.IsShopOpen and A.IsShopOpen() then A.OpenShop("wardrobe") end
		return
	end

	if A.OpenShop then A.OpenShop(mode) end
end)

 
function A.MyWorn()
	local out = {}
	local set = A.Worn[LocalPlayer()]

	for _, e in ipairs(set and set.entries or {}) do
		local item = A.Get(e.id)
		if item then out[item.slot] = e end
	end

	return out
end

function A.IsOwned(id)
	return A.Mine.free or A.Mine.owned[id] == true
end

 
 
 
function A.CanWearHere(item, inShop)
	if not item then return false end
	if item.quick or inShop then return true end
	 
	if A.Setting("wardrobe", true) and A.IsOwned(item.id) then return true end

	return MRP.HasAccess(LocalPlayer(), A.PRIV_MANAGE) == true
end

 

function A.SendWear(id, skin)
	net.Start(NET.Wear)
		MRP.Net.WriteString(id, A.IdMax)
		net.WriteUInt(math.Clamp(skin or 0, 0, 63), 6)
	net.SendToServer()
end

function A.SendRemove(slot)
	local i = A.SlotIndex[slot]
	if not i then return end

	net.Start(NET.Remove)
		net.WriteUInt(i, 4)
	net.SendToServer()
end

function A.SendAdjust(id, adj)
	net.Start(NET.Adjust)
		MRP.Net.WriteString(id, A.IdMax)
		A.WriteAdjust(adj)
	net.SendToServer()
end

function A.SendBuy(id, currency, seen, skin)
	net.Start(NET.Buy)
		MRP.Net.WriteString(id, A.IdMax)
		net.WriteBool(currency == "gold")
		net.WriteUInt(math.max(0, math.floor(seen or 0)), 32)
		net.WriteUInt(math.Clamp(skin or 0, 0, 63), 6)
	net.SendToServer()
end








function A.BuyQueue(list)
	local q = { list = list, i = 0, at = 0 }
	A.Queue = q

	function q.next()
		if A.Queue ~= q then return end
		q.i, q.waiting = q.i + 1, false
		local e = q.list[q.i]
		if not e then A.Queue = nil return end

		A.SendBuy(e.id, "money", e.seen, e.skin)
		q.at = RealTime()
		timer.Create("MRP_Accessories.BuyQueue", 8, 1, function() if A.Queue == q then A.Queue = nil end end)
	end

	q.next()
end

hook.Add("MRP_Accessories.MineChanged", "MRP_Accessories.BuyQueue", function()
	local q = A.Queue
	local e = q and q.list[q.i]
	if not e or q.waiting or not A.IsOwned(e.id) then return end

	q.waiting = true
	timer.Simple(math.max(0, 1.05 - (RealTime() - q.at)), q.next)
end)

function A.SendAdminItem(id, data)
	net.Start(NET.AdminItem)
		MRP.Net.WriteString(id, A.IdMax)
		net.WriteBool(data == nil)
		if data ~= nil then MRP.Net.WriteTable(A.PackOverrides({ items = { [id] = data } }).items[id]) end
	net.SendToServer()
end

function A.SendAdminProfile(model, prof)
	net.Start(NET.AdminProfile)
		MRP.Net.WriteString(model, A.ModelMax)
		MRP.Net.WriteTable(prof or {})
	net.SendToServer()
end

 

 
 
 
 
 
local function ready()
	if util.NetworkStringToID(NET.Ready) == 0 then
		MsgC(Color(255, 179, 64), "[mrp_accessories] le serveur n'a pas charge la boutique d'accessoires.\n")
		return
	end

	net.Start(NET.Ready)
	net.SendToServer()
end

if IsValid(LocalPlayer()) then
	ready()
else
	hook.Add("InitPostEntity", "MRP_Accessories.Ready", ready)
end

concommand.Add("mrp_accessories_debug", function()
	local n, e = 0, 0
	for ply, set in pairs(A.Worn) do
		n = n + 1
		e = e + #set.entries
		print(("  %s : %s"):format(IsValid(ply) and ply:Nick() or "?", table.concat((function()
			local t = {}
			for _, x in ipairs(set.entries) do t[#t + 1] = x.id .. "#" .. x.skin end
			return t
		end)(), ", ")))
	end
	local pooled = 0
	for _, ent in pairs(A.Pool or {}) do if IsValid(ent) then pooled = pooled + 1 end end
	print(("[mrp_accessories] %d joueur(s) équipé(s), %d accessoire(s), %d modèle(s) partagé(s)"):format(n, e, pooled))
end)







local grad = {
	u = Material("vgui/gradient-u"), d = Material("vgui/gradient-d"),
	l = Material("vgui/gradient-l"), r = Material("vgui/gradient-r"),
}

local gasShown = 0
local breath, nextBreath = nil, 0

local function stopBreath()
	if breath then breath:Stop() end
end

hook.Add("HUDPaintBackground", "MRP_Accessories.GasMask", function()
	local ply = LocalPlayer()
	local on = IsValid(ply) and ply:Alive() and not ply:ShouldDrawLocalPlayer() and A.WearsGasMask(ply)

	gasShown = math.Approach(gasShown, on and 1 or 0, FrameTime() * 3)

	if on then
		local now = RealTime()
		if now >= nextBreath then
			nextBreath = now + 3.6
			breath = breath or CreateSound(ply, "player/breathe1.wav")
			breath:Stop()
			breath:PlayEx(0.22, 85)
		end
	elseif breath and breath:IsPlaying() then
		stopBreath()
		nextBreath = 0
	end

	if gasShown <= 0 then return end

	local w, h = ScrW(), ScrH()
	local bw, bh = w * 0.2, h * 0.24

	 
	for pass = 1, 2 do
		local k = pass == 1 and 1 or 0.45
		surface.SetDrawColor(MRP.Alpha(MRP.Color.OverlayInk, 235 * gasShown))
		surface.SetMaterial(grad.u) surface.DrawTexturedRect(0, 0, w, bh * k)
		surface.SetMaterial(grad.d) surface.DrawTexturedRect(0, h - bh * k, w, bh * k)
		surface.SetMaterial(grad.l) surface.DrawTexturedRect(0, 0, bw * k, h)
		surface.SetMaterial(grad.r) surface.DrawTexturedRect(w - bw * k, 0, bw * k, h)
	end
end)


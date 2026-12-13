-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_croupier.lua













local C = MRP_Casino

C.CroupierCl = C.CroupierCl or {}
local CC = C.CroupierCl

CC.OP = { TAKE = 1, LEAVE = 2, TIP = 3, GESTURE = 4 }

function C.IsCroupier(ply)
	ply = ply or LocalPlayer()
	if not IsValid(ply) then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.mrpCroupier == true
end

function CC.Of(ent)
	if not IsValid(ent) then return nil end
	local ply = ent:GetNW2Entity("mrp_casino.croupier")
	return IsValid(ply) and ply or nil
end

 
function CC.Holding(ent) return CC.Of(ent) == LocalPlayer() end

function CC.Send(op, ent, value)
	net.Start(C.NET.Croupier)
		net.WriteUInt(op, 3)
		net.WriteEntity(ent)
		net.WriteUInt(value or 0, 16)
	net.SendToServer()
end

function CC.Gesture(ent, gesture) CC.Send(CC.OP.GESTURE, ent, gesture) end
function CC.Tip(ent, value) CC.Send(CC.OP.TIP, ent, value) end

 
function C.CroupierActions(onHold)
	return {
		 
		 
		{ label = "Tenir la table", icon = "user", tone = "info",
		  visible = function(e) return C.IsCroupier() and not CC.Holding(e) end,
		  enabled = function(e) return not CC.Of(e) end,
		  why = function(e)
		      local who = CC.Of(e)
		      return IsValid(who) and (who:Nick() .. " tient déjà cette table") or nil
		  end,
		  onUse = function(e)
		      CC.Send(CC.OP.TAKE, e)
		       
		      CC.pendingOpen = { ent = e, until_ = RealTime() + 2, open = onHold }
		  end },
		{ label = "Reprendre le poste", icon = "eye",
		  visible = function(e) return CC.Holding(e) end,
		  onUse = function(e) if onHold then onHold(e) end end },
		{ label = "Lâcher la table", icon = "logout", tone = "warning",
		  visible = function(e) return CC.Holding(e) end,
		  onUse = function(e) CC.Send(CC.OP.LEAVE, e) end },
	}
end

hook.Add("Think", "MRP_Casino.CroupierOpen", function()
	local p = CC.pendingOpen
	if not p then return end
	if RealTime() > p.until_ or not IsValid(p.ent) then CC.pendingOpen = nil return end
	if CC.Holding(p.ent) then
		CC.pendingOpen = nil
		if p.open then p.open(p.ent) end
	end
end)

 
 
 

net.Receive(C.NET.Announce, function()
	local ent = net.ReadEntity()
	local text = MRP.Net.ReadString(120)
	local who = MRP.Net.ReadString(32)
	local tone = MRP.Net.ReadString(12)

	if text == "" then return end

	if IsValid(ent) and text:find("Rien ne va plus", 1, true) then C.Sound("Bell", ent, 70) end

	MRP.Notify({
		title = who ~= "" and ("Croupier " .. who) or "Casino",
		text = text,
		kind = tone ~= "" and tone or "info",
		icon = "user",
		life = 5,
		silent = true,
	})
end)


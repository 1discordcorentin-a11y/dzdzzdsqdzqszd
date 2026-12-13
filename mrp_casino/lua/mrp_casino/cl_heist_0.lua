-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_heist.lua











local C = MRP_Casino
local H = MRP_Heist
local CH = C.Heist

H.RegisterGameLook(CH.GAME_LOCK, { label = "CROCHETAGE", title = "Crocheter la porte de service", icon = "key",  grad = "Brand", tint = "Accent", unit = "Goupille" })
H.RegisterGameLook(CH.GAME_SAFE, { label = "COFFRE",     title = "Trouver la combinaison",       icon = "lock", grad = "Brand", tint = "Accent" })

 
 
 

local crew, crewChangedAt = nil, 0

net.Receive(CH.NET_CREW, function()
	if not net.ReadBool() then
		crew = nil
		return
	end

	local t = util.JSONToTable(net.ReadString() or "")
	if not istable(t) then return end

	if not crew or crew.safeOpen ~= t.safeOpen or crew.siren ~= t.siren or crew.clerkHeld ~= t.clerkHeld then
		crewChangedAt = CurTime()
	end

	crew = t
end)

local function public()
	return MRP.Sync and MRP.Sync.Get(CH.SYNC) or nil
end

local function isPolice()
	local ply = LocalPlayer()

	return ply.isCP ~= nil and ply:isCP()
end

 
 
 

local function countdown(at)
	return at and math.max(0, math.ceil(at - CurTime())) or 0
end






local function crewObjective(c)
	local use = MRP.Keys.Bind("+use")
	local o = {
		robber = true,
		header = "BRAQUAGE EN COURS",
		icon = "money",
		deadline = c.deadline,
		steps = 3,
		changedAt = crewChangedAt,
	}

	if c.safeOpen and c.filled then
		o.step = 3
		o.title = "La revente"
		o.goal = "Le coffre est vide : revendez les sacs au receleur avant la fin du temps. "
			.. "Abattu ou arrêté, le porteur perd son sac."
	elseif c.safeOpen then
		o.step = 2
		o.title = "Le butin"
		o.goal = ("Sac en main, tenez %s sur le coffre : une liasse à la fois. Puis revendez au receleur."):format(use)
	else
		o.step = 1
		o.title = "Le coffre"
		o.goal = ("Salle de comptage : %s sur le coffre pour chercher la combinaison. À plusieurs, chacun fait avancer la même (%d %%).")
			:format(use, math.floor((c.safeProgress or 0) * 100))
	end

	if c.how == "caisse" and not c.clerkHidden then
		local w = CH.Clerk()
		o.goal = o.goal .. (c.clerkHeld and (" Gardez " .. w.le .. " en joue.")
			or (" " .. w.Le .. " n'est plus tenu" .. w.e .. " en joue !"))
	end

	if c.filmed then o.goal = o.goal .. " Votre visage a été vu : vous serez recherché." end

	local pub = public()

	 
	if c.siren then
		o.tag = { text = "Alarme du coffre", color = MRP.Color.Danger }
	elseif countdown(c.safeAlarmAt) > 0 then
		o.tag = { text = ("Capteur du coffre : %d s"):format(countdown(c.safeAlarmAt)), color = MRP.Color.Danger }
	elseif countdown(c.witnessesAt) > 0 then
		o.tag = { text = ("Les clients appellent dans %d s"):format(countdown(c.witnessesAt)), color = MRP.Color.Danger }
	elseif c.how == "caisse" and not c.clerkHidden then
		o.tag = c.clerkHeld and { text = "Caissière tenue", color = MRP.Color.Success }
			or { text = "Caissière libre", color = MRP.Color.Danger }
	elseif pub and pub.alerted then
		o.tag = { text = "Police prévenue", color = MRP.Color.Danger }
	elseif c.how ~= "caisse" and countdown(c.lateAlarmAt) > 0 then
		o.tag = { text = ("Personne ne sait : police dans %d s au plus tard"):format(countdown(c.lateAlarmAt)), color = MRP.Color.Warning }
	elseif c.how ~= "caisse" then
		o.tag = { text = "Personne ne sait", color = MRP.Color.Success }
	end

	return o
end

local POLICE_TITLE = {
	caissiere = "Alarme silencieuse",
	clients   = "Appel de clients",
	coffre    = "Capteur du coffre",
}

local function policeObjective(p)
	return {
		robber = false,
		header = "ALERTE CASINO",
		icon = "shield",
		title = POLICE_TITLE[p.alertBy] or "Braquage en cours",
		goal = "Rendez-vous au casino. Arrêtez les porteurs de sacs : tenir {touche:+use} sur un sac au sol le saisit.",
		deadline = p.deadline,
		steps = 0,
		tag = p.siren and { text = "Alarme", color = MRP.Color.Danger } or nil,
	}
end

local panel = { alpha = 0, o = nil }

 
 
 






local mark = { m = -1 }

local function paintMarkerSticker(x, y, meters)
	local St = MRP.Sticker
	local now = RealTime()

	if not mark.seen or now - mark.seen > 0.5 then mark.shownAt = now end
	mark.seen = now

	local age = now - mark.shownAt
	local d = MRP.SH(28)
	local wiggle = age < 0.45 and 12 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.45 * St.Bounce(age, 0.4), wiggle)

	St.Icon("money", x, y, d, MRP.Color.Danger)

	St.Pop(pushed)

	if mark.m ~= meters then
		mark.m = meters
		mark.text = meters .. " m"
	end

	local font = MRP.Font.HudStrong
	local ph = MRP.SH(18)
	local pw = MRP.TextWidth(mark.text, font) + MRP.SH(8) * 2
	local py = y + d / 2 + MRP.SH(6)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg)
	MRP.Draw.Text(mark.text, font, math.Round(x), math.Round(py + ph / 2), MRP.Color.OverlayText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	St.Text("Casino", MRP.Font.HudText, x, py + ph + MRP.SH(3), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

local function drawMarker(pos)
	local screen = (pos + Vector(0, 0, 80)):ToScreen()
	if not screen.visible then return end

	local dist = LocalPlayer():GetPos():Distance(pos)

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintMarkerSticker, screen.x, screen.y, math.floor(dist * 0.019))
		return
	end

	local size = MRP.SH(16)

	MRP.Icon("money", screen.x - size / 2, screen.y - size / 2, size, MRP.Color.Danger)
	MRP.Draw.Text(("Casino, %d m"):format(math.floor(dist * 0.019)), MRP.Font.HudText,
		screen.x, screen.y + size / 2 + MRP.SH(1.5), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end

 
 
 

hook.Add("HUDPaint", "MRP_Casino.Heist", function()
	if not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local p = public()
	local o

	if crew then
		o = crewObjective(crew)
	elseif p and p.alerted and isPolice() then
		o = policeObjective(p)
	end

	panel.alpha = MRP.Approach(panel.alpha, o and 1 or 0, MRP.Speed.Base)
	if o then panel.o = o end

	if panel.o and panel.alpha > 0.01 and H.DrawObjective then H.DrawObjective(panel.o, panel.alpha) end

	if p and p.alerted and p.pos and isPolice() then drawMarker(p.pos) end
end)


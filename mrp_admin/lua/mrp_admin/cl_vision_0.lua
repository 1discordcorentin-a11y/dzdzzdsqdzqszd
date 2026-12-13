-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_vision.lua































local A = MRP_Admin

local function cv(name, default, help)
	return CreateClientConVar("mrp_admin_" .. name, default, true, false, help)
end

A.Vision = {
	names  = cv("v_names", "1", "Noms à travers les murs"),
	boxes  = cv("v_boxes", "0", "Silhouettes"),
	lines  = cv("v_lines", "0", "Lignes vers les joueurs"),
	owner  = cv("v_owner", "1", "Propriétaire de ce qu'on vise"),
	staff  = cv("v_staff", "1", "Inclure le staff"),
	range  = cv("v_range", "3000", "Portée de la vision staff (unités)"),
}

 
A.Focus = A.Focus

local V = A.Vision





 
 
local function setHidden(p, on)
	p:SetNoDraw(on)
	p:DrawShadow(not (on and A.Setting("noshadow")))

	p.MRP_AdminHidden = on or nil
end

 
local CLOAK_MAT = A.CLOAK_MAT

local function lookOf(e, seen)
	if not IsValid(e) then return end

	local mat = seen and "" or CLOAK_MAT
	local alpha = seen and 255 or 0

	if e:GetMaterial() ~= mat then e:SetMaterial(mat) end

	local c = e:GetColor()
	if c.a ~= alpha then c.a = alpha e:SetColor(c) end
end

 
 
 
local function setSeeThrough(p, on)
	if on then
		lookOf(p, true)
		lookOf(p:GetActiveWeapon(), true)
	elseif A.IsCloaked(p) then
		lookOf(p, false)
		lookOf(p:GetActiveWeapon(), false)
	end

	p.MRP_AdminSeeThrough = on or nil
end








local enPoste = A.CloakSuivis or setmetatable({}, { __mode = "k" })
A.CloakSuivis = enPoste

hook.Add("EntityNetworkedVarChanged", "MRP_Admin.Cloak", function(ent, name, old, new)
	if new and (name == "mrp_admin_duty" or name == "mrp_admin_cloak") then enPoste[ent] = true end
end)

local nextRonde = 0

hook.Add("Think", "MRP_Admin.Cloak", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local now = RealTime()
	if now >= nextRonde then
		nextRonde = now + 1
		for _, p in player.Iterator() do
			if A.IsOnDuty(p) or A.IsCloaked(p) or p.MRP_AdminHidden then enPoste[p] = true end
		end
	end

	local sees = A.SeesCloaked(lp)

	 
	if A.IsCloaked(lp) then
		setSeeThrough(lp, true)
	elseif lp.MRP_AdminSeeThrough then
		setSeeThrough(lp, false)
	end

	for p in pairs(enPoste) do
		if not IsValid(p) or not p:IsPlayer() then
			enPoste[p] = nil
		elseif p ~= lp then
			local want = A.IsCloaked(p) and not sees
			local through = A.IsCloaked(p) and sees

			 
			 
			if through then
				setSeeThrough(p, true)
			elseif p.MRP_AdminSeeThrough then
				setSeeThrough(p, false)
			end

			 
			 
			if want and not p:GetNoDraw() then
				setHidden(p, true)
			elseif not want and p.MRP_AdminHidden then
				setHidden(p, false)
			end

			if not want and not p.MRP_AdminHidden and not p.MRP_AdminSeeThrough and not A.IsOnDuty(p) then enPoste[p] = nil end
		end
	end
end)









local armesCachees = A.CloakArmes or setmetatable({}, { __mode = "k" })
A.CloakArmes = armesCachees

hook.Add("PreRender", "MRP_Admin.CloakArme", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local sees = A.SeesCloaked(lp)

	for p in pairs(enPoste) do
		if IsValid(p) and p ~= lp and A.IsCloaked(p) and not sees then
			local w = p:GetActiveWeapon()

			if IsValid(w) and not w:GetNoDraw() then
				w:SetNoDraw(true)
				armesCachees[w] = p
			end
		end
	end

	for w, p in pairs(armesCachees) do
		if not IsValid(w) then
			armesCachees[w] = nil
		elseif not IsValid(p) or w:GetOwner() ~= p or not A.IsCloaked(p) or sees then
			w:SetNoDraw(false)
			armesCachees[w] = nil
		end
	end
end)






hook.Add("PrePlayerDraw", "MRP_Admin.Cloak", function(p)
	if not A.IsCloaked(p) then return end

	if p ~= LocalPlayer() and not A.SeesCloaked(LocalPlayer()) then return true end

	p.MRP_AdminBlend = true
	render.SetBlend(0.35)
end)

hook.Add("PostPlayerDraw", "MRP_Admin.Cloak", function(p)
	if p.MRP_AdminBlend then
		p.MRP_AdminBlend = nil
		render.SetBlend(1)
	end
end)

 
 
hook.Remove("DrawPhysgunBeam", "MRP_Admin.Cloak")





local BADGE_DIST = 700

 
local badgeFilter = {}
local badgeTrace = { filter = badgeFilter, mask = MASK_OPAQUE }

local function drawBadges(lp)
	local eye = lp:EyePos()

	for p in pairs(enPoste) do
		if IsValid(p) and p ~= lp and A.IsOnDuty(p) and not A.IsCloaked(p) and p:Alive() then
			local head = p:EyePos() + Vector(0, 0, 14)

			if head:DistToSqr(eye) < BADGE_DIST * BADGE_DIST then
				badgeTrace.start, badgeTrace.endpos = eye, head
				badgeFilter[1], badgeFilter[2] = lp, p
				local tr = util.TraceLine(badgeTrace)

				if not tr.Hit then
					local s = head:ToScreen()

					if s.visible then
						local font = MRP.Font.HudMicro or MRP.Font.Micro
						local text = "STAFF"
						 
						 
						local name = p:GetNW2String("mrp_admin_badge", "")
						local tw = MRP.TextWidth(text, font)
						local nw = name ~= "" and MRP.TextWidth(name, font) or 0
						local gap = name ~= "" and MRP.SH(6) or 0
						local pad = MRP.SH(6)
						local h = MRP.SH(18)
						local w = tw + gap + nw + pad * 2
						local x0 = s.x - w / 2
						local ink

						 
						if MRP.Sticker then
							MRP.Sticker.Pill(x0, s.y - h, w, h, MRP.Color.Primary)
							ink = MRP.Sticker.InkOn(MRP.Color.Primary)
						else
							MRP.Draw.RoundedBox(x0, s.y - h, w, h, MRP.SH(4), MRP.Color.Primary)
							ink = MRP.OnColor(MRP.Color.Primary)
						end

						MRP.Draw.Text(text, font, math.Round(x0 + pad), math.Round(s.y - h / 2), ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

						if name ~= "" then
							MRP.Draw.Text(name, font, math.Round(x0 + pad + tw + gap), math.Round(s.y - h / 2),
								ColorAlpha(ink, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						end
					end
				end
			end
		end
	end
end





local function boxOnScreen(p)
	local mins, maxs = p:OBBMins(), p:OBBMaxs()
	local pos = p:GetPos()
	local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
	local any = false

	for i = 0, 7 do
		local c = pos + Vector(
			bit.band(i, 1) == 0 and mins.x or maxs.x,
			bit.band(i, 2) == 0 and mins.y or maxs.y,
			bit.band(i, 4) == 0 and mins.z or maxs.z)
		local s = c:ToScreen()

		if s.visible then
			any = true
			x1, y1 = math.min(x1, s.x), math.min(y1, s.y)
			x2, y2 = math.max(x2, s.x), math.max(y2, s.y)
		end
	end

	if not any then return end

	return x1, y1, x2, y2
end

local function money(p)
	local m = p.getDarkRPVar and p:getDarkRPVar("money")

	if not m then return nil end

	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(m) or tostring(m)
end

local function playtime(p)
	if not p.GetUTimeTotalTime then return nil end

	local secs = p:GetUTimeTotalTime() or 0

	return MRP.FormatDuration and MRP.FormatDuration(secs) or (math.floor(secs / 3600) .. " h")
end

 
 
 
function A.PlayerFacts(p)
	 
	 
	local steam = p.SteamName and p:SteamName() or p:Nick()
	local rp = hook.Run("MRP.VraiNom", p) or (p.getDarkRPVar and p:getDarkRPVar("rpname"))
	local title = (isstring(rp) and rp ~= "" and rp ~= steam) and (rp .. "  -  " .. steam) or steam

	local state = { team.GetName(p:Team()), math.max(0, p:Health()) .. " PV" }

	if p:Armor() > 0 then state[#state + 1] = p:Armor() .. " armure" end

	local rank = A.Mod.RankLabel(p, true)

	if rank then state[#state + 1] = rank end

	local details = { p:SteamID() }
	local w = p:GetActiveWeapon()

	if IsValid(w) then details[#details + 1] = w.GetPrintName and w:GetPrintName() or w:GetClass() end

	local m, t = money(p), playtime(p)

	if m then details[#details + 1] = m end

	 
	 
	local bank = A.BankText and A.BankText(p)

	if bank then details[#details + 1] = bank end
	if t then details[#details + 1] = t .. " de jeu" end

	return title, state, details
end

 
 
 
function A.BodyOf(p)
	if not IsValid(p) then return nil end

	if p:Alive() then
		return MRP_Medic and MRP_Medic.BodyOf and MRP_Medic.BodyOf(p) or nil
	end

	local corpse = p:GetNW2Entity("MRPMed.Corpse")

	if IsValid(corpse) then return corpse end

	local rag = p:GetRagdollEntity()

	return IsValid(rag) and rag or nil
end

 
local BODY_RADIUS = 11

 
 
 
 
function A.RayHitsBody(eye, dir, body, range)
	local best
	local r2 = BODY_RADIUS * BODY_RADIUS

	local function test(pos)
		local to = pos - eye
		local t = to:Dot(dir)

		if t > 0 and t < range and (to - dir * t):LengthSqr() < r2 and (not best or t < best) then best = t end
	end

	for i = 0, body:GetBoneCount() - 1 do
		local pos = body:GetBonePosition(i)

		if pos then
			test(pos)

			local parent = body:GetBoneParent(i)
			local ppos = parent and parent >= 0 and body:GetBonePosition(parent)

			if ppos then
				for f = 0.25, 0.75, 0.25 do test(LerpVector(f, pos, ppos)) end
			end
		end
	end

	return best
end

 
function A.IsDownOrDead(p)
	return IsValid(p) and (not p:Alive() or (MRP_Medic and MRP_Medic.IsDown and MRP_Medic.IsDown(p)) or false)
end

 
 
 
 
 
 
function A.AimedPlayer(lp, maxDeg, range, filter, withDead)
	local eye, dir = lp:EyePos(), lp:GetAimVector()
	local tr = lp:GetEyeTrace()
	local hit = tr.Entity

	if IsValid(hit) and hit:IsPlayer() and hit:Alive() and (not filter or filter(hit)) then return hit end

	 
	 
	if withDead then
		local nearest, nearestT

		for _, p in player.Iterator() do
			local body = p ~= lp and A.BodyOf(p)

			if IsValid(body) and (not filter or filter(p)) then
				local t = A.RayHitsBody(eye, dir, body, range)

				if t and (not nearestT or t < nearestT) then nearest, nearestT = p, t end
			end
		end

		if nearest then return nearest end
	end

	local best, bestDot = nil, math.cos(math.rad(maxDeg))
	local r2 = range * range

	for _, p in player.Iterator() do
		local body = withDead and A.BodyOf(p) or nil

		if p ~= lp and (p:Alive() or body) and (not filter or filter(p)) then
			local center = IsValid(body) and body:WorldSpaceCenter() or p:WorldSpaceCenter()
			local to = center - eye
			local d2 = to:LengthSqr()

			if d2 <= r2 and d2 > 1 then
				local dot = dir:Dot(to:GetNormalized())

				if dot > bestDot then best, bestDot = p, dot end
			end
		end
	end

	return best
end

 
 
local function shadowText(text, font, x, y, col, ax, ay)
	if MRP.Sticker then return MRP.Sticker.Text(text, font, x, y, col, ax, ay) end

	return MRP.Draw.TextShadow(text, font, x, y, col, ax, ay)
end

local function drawPlayer(lp, p, focus, aimed)
	local col = team.GetColor(p:Team())
	local x1, y1, x2, y2 = boxOnScreen(p)

	if not x1 then return end

	local cx = (x1 + x2) / 2

	if V.boxes:GetBool() or focus then
		MRP.Draw.Outline(x1, y1, x2 - x1, y2 - y1, MRP.SH(4), MRP.SH(2), col)
	end

	if V.lines:GetBool() or focus then
		MRP.Draw.Stroke(ScrW() / 2, ScrH(), cx, y2, MRP.SH(1.5), MRP.Alpha(col, 160))
	end

	if not (V.names:GetBool() or focus) then return end

	local line1, state, details = A.PlayerFacts(p)
	local line2, line3 = table.concat(state, "  -  "), table.concat(details, "  -  ")
	local dist = math.floor(lp:GetPos():Distance(p:GetPos()) / 52.5)

	local fTitle = MRP.Font.HudStrong or MRP.Font.SmallStrong
	local fText = MRP.Font.HudMicro or MRP.Font.Micro
	local y = y1 - MRP.SH(4)

	 
	 
	 
	if (focus or aimed) and A.InGroups(lp, "vision_groups") then
		shadowText(line3, fText, cx, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		y = y - MRP.SH(14)
	end

	shadowText(line2 .. "  -  " .. dist .. " m", fText, cx, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	shadowText(line1, fTitle, cx, y - MRP.SH(14), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

local function drawVision(lp)
	local range = math.Clamp(V.range:GetInt(), 200, 30000)
	local r2 = range * range
	local eye = lp:GetPos()
	local focus = IsValid(A.Focus) and A.Focus or nil
	local aimed = not focus and A.AimedPlayer(lp, 4, range) or nil

	for _, p in player.Iterator() do
		if p ~= lp and p:Alive() then
			if focus then
				if p == focus then drawPlayer(lp, p, true) end
			elseif p:GetPos():DistToSqr(eye) <= r2 and (V.staff:GetBool() or not A.Mod.IsStaff(p)) then
				drawPlayer(lp, p, false, p == aimed)
			end
		end
	end
end

 
local function drawOwner(lp)
	local tr = lp:GetEyeTrace()
	local e = tr.Entity

	if not IsValid(e) or e:IsPlayer() or e:IsWorld() then return end

	local text = e:GetClass()

	if e.CPPIGetOwner then
		local owner = e:CPPIGetOwner()

		if IsValid(owner) and owner:IsPlayer() then
			text = owner:Nick() .. "  -  " .. text
		elseif owner == nil then
			text = "Sans propriétaire  -  " .. text
		else
			text = "Propriétaire parti  -  " .. text
		end
	end

	local font = MRP.Font.HudMicro or MRP.Font.Micro
	local x, y = ScrW() / 2, ScrH() / 2 + MRP.SH(28)

	shadowText(text, font, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end





local dutySeen = nil    

local function drawDutyBar(lp)
	local font = MRP.Font.HudMicro or MRP.Font.Micro
	local text = A.IsCloaked(lp) and "EN POSTE  -  INVISIBLE" or "EN POSTE  -  VISIBLE"

	if lp:GetObserverMode() ~= OBS_MODE_NONE then text = text .. "  -  SAUT POUR ARRÊTER D'OBSERVER" end

	local tw = MRP.TextWidth(text, font)
	local pad = MRP.SH(10)
	local h = MRP.SH(22)
	local x, y = ScrW() / 2 - (tw + pad * 2) / 2, MRP.SH(12)

	 
	 
	local St = MRP.Sticker

	if St and St.Pill then
		local cloaked = A.IsCloaked(lp)

		if cloaked ~= dutySeen then
			dutySeen = cloaked
			St.Mark("mrp_admin.duty")
		end

		local w = tw + pad * 2
		local fill = cloaked and MRP.Color.OverlayBg or MRP.Color.Primary
		local pushed = St.Push(ScrW() / 2, y + h / 2, 1 + 0.3 * St.Bounce(St.Since("mrp_admin.duty"), 0.35))

		St.Pill(x, y, w, h, fill)
		MRP.Draw.Text(text, font, math.Round(ScrW() / 2), math.Round(y + h / 2),
			cloaked and MRP.Color.OverlayText or St.InkOn(fill), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
		return
	end

	MRP.Draw.RoundedBox(x, y, tw + pad * 2, h, MRP.SH(6), A.IsCloaked(lp) and MRP.Color.Surface or MRP.Color.Primary)
	MRP.Draw.Text(text, font, ScrW() / 2, y + h / 2,
		A.IsCloaked(lp) and MRP.Color.Text or MRP.OnColor(MRP.Color.Primary), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintVision(lp)
	drawBadges(lp)

	if A.IsOnDuty(lp) then
		drawVision(lp)

		if V.owner:GetBool() then drawOwner(lp) end

		drawDutyBar(lp)
	else
		dutySeen = nil
	end
end

hook.Add("HUDPaint", "MRP_Admin.Vision", function()
	local lp = LocalPlayer()
	if not IsValid(lp) or not MRP.Draw then return end

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintVision, lp)
	else
		paintVision(lp)
	end
end)









local lamp

local function lampOff()
	if IsValid(lamp) then lamp:Remove() end

	lamp = nil
end

hook.Add("PlayerBindPress", "MRP_Admin.Lamp", function(ply, bind, pressed)
	if not pressed or not string.find(bind, "impulse 100", 1, true) then return end
	if not A.IsCloaked(ply) or not A.Setting("lamp") then return end

	if IsValid(lamp) then
		lampOff()
	else
		lamp = ProjectedTexture()
		lamp:SetTexture("effects/flashlight001")
		lamp:SetFOV(60)
		lamp:SetFarZ(1200)
		lamp:SetBrightness(2)
		lamp:SetEnableShadows(false)
	end

	surface.PlaySound("items/flashlight1.wav")

	return true
end)

hook.Add("Think", "MRP_Admin.Lamp", function()
	if not lamp then return end

	local lp = LocalPlayer()

	if not IsValid(lamp) or not A.IsCloaked(lp) then return lampOff() end

	lamp:SetPos(lp:EyePos())
	lamp:SetAngles(lp:EyeAngles())
	lamp:Update()
end)


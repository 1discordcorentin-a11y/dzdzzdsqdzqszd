-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_wheel.lua













local C = MRP_Casino
local G = C.Geo.Wheel

local STEP = 360 / #G.segments

 
local function angleNow(ent)
	local start = ent:GetSpinStart()
	if start <= 0 then return ent:GetToAngle(), false end

	local u = math.Clamp((CurTime() - start) / G.spinTime, 0, 1)
	local from, to = ent:GetFromAngle(), ent:GetToAngle()
	 
	local e = 1 - (1 - u) ^ 4
	return from + (to - from) * e, u < 1
end

local function wheelModel(ent)
	local m = ent.mrpWheelMdl
	if IsValid(m) then return m end

	m = ClientsideModel(G.wheelModel, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	ent.mrpWheelMdl = m
	return m
end

local function money(n) return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or (MRP.Number(n) .. " $") end

function C.WheelDraw(ent)
	ent:DrawModel()
	if EyePos():DistToSqr(ent:GetPos()) > 2000 * 2000 then return end

	local m = wheelModel(ent)
	if not m then return end

	local w, spinning = angleNow(ent)
	local ang = ent:GetAngles()
	ang:RotateAroundAxis(ent:GetForward(), w)

	m:SetRenderOrigin(ent:LocalToWorld(G.hub))
	m:SetRenderAngles(ang)
	m:SetupBones()
	m:DrawModel()

	 
	local peg = math.floor((w - G.pointer + STEP / 2) / STEP)
	if ent.mrpLastPeg and peg ~= ent.mrpLastPeg and spinning then
		local u = math.Clamp((CurTime() - ent:GetSpinStart()) / G.spinTime, 0, 1)
		C.Sound("Button", ent, 68, math.floor(Lerp(u, 140, 95)), 0.7)
	end
	ent.mrpLastPeg = peg

	 
	if ent.mrpWasSpinning and not spinning then
		timer.Simple(0.3, function()
			if not IsValid(ent) then return end
			local prize = ent:GetPrize()
			local seg = G.segments[ent:GetSegment()]
			if seg and (seg.kind == "jackpot" or seg.kind == "ace") and prize > 0 then
				C.Sound("Jackpot", ent, 85)
			elseif prize >= 1000 then
				C.Sound("BigWin", ent, 78)
			elseif prize > 0 then
				C.Sound("Win", ent, 72)
			end
		end)
	end
	ent.mrpWasSpinning = spinning
end

function C.WheelInit(ent)
	MRP.World.Attach(ent, {
		icon = "refresh",
		title = "Roue de la fortune",
		offset = 12,
		maxDist = 400,
		speed = 3,
		select = true,
		actions = {
			{ label = "Tourner la roue", icon = "refresh",
			  enabled = function(e) return e:GetSpinStart() <= 0 end,
			  onUse = function(e)
			      net.Start(C.NET.Wheel)
			          net.WriteEntity(e)
			      net.SendToServer()
			  end },
		},
		update = function(plate, e)
			if e:GetSpinStart() > 0 then
				local who = e:GetSpinner()
				plate.subtitle = IsValid(who) and (who:Nick() .. " tourne la roue") or "La roue tourne"
			elseif e:GetLastName() ~= "" then
				local prize = e:GetPrize()
				plate.subtitle = prize > 0 and ("Dernier gain : %s pour %s"):format(money(prize), e:GetLastName())
					or ("Un tour gratuit par jour. Dernier tour : %s, perdu"):format(e:GetLastName())
			else
				plate.subtitle = "Un tour gratuit par jour, gains en dollars"
			end
		end,
	})
end

function C.WheelRemove(ent)
	if IsValid(ent.mrpWheelMdl) then ent.mrpWheelMdl:Remove() end
	MRP.World.Detach(ent)
end

 
for _, ent in ipairs(ents.FindByClass(C.Class.Wheel)) do C.WheelInit(ent) end


-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_live.lua
















local B = MRP_Bodycam

local L = B.Live or {}
B.Live = L

local SC = MRP.Screen

 
local function active()
	return RealTime() - (L.shownAt or 0) < 0.3
end

 
 
 

local function target()
	local t = L.target
	if not IsValid(t) or not t:IsPlayer() then return nil end
	return t
end

local function ensureRT()
	if L.rt then return end

	 
	 
	local name = ("mrp_bodycam_live_%dx%d"):format(B.LiveW, B.LiveH)
	L.rt = GetRenderTargetEx(name, B.LiveW, B.LiveH, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
	L.mat = CreateMaterial(name, "UnlitGeneric", { ["$basetexture"] = L.rt:GetName(), ["$model"] = 1 })
end

 
local function live(t)
	return t and t:Alive() and t:GetNWBool(B.NW_SERVICE, false) and not t:IsDormant()
end

 
 
hook.Add("ShouldDrawLocalPlayer", "MRP_Bodycam.Live", function()
	if B.LiveRendering then return true end
end)

hook.Add("PostRender", "MRP_Bodycam.Live", function()
	if not active() or B.LiveRendering then return end

	local t = target()
	if not live(t) then L.ready = false return end

	local now = RealTime()
	if now < (L.nextAt or 0) then return end
	L.nextAt = now + 1 / B.LiveFPS

	 
	 
	local wep = t:GetActiveWeapon()
	local long = (IsValid(wep) and B.LongGunHoldTypes[string.lower(wep:GetHoldType() or "")]) and 1 or 0
	local k = math.min(1, math.min(now - (L.longAt or now), 0.25) * B.ShiftSmoothing)
	L.longAt = now
	L.long = Lerp(k, L.long or long, long)

	t:SetupBones()
	local pos, ang = B.ChestFrame(t, true, 0, B.LongGunFacing * L.long)
	if not pos then return end

	ensureRT()

	B.LiveRendering = t
	render.PushRenderTarget(L.rt)
		render.Clear(0, 0, 0, 255, true, true)
		local ok, err = pcall(render.RenderView, {
			origin = pos, angles = ang, x = 0, y = 0, w = B.LiveW, h = B.LiveH,
			fov = B.CameraFOV, znear = 2, drawviewmodel = false, drawhud = false,
			dopostprocess = false, drawmonitors = false,
		})
		if ok then
			cam.Start2D()
			B.DrawStamp(B.LiveW, B.LiveH, B.SerialOf(t))
			cam.End2D()
		end
	render.PopRenderTarget()
	B.LiveRendering = nil

	if ok then
		L.ready = true
	else
		ErrorNoHalt("[mrp_bodycam] vue en direct : " .. tostring(err) .. "\n")
	end
end)

 
 
 

local function sendWatch(t)
	net.Start(B.Net.LiveWatch)
		net.WriteUInt(IsValid(t) and t:EntIndex() or 0, 16)
	net.SendToServer()
end

 
 
 
timer.Create("MRP_Bodycam.Live", 1, 0, function()
	if active() then
		if target() then sendWatch(L.target) end
		L.watching = target() ~= nil

		if RealTime() - (L.listAt or 0) > 3 then
			L.listAt = RealTime()
			net.Start(B.Net.LiveList)
			net.SendToServer()
		end
	elseif L.watching then
		L.watching = false
		L.target, L.ready = nil, false
		sendWatch(nil)
	end
end)

net.Receive(B.Net.LiveList, function()
	local list = MRP.Net.ReadTable(16000)
	if istable(list) then L.list = list end
end)

 
 
 

local ROW, PER = 34, 6

 
local function hit(id, x, y, w, h)
	if not SC.Hover(x, y, w, h) then return false, false end

	local V = MRP_Police and MRP_Police.PosteVue
	SC.HotEnt = V and V.ent
	SC.HotID = id
	SC.HotFrame = FrameNumber()

	if SC.Click then
		SC.Click = false
		MRP.Play("Click")
		return true, true
	end

	return false, true
end

local function select(entry)
	local t = Entity(tonumber(entry.ent) or 0)
	if not IsValid(t) or not t:IsPlayer() then return end

	L.target, L.sel, L.ready, L.long, L.nextAt = t, entry, false, nil, 0
	sendWatch(t)
end

local function drawPage(x, y, w, h)
	local Col = SC.Col
	L.shownAt = RealTime()

	local list = L.list
	if not list then
		if RealTime() - (L.listAt or 0) > 1 then
			L.listAt = RealTime()
			net.Start(B.Net.LiveList)
			net.SendToServer()
		end
		SC.Text("Recherche des caméras…", MRP.Font.Body, x, y + 16, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	if #list == 0 then
		L.target = nil
		SC.Text("Aucun agent en service", MRP.Font.BodyStrong, x + w / 2, y + h / 2 - 12, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		SC.Text("Un agent apparaît ici dès qu'il prend son service.", MRP.Font.Small, x + w / 2, y + h / 2 + 14, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	 
	local selIdx
	for i, e in ipairs(list) do
		if L.sel and e.ent == L.sel.ent then selIdx = i end
	end
	if not selIdx then selIdx = 1 select(list[1]) end

	 
	local lw = 150
	local pages = math.ceil(#list / PER)
	L.page = math.Clamp(L.page or 1, 1, pages)

	for k = 1, PER do
		local i = (L.page - 1) * PER + k
		local e = list[i]
		if not e then break end

		local ry = y + (k - 1) * (ROW + 4)
		local pressed, hover = hit("bodycam.agent." .. i, x, ry, lw, ROW)

		if pressed and i ~= selIdx then selIdx = i select(e) end

		if i == selIdx then
			SC.Rect(x, ry, lw, ROW, MRP.Radius.SM, Col("Track"))
		elseif hover then
			SC.Outline(x, ry, lw, ROW, MRP.Radius.SM, 1, MRP.Color.Primary)
		end

		 
		SC.Circle(x + 11, ry + 11, 4, e.rec and MRP.Color.Danger or MRP.Color.Success)
		SC.Text(SC.Fit(tostring(e.name or "?"), MRP.Font.SmallStrong, lw - 28), MRP.Font.SmallStrong, x + 22, ry + 11,
			i == selIdx and Col("Text") or Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		SC.Text(SC.Fit(tostring(e.job or ""), MRP.Font.Micro or MRP.Font.Caption, lw - 28), MRP.Font.Micro or MRP.Font.Caption,
			x + 22, ry + 25, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if pages > 1 then
		local py = y + h - 28
		if SC.Arrow("bodycam.prev", x, py, 28, 28, "left", L.page <= 1) then L.page = L.page - 1 end
		SC.Dots(x + lw / 2, py + 14, L.page, pages)
		if SC.Arrow("bodycam.next", x + lw - 28, py, 28, 28, "right", L.page >= pages) then L.page = L.page + 1 end
	end

	 
	local fx = x + lw + 12
	local fw = w - lw - 12
	local fh = math.min(h - 26, fw * B.LiveH / B.LiveW)
	fw = math.floor(fh * B.LiveW / B.LiveH)

	SC.Rect(fx, y, fw, fh, 0, MRP.Color.Cinema)

	local t = target()
	local status, scol

	if not t or not t:Alive() or not t:GetNWBool(B.NW_SERVICE, false) then
		SC.Text("Signal perdu", MRP.Font.H3, fx + fw / 2, y + fh / 2, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		status, scol = "hors service", MRP.Color.Danger
	elseif not L.ready or not L.mat then
		SC.Text("Connexion au flux…", MRP.Font.Body, fx + fw / 2, y + fh / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		status, scol = "connexion", Col("Soft")
	else
		local K = SC.K()
		surface.SetMaterial(L.mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(fx * K, y * K, fw * K, fh * K)

		if (RealTime() % MRP.Feed.RecBlink) < MRP.Feed.RecBlink * 0.6 then
			SC.Circle(fx + 12, y + 12, 4, MRP.Color.Danger)
		end
		SC.Text("DIRECT", MRP.Font.MonoSmall, fx + 22, y + 12, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		status, scol = "en direct", MRP.Color.Success
	end

	local sel = list[selIdx]
	SC.Text(SC.Fit(tostring(sel and sel.name or "?"), MRP.Font.SmallStrong, fw - 90), MRP.Font.SmallStrong, fx, y + fh + 14,
		Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	SC.Text(status, MRP.Font.Small, fx + fw, y + fh + 14, scol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

hook.Add("MRP_Police.PosteOnglets", "MRP_Bodycam.Live", function(t, s)
	if s.poste and B.CanCommand(LocalPlayer()) then
		t[#t + 1] = { "bodycams", "Bodycams", "camera" }
	end
end)

hook.Add("MRP_Police.PostePage", "MRP_Bodycam.Live", function(id, _, x, y, w, h)
	if id ~= "bodycams" then return end
	drawPage(x, y, w, h)
	return true
end)


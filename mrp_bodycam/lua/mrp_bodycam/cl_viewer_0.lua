-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_viewer.lua
















local B = MRP_Bodycam
local NET = B.Net

local CACHE = B.Dir .. "/cache"
file.CreateDir(B.Dir)
file.CreateDir(CACHE)

if MRP.Keys then
	MRP.Keys.Register({
		id = "bodycam_menu", group = "Police", order = 45,
		label = "Bodycam : mes enregistrements",
		help = "Revoir ce que la caméra a gardé",
		convar = "mrp_bodycam_key_menu",
	})
end

 
 
 

local listFrame

local function fmtDuration(s)
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function fillList(all, rows)
	if not IsValid(listFrame) then return end

	local body = listFrame.Body
	body:Clear()

	if #rows == 0 then
		local empty = vgui.Create("MRPEmptyState", body)
		empty:Dock(FILL)
		empty:SetIcon("camera")
		empty:SetTitle("Aucun enregistrement")
		empty:SetDescription("Allumez votre bodycam en service, puis coupez-la : les dernières minutes sont gardées ici.")
		return
	end

	local scroll = vgui.Create("MRPScrollPanel", body)
	scroll:Dock(FILL)

	for _, row in ipairs(rows) do
		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
		item:SetIcon("camera")

		local when = os.date("%d/%m %H:%M", row.started)
		item:SetLabel(all and (when .. " - " .. row.nick) or when)
		item:SetMeta(fmtDuration(row.duration) .. (row.audio and "" or " - muet"))

		item.DoClick = function()
			net.Start(NET.Open)
			net.WriteUInt(row.id, 32)
			net.SendToServer()
			listFrame:Close()
		end
	end
end

function B.OpenList()
	if IsValid(listFrame) then listFrame:Close() return end

	listFrame = vgui.Create("MRPFrame")
	listFrame:SetTitle("Bodycam")
	listFrame:SetSubtitle("Enregistrements")
	listFrame:SetResponsiveSize(0.32, 0.6, 480, 420, 680, 760)
	if listFrame.SetVeil then listFrame:SetVeil(false) end
	listFrame:Open()

	net.Start(NET.List)
	net.SendToServer()
end

net.Receive(NET.ListReply, function()
	local all = net.ReadBool()
	local rows = MRP.Net.ReadTable(64000) or {}
	if IsValid(listFrame) then listFrame:SetSubtitle(all and "Tous les agents" or "Vos enregistrements") end
	fillList(all, rows)
end)

 
 
concommand.Add("mrp_bodycam_replay", function() B.OpenList() end)

hook.Add("Think", "MRP_Bodycam.MenuKey", function()
	local code = MRP.Keys and MRP.Keys.Get("bodycam_menu") or 0
	local down = code > 0 and input.IsButtonDown(code) and not vgui.GetKeyboardFocus()
		and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()
		and not (IsValid(LocalPlayer()) and LocalPlayer():IsTyping())

	if down and not B.menuKeyWas then (B.OpenExport or B.OpenList)() end
	B.menuKeyWas = down
end)

 
 
 

local incoming

net.Receive(NET.Data, function()
	local kind = net.ReadUInt(2)
	local id = net.ReadUInt(32)

	if kind == 1 then
		incoming = { id = id, sizes = { net.ReadUInt(32), net.ReadUInt(32) }, parts = { {}, {} }, got = { 0, 0 } }
		MRP.NotifyProgress("mrp_bodycam_dl", "Chargement de l'enregistrement", 0)
		return
	end

	if not incoming or incoming.id ~= id then return end

	local part = net.ReadUInt(2)
	local len = net.ReadUInt(16)
	local piece = net.ReadData(len)

	if part < 1 or part > 2 then return end

	local list = incoming.parts[part]
	list[#list + 1] = piece
	incoming.got[part] = incoming.got[part] + #piece

	local total = incoming.sizes[1] + incoming.sizes[2]
	local got = incoming.got[1] + incoming.got[2]
	MRP.NotifyProgress("mrp_bodycam_dl", "Chargement de l'enregistrement", got / math.max(total, 1))

	if incoming.got[1] >= incoming.sizes[1] and incoming.got[2] >= incoming.sizes[2] then
		MRP.NotifyKill("mrp_bodycam_dl")

		local scene = table.concat(incoming.parts[1])
		local audio = table.concat(incoming.parts[2])
		local recId = incoming.id
		incoming = nil

		B.Play(recId, scene, audio)
	end
end)

 
 
 

local player_   

 
local function serial(sid64)
	local n = tonumber(util.CRC(sid64 or "")) or 0
	return string.format("X%08d", n % 100000000)
end

local function hideWorld(p)
	local center = p.rp:Center()
	if not center then return end

	 
	local own = {}
	for _, m in pairs(p.rp.models) do own[m] = true end
	for _, m in pairs(p.rp.weapons) do own[m] = true end

	for _, ent in ipairs(ents.FindInSphere(center, (p.rp.head.radius or 2000) + 500)) do
		if IsValid(ent) and not own[ent] and not ent:IsPlayer() and not ent:IsWorld() and not ent:GetNoDraw()
			and ent:EntIndex() > 0 then
			local class = ent:GetClass()
			if string.StartWith(class, "prop_") or ent:IsVehicle() or ent:IsNPC() or ent:IsScripted() then
				ent:SetNoDraw(true)
				p.hidden[ent] = true
			end
		end
	end
end

local function restoreWorld(p)
	for ent in pairs(p.hidden) do
		if IsValid(ent) then ent:SetNoDraw(false) end
	end
	p.hidden = {}
end

local function seek(p, ms)
	ms = math.Clamp(ms, 0, p.rp:Duration())
	p.ms = ms
	p.rp:SeekSounds(ms)
	if IsValid(p.channel) then p.channel:SetTime(ms / 1000) end
end

local function setPlaying(p, on)
	p.playing = on
	if IsValid(p.channel) then
		if on then p.channel:Play() else p.channel:Pause() end
	end
end







local MUTED_CONVARS = { "utime_enable" }

local function muteThirdParty(p)
	p.muted = {}
	for _, name in ipairs(MUTED_CONVARS) do
		local cv = GetConVar(name)
		if cv then
			p.muted[name] = cv:GetString()
			RunConsoleCommand(name, "0")
		end
	end
end

local function restoreThirdParty(p)
	for name, value in pairs(p.muted or {}) do RunConsoleCommand(name, value) end
	p.muted = nil
end

function B.StopPlayer()
	local p = player_
	if not p then return end
	player_ = nil
	restoreThirdParty(p)

	if IsValid(p.channel) then p.channel:Stop() end
	if MRP.Overlay then MRP.Overlay.Leave("mrp_bodycam") end

	 
	net.Start(NET.View)
	net.WriteBool(false)
	net.SendToServer()
	restoreWorld(p)
	p.rp:Destroy()
	if IsValid(p.panel) then p.panel:Remove() end
end

function B.Play(recId, scene, audio)
	B.StopPlayer()

	local rp, why = B.Replay.Load(scene)
	if not rp then
		MRP.Notify("Enregistrement illisible : " .. tostring(why), "danger")
		return
	end

	local p = { rp = rp, ms = 0, playing = true, hidden = {}, serial = serial(rp.head.sid64) }
	player_ = p

	 
	if audio ~= "" then
		local path = CACHE .. "/" .. recId .. ".dat"
		file.Write(path, audio)

		sound.PlayFile("data/" .. path, "noplay noblock", function(channel, err, errName)
			if player_ ~= p then
				if IsValid(channel) then channel:Stop() end
				return
			end

			if not IsValid(channel) then
				MRP.Notify("Son de l'enregistrement illisible (" .. tostring(errName or err) .. ")", "warning")
				return
			end

			p.channel = channel
			channel:SetTime(p.ms / 1000)
			if p.playing then channel:Play() end
		end)
	end

	 
	if MRP.Overlay then MRP.Overlay.Enter("mrp_bodycam") end
	muteThirdParty(p)

	rp:SeekSounds(0)
	rp:Update(0)
	hideWorld(p)
	p.nextHide = RealTime() + 2

	p.panel = vgui.Create("MRPBodycamPlayer")
	p.panel:SetPlayer(p)
end

 
 
 

hook.Add("Think", "MRP_Bodycam.Player", function()
	local p = player_
	if not p then return end

	if p.playing then
		 
		local ch = p.channel
		if IsValid(ch) and ch:GetState() == GMOD_CHANNEL_PLAYING then
			p.ms = ch:GetTime() * 1000
		else
			p.ms = p.ms + RealFrameTime() * 1000
		end

		if p.ms >= p.rp:Duration() then
			p.ms = p.rp:Duration()
			setPlaying(p, false)
		end

		p.rp:Sounds(p.ms)
	end

	p.rp:Update(p.ms)

	 
	 
	if RealTime() > (p.nextView or 0) then
		p.nextView = RealTime() + 0.25
		local pos = p.rp:Camera()
		if pos then
			net.Start(NET.View)
			net.WriteBool(true)
			net.WriteVector(pos)
			net.SendToServer()
		end
	end

	if RealTime() > p.nextHide then
		p.nextHide = RealTime() + 2
		hideWorld(p)
	end
end)

hook.Add("CalcView", "MRP_Bodycam.Player", function(ply, origin, angles, fov)
	local p = player_
	if not p then return end

	local pos, ang = p.rp:Camera()
	if not pos then return end

	return { origin = pos, angles = ang, fov = B.CameraFOV, drawviewer = false, znear = 3 }
end)

hook.Add("PostDrawOpaqueRenderables", "MRP_Bodycam.Player", function(depth, skybox)
	if player_ and not skybox then player_.rp:DrawWeapons() end
end)

hook.Add("PrePlayerDraw", "MRP_Bodycam.Player", function()
	if player_ then return true end
end)

hook.Add("PreDrawViewModel", "MRP_Bodycam.Player", function()
	if player_ then return true end
end)

 
 
 
hook.Add("HUDShouldDraw", "MRP_Bodycam.Player", function()
	if player_ then return false end
end)

hook.Add("ShutDown", "MRP_Bodycam.Player", B.StopPlayer)

 
 
 

 
 
local function drawStamp(p, w)
	local col = MRP.Color.OverlayText
	local font = MRP.FontAt("Mono", B.StampScale)
	local x, y = w - MRP.S(MRP.Feed.BracketInset), MRP.S(MRP.Feed.BracketInset)
	local line = draw.GetFontHeight(font)

	local wall = p.rp:WallTime(p.ms)
	MRP.Draw.TextShadow(B.StampText(math.floor(wall)), font, x, y, col, TEXT_ALIGN_RIGHT)
	MRP.Draw.TextShadow("AXON BODY 3 " .. p.serial, font, x, y + line, col, TEXT_ALIGN_RIGHT)
end

local PANEL = {}

function PANEL:Init()
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(true)
	self:SetMouseInputEnabled(true)
end

function PANEL:SetPlayer(p) self.p = p end

 
function PANEL:TrackRect()
	local w, h = self:GetWide(), self:GetTall()
	local pad = MRP.SH(MRP.Space.LG)
	local barH = MRP.SH(54)
	local x0 = pad + MRP.SH(46)
	local x1 = w - pad - MRP.SH(150)
	return x0, h - pad - barH / 2, x1 - x0, barH, pad
end

function PANEL:Paint(w, h)
	local p = self.p
	if not p then return end

	drawStamp(p, w)

	 
	local tx, ty, tw, barH, pad = self:TrackRect()
	local barY = h - pad - barH
	MRP.Draw.RoundedBox(pad, barY, w - pad * 2, barH, MRP.S(MRP.Radius.LG), MRP.Color.OverlayGlass)

	local col = MRP.Color.OverlayText
	local icon = MRP.SH(18)
	local ix, iy = pad + MRP.SH(16), barY + (barH - icon) / 2

	if p.playing then
		local bw = math.max(2, math.floor(icon / 3))
		MRP.Draw.Box(ix, iy, bw, icon, col)
		MRP.Draw.Box(ix + icon - bw, iy, bw, icon, col)
	else
		MRP.Icon("play", ix, iy, icon, col)
	end

	local trackH = MRP.SH(6)
	local frac = p.ms / math.max(p.rp:Duration(), 1)
	MRP.Draw.RoundedBox(tx, ty - trackH / 2, tw, trackH, trackH / 2, MRP.Color.OverlayTrack)
	if frac > 0 then
		MRP.Draw.GradientRounded(tx, ty - trackH / 2, math.max(trackH, tw * frac), trackH, trackH / 2, MRP.Grad.Brand, 0)
	end

	local time = fmtDuration(math.floor(p.ms / 1000)) .. " / " .. fmtDuration(math.floor(p.rp:Duration() / 1000))
	MRP.Draw.Text(time, MRP.Font.HudStrong, w - pad - MRP.SH(16), ty, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	MRP.Draw.Text("Espace : lecture   ←  → : 5 s   Retour arrière : fermer", MRP.Font.HudMicro,
		w / 2, barY - MRP.SH(MRP.Space.SM), MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

function PANEL:OnMousePressed(code)
	local p = self.p
	if not p or code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()
	local tx, ty, tw, barH, pad = self:TrackRect()

	if my >= ty - barH / 2 and my <= ty + barH / 2 then
		if mx < tx then
			setPlaying(p, not p.playing)
		elseif mx <= tx + tw then
			seek(p, (mx - tx) / tw * p.rp:Duration())
		end
	end
end

function PANEL:OnKeyCodePressed(code)
	local p = self.p
	if not p then return end

	if code == KEY_SPACE then
		if not p.playing and p.ms >= p.rp:Duration() then seek(p, 0) end
		setPlaying(p, not p.playing)
	elseif code == KEY_LEFT then
		seek(p, p.ms - 5000)
	elseif code == KEY_RIGHT then
		seek(p, p.ms + 5000)
	elseif code == KEY_BACKSPACE or code == KEY_ESCAPE then
		B.StopPlayer()
	end
end

function PANEL:Think()
	 
	 
	if input.IsKeyDown(KEY_ESCAPE) and gui.IsGameUIVisible() then
		gui.HideGameUI()
		B.StopPlayer()
	end
end

vgui.Register("MRPBodycamPlayer", PANEL, "EditablePanel")


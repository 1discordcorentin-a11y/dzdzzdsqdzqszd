-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_export.lua
















local B = MRP_Bodycam
local NET = B.Net

local OUT_DIR = B.Dir .. "/exports"
file.CreateDir(B.Dir)
file.CreateDir(OUT_DIR)

local CHOICES = { 30, 60, 120, 300 }   

B.Last = B.Last or nil    

hook.Add("MRP.Bodycam.ClientStopped", "MRP_Bodycam.Export", function(segments)
	if #segments == 0 then return end

	B.Last = { segments = segments, stoppedAt = segments[#segments].wallEnd }
	MRP.Notify({
		title = "Bodycam",
		text = "Enregistrement prêt. Tapez mrp_bodycam pour en exporter un extrait avant le prochain allumage.",
		kind = "info", icon = "camera", life = 8,
	})
end)

local function fmt(s)
	return s >= 60 and string.format("%d min%s", math.floor(s / 60), s % 60 > 0 and string.format(" %02d", s % 60) or "")
		or string.format("%d s", s)
end

 
 
 

local job    

 
 
local function push()
	if job and job.inflight == 0 and job.parts[job.part] and RealTime() < (job.nextSend or 0) then
		timer.Create("MRP_Bodycam.ExportPace", job.nextSend - RealTime(), 1, push)
		return
	end

	while job and job.inflight < 1 and job.parts[job.part] do
		local data = job.parts[job.part]
		local piece = string.sub(data, job.offset + 1, job.offset + B.ExportChunk)

		net.Start(NET.ExportChunk)
		net.WriteUInt(#piece, 16)
		net.WriteData(piece, #piece)
		net.SendToServer()

		job.inflight = job.inflight + 1
		job.offset = job.offset + #piece
		job.nextSend = RealTime() + #piece / B.ExportRate
		if job.offset >= #data then job.part, job.offset = job.part + 1, 0 end
	end
end

net.Receive(NET.ExportAck, function()
	if not job then return end
	if not job.started then
		job.started = true
	else
		job.inflight = math.max(0, job.inflight - 1)
	end
	push()
end)

local function export(seconds)
	local last = B.Last
	if not last then return end

	local to = last.stoppedAt
	local from = to - seconds * 1000

	local chosen, parts = {}, {}
	for _, seg in ipairs(last.segments) do
		if seg.wallEnd > from and seg.wallStart < to then
			local data = file.Read("videos/" .. seg.name .. ".webm", "GAME")
			if not data or #data < 16 then
				MRP.Notify("Bodycam : une tranche de vidéo est introuvable (" .. seg.name .. ").", "danger")
				return
			end
			chosen[#chosen + 1] = seg
			parts[#parts + 1] = data
		end
	end

	if #chosen == 0 then
		MRP.Notify("Bodycam : rien à exporter sur cette durée.", "warning")
		return
	end

	from = math.max(from, chosen[1].wallStart)

	job = { parts = parts, part = 1, offset = 0, inflight = 0, started = false }

	net.Start(NET.ExportStart)
	net.WriteDouble(from)
	net.WriteDouble(to)
	net.WriteUInt(#chosen, 4)
	for i, seg in ipairs(chosen) do
		net.WriteDouble(seg.wallStart)
		net.WriteDouble(seg.wallEnd)
		net.WriteUInt(#parts[i], 32)
	end
	net.SendToServer()

	MRP.NotifyProgress("mrp_bodycam_export", "Export de l'extrait", 0)
end

 
 
 

net.Receive(NET.ExportState, function()
	local kind, text, frac = net.ReadString(), net.ReadString(), net.ReadFloat()

	if kind == "erreur" then
		job = nil
		MRP.NotifyKill("mrp_bodycam_export")
		MRP.Notify("Bodycam : " .. text, "danger", 8)
	elseif kind == "fini" then
		job = nil
		MRP.NotifyKill("mrp_bodycam_export")
		MRP.Notify({ title = "Bodycam", text = text, kind = "success", icon = "camera", life = 10 })
	else
		MRP.NotifyProgress("mrp_bodycam_export", text, frac)
	end
end)

local incoming

net.Receive(NET.ExportData, function()
	local kind = net.ReadUInt(2)

	if kind == 1 then
		job = nil
		incoming = { size = net.ReadUInt(32), parts = {}, got = 0 }
		return
	end

	if not incoming then return end

	local n = net.ReadUInt(16)
	incoming.parts[#incoming.parts + 1] = net.ReadData(n)
	incoming.got = incoming.got + n
	MRP.NotifyProgress("mrp_bodycam_export", "Réception de la vidéo finale", incoming.got / math.max(incoming.size, 1))

	if incoming.got >= incoming.size then
		local name = "bodycam_" .. os.date("%Y-%m-%d_%H-%M-%S") .. ".dat"
		file.Write(OUT_DIR .. "/" .. name, table.concat(incoming.parts))
		incoming = nil

		MRP.NotifyKill("mrp_bodycam_export")
		MRP.Notify({
			title = "Bodycam : vidéo prête",
			text = "garrysmod/data/" .. OUT_DIR .. "/" .. name .. " - renommez-la en .mp4 pour la regarder ou la publier.",
			kind = "success", icon = "camera", life = 20,
		})
		print("[mrp_bodycam] vidéo exportée : garrysmod/data/" .. OUT_DIR .. "/" .. name .. " (renommer en .mp4)")
	end
end)

 
 
 

local frame

function B.OpenExport()
	if IsValid(frame) then frame:Close() return end

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Bodycam")
	frame:SetSubtitle("Exporter un extrait")
	frame:SetResponsiveSize(0.3, 0.32, 480, 300, 640, 420)
	if frame.SetVeil then frame:SetVeil(false) end
	frame:Open()

	local last = B.Last
	local total = 0
	if last then
		local first = last.segments[1].wallStart
		total = math.floor((last.stoppedAt - first) / 1000)
	end

	local text = vgui.Create("MRPLabel", frame.Body)
	text:Dock(TOP)
	text:SetRole("Body")
	text:SetWrap(true)
	text:SetAutoHeight(true)
	text:SetColor(MRP.Color.TextMuted)

	if B.Rec and B.Rec.on then
		text:SetText("La caméra tourne encore : coupez-la d'abord.")
		return
	end

	if not last or total <= 0 then
		text:Remove()

		local slot = vgui.Create("MRPPlaceholder", frame.Body)
		slot:Dock(TOP)
		slot:SetIcon("camera")
		slot:SetTitle("Aucun enregistrement")
		slot:SetText("Allumez votre bodycam en service, puis coupez-la")
		return
	end

	text:SetText(string.format("Dernier enregistrement : %s, arrêté à %s. Choisissez la durée à garder avant l'arrêt. "
		.. "Il sera remplacé au prochain allumage de la caméra.",
		fmt(total), os.date("%H:%M", math.floor(last.stoppedAt / 1000))))

	local row = vgui.Create("MRPRow", frame.Body)
	row:Dock(BOTTOM)
	row:SetAlign("right")

	local shown = {}
	for _, s in ipairs(CHOICES) do
		if s < total then shown[#shown + 1] = s end
	end
	shown[#shown + 1] = total

	for i, s in ipairs(shown) do
		local b = row:Add("MRPButton")
		b:SetVariant(i == #shown and "primary" or "outline")
		b:SetLabel(i == #shown and ("Tout (" .. fmt(s) .. ")") or fmt(s))
		b:SizeToLabel()
		b.DoClick = function()
			frame:Close()
			export(s)
		end
	end
end

concommand.Add("mrp_bodycam", function() B.OpenExport() end)


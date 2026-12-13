-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_target.lua























local A = MRP_Admin
local M = A.Mod

 
local CONE = 8

 
 
 
local function rpName(p)
	if not IsValid(p) then return "?" end

	local rp = hook.Run("MRP.VraiNom", p) or (p.getDarkRPVar and p:getDarkRPVar("rpname"))

	if isstring(rp) and rp ~= "" then return rp end

	return p.SteamName and p:SteamName() or p:Nick()
end

local function steamName(p)
	return IsValid(p) and (p.SteamName and p:SteamName() or p:Nick()) or "?"
end

 
 
 

 
local function scaleRows(kind)
	local lp = LocalPlayer()
	local out = {}

	for _, row in ipairs(A.Scale()) do
		if row.kind == kind then
			if kind == "kick" and M.Can(lp, "kick") then
				out[#out + 1] = row
			elseif kind == "ban" and M.CanBanFor(lp, row.minutes) then
				out[#out + 1] = row
			end
		end
	end

	return out
end

 
 
 
 
 
 
 
 
local function apply(target, row)
	if not IsValid(target) then return MRP.Notify("Le joueur s'est déconnecté.", "info") end

	local who = rpName(target) .. " (" .. steamName(target) .. ")"

	if row.kind == "kick" then
		return MRP.Confirm("Exclure " .. rpName(target) .. " ?", who .. "  -  " .. row.label,
			function()
				if IsValid(target) then M.Run("kick", target, false, row.label) end
			end, { confirmLabel = "Exclure", variant = "danger" })
	end

	local froze = false

	if M.Can(LocalPlayer(), "freeze") and not M.IsFrozen(target) then
		M.Run("freeze", target)
		froze = true
	end

	local final = row.minutes == 0

	MRP.Confirm(final and "Bannir définitivement ?" or ("Bannir " .. A.PenaltyText(row) .. " ?"),
		who .. "  -  " .. row.label,
		function()
			if not IsValid(target) then return end

			 
			if froze then M.Run("freeze", target, true) end

			M.Run("ban", target, false, row.minutes, row.label)
		end, {
			confirmLabel = final and "Bannir définitivement" or "Bannir",
			variant = "danger",
			onCancel = function()
				if froze and IsValid(target) then M.Run("freeze", target, true) end
			end,
		})
end

 
local FREE_DURATIONS = { 60, 360, 1440, 4320, 10080, 20160, 43200, 0 }

 
local function askFree(target, kind)
	local function reason(minutes)
		MRP.Prompt(kind == "kick" and "Exclure " .. rpName(target) or "Bannir " .. rpName(target), "Motif",
			function(text)
				text = string.Trim(text or "")

				if text ~= "" then apply(target, { label = text, kind = kind, minutes = minutes }) end
			end, { placeholder = "Ce que le joueur a fait", confirmLabel = "Valider" })
	end

	if kind == "kick" then return reason() end

	local choices = {}

	for _, m in ipairs(FREE_DURATIONS) do
		if M.CanBanFor(LocalPlayer(), m) then
			choices[#choices + 1] = { label = A.PenaltyText({ kind = "ban", minutes = m }), data = m }
		end
	end

	if #choices == 0 then return end

	MRP.Choose("Bannir " .. rpName(target), choices, function(_, _, m) reason(m) end,
		{ subtitle = "Durée, puis motif" })
end

 
local function chooseRow(target, kind)
	local choices = {}

	for _, row in ipairs(scaleRows(kind)) do
		choices[#choices + 1] = { label = row.label .. "  -  " .. A.PenaltyText(row), data = row }
	end

	choices[#choices + 1] = { label = "Autre motif…", data = false, icon = "edit" }

	MRP.Choose((kind == "kick" and "Exclure " or "Bannir ") .. rpName(target), choices, function(_, _, row)
		if row then return apply(target, row) end

		askFree(target, kind)
	end, { subtitle = "Barème" })
end

local function rowPills(target, kind)
	local pills = {}

	for _, row in ipairs(scaleRows(kind)) do
		pills[#pills + 1] = {
			label = row.label,
			detail = A.PenaltyText(row),
			icon = kind == "kick" and "logout" or (row.minutes == 0 and "error" or "clock"),
			run = function() apply(target, row) end,
		}
	end

	pills[#pills + 1] = { label = "Autre motif", icon = "edit", run = function() askFree(target, kind) end }

	return pills
end

 
 
A.ChooseSanction = chooseRow
A.ScaleRows = scaleRows

 
 
 












local function sitOf(p)
	local id = istable(sReport) and sReport.GetNetVar and sReport.GetNetVar(p, "sit")

	return (isnumber(id) and id > 0) and id or nil
end

local function sendSit(write)
	net.Start("sReport:Networking")
		write()
	net.SendToServer()
end

 
function A.EntretienItem(target)
	local lp = LocalPlayer()

	if not istable(sReport) or not isfunction(sReport.HasPermission) then return end
	if not sReport.HasPermission(lp, "sReport_Sit") then return end

	local mine, theirs = sitOf(lp), sitOf(target)

	 
	if not mine and not theirs then
		return {
			label = "Entretien", icon = "users",
			run = function()
				if not IsValid(target) then return end

				sendSit(function()
					net.WriteUInt(4, 3)
					net.WriteEntity(target)
				end)
			end,
		}
	end

	if not mine or not (sReport.hasSitPerms and sReport.hasSitPerms(lp, mine)) then return end

	 
	if theirs == mine then
		return {
			label = "Retirer de l'entretien", icon = "logout",
			run = function()
				if not IsValid(target) then return end

				sendSit(function()
					net.WriteUInt(2, 3)
					net.WriteUInt(2, 2)
					net.WriteString(target:IsBot() and tostring(target:EntIndex()) or target:SteamID64())
				end)
			end,
		}
	end

	if theirs then return end

	 
	return {
		label = "Ajouter à l'entretien", icon = "users",
		run = function()
			if not IsValid(target) then return end

			sendSit(function()
				net.WriteUInt(2, 3)
				net.WriteUInt(1, 2)
				net.WriteEntity(target)
			end)
		end,
	}
end

 
 
 






local function askVehicle(target, idx)
	if not IsValid(target) then return MRP.Notify("Le joueur s'est déconnecté.", "info") end

	net.Start("mrp_admin.vehicule")
		net.WriteUInt(target:UserID(), 16)
		net.WriteUInt(idx or 0, 16)
	net.SendToServer()
end

A.GotoVehicle = askVehicle

net.Receive("mrp_admin.vehicule", function()
	local target = Player(net.ReadUInt(16))
	local rows = MRP.Net.ReadTable(16000)

	if not IsValid(target) or not istable(rows) then return end

	local choices = {}

	for _, r in ipairs(rows) do
		local meta = ("à %d m de lui"):format(r.dist or 0)

		if r.driver then meta = meta .. ", conduit par " .. r.driver end

		choices[#choices + 1] = { label = ("%s (%s)"):format(r.name, meta), data = r.idx, icon = "gauge" }
	end

	MRP.Choose("Véhicules de " .. rpName(target), choices, function(_, _, idx)
		askVehicle(target, idx)
	end, { subtitle = "Le plus proche de lui en premier" })
end)

local function vehicleItem(target)
	return {
		label = "Son véhicule", icon = "gauge",
		run = function() askVehicle(target) end,
	}
end

 
 
 

local function buildItems(target)
	local lp = LocalPlayer()
	local out = {}

	local function add(id, def)
		def.id = "mrp_admin.target." .. id
		out[#out + 1] = def
	end

	 
	 
	 
	 
	 
	 
	local function addCopy()
		local copy = {
			label = "Copier le Steam ID", icon = "license",
			run = function()
				if not IsValid(target) then return MRP.Notify("Le joueur s'est déconnecté.", "info") end

				SetClipboardText(target:SteamID())
				MRP.Notify("Steam ID de " .. rpName(target) .. " copié : " .. target:SteamID(), "info")
			end,
		}

		 
		 
		local Menu = A.Menu
		local fiche

		if Menu and Menu.CanOpen and Menu.OpenFiche and Menu.CanOpen() then
			fiche = {
				label = "Fiche", icon = "user",
				run = function()
					if not IsValid(target) then return MRP.Notify("Le joueur s'est déconnecté.", "info") end

					Menu.OpenFiche({ uid = target:UserID(), sid = target:SteamID64() })
				end,
			}
		end

		local max = MRP_Context and MRP_Context.Config and MRP_Context.Config.MaxItems or 12

		if #out < max then
			if not fiche then return add("steamid", copy) end

			return add("fiche", {
				label = fiche.label, icon = fiche.icon, run = fiche.run,
				pills = function() return { { label = "Ouvrir sa fiche", icon = "user", run = fiche.run }, copy } end,
			})
		end

		for _, def in ipairs(out) do
			if def.id == "mrp_admin.target.logs" then
				local open = def.run

				def.pills = function()
					local pills = { { label = "Ouvrir les logs", icon = "layers", run = open } }

					if fiche then pills[#pills + 1] = fiche end

					pills[#pills + 1] = copy

					return pills
				end

				return
			end
		end
	end

	 
	 
	local function addVehicle()
		if not M.Can(lp, "goto") then return end

		local item = vehicleItem(target)
		local max = MRP_Context and MRP_Context.Config and MRP_Context.Config.MaxItems or 12

		 
		if #out < max - 1 then return add("vehicle", item) end

		for _, id in ipairs({ "mrp_admin.target.spectate", "mrp_admin.target.logs" }) do
			for _, def in ipairs(out) do
				if def.id == id and not def.pills then
					local first = { label = def.label, icon = def.icon, run = def.run }

					def.pills = function() return { first, item } end

					return
				end
			end
		end

		if #out < max then add("vehicle", item) end
	end

	 
	 
	 
	local dead = not target:Alive()

	if A.IsDownOrDead(target) and MRP.HasAccess(lp, "mrp_medic_respawn") then
		add("revive", {
			label = "Réanimer", icon = "heart",
			run = function()
				if IsValid(target) then RunConsoleCommand("mrp_medic_revive", target:SteamID()) end
			end,
		})
	end

	local sit = A.EntretienItem(target)

	if sit then add("sit", sit) end

	 
	 
	if dead then
		if M.Can(lp, "kick") then
			add("kick", {
				label = "Exclure", icon = "logout",
				run = function() chooseRow(target, "kick") end,
				pills = function() return rowPills(target, "kick") end,
			})
		end

		if M.BanRange(lp) then
			add("ban", {
				label = "Bannir", icon = "error",
				run = function() chooseRow(target, "ban") end,
				pills = function() return rowPills(target, "ban") end,
			})
		end

		if A.HasPlayerWarns() then
			add("warns", {
				label = "Avertir", icon = "warning",
				run = function() A.WarnTarget(target) end,
				pills = function() return A.WarnPills(target) end,
			})
		end

		if A.HasPlayerLogs() then
			add("logs", { label = "Logs", icon = "layers", run = function() A.OpenPlayerLogs(target) end })
		end

		addVehicle()
		addCopy()

		return out
	end

	if M.Can(lp, "freeze") then
		local frozen = M.IsFrozen(target)

		add("freeze", {
			label = frozen and "Dégeler" or "Geler", icon = frozen and "unlock" or "lock",
			run = function() M.Run("freeze", target, frozen) end,
		})
	end

	if M.Can(lp, "jail") then
		local jailed = M.IsJailed(target)

		add("jail", {
			label = jailed and "Libérer" or "Cellule", icon = jailed and "unlock" or "key",
			run = function() M.Run("jail", target, jailed) end,
		})
	end

	if M.Can(lp, "strip") then
		add("strip", { label = "Désarmer", icon = "weapon", run = function() M.Run("strip", target) end })
	end

	if M.Can(lp, "kick") then
		add("kick", {
			label = "Exclure", icon = "logout",
			run = function() chooseRow(target, "kick") end,
			pills = function() return rowPills(target, "kick") end,
		})
	end

	if M.BanRange(lp) then
		add("ban", {
			label = "Bannir", icon = "error",
			run = function() chooseRow(target, "ban") end,
			pills = function() return rowPills(target, "ban") end,
		})
	end

	if M.Can(lp, "spectate") then
		add("spectate", { label = "Observer", icon = "eye", run = function() M.Run("spectate", target) end })
	end

	if M.Can(lp, "slay") then
		add("slay", { label = "Tuer", icon = "combat", run = function() M.Run("slay", target) end })
	end

	local canGag, canMute = M.Can(lp, "gag"), M.Can(lp, "mute")

	if canGag or canMute then
		local gagged, muted = M.IsGagged(target), M.IsMuted(target)

		add("voice", {
			label = "Voix et chat", icon = "mic",
			 
			 
			run = function()
				local restore = (not canGag or gagged) and (not canMute or muted)

				if canGag and gagged == restore then M.Run("gag", target, restore) end
				if canMute and muted == restore then M.Run("mute", target, restore) end
			end,
			pills = function()
				local pills = {}

				if canGag then
					pills[#pills + 1] = { label = gagged and "Rendre la voix" or "Couper la voix", icon = "mic",
						run = function() M.Run("gag", target, gagged) end }
				end

				if canMute then
					pills[#pills + 1] = { label = muted and "Rendre le chat" or "Couper le chat", icon = "message",
						run = function() M.Run("mute", target, muted) end }
				end

				return pills
			end,
		})
	end

	if A.HasPlayerWarns() then
		add("warns", {
			label = "Avertir", icon = "warning",
			run = function() A.WarnTarget(target) end,
			pills = function() return A.WarnPills(target) end,
		})
	end

	if A.HasPlayerLogs() then
		add("logs", { label = "Logs", icon = "layers", run = function() A.OpenPlayerLogs(target) end })
	end

	addVehicle()
	addCopy()

	return out
end

 
 
 

local CARD_W, CARD_GAP = 380, 330

local function drawCard(panel, target, appear)
	if not IsValid(target) then return end

	local S = MRP.S
	local x = panel.m_cx + S(CARD_GAP)
	local pad = S(16)
	local w = S(CARD_W)

	local fTitle = MRP.Font.H3 or MRP.Font.Title
	local fText = MRP.Font.Small or MRP.Font.Body
	local fStrong = MRP.Font.SmallStrong or fText
	local lh = draw.GetFontHeight(fText) + S(4)

	local _, state, details = A.PlayerFacts(target)
	local lines = {}

	for _, l in ipairs(state) do lines[#lines + 1] = l end

	if A.InGroups(LocalPlayer(), "vision_groups") then
		for _, l in ipairs(details) do lines[#lines + 1] = l end
	end

	 
	local action

	if panel.m_pill and panel.m_pills and panel.m_pills[panel.m_pill] then
		local pill = panel.m_pills[panel.m_pill]
		local owner = panel.Items[panel.m_pillOwner]

		action = (owner and owner.label .. "  -  " or "") .. pill.label .. (pill.detail and ("  -  " .. pill.detail) or "")
	elseif panel.m_sel and panel.Items[panel.m_sel] then
		action = panel.Items[panel.m_sel].label
	end

	local titleH = draw.GetFontHeight(fTitle)
	local h = pad * 2 + titleH + S(4) + lh + S(10) + #lines * lh + (action and (S(12) + lh) or 0)
	local y = panel.m_cy - h / 2

	surface.SetAlphaMultiplier(appear)

	MRP.Draw.RoundedBox(x, y, w, h, S(12), MRP.Color.OverlayBg)

	local ty = y + pad

	MRP.Draw.Text(MRP.Truncate(rpName(target), fTitle, w - pad * 2), fTitle, x + pad, ty,
		MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	ty = ty + titleH + S(4)

	MRP.Draw.Text(MRP.Truncate(steamName(target), fText, w - pad * 2), fText, x + pad, ty,
		MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	ty = ty + lh + S(10)

	for _, l in ipairs(lines) do
		MRP.Draw.Text(MRP.Truncate(l, fText, w - pad * 2), fText, x + pad, ty,
			MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		ty = ty + lh
	end

	if action then
		ty = ty + S(12)

		MRP.Draw.Text(MRP.Truncate(action, fStrong, w - pad * 2), fStrong, x + pad, ty,
			MRP.Brand.Peach, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	surface.SetAlphaMultiplier(1)
end

 
 
 

hook.Add("MRP_Context.Override", "MRP_Admin.Target", function(ply)
	if not A.IsOnDuty(ply) or not A.InGroups(ply, "wheel_groups") then return end

	local range = math.Clamp(A.Vision.range:GetInt(), 200, 30000)
	local target = A.AimedPlayer(ply, CONE, range, function(p) return M.CanTarget(ply, p) end, true)

	if not IsValid(target) then return end

	local items = buildItems(target)

	if #items == 0 then return end

	A.Focus = target

	return {
		items = items,
		hub = rpName(target),
		paint = function(panel, appear) drawCard(panel, target, appear) end,
		onClose = function()
			if A.Focus == target then A.Focus = nil end
		end,
	}
end)


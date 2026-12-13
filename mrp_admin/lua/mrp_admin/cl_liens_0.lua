-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_liens.lua




























local A = MRP_Admin

local function hasCommand(name)
	return concommand.GetTable()[name] ~= nil
end

local function sreportCan(perm)
	local lp = LocalPlayer()

	return istable(sReport) and isfunction(sReport.HasPermission) and sReport.HasPermission(lp, perm) == true
end

local function hasLogs()
	return istable(GAS) and istable(GAS.Logging)
end

local function hasWarns()
	return A.CanWarn ~= nil and A.CanWarn()
end

 
local function eprotectCan()
	local cfg = istable(eProtect) and istable(eProtect.config) and eProtect.config["permission"]

	return istable(cfg) and cfg[LocalPlayer():GetUserGroup()] == true
end

local function gprotectCan(perm)
	return istable(gProtect) and isfunction(gProtect.HasPermission) and gProtect.HasPermission(LocalPlayer(), perm) == true
end

 
A.Links = {
	{
		 
		id = "sanctions", label = "Modernly Menu", icon = "shield",
		ok = function() return A.Menu ~= nil and A.Menu.CanOpen ~= nil and A.Menu.CanOpen() end,
		open = function() A.Menu.Open() end,
	},
	{
		id = "xgui", label = "Menu ULX", icon = "settings",
		 
		 
		ok = function() return A.Mod.Ready() end,
		open = function() A.Mod.OpenMenu() end,
	},
	{
		id = "tickets", label = "Tickets en cours", icon = "bell",
		ok = function() return hasCommand("sreport_activemenu") and sreportCan("sReport_ActiveMenu") end,
		open = function() RunConsoleCommand("sreport_activemenu") end,
	},
	{
		id = "sreport", label = "sReport", icon = "message",
		ok = function() return hasCommand("sreport_admin") and sreportCan("sReport_AdminMenu") end,
		open = function() RunConsoleCommand("sreport_admin") end,
	},
	{
		id = "logs", label = "Logs", icon = "layers",
		ok = hasLogs,
		open = function() RunConsoleCommand("gmodadminsuite", "logging") end,
	},
	{
		id = "warns", label = "Avertissements", icon = "warning",
		ok = hasWarns,
		open = function() A.OpenWarns() end,
	},
	{
		id = "eprotect", label = "eProtect", icon = "lock",
		ok = function() return hasCommand("eprotect_menu") and eprotectCan() end,
		open = function() RunConsoleCommand("eprotect_menu") end,
	},
	{
		id = "gprotect", label = "gProtect", icon = "box",
		ok = function()
			return hasCommand("gprotect_settings") and (gprotectCan("gProtect_Settings") or gprotectCan("gProtect_DashboardAccess"))
		end,
		open = function() RunConsoleCommand("gprotect_settings") end,
	},
	{
		id = "stats", label = "Statistiques", icon = "gauge",
		ok = function()
			return hasCommand("mrp_stats") and istable(MRP_Stats) and MRP_Stats.PRIV ~= nil
				and MRP.HasAccess(LocalPlayer(), MRP_Stats.PRIV)
		end,
		open = function() RunConsoleCommand("mrp_stats") end,
	},
}

 
function A.AvailableLinks()
	local out = {}

	for _, l in ipairs(A.Links) do
		local ok, yes = pcall(l.ok)

		if ok and yes then out[#out + 1] = l end
	end

	return out
end





A.HasPlayerLogs = hasLogs
A.HasPlayerWarns = hasWarns

 
 
 
function A.OpenPlayerLogs(p)
	if not hasLogs() or not IsValid(p) then return end

	local L = GAS.Logging

	if IsValid(L.Menu) and L.Menu.ViewPlayerLogs then
		L.Menu:ViewPlayerLogs(p:AccountID(), p)
	else
		L.ViewLogs = p:AccountID()
		L.ViewLogsPly = p
		L.ViewLogsDeepStorage = nil

		RunConsoleCommand("gmodadminsuite", "logging")
	end
end

 
 
 
function A.OpenPlayerLogsId(sid64)
	if not hasLogs() or not isstring(sid64) or not string.match(sid64, "^7656119%d+$") then return end

	local p = player.GetBySteamID64(sid64)

	if IsValid(p) then return A.OpenPlayerLogs(p) end

	local steamid = util.SteamIDFrom64(sid64)
	local y, z = string.match(steamid or "", "^STEAM_%d:(%d):(%d+)$")

	if not y then return end

	local account = tonumber(z) * 2 + tonumber(y)
	local L = GAS.Logging

	if IsValid(L.Menu) and L.Menu.ViewPlayerLogs then
		L.Menu:ViewPlayerLogs(account)
	else
		L.ViewLogs = account
		L.ViewLogsPly = nil
		L.ViewLogsDeepStorage = nil

		RunConsoleCommand("gmodadminsuite", "logging")
	end
end

 
function A.OpenPlayerWarns(p)
	if not hasWarns() or not IsValid(p) then return end

	A.OpenWarns(p)
end








local function gprotectCadence()
	if timer.Exists("gP:updateLookAt") then timer.Adjust("gP:updateLookAt", 0.2) end
end

hook.Add("InitPostEntity", "MRP_Admin.gProtectCadence", gprotectCadence)
gprotectCadence()


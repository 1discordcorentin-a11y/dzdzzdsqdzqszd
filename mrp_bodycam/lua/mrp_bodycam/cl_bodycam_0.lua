-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/cl_bodycam.lua







local B = MRP_Bodycam

local GROUP = "Police"

if MRP.Keys then
	MRP.Keys.Register({
		id = "bodycam_toggle", group = GROUP, order = 40,
		label = "Bodycam : allumer / couper",
		help = "Couper sauvegarde les dernières minutes",
		convar = "mrp_bodycam_key_toggle",
	})
end

local function toggle()
	net.Start(B.Net.Toggle)
	net.SendToServer()
end

concommand.Add("mrp_bodycam_toggle", toggle)

 
local function inputFree(me)
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
	if IsValid(vgui.GetKeyboardFocus()) then return false end
	if me:IsTyping() then return false end
	return true
end

local edges = {}

local function pressed(id, free)
	local code = MRP.Keys and MRP.Keys.Get(id) or 0
	local down = free and code > 0 and input.IsButtonDown(code)
	local was = edges[id]

	edges[id] = down

	return down and not was
end

hook.Add("Think", "MRP_Bodycam.Input", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local free = inputFree(me)

	if pressed("bodycam_toggle", free) then toggle() end
end)


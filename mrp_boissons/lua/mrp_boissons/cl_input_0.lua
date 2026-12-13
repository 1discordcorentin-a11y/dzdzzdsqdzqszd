-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/cl_input.lua














local B = MRP_Boissons

local KEY_ID = "boissons_uriner"

if MRP.Keys and MRP.Keys.Register then
	MRP.Keys.Register({
		id = KEY_ID,
		group = "Personnage",
		label = "Uriner",
		help = "Maintenir pour se soulager, là où l'on vise. La barre d'urine se remplit en buvant.",
		convar = "mrp_boissons_uriner_key",
		default = KEY_U,
		order = 50,
	})
end

local held = false

local function send(start)
	if held == start then return end
	held = start
	net.Start("MRP_Boissons.Pee")
	net.WriteBool(start)
	net.SendToServer()
end

concommand.Add("+mrp_uriner", function() send(true) end)
concommand.Add("-mrp_uriner", function() send(false) end)

local function typing()
	local lp = LocalPlayer()
	return gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.GetKeyboardFocus() ~= nil
		or (IsValid(lp) and lp:IsTyping()) or vgui.CursorVisible()
		or (MRP.Keys and MRP.Keys.IsCapturing and MRP.Keys.IsCapturing())
end

local function keyCode()
	if MRP.Keys and MRP.Keys.Get then return MRP.Keys.Get(KEY_ID) end
	return KEY_U
end

hook.Add("Think", "MRP_Boissons.Touche", function()
	local code = keyCode()
	if not code or code <= 0 then
		if held then send(false) end
		return
	end
	local down = (code >= MOUSE_FIRST and input.IsMouseDown(code) or input.IsKeyDown(code)) and not typing()
	if down ~= held then send(down) end
end)

 

if MRP.IconImage and MRP.IconFile then
	MRP.IconImage("mrp_vessie", MRP.IconFile("mrp_vessie", "ic26_dash_water.png"))
end

local function addBar()
	if not MRP_HUD or not MRP_HUD.AddBar or not MRP_HUD.SetProvider then return false end
	 
	MRP_HUD.SetProvider("mrp_vessie", function(ply)
		if not B.On("pee") then return nil end
		local v = B.Bladder(ply)
		if v < 1 then return nil end
		return v, B.BladderMax
	end)
	MRP_HUD.AddBar({ key = "mrp_vessie", source = "Provided", provider = "mrp_vessie", icon = "mrp_vessie", grad = "Hunger", critical = false })
	return true
end

if not addBar() then
	hook.Add("InitPostEntity", "MRP_Boissons.Barre", function()
		timer.Simple(1, addBar)
	end)
end


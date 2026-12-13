-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/cl_quick.lua







local A = MRP_Admin
local S = MRP.S
local Space = MRP.Space

local function title(parent, text, top)
	local l = parent:Add("MRPLabel")
	l:Dock(TOP)
	l:SetRole("SmallStrong")
	l:SetUppercase(true)
	l:SetText(text)
	l:SetColor(MRP.Color.TextMuted)
	l:DockMargin(0, top == false and 0 or S(Space.MD), 0, S(Space.XS))
	l:SizeToContentsY()

	return l
end

local function smallFrame(name, titleText, subtitle, w, h, noOpen)
	if IsValid(A[name]) then A[name]:Close() end

	local f = vgui.Create("MRPFrame")

	f:SetTitle(titleText)
	f:SetSubtitle(subtitle)
	f:SetSize(S(w), S(h))
	f:SetModal(false)

	if not noOpen then f:Open() end

	A[name] = f

	return f
end

 
 
 
local function fitAndOpen(f, col)
	 
	 
	f:InvalidateLayout(true)
	f.Body:InvalidateLayout(true)
	col:InvalidateLayout(true)

	for _, child in ipairs(col:GetChildren()) do child:InvalidateLayout(true) end

	col:InvalidateLayout(true)

	local _, top, _, bottom = f.Body:GetDockPadding()

	f:SetTall(math.min(f:HeaderHeight() + top + bottom + col:GetTall(), ScrH() - S(80)))
	f:Open()
end





local RANGES = {
	{ label = "1 000", value = 1000 },
	{ label = "3 000", value = 3000 },
	{ label = "6 000", value = 6000 },
	{ label = "Toute la carte", value = 30000 },
}

function A.OpenQuickSettings()
	local lp = LocalPlayer()
	local f = smallFrame("QuickSettings", "Paramètres du poste", "Prend effet tout de suite", 480, 760, true)

	f:SetBodyPadding(Space.LG)

	local sc = f.Body:Add("MRPColumn")
	sc:Dock(TOP)
	sc:SetGap(0)

	local onDuty = A.IsOnDuty(lp)

	title(sc, "Service", false)

	 
	 
	 
	if onDuty then
		local function duty(label, checked, op)
			local t = sc:Add("MRPToggle")
			t:Dock(TOP)
			t:SetLabel(label)
			t:SetChecked(checked, true)
			t.OnChange = function() A.SendDuty(op) end
		end

		duty("Invisible pour les joueurs", A.IsCloaked(lp), 3)
		duty(("Noclip (touche %s aussi)"):format(MRP.Keys.Bind("noclip")), lp:GetMoveType() == MOVETYPE_NOCLIP, 4)
		duty("Invulnérable", lp:GetNW2Bool("mrp_admin_god", true), 5)

		 
		if A.NoclipCvar and A.ClampNoclip then
			local speed = sc:Add("MRPSlider")
			speed:Dock(TOP)
			speed:DockMargin(0, S(Space.SM), 0, 0)
			speed:SetLabel("Vitesse du noclip")
			speed:SetSuffix(" ×")
			speed:SetMin(A.NOCLIP_MIN)
			speed:SetMax(A.NoclipMax())
			speed:SetDecimals(1)
			speed:SetValue(A.ClampNoclip(A.NoclipCvar:GetFloat()), true)
			speed.OnValueCommitted = function(_, v)
				RunConsoleCommand(A.NoclipCvar:GetName(), tostring(A.ClampNoclip(v)))
			end
		end
	else
		local l = sc:Add("MRPLabel")
		l:Dock(TOP)
		l:SetRole("Body")
		l:SetColor(MRP.Color.TextSoft)
		l:SetWrap(true)
		l:SetAutoHeight(true)
		l:SetText("Invisibilité, noclip et invulnérabilité n'existent qu'en poste. "
			.. "Hors poste, tu joues ton personnage, visible comme tout le monde.")
		l:SizeToContentsY()
	end

	 
	 
	if A.TicketsCvar and A.Setting("sreport_duty") == true and A.Setting("sreport_hors_poste") ~= false then
		title(sc, "Tickets")

		local t = sc:Add("MRPToggle")
		t:Dock(TOP)
		t:SetLabel("Voir les tickets hors poste")
		t:SetChecked(A.TicketsCvar:GetBool(), true)
		t.OnChange = function(_, on)
			RunConsoleCommand(A.TicketsCvar:GetName(), on and "1" or "0")
			A.SendDuty(6)
		end

		local l = sc:Add("MRPLabel")
		l:Dock(TOP)
		l:DockMargin(0, S(Space.XS), 0, 0)
		l:SetRole("Small")
		l:SetColor(MRP.Color.TextSoft)
		l:SetWrap(true)
		l:SetAutoHeight(true)
		l:SetText(A.Setting("sreport_prise_poste") ~= false
			and "Tu reçois les tickets même en jouant ton personnage. En prendre un te met en poste."
			or "Tu reçois les tickets même en jouant ton personnage.")
		l:SizeToContentsY()
	end

	title(sc, "Vision staff")

	local function vision(cvar, label)
		local t = sc:Add("MRPToggle")
		t:Dock(TOP)
		t:SetLabel(label)
		t:SetChecked(cvar:GetBool(), true)
		t.OnChange = function(_, on) RunConsoleCommand(cvar:GetName(), on and "1" or "0") end
	end

	vision(A.Vision.names, "Noms à travers les murs")
	vision(A.Vision.boxes, "Silhouettes")
	vision(A.Vision.lines, "Lignes vers les joueurs")
	vision(A.Vision.owner, "Propriétaire de ce que je vise")
	vision(A.Vision.staff, "Inclure le staff")

	title(sc, "Portée de la vision")

	local grid = sc:Add("MRPGrid")
	grid:Dock(TOP)
	grid:SetColumns(2)
	grid:SetGap(Space.XS)

	local current = A.Vision.range:GetInt()
	local buttons = {}

	for _, r in ipairs(RANGES) do
		local b = grid:Add("MRPButton")
		b:SetButtonSize("sm")
		b:SetLabel(r.label)
		b:SetVariant(current == r.value and "secondary" or "ghost")
		b.DoClick = function()
			RunConsoleCommand(A.Vision.range:GetName(), tostring(r.value))

			for _, other in ipairs(buttons) do other:SetVariant(other == b and "secondary" or "ghost") end
		end

		buttons[#buttons + 1] = b
	end

	fitAndOpen(f, sc)
end


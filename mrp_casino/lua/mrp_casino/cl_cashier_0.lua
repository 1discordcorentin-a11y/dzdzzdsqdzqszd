-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_cashier.lua









local C = MRP_Casino

local function send(ent, buy, amount)
	net.Start(C.NET.Cashier)
		net.WriteEntity(ent)
		net.WriteBool(buy)
		net.WriteUInt(math.Clamp(math.floor(amount), 0, 4294967295), 32)
	net.SendToServer()
end

local function buy(ent)
	local money = LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or 0

	MRP.Prompt("Acheter des jetons", "Combien de jetons ? (1 jeton = 1 $)", function(n)
		if IsValid(ent) then send(ent, true, n) end
	end, {
		numeric = true, min = 1, max = C.CashierMax(),
		subtitle = "Sur vous : " .. MRP.Money(money),
		suffix = "jetons",
		confirmLabel = "Acheter",
	})
end

local function sell(ent)
	if C.Me.chips <= 0 then
		return MRP.Notify("Vous n'avez aucun jeton.", "info")
	end

	MRP.Prompt("Rendre des jetons", "Combien de jetons rendre ?", function(n)
		if IsValid(ent) then send(ent, false, n) end
	end, {
		numeric = true, min = 1, max = math.min(C.Me.chips, C.CashierMax()),
		default = math.min(C.Me.chips, C.CashierMax()),
		subtitle = "Votre solde : " .. C.Format(C.Me.chips),
		suffix = "jetons",
		confirmLabel = "Encaisser",
	})
end

 
 
net.Receive(C.NET.Cashier, function()
	local ent = net.ReadEntity()
	if not IsValid(ent) then return end

	local solde = function()
		return C.Me.loaded and ("Vos jetons : " .. C.Format(C.Me.chips)) or "Solde en chargement…"
	end

	if not MRP.Interact then return buy(ent) end

	MRP.Interact.Open({
		ent = ent,
		title = "Caisse du casino",
		subtitle = solde(),
		icon = "money",
		actions = {
			{ label = "Acheter des jetons", icon = "plus", onUse = function(e) buy(e) end },
			{ label = "Rendre des jetons", icon = "wallet",
			  enabled = function() return C.Me.chips > 0 end,
			  why = function() return "Vous n'avez aucun jeton." end,
			  onUse = function(e) sell(e) end },
		},
	})
end)

 
 
function C.AttachCashier(ent)
	MRP.World.Attach(ent, {
		icon = "money",
		title = "Caisse du casino",
		offset = 12,
		speed = 3,
		update = function(plate)
			plate.subtitle = C.Me.loaded and ("Vos jetons : " .. MRP.Number(C.Me.chips)) or "Solde en chargement…"
		end,
	})
end

 
for _, ent in ipairs(ents.FindByClass(C.Class.Cashier)) do C.AttachCashier(ent) end


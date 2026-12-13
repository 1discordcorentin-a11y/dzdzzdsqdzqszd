-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_admin.lua









local C = MRP_Casino

local GAME_NAME = {
	slot = "Machines à sous", blackjack = "Blackjack", roulette = "Roulette",
	poker = "Hold'em entre joueurs (caves)", holdem = "Casino Hold'em", wheel = "Roue de la fortune ($ offerts)",
}

local function row(parent, label, value, sub)
	local item = parent:Add("MRPListItem")
	item:Dock(TOP)
	item:DockMargin(0, 0, 0, sub and 0 or MRP.S(MRP.Space.XS))
	item:SetLabel(label)
	item:SetMeta(value)

	if sub then
		local note = parent:Add("MRPLabel")
		note:Dock(TOP)
		note:DockMargin(MRP.S(MRP.Space.SM), MRP.S(2), 0, MRP.S(MRP.Space.SM))
		note:SetRole("Small")
		note:SetColor(MRP.Color.TextMuted or MRP.Color.Text)
		note:SetWrap(true)
		note:SetText(sub)
	end

	return item
end

local function build(frame, data)
	frame.Body:Clear()

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	local function section(title)
		local t = scroll:Add("MRPSectionTitle")
		t:Dock(TOP)
		t:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.SM))
		t:SetText(title)
	end

	section("Jackpot")
	row(scroll, "Pot en cours", C.Format(data.pot or 0),
		("%.1f %% de chaque mise y part ; il tombe une fois sur %s tirages"):format((data.share or 0) * 100, MRP.Number(data.jackpotOdds or 0)))
	row(scroll, "Retour des machines hors jackpot", ("%.1f %%"):format((data.rtp or 0) * 100),
		("Un tirage sur %.1f est gagnant"):format(1 / math.max(0.001, data.freq or 1)))

	section("Par jeu")
	local totalW, totalP = 0, 0
	for _, g in ipairs(data.games or {}) do
		if GAME_NAME[g.game] then
			totalW, totalP = totalW + g.wagered, totalP + g.paid
			local profit = g.wagered - g.paid
			local rate = g.wagered > 0 and (g.paid / g.wagered * 100) or 0
			row(scroll, GAME_NAME[g.game], C.Format(profit),
				("%s parties, %s misés, %s rendus (%.1f %%)"):format(MRP.Number(g.rounds), MRP.Number(g.wagered), MRP.Number(g.paid), rate))
		end
	end
	row(scroll, "Bénéfice de la ville (sorti du serveur)", C.Format(totalW - totalP),
		"Ce que les joueurs ont perdu en tout, moins la mise de départ des jackpots")

	section("Joueurs connectés")
	if #(data.players or {}) == 0 then
		local empty = scroll:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetTall(MRP.S(140))
		if empty.SetTitle then empty:SetTitle("Personne n'a encore de solde chargé") end
	end
	for _, p in ipairs(data.players or {}) do
		row(scroll, p.name, C.Format(p.chips), p.loss > 0 and ("Perte du jour : " .. C.Format(p.loss)) or nil)
	end
end

function C.OpenAdmin()
	if IsValid(C.AdminFrame) then C.AdminFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Comptes du casino")
	f:SetSubtitle("Mises, gains, jackpot et soldes")
	f:SetResponsiveSize(0.42, 0.66, 560, 460, 860, 860)
	f:Open()
	C.AdminFrame = f

	net.Start(C.NET.Admin)
	net.SendToServer()
end

net.Receive(C.NET.Admin, function()
	local data = MRP.Net.ReadTable(60000)
	if istable(data) and IsValid(C.AdminFrame) then build(C.AdminFrame, data) end
end)


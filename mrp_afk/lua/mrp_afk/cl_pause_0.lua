-- oink.industries
-- lua source: addons/mrp_afk/lua/mrp_afk/cl_pause.lua










local A = MRP_AFK

if not (MRP_Pause and MRP_Pause.AddEntry and MRP_Pause.AddPage) then return end

local NB = string.char(0xC2, 0xA0)

local function ouverte()
	return A.Setting("enabled") == true and A.Setting("volontaire") == true
end

MRP_Pause.AddEntry({
	id = "mrp_afk", group = "main", order = 45,
	label = "AFK Farm", icon = "moon",
	hint = "Se mettre à l'abri et toucher un petit gain en son absence.",
	canSee = function() return ouverte() and not A.InFarm(LocalPlayer()) end,
	page = "mrp_afk",
})

MRP_Pause.AddPage("mrp_afk", {
	title = "AFK Farm",
	subtitle = "À l'abri, hors du monde, le temps de votre absence",
	build = function(body, menu)
		local function para(text, role, col)
			local l = body:Add("MRPLabel")
			l:SetRole(role or "Body")
			l:SetColor(col or MRP.Color.Text)
			l:SetWrap(true)
			l:SetText(text)
			l:Dock(TOP)
			l:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
			return l
		end

		para("Votre personnage quitte le monde" .. NB .. ": personne ne le voit, personne ne peut le toucher. "
			.. "Salaire, épargne, faim et temps de jeu sont en pause.", "Body", MRP.Color.TextMuted)

		 
		local gains = {}
		local mult = A.UltraMult(LocalPlayer())

		for _, r in ipairs(A.Setting("gains") or {}) do
			local k = A.Kinds[r.key]
			local n = math.floor((tonumber(r.montant) or 0) * ((r.ultra ~= false) and mult or 1) + 0.5)

			if k and r.actif ~= false and n > 0 then
				gains[#gains + 1] = ("%s toutes les %d min"):format(k.format and k.format(n) or tostring(n),
					math.max(1, tonumber(r.toutes) or 10))
			end
		end

		if #gains > 0 then
			local min = math.max(0, tonumber(A.Setting("min_gain")) or 0)
			para("Ce qui tombe" .. NB .. ": " .. table.concat(gains, ", ") .. "."
				.. (min > 0 and (" Rien avant " .. min .. " min.") or ""), "BodyStrong")
		end

		local r = A.Rangements()
		if #r > 0 then
			para("Ce qui est rangé en entrant" .. NB .. ": " .. table.concat(r, NB .. "; ") .. ".", "Body", MRP.Color.TextMuted)
		end

		local card = body:Add("MRPPauseCard")
		card:Setup({
			icon = "moon", title = "Entrer dans l'AFK Farm",
			text = "Une confirmation rappelle ce qui sera rangé.",
		})
		card:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		card.DoClick = function()
			if IsValid(menu) and menu.Close then menu:Close(true) end
			A.Demander()
		end
	end,
})


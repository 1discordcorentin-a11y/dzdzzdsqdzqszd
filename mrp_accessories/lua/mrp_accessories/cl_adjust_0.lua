-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/cl_adjust.lua

























local A = MRP_Accessories

 
local baseProfile = A.BaseProfile or A.Profile
A.BaseProfile = baseProfile

function A.Profile(model, slot)
	local p = A.ProfilePreview
	if p and p.slot == slot and isstring(model) and string.lower(model) == p.model then return p.adj end

	return baseProfile(model, slot)
end

local SLIDERS = {
	{ key = "u", label = "Hauteur",           kind = "pos" },
	{ key = "f", label = "Avant / arrière",   kind = "pos" },
	{ key = "l", label = "Gauche / droite",   kind = "pos" },
	{ key = "p", label = "Inclinaison",       kind = "ang" },
	{ key = "y", label = "Rotation",          kind = "ang" },
	{ key = "r", label = "Bascule",           kind = "ang" },
	{ key = "s", label = "Taille",            kind = "scale" },
}

local function copyAdj(adj)
	local c = A.NeutralAdjust()
	for k in pairs(c) do if adj and adj[k] ~= nil then c[k] = adj[k] end end
	return c
end

 







A.Draft = A.Draft or {}

 
function A.MyAdjust(id)
	return A.Mine.adjust[id] or A.Draft[id]
end

 
function A.SaveMyAdjust(id, adj)
	adj = A.ClampAdjust(adj, A.AdjustLimits())
	local keep = not A.IsNeutral(adj) and adj or nil

	if A.IsOwned(id) then
		A.SendAdjust(id, adj)
		A.Mine.adjust[id] = keep
		A.Draft[id] = nil
	else
		A.Draft[id] = keep
	end
end

 
 
hook.Add("MRP_Accessories.MineChanged", "MRP_Accessories.Draft", function()
	local delay = 0

	for id, adj in pairs(A.Draft) do
		if A.IsOwned(id) then
			A.Draft[id] = nil

			if not A.Mine.adjust[id] then
				A.Mine.adjust[id] = adj
				timer.Simple(delay, function() A.SendAdjust(id, adj) end)
				delay = delay + 0.3
			end
		end
	end
end)

 
local function buildSliders(host, adj, lim, onChange)
	local list = {}

	for _, def in ipairs(SLIDERS) do
		local s = host:Add("MRPSlider")
		s:SetLabel(def.label)

		if def.kind == "pos" then
			s:SetMin(-lim.pos) s:SetMax(lim.pos) s:SetDecimals(2) s:SetSuffix(" u")
		elseif def.kind == "ang" then
			s:SetMin(-lim.ang) s:SetMax(lim.ang) s:SetDecimals(1) s:SetSuffix("°")
		else
			s:SetMin(lim.scaleMin) s:SetMax(lim.scaleMax) s:SetDecimals(3) s:SetSuffix(" ×")
		end

		s:SetValue(adj[def.key], true)

		s.OnValueChanged = function(_, v)
			adj[def.key] = v
			onChange()
		end

		list[def.key] = s
	end

	return list
end






function A.BuildMyAdjust(host, item, opts)
	opts = opts or {}

	local owned = A.IsOwned(item.id)
	local adj = copyAdj(A.MyAdjust(item.id))
	local lim = A.AdjustLimits()

	local function live() if opts.onLive then opts.onLive(copyAdj(adj)) end end
	local function done() if opts.onClose then opts.onClose() end end

	local head = host:Add("MRPRow")
	head:SetAlign("between")

	local title = head:Add("MRPLabel")
	title:SetRole("H3")
	title:SetText("Ajuster : " .. item.name)
	title:SizeToContentsX()

	local closeBtn = head:Add("MRPIconButton")
	closeBtn:SetIcon("close")
	closeBtn.DoClick = done

	local help = host:Add("MRPLabel")
	help:SetRole("Small")
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetColor(MRP.Color.TextMuted)
	help:SetText(owned
		and "Pour ce personnage seulement, si la pièce tombe mal sur votre visage. Les axes suivent le corps : « hauteur » monte le long de la tête, même penchée."
		or "Réglez-la sur vous avant de l'acheter : ce réglage sera gardé à l'achat, pour ce personnage.")

	local sliders = buildSliders(host, adj, lim, live)

	local row = host:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	local save = row:Add("MRPButton")
	save:SetLabel(owned and "Enregistrer" or "Garder pour l'achat")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		A.SaveMyAdjust(item.id, adj)
		MRP.Play("Click")
		done()
	end

	local reset = row:Add("MRPButton")
	reset:SetLabel("Remettre à zéro")
	reset:SetVariant("ghost")
	reset:SetIcon("refresh")
	reset:SizeToLabel()
	reset.DoClick = function()
		local n = A.NeutralAdjust()
		for k, s in pairs(sliders) do
			adj[k] = n[k]
			s:SetValue(n[k], true)
		end
		live()
	end

	live()
end





function A.BakeAdjust(item, adj)
	local lm, s = A.ComposeLocal(item, adj)
	return { pos = lm:GetTranslation(), ang = lm:GetAngles(), scale = math.Round(s, 4) }
end

local function field(parent, label, value, numeric)
	local l = parent:Add("MRPLabel")
	l:SetRole("SmallStrong")
	l:SetText(label)

	local e = parent:Add("MRPTextEntry")
	if numeric then e:SetNumeric(true) end
	e:SetValue(tostring(value or ""))

	return e
end

function A.BuildAdjust(host, ui)
	local item = A.Get(ui.selected)
	if not item then return end

	local model = string.lower(IsValid(ui.preview) and ui.preview:ModelPath() or LocalPlayer():GetModel() or "")
	local canEdit = ui.mode == "edit"
	local owned = A.IsOwned(item.id)

	 
	if not canEdit then
		ui.target = "mine"
		return A.BuildMyAdjust(host, item, {
			onLive = function(adj)
				ui.liveAdj = adj
				A.RefreshPreview()
			end,
			onClose = function()
				ui.adjusting, ui.work, ui.target, ui.liveAdj = false, nil, nil, nil
				A.RefreshPreview()
				A.RebuildDetails()
			end,
		})
	end

	 
	 
	ui.target = ui.target or "default"
	if ui.target == "mine" and not owned then ui.target = "default" end

	 
	local start
	if ui.target == "mine" then
		start = copyAdj(A.Mine.adjust[item.id])
	elseif ui.target == "profile" then
		start = copyAdj(baseProfile(model, item.slot))
	else
		start = A.NeutralAdjust()
	end

	ui.work = ui.work or start
	local adj = ui.work

	local lim = ui.target == "mine" and A.AdjustLimits() or A.HardMax

	 
	local function apply()
		ui.liveAdj, ui.liveOverride, A.ProfilePreview = nil, nil, nil

		if ui.target == "mine" then
			ui.liveAdj = copyAdj(adj)
		elseif ui.target == "default" then
			ui.liveOverride = A.BakeAdjust(item, adj)
			ui.liveAdj = A.NeutralAdjust()
		else
			A.ProfilePreview = { model = model, slot = item.slot, adj = copyAdj(adj) }
			A.CatalogRev = A.CatalogRev + 1
		end

		A.RefreshPreview()
	end

	local function close()
		ui.adjusting, ui.work, ui.target = false, nil, nil
		ui.liveAdj, ui.liveOverride, A.ProfilePreview = nil, nil, nil
		A.CatalogRev = A.CatalogRev + 1
		A.RefreshPreview()
		A.RebuildDetails()
	end

	 
	local head = host:Add("MRPRow")
	head:SetAlign("between")

	local title = head:Add("MRPLabel")
	title:SetRole("H3")
	title:SetText(canEdit and ("Éditer : " .. item.name) or ("Ajuster : " .. item.name))
	title:SizeToContentsX()

	local closeBtn = head:Add("MRPIconButton")
	closeBtn:SetIcon("close")
	closeBtn.DoClick = close

	if canEdit then
		local combo = host:Add("MRPComboBox")
		if owned then combo:AddChoice("Mon réglage (ce personnage)", "mine", ui.target == "mine") end
		combo:AddChoice("Placement de départ (tout le serveur)", "default", ui.target == "default")
		combo:AddChoice(("Profil du modèle : %s"):format(A.SlotNames[item.slot] or item.slot), "profile", ui.target == "profile")
		combo.OnSelect = function(_, _, data)
			ui.target, ui.work = data, nil
			ui.liveAdj, ui.liveOverride, A.ProfilePreview = nil, nil, nil
			A.RebuildDetails()
		end
	end

	local help = host:Add("MRPLabel")
	help:SetRole("Small")
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetColor(MRP.Color.TextMuted)
	help:SetText(ui.target == "mine"
		and "Pour ce personnage seulement. Les axes suivent le corps : « hauteur » monte le long de la tête, même penchée."
		or ui.target == "default"
		and "Le placement de départ de cet accessoire, pour tout le serveur. Réglez-le sur un modèle de référence."
		or ("Décale tout ce qui se porte ici sur le modèle %s, pour tout le serveur."):format(string.GetFileFromFilename(model)))

	 
	buildSliders(host, adj, lim, apply)

	 
	local row = host:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	local save = row:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		local clean = A.ClampAdjust(adj, lim)

		if ui.target == "mine" then
			A.SendAdjust(item.id, clean)
			A.Mine.adjust[item.id] = not A.IsNeutral(clean) and clean or nil
		elseif ui.target == "profile" then
			local prof = table.Copy((A.Overrides.profiles or {})[model] or {})
			prof[item.slot] = not A.IsNeutral(clean) and clean or nil
			A.SendAdminProfile(model, prof)
		else
			local data = table.Copy(A.Overrides.items[item.id] or {})
			local baked = A.BakeAdjust(item, clean)
			data.pos, data.ang, data.scale = baked.pos, baked.ang, baked.scale
			A.SendAdminItem(item.id, data)
		end

		MRP.Play("Click")
		close()
	end

	local reset = row:Add("MRPButton")
	reset:SetLabel("Remettre à zéro")
	reset:SetVariant("ghost")
	reset:SetIcon("refresh")
	reset:SizeToLabel()
	reset.DoClick = function()
		ui.work = A.NeutralAdjust()
		A.RebuildDetails()
	end

	 
	 
	if ui.target ~= "mine" then
		local flip = row:Add("MRPButton")
		flip:SetLabel("Retourner (180°)")
		flip:SetVariant("ghost")
		flip:SetIcon("refresh")
		flip:SizeToLabel()
		flip.DoClick = function()
			local y = (adj.y or 0) + 180
			if y > 180 then y = y - 360 end
			adj.y = y
			MRP.Play("Click")
			A.RebuildDetails()
		end
	end

	apply()

	if not canEdit or ui.target ~= "default" then return end

	 
	local div = host:Add("MRPDivider")
	div:SetLabel("Fiche de l'accessoire")

	local over = A.Overrides.items[item.id] or {}

	local name = field(host, "Nom", item.name)
	local money = field(host, "Prix en argent (0 = pas en argent)", A.Price(item, "money") or 0, true)
	local gold = field(host, "Prix en Gold (0 = pas en Gold)", string.format("%.4f", (A.Price(item, "gold") or 0) / 1e6), false)

	local catLabel = host:Add("MRPLabel")
	catLabel:SetRole("SmallStrong")
	catLabel:SetText("Catégorie")

	local cat = host:Add("MRPComboBox")
	for _, c in ipairs(A.Categories) do cat:AddChoice(c.name, c.id, c.id == item.cat) end

	local sale = host:Add("MRPToggle")
	sale:SetLabel("En vente")
	sale:SetChecked(item.enabled ~= false, true)

	local quick = host:Add("MRPToggle")
	quick:SetLabel("Se remet hors boutique")
	quick:SetDescription("Cagoule, casque : remis loin du vendeur, depuis le menu rapide")
	quick:SetChecked(item.quick == true, true)

	local hides = host:Add("MRPToggle")
	hides:SetLabel("Cache le visage")
	hides:SetDescription("Rend anonyme (mrp_heist) : « Individu masqué »")
	hides:SetChecked(item.hidesFace == true, true)

	local row2 = host:Add("MRPRow")
	row2:SetGap(MRP.Space.SM)

	local saveInfo = row2:Add("MRPButton")
	saveInfo:SetLabel("Enregistrer la fiche")
	saveInfo:SetIcon("check")
	saveInfo:SizeToLabel()
	saveInfo.DoClick = function()
		local data = table.Copy(over)
		data.name = name:GetValue()
		data.money = math.max(0, math.floor(tonumber(money:GetValue()) or 0))
		 
		 
		local goldText = ((gold:GetValue() or ""):gsub(",", "."))
		data.gold = math.max(0, math.floor((tonumber(goldText) or 0) * 1e6 + 0.5))
		local _, catId = cat:GetSelected()
		data.cat = catId or item.cat
		data.enabled = sale:GetChecked()
		data.quick = quick:GetChecked()
		data.hidesFace = hides:GetChecked()
		A.SendAdminItem(item.id, data)
		MRP.Play("Click")
	end

	local back = row2:Add("MRPButton")
	back:SetLabel("Valeurs de départ")
	back:SetVariant("danger")
	back:SetIcon("trash")
	back:SizeToLabel()
	back.DoClick = function()
		MRP.Confirm("Valeurs de départ",
			("Effacer tous les réglages de %s (nom, prix, placement, vente) ?"):format(item.name),
			function() A.SendAdminItem(item.id, nil) close() end,
			{ confirmLabel = "Effacer", variant = "danger" })
	end

	 
	local div2 = host:Add("MRPDivider")
	div2:SetLabel("Modèle d'aperçu")

	local mdl = host:Add("MRPTextEntry")
	mdl:SetPlaceholder("models/…/modele.mdl")
	mdl:SetValue(ui.previewModel or "")

	local row3 = host:Add("MRPRow")
	row3:SetGap(MRP.Space.SM)

	local use = row3:Add("MRPButton")
	use:SetLabel("Essayer ce modèle")
	use:SetVariant("secondary")
	use:SizeToLabel()
	use.DoClick = function()
		local path = string.lower(string.Trim(mdl:GetValue() or ""))
		if not A.ValidModelPath(path) or not util.IsValidModel(path) then
			return MRP.Notify("Modèle introuvable sur votre client.", "warning")
		end
		ui.previewModel = path
		A.RebuildDetails()
		A.RefreshPreview()
	end

	local mine = row3:Add("MRPButton")
	mine:SetLabel("Mon modèle")
	mine:SetVariant("ghost")
	mine:SizeToLabel()
	mine.DoClick = function()
		ui.previewModel = nil
		A.RebuildDetails()
		A.RefreshPreview()
	end
end


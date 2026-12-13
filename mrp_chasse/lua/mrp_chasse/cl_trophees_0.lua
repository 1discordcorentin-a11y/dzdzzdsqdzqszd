-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_trophees.lua




















local C = MRP_Chasse

local NUM = { "abattus", "depeces", "tetes", "albinos", "melanique", "peaux_intactes", "record_cors", "premier", "dernier" }
local RARETES = { "Commun", "Peu commun", "Rare", "Très rare", "Légendaire" }

local function S(v) return MRP.S and MRP.S(v) or v end
local function font(role) return (MRP.Font and (MRP.Font[role] or MRP.Font.Body)) or "DermaDefault" end
local function col(name, repli) return (MRP.Color and MRP.Color[name]) or repli or color_white end
local function rareteNom(r) return (MRP.Fx and MRP.Fx.Raretes and MRP.Fx.Raretes[r]) or RARETES[r] or "" end

local function fmtKg(v)
	return ((v < 10 and string.format("%.1f", v) or string.format("%d", math.Round(v))):gsub("%.", ",")) .. " kg"
end

 
 
 

local modeles = {}

 
local tetes = {}
if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange("mrp_chasse.tetes", "mrp_chasse.trophees", function(t) tetes = istable(t) and t or {} end)
	if MRP.Sync.Has("mrp_chasse.tetes") then tetes = MRP.Sync.Get("mrp_chasse.tetes") or {} end
end

local function modele(chemin)
	local m = modeles[chemin]
	if IsValid(m) then return m end
	m = ClientsideModel(chemin, RENDERGROUP_OTHER)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m:SetIK(false)
	local idle = m:LookupSequence("idle")
	if idle and idle >= 0 then m:ResetSequence(idle) m:SetCycle(0.2) end
	m:SetPlaybackRate(0)
	modeles[chemin] = m
	return m
end

local function liberer()
	for k, m in pairs(modeles) do if IsValid(m) then m:Remove() end modeles[k] = nil end
end

local function ecussonModele()
	if not file.Exists(C.Models.ecusson, "GAME") then return nil end  
	return modele(C.Models.ecusson)
end

local WHITE = Material("models/debug/debugwhite")

 
 
local FACE, COU_Z = 4.6, 3.5
local SOUS_COU = 0.3  






local squelettes = {}
local function squelette(m)
	local mdl = m:GetModel()
	if squelettes[mdl] ~= nil then return squelettes[mdl] or nil end

	m:SetModelScale(1, 0)
	m:SetPos(vector_origin)
	m:SetAngles(angle_zero)
	m:SetupBones()

	local tete, nez
	for i = 0, m:GetBoneCount() - 1 do
		local p = m:GetBonePosition(i)
		if p then
			local n = string.lower(m:GetBoneName(i) or "")
			if not tete and (n:find("head", 1, true) or n:find("scull", 1, true)) then tete = p end
			nez = math.max(nez or p.x, p.x)
		end
	end

	squelettes[mdl] = tete and { tete = tete, nez = nez } or false
	return squelettes[mdl] or nil
end





local function dessiner(x, y, w, h, e, etat, pelage)
	local ecu = ecussonModele()
	local chemin, vrai = C.EspeceModel(e)
	local bete = modele(chemin)

	local cible = Vector(FACE + 4, 0, 1)
	local pos = Vector(74, -22, 8)
	local ang = (cible - pos):Angle()

	cam.Start3D(pos, ang, 34, x, y, w, h, 4, 400)
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(Vector(0, 0, 0))
		render.ResetModelLighting(0.32, 0.3, 0.28)
		render.SetModelLighting(BOX_FRONT, 0.95, 0.88, 0.78)
		render.SetModelLighting(BOX_TOP, 0.7, 0.68, 0.64)
		render.SetModelLighting(BOX_RIGHT, 0.45, 0.45, 0.48)

		if IsValid(ecu) then
			ecu:SetPos(vector_origin)
			ecu:SetAngles(angle_zero)
			ecu:SetupBones()
			ecu:DrawModel()
		end

		if IsValid(bete) then
			local monte = e.trophee
			local mes = monte and tetes[e.id]
			if mes and (mes.rate or mes.mdl ~= chemin or not mes.c) then mes = nil end
			 
			if mes and mes.seq and bete.mrpSeq ~= mes.seq then
				local sq = bete:LookupSequence(mes.seq)
				if sq and sq >= 0 then bete:ResetSequence(sq) bete:SetCycle(0.2) bete:SetPlaybackRate(0) end
				bete.mrpSeq = mes.seq
			end
			local sq = monte and not mes and e.cou and squelette(bete)
			local mins, maxs = bete:GetModelBounds()
			local L, H = maxs.x - mins.x, maxs.z - mins.z

			bete:SetAngles(angle_zero)
			local planCou
			if mes then
				 
				 
				 
				 
				 
				local d, c = Vector(mes.d[1], mes.d[2], mes.d[3]), Vector(mes.c[1], mes.c[2], mes.c[3])
				local elev = math.deg(math.atan2(d.z, d.x))
				local ang = Angle(elev - math.Clamp(elev, 0, 35), 0, 0)
				local s = math.min(math.min(10 + 3 * (e.place or 1), 23) / math.max(mes.long, 1), 17 / math.max(mes.haut, 1))
				local v = c * s
				v:Rotate(ang)
				bete:SetModelScale(s, 0)
				bete:SetAngles(ang)
				bete:SetPos(Vector(FACE, 0, COU_Z) - v)
				 
				local n = Vector(d)
				n:Rotate(ang)
				planCou = { n, n:Dot(Vector(FACE, 0, COU_Z)) - 0.2, COU_Z - SOUS_COU * s * mes.long }
			elseif sq then
				 
				 
				local coupe = sq.tete.x - e.cou
				local long = math.max(sq.nez + 5 - coupe, 1)
				local s = math.min(10 + 3 * (e.place or 1), 23) / long
				bete:SetModelScale(s, 0)
				bete:SetPos(Vector(FACE - coupe * s, 0, COU_Z - (sq.tete.z - e.cou * 0.45) * s))
			elseif monte then
				 
				local s = 22 / math.max(H, L * 0.55, 1)
				bete:SetModelScale(s, 0)
				bete:SetPos(Vector(FACE - (maxs.x - 0.42 * L) * s, 0, COU_Z - ((mins.z + maxs.z) / 2 + 0.18 * H) * s))
			else
				 
				local s = 13 / math.max(H, L * 0.8, 1)
				bete:SetModelScale(s, 0)
				bete:SetPos(Vector(FACE + 5 - (mins.x + maxs.x) / 2 * s, 0, -8 - mins.z * s))
			end
			bete:SetupBones()

			local r, g, b = 1, 1, 1
			local tint = pelage and C.Pelages[pelage] and C.Pelages[pelage].couleur
				or (not vrai and MRP.Settings.Get(C.ID, "teinte") ~= false and e.teinte or nil)
			if tint then r, g, b = tint.r / 255, tint.g / 255, tint.b / 255 end

			if etat ~= "tete" then
				 
				local t = col("TextMuted")
				local k = etat == "ombre" and 0.35 or 0.12
				render.MaterialOverride(WHITE)
				r, g, b = t.r / 255 * k, t.g / 255 * k, t.b / 255 * k
			end

			render.SetColorModulation(r, g, b)
			if monte then
				render.EnableClipping(true)
				 
				 
				 
				if planCou then
					render.PushCustomClipPlane(planCou[1], planCou[2])
					render.PushCustomClipPlane(Vector(0, 0, 1), planCou[3])
				else
					render.PushCustomClipPlane(Vector(1, 0, 0), FACE - 0.2)
				end
				bete:DrawModel()
				if planCou then render.PopCustomClipPlane() end
				render.PopCustomClipPlane()
				render.EnableClipping(false)
			else
				bete:DrawModel()
			end
			render.SetColorModulation(1, 1, 1)
			render.MaterialOverride(nil)
		end

		render.SuppressEngineLighting(false)
	cam.End3D()
end

 
C.DessinerTrophee = dessiner

 
 
 

local salle

local function ligneDe(data, id)
	return data.especes[id]
end

local function carte(parent, e, l, clip)
	local p = vgui.Create("Panel", parent)
	p:SetSize(S(232), S(352))

	local abattus = l and l.abattus or 0
	local tetes = l and l.tetes or 0
	local etat = (tetes > 0 or (not e.trophee and abattus > 0)) and "tete" or (abattus > 0 and "ombre" or "inconnu")
	local rar = e.rarete or 1
	if l and l.tete_pelage ~= "" then rar = 4 end

	function p:Paint(w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius and MRP.Radius.LG or 12), col("Surface"))

		local hz = math.floor(h * 0.54)
		local x, y = self:LocalToScreen(0, 0)
		 
		local cx, cy = clip:LocalToScreen(0, 0)
		render.SetScissorRect(cx, cy, cx + clip:GetWide(), cy + clip:GetTall(), true)
		dessiner(x, y, w, hz, e, etat, l and l.tete_pelage ~= "" and l.tete_pelage or nil)
		render.SetScissorRect(0, 0, 0, 0, false)

		local pad = S(14)
		local ty = hz + S(8)
		draw.SimpleText(e.nom, font("Title"), pad, ty, etat == "inconnu" and col("TextMuted", col("Text")) or col("Text"))
		ty = ty + S(28)

		 
		local d = S(8)
		MRP.Draw.RoundedBox(pad, ty + S(5), d, d, d / 2, (MRP.Color.Rarity and MRP.Color.Rarity[rar]) or col("Accent"))
		local rn = rareteNom(rar)
		if l and l.tete_pelage ~= "" and C.Pelages[l.tete_pelage] then rn = rn .. " - tête " .. C.Pelages[l.tete_pelage].nom end
		draw.SimpleText(rn, font("Small"), pad + d + S(6), ty, col("TextMuted", col("Text")))
		ty = ty + S(24)

		if not l or abattus == 0 then
			draw.SimpleText("Jamais abattu", font("Small"), pad, ty, col("TextMuted", col("Text")))
			return
		end

		local lignes = {}
		lignes[#lignes + 1] = ("%d abattu%s - %d dépecé%s%s"):format(abattus, abattus > 1 and "s" or "", l.depeces, l.depeces > 1 and "s" or "",
			e.trophee and (" - %d tête%s"):format(tetes, tetes > 1 and "s" or "") or "")
		if l.record_poids > 0 then
			lignes[#lignes + 1] = "Record : " .. fmtKg(l.record_poids) .. (l.record_cors > 0 and (" - " .. l.record_cors .. " cors") or "")
		end
		if l.depeces > 0 then
			lignes[#lignes + 1] = ("Peaux intactes : %d/%d - %d %% en moyenne"):format(l.peaux_intactes, l.depeces, math.Round(l.qualite * 100))
		end
		for _, txt in ipairs(lignes) do
			draw.SimpleText(txt, font("Small"), pad, ty, col("Text"))
			ty = ty + S(20)
		end

		 
		local px = pad
		for _, k in ipairs({ "albinos", "melanique" }) do
			local n = l[k] or 0
			if n > 0 and C.Pelages[k] then
				local txt = C.Pelages[k].nom .. " × " .. n
				surface.SetFont(font("Small"))
				local tw, th = surface.GetTextSize(txt)
				local bw, bh = tw + S(16), th + S(6)
				MRP.Draw.RoundedBox(px, ty + S(4), bw, bh, bh / 2, (MRP.Color.Rarity and MRP.Color.Rarity[4]) or col("Warning"))
				draw.SimpleText(txt, font("Small"), px + S(8), ty + S(4) + bh / 2, col("Surface"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				px = px + bw + S(6)
			end
		end
	end

	return p
end

local function ouvrir(data)
	if IsValid(salle) then salle:Remove() end

	local tot = { abattus = 0, depeces = 0, tetes = 0, intactes = 0, rares = 0, especes = 0 }
	for _, l in pairs(data.especes) do
		tot.abattus = tot.abattus + l.abattus
		tot.depeces = tot.depeces + l.depeces
		tot.tetes = tot.tetes + l.tetes
		tot.intactes = tot.intactes + l.peaux_intactes
		tot.rares = tot.rares + l.albinos + l.melanique
		if l.abattus > 0 then tot.especes = tot.especes + 1 end
	end

	local f = vgui.Create("MRPFrame")
	salle = f
	f:SetTitle("Salle des trophées")
	if f.SetSubtitle then
		f:SetSubtitle((data.nom ~= "" and (data.nom .. " - ") or "") .. ("%d bête%s abattue%s"):format(tot.abattus, tot.abattus > 1 and "s" or "", tot.abattus > 1 and "s" or ""))
	end
	if f.SetResponsiveSize then f:SetResponsiveSize(0.66, 0.78, 900, 600, 1320, 960) else f:SetSize(1200, 800) f:Center() end
	if f.Open then f:Open() else f:MakePopup() end
	local oldRemove = f.OnRemove
	function f:OnRemove()
		liberer()
		if oldRemove then oldRemove(self) end
	end

	local body = f.Body or f

	 
	local bandeau = vgui.Create("Panel", body)
	bandeau:Dock(TOP)
	bandeau:SetTall(S(72))
	bandeau:DockMargin(0, 0, 0, S(MRP.Space and MRP.Space.MD or 16))
	local chiffres = {
		{ "Bêtes abattues", tot.abattus, "target" },
		{ "Dépecées", tot.depeces, "tool" },
		{ "Têtes au mur", tot.tetes, "star" },
		{ "Peaux intactes", tot.depeces > 0 and (math.Round(tot.intactes / tot.depeces * 100) .. " %") or "-", "shield" },
		{ "Pelages rares", tot.rares, "eye" },
		{ "Espèces", tot.especes .. "/" .. #C.Especes, "license" },
	}
	function bandeau:Paint(w, h)
		local n = #chiffres
		local gap = S(10)
		local cw = (w - gap * (n - 1)) / n
		for i, c in ipairs(chiffres) do
			local x = math.floor((i - 1) * (cw + gap))
			MRP.Draw.RoundedBox(x, 0, math.floor(cw), h, S(MRP.Radius and MRP.Radius.MD or 8), col("Surface"))
			if MRP.Icon then MRP.Icon(c[3], x + S(14), h / 2 - S(11), S(22), col("Accent")) end
			draw.SimpleText(tostring(c[2]), font("H3"), x + S(46), h / 2 - S(2), col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			draw.SimpleText(c[1], font("Small"), x + S(46), h / 2 + S(2), col("TextMuted", col("Text")), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	local scroll = vgui.Create("MRPScrollPanel", body)
	scroll:Dock(FILL)

	local grille = scroll:Add("DIconLayout")
	grille:Dock(TOP)
	grille:SetSpaceX(S(MRP.Space and MRP.Space.MD or 16))
	grille:SetSpaceY(S(MRP.Space and MRP.Space.MD or 16))

	 
	local ordre = {}
	for _, e in ipairs(C.Especes) do ordre[#ordre + 1] = e end
	table.sort(ordre, function(a, b)
		if (a.trophee and 1 or 0) ~= (b.trophee and 1 or 0) then return a.trophee == true end
		if (a.rarete or 1) ~= (b.rarete or 1) then return (a.rarete or 1) > (b.rarete or 1) end
		return a.nom < b.nom
	end)
	for _, e in ipairs(ordre) do
		carte(grille, e, ligneDe(data, e.id), scroll)
	end
end

net.Receive("mrp_chasse.Tableau", function()
	local data = { nom = net.ReadString(), especes = {} }
	for _ = 1, net.ReadUInt(5) do
		local l = { espece = net.ReadString() }
		for _, k in ipairs(NUM) do l[k] = net.ReadUInt(32) end
		l.qualite = net.ReadFloat()
		l.record_poids = net.ReadFloat()
		l.tete_pelage = net.ReadString()
		data.especes[l.espece] = l
	end
	ouvrir(data)
end)

concommand.Add("mrp_chasse_trophees", function()
	net.Start("mrp_chasse.TableauDemande")
	net.SendToServer()
end, nil, "Ouvre votre salle des trophées de chasse.")


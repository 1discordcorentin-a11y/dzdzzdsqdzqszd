-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_visee.lua



















local C = MRP_Chasse

local RARETES = { "Commun", "Peu commun", "Rare", "Très rare", "Légendaire" }

local function rareteNom(r)
	return (MRP.Fx and MRP.Fx.Raretes and MRP.Fx.Raretes[r]) or RARETES[r] or ""
end

local function metres(u) return math.Round(u * 0.01905) end

local function fmtKg(v)
	return (v < 10 and string.format("%.1f", v) or string.format("%d", math.Round(v))):gsub("%.", ",")
end

 
local function fusilEpaule(lp)
	local wep = lp:GetActiveWeapon()
	if not C.FusilDeArme(wep) then return nil end
	if not wep.GetMWAimDelta or wep:GetMWAimDelta() < 0.6 then return nil, wep end
	return wep, wep
end

 
local cache = { t = 0 }
local function beteVisee(lp, wep)
	local now = CurTime()
	if now - cache.t < 0.05 then
		if cache.ent and not C.Lisible(cache.ent, C.Classes.animal) then cache.ent, cache.dist = nil, nil end
		return cache.ent, cache.dist
	end
	cache.t = now

	local ang = lp:EyeAngles()
	if wep.MW_GetBreathingAngle then ang = ang + wep:MW_GetBreathingAngle() end

	local portee = C.FicheFusil(lp, C.FusilDeArme(wep)).ident
	local start = lp:EyePos()
	local tr = util.TraceHull({ start = start, endpos = start + ang:Forward() * portee,
		mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), filter = lp, mask = MASK_SHOT })

	local ent = tr.Entity
	if C.Lisible(ent, C.Classes.animal) then
		cache.ent, cache.dist = ent, tr.HitPos:Distance(start)
	else
		cache.ent, cache.dist = nil, nil
	end
	return cache.ent, cache.dist
end

local function pastille(x, y, txt, font, fg, dot)
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(txt)

	 
	 
	local St = MRP.Sticker
	if St then
		local d = dot and MRP.SH(9) or 0
		local gap = dot and MRP.S(8) or 0
		local h = th + MRP.S(10)
		local x0 = math.floor(x - (tw + d + gap) / 2)
		if dot then St.Circle(x0 + d / 2, y + h / 2, d / 2, dot) end
		St.Text(txt, font, x0 + d + gap, y + h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return h
	end
	local pad, d = MRP.S(12), dot and MRP.S(8) or 0
	local w, h = tw + pad * 2 + (dot and d + MRP.S(8) or 0), th + MRP.S(10)
	local x0 = math.floor(x - w / 2)

	MRP.Draw.RoundedBox(x0, y, w, h, h / 2, MRP.Color.OverlayGlass)
	local tx = x0 + pad
	if dot then
		MRP.Draw.RoundedBox(tx, y + h / 2 - d / 2, d, d, d / 2, dot)
		tx = tx + d + MRP.S(8)
	end
	draw.SimpleText(txt, font, tx, y + h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return h
end

local paintVisee

hook.Add("HUDPaint", "MRP_Chasse.Visee", function()
	if MRP.Sticker and MRP.Draw and MRP.Draw.Screen then return MRP.Draw.Screen(paintVisee) end
	return paintVisee()
end)

paintVisee = function()
	local lp = LocalPlayer()
	if not (IsValid(lp) and lp:Alive()) then return end
	if not (MRP.Draw and MRP.Font and MRP.Color and C.FicheFusil) then return end

	local wep, enMain = fusilEpaule(lp)
	if not wep then
		if not enMain then return end
		 
		local posture = C.Posture(lp)
		local key = MRP_Prone and MRP_Prone.GetKey and MRP_Prone.GetKey() or 0
		local touche = key > 0 and (" (" .. MRP.Keys.Name(key, true) .. ")") or ""
		local msg
		if posture == "allonge" then
			msg = "Allongé : le tir le plus précis - Clic droit pour épauler"
		elseif posture == "accroupi" then
			msg = "Accroupi : un peu plus précis - Allongez-vous" .. touche .. " pour l'être bien plus"
		else
			msg = "Clic droit pour épauler - Allongez-vous" .. touche .. " : le tir est bien plus précis"
		end
		local small = MRP.Font.Small or MRP.Font.HudText
		pastille(ScrW() / 2, ScrH() - MRP.S(110), msg, small, MRP.Color.OverlaySoft)
		return
	end

	local cx, y = ScrW() / 2, ScrH() / 2 + MRP.S(70)
	local font = MRP.Font.HudText or MRP.Font.Small
	local small = MRP.Font.Small or font
	local gap = MRP.S(6)

	 
	local ent, dist = beteVisee(lp, wep)
	if C.Lisible(ent, C.Classes.animal) then
		local e = C.ParId[ent:GetEspece()]
		local pel = C.Pelages[ent:GetPelage()]
		if e then
			 
			local rz = ent:GetNW2Int("mrp_chasse.rarete", 0)
			local rar = pel and 4 or (rz > 0 and rz or (e.rarete or 1))
			local col = (MRP.Color.Rarity and MRP.Color.Rarity[rar]) or MRP.Color.Accent

			local bits = { e.nom .. (pel and (" " .. pel.nom) or ""), rareteNom(rar) }
			local fw = C.FusilDeArme(lp:GetActiveWeapon())
			local lun = fw and C.NiveauNW(lp, C.AmelioId(fw, "lunette")) or 0
			if lun >= 2 and ent:GetPoids() > 0 then bits[#bits + 1] = "≈ " .. fmtKg(ent:GetPoids()) .. " kg" end
			bits[#bits + 1] = metres(dist or 0) .. " m"
			bits[#bits + 1] = MRP.Keys.Bind("+use") .. " : sa fiche"

			y = y + pastille(cx, y, table.concat(bits, " - "), font, MRP.Color.OverlayText, col) + gap
		end
	end

	 
	local delta = wep.GetMWBreathingDelta and wep:GetMWBreathingDelta() or 1
	local hors = wep.GetMWOutOfBreath and wep:GetMWOutOfBreath()
	local retenu = wep.ChasseRetenu and wep:ChasseRetenu()

	if retenu or hors or delta < 1 then
		local bw, bh = MRP.S(180), MRP.S(5)
		local bx = math.floor(cx - bw / 2)

		 
		local St = MRP.Sticker
		if St then
			local sh = MRP.SH(8)
			St.Bar(bx, y, bw, sh, delta, hors and MRP.Color.Danger or (retenu and MRP.Color.Accent or MRP.Color.OverlayText))
			St.Text(hors and "Hors d'haleine" or (retenu and "Souffle retenu" or "Souffle"), small,
				cx, y + sh + gap, hors and MRP.Color.Danger or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			return
		end

		MRP.Draw.RoundedBox(bx, y, bw, bh, bh / 2, MRP.Color.OverlayGlass)
		local fill = math.max(math.floor(bw * delta), bh)
		MRP.Draw.RoundedBox(bx, y, fill, bh, bh / 2,
			hors and MRP.Color.Danger or (retenu and MRP.Color.Accent or MRP.Color.OverlayMuted))
		y = y + bh + gap
		draw.SimpleText(hors and "Hors d'haleine" or (retenu and "Souffle retenu" or "Souffle"), small,
			cx, y, hors and MRP.Color.Danger or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	 
	local posture = C.Posture(lp)
	local msg
	if posture == "allonge" then
		msg = "Allongé : la visée est très stable"
	elseif posture == "accroupi" then
		msg = "Accroupi : la visée tremble moins"
	else
		local key = MRP_Prone and MRP_Prone.GetKey and MRP_Prone.GetKey() or 0
		msg = "Accroupissez-vous" .. (key > 0 and (" ou allongez-vous (" .. MRP.Keys.Name(key, true) .. ")") or "")
			.. " pour stabiliser - " .. MRP.Keys.Bind("+speed") .. " : retenir son souffle"
	end
	local txt = MRP.Sticker and MRP.Sticker.Text or draw.SimpleText
	txt(msg, small, cx, y, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

 
 
local traits = {}
local VIE = 1.6
local matTrait = Material("effects/laser1")
local matPoint = Material("sprites/light_glow02_add")

net.Receive("mrp_chasse.Impact", function()
	local a, b, touche = net.ReadVector(), net.ReadVector(), net.ReadBool()
	traits[#traits + 1] = { a = a, b = b, touche = touche, t = CurTime() }
	if #traits > 6 then table.remove(traits, 1) end
end)

hook.Add("PostDrawTranslucentRenderables", "MRP_Chasse.Trajet", function(_, skybox)
	if skybox or #traits == 0 or not MRP.Color then return end
	local now = CurTime()
	for i = #traits, 1, -1 do
		local tr = traits[i]
		local age = now - tr.t
		if age > VIE * 2 then
			table.remove(traits, i)
		else
			local base = tr.touche and (MRP.Color.Success or MRP.Color.Accent) or MRP.Color.Accent
			local dir = (tr.b - tr.a):GetNormalized()
			 
			local a = tr.a + dir * 48 - Vector(0, 0, 3)
			if age < VIE then
				local k = 1 - age / VIE
				render.SetMaterial(matTrait)
				render.DrawBeam(a, tr.b, 1.6, 0, 1, Color(base.r, base.g, base.b, 200 * k))
			end
			local k2 = 1 - age / (VIE * 2)
			cam.IgnoreZ(true)
			render.SetMaterial(matPoint)
			render.DrawSprite(tr.b, 14, 14, Color(base.r, base.g, base.b, 255 * k2))
			cam.IgnoreZ(false)
		end
	end
end)

 
 
 
 
local SON_INSPIRE = "modernlyrp/chasse/souffle_inspire_01.ogg"
local SON_EXPIRE = "modernlyrp/chasse/souffle_expire_01.ogg"
local avant, tensionVue = false, 0

hook.Add("Think", "MRP_Chasse.Souffle", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local wep = lp:GetActiveWeapon()
	local retenu = IsValid(wep) and C.FusilDeArme(wep) and wep.ChasseRetenu and wep:ChasseRetenu() or false
	if retenu ~= avant then
		if retenu then
			lp:EmitSound(SON_INSPIRE, 0, math.random(97, 103), 0.22, CHAN_STATIC)
		else
			local bout = IsValid(wep) and wep.GetMWOutOfBreath and wep:GetMWOutOfBreath()
			lp:EmitSound(SON_EXPIRE, 0, math.random(97, 103), bout and 0.35 or 0.2, CHAN_STATIC)
		end
		avant = retenu
	end
	local k = (IsValid(wep) and wep.ChasseTension and wep:ChasseTension()) or 0
	tensionVue = Lerp(math.min(FrameTime() * 6, 1), tensionVue, k)
end)

hook.Add("RenderScreenspaceEffects", "MRP_Chasse.Souffle", function()
	if tensionVue < 0.01 then return end
	local k = tensionVue
	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = -0.06 * k,
		["$pp_colour_contrast"] = 1 + 0.08 * k,
		["$pp_colour_colour"] = 1 - 0.9 * k,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
end)

 







local fiche = nil  

hook.Add("KeyPress", "MRP_Chasse.Fiche", function(ply, key)
	if key ~= IN_USE or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	local wep = fusilEpaule(ply)
	if not wep then return end
	local ent = beteVisee(ply, wep)
	local id = C.Lisible(ent, C.Classes.animal) and ent:GetEspece() or nil
	if fiche and (not id or fiche.espece == id) then
		fiche.fin = CurTime()
		if MRP.Play then MRP.Play("Close") end
		return
	end
	if id and C.ParId[id] then
		fiche = { espece = id, t = CurTime() }
		if MRP.Play then MRP.Play("Open") end
	end
end)

 
function C.OuvrirFicheBete(id)
	if C.ParId[id] then fiche = { espece = id, t = CurTime() } end
end

hook.Add("HUDPaint", "MRP_Chasse.Fiche", function()
	if not fiche then return end
	local lp = LocalPlayer()
	local cs = MRP.FxStyle and MRP.FxStyle.Carnet
	local e = C.ParId[fiche.espece]
	if not (IsValid(lp) and cs and e and C.InfosEspece) then fiche = nil return end

	local now = CurTime()
	local wep = fusilEpaule(lp)
	if not wep then
		fiche.horsVisee = fiche.horsVisee or now
		if now - fiche.horsVisee > 1.2 then fiche.fin = fiche.fin or now end
	else
		fiche.horsVisee = nil
	end
	if now - fiche.t > 25 then fiche.fin = fiche.fin or now end
	local a = math.Clamp((now - fiche.t) * 6, 0, 1)
	if fiche.fin then
		a = math.min(a, 1 - (now - fiche.fin) * 5)
		if a <= 0 then fiche = nil return end
	end

	local S = MRP.S
	local W = S(400)
	local x = ScrW() - W - S(36)
	local pad = S(18)
	local cov = cs.Couvertures.bois
	local infos = C.InfosEspece(e)

	 
	local H = pad * 2 + S(64) + S(40)
	for _, r in ipairs(infos) do
		if r.id ~= "gabarit" then H = H + S(26) + #r.lignes * S(22) + (r.fusils and S(70) or 0) end
	end
	local y0 = math.floor(ScrH() / 2 - H / 2)

	surface.SetAlphaMultiplier(a)
	MRP.Draw.RoundedBox(x - S(6), y0 - S(6), W + S(12), H + S(12), S(12), cov[1])
	MRP.Draw.RoundedBox(x, y0, W, H, S(8), cs.Page)

	local y = y0 + pad
	local tx = x + pad
	local lw = W - pad * 2
	draw.SimpleText(e.nom, MRP.Font.H3, tx, y, cs.Ink)
	y = y + S(34)
	local rar = C.RareteEspece and C.RareteEspece(e) or e.rarete or 1
	draw.SimpleText(string.upper(rareteNom(rar)) .. " - " .. string.upper(C.Calibres[e.arme or 1] or ""), MRP.Font.SmallStrong, tx, y,
		(MRP.Color.Rarity and MRP.Color.Rarity[rar]) or cs.InkSoft)
	y = y + S(30)

	 
	local fw = C.FusilDeArme(lp:GetActiveWeapon())
	local q = fw and C.QualiteArme and C.QualiteArme(fw, e) or 1
	local bon = q >= 1
	local col = bon and (MRP.Color.Success or cs.Ink) or (MRP.Color.Danger or cs.Ink)
	if fw then
		if MRP.Icon then MRP.Icon(bon and "check" or "warning", tx, y + S(1), S(18), col) end
		draw.SimpleText((fw.court or fw.nom) .. (bon and " : elle convient" or (" : " .. (C.EcartArme and C.EcartArme(fw, e) or "ne convient pas") .. ", la peau sera abîmée")),
			MRP.Font.BodyStrong, tx + S(26), y, col)
		y = y + S(34)
	end

	for _, r in ipairs(infos) do
		if r.id ~= "gabarit" then
			draw.SimpleText(string.upper(r.titre), MRP.Font.SmallStrong, tx, y, cs.InkSoft)
			y = y + S(24)
			if r.fusils and #r.fusils > 0 then
				local n = #r.fusils
				local gap = S(8)
				local cw = (lw - gap * (n - 1)) / n
				for i, f in ipairs(r.fusils) do
					local cx = tx + (i - 1) * (cw + gap)
					MRP.Draw.RoundedBox(cx, y, cw, S(62), S(6), cs.PageEdge)
					if C.DessinerFusil then C.DessinerFusil(f, cx + S(4), y + S(2), cw - S(8), S(40)) end
					draw.SimpleText(f.court or f.nom, MRP.Font.Small, cx + cw / 2, y + S(51), cs.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				y = y + S(70)
			end
			for _, l in ipairs(r.lignes) do
				if MRP.Icon then MRP.Icon(l.icone or "info", tx, y + S(2), S(16), l.fort and (MRP.Brand and MRP.Brand.Coral or cs.Ink) or cs.InkSoft) end
				draw.SimpleText(l.texte, l.fort and MRP.Font.BodyStrong or MRP.Font.Small, tx + S(24), y, l.doux and cs.InkSoft or cs.Ink)
				y = y + S(22)
			end
			y = y + S(2)
		end
	end
	surface.SetAlphaMultiplier(1)
end)


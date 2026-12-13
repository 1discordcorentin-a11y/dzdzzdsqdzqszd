-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_depecage.lua












local C = MRP_Chasse
local E = C.Etape

 
local lame, dernierCoups, flash = 0, 0, 0

hook.Add("InputMouseApply", "MRP_Chasse.Depecage", function(cmd, x, y, ang)
	local lp = LocalPlayer()
	if not (IsValid(lp) and lp:KeyDown(IN_ATTACK) and C.Depece(lp)) then return end

	local ampleur = math.max(C.Num("depec_ampleur"), 1)
	lame = math.Clamp(lame + x / ampleur, -1, 1)
	return true  
end)

local function texte(txt, font, x, y, col, ax)
	if MRP.Sticker then
		MRP.Sticker.Text(txt, font, x, y, col, ax or TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	else
		draw.SimpleText(txt, font, x, y, col, ax or TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
	surface.SetFont(font)
	local _, h = surface.GetTextSize(txt)
	return h
end

local function couteauEnMain(lp)
	local wep = lp:GetActiveWeapon()
	return IsValid(wep) and wep:GetClass() == C.Classes.couteau
end

local function beteVisee(lp)
	local tr = lp:GetEyeTrace()
	local ent = C.CarcasseDe(tr.Entity)
	if C.Lisible(ent, C.Classes.carcasse) and tr.HitPos:DistToSqr(lp:EyePos()) < 140 * 140 then
		return ent
	end
end






local function stickerGlissiere(lp, carc, cx, y, font, small)
	local St = MRP.Sticker
	local SH = MRP.SH

	local w, h = MRP.S(260), SH(8)
	local x0 = math.floor(cx - w / 2)
	St.Pill(x0, y, w, h, MRP.Color.OverlayBg)

	local allume = RealTime() - flash < 0.18
	local bord, bh = SH(8), h + SH(10)
	St.Pill(x0 - bord - SH(6), y + h / 2 - bh / 2, bord, bh, (allume and lame < 0) and MRP.Color.Accent or MRP.Color.OverlayBg)
	St.Pill(x0 + w + SH(6), y + h / 2 - bh / 2, bord, bh, (allume and lame > 0) and MRP.Color.Accent or MRP.Color.OverlayBg)

	local d = SH(16)
	local lx = cx + lame * (w / 2)
	local p = St.Push(lx, y + h / 2, 1 + 0.4 * St.Bounce(RealTime() - flash, 0.3))
	St.Circle(lx, y + h / 2, d / 2, lp:KeyDown(IN_ATTACK) and MRP.Color.OverlayText or MRP.Color.OverlayBg)
	St.Pop(p)
	y = y + h / 2 + d / 2 + SH(8)

	 
	local coups = carc:GetCoups()
	local max = math.max(carc:GetCoupsMax(), 1)
	local q = carc:GetQualite()
	local qc = q >= 0.85 and MRP.Color.Success or (q >= 0.6 and MRP.Color.Warning or MRP.Color.Danger)

	local bw = MRP.S(200)
	St.Bar(math.floor(cx - bw / 2), y, bw, SH(8), coups / max, MRP.Color.OverlayText)
	y = y + SH(8) + MRP.S(6)

	local e = C.ParId[carc:GetEspece()]
	y = y + texte(("%s - peau %d %% intacte"):format(e and e.nom or "Peau", math.Round(q * 100)), font, cx, y, qc)
	texte(lp:KeyDown(IN_ATTACK) and "Va-et-vient, sans vous précipiter" or "Clic tenu, puis va-et-vient (souris ou gauche/droite)",
		small, cx, y + MRP.S(2), MRP.Color.OverlaySoft)
end

hook.Add("HUDPaint", "MRP_Chasse.Depecage", function()
	local lp = LocalPlayer()
	if not (IsValid(lp) and lp:Alive() and MRP.Draw and MRP.Color and MRP.Font) then return end
	if not couteauEnMain(lp) then return end

	local cx, y = ScrW() / 2, ScrH() / 2 + MRP.S(60)
	local font = MRP.Font.HudText or MRP.Font.Small
	local small = MRP.Font.Small or font

	local carc = C.Depece(lp)
	if carc and not C.Lisible(carc, C.Classes.carcasse) then carc = nil end
	if not carc then
		lame = Lerp(FrameTime() * 6, lame, 0)
		local ent = beteVisee(lp)
		if not ent then return end
		local etape = ent:GetEtape()
		local msg = etape == E.INTACTE and "Clic : saigner la bête"
			or etape == E.PEAU and "Clic : reprendre la peau"
			or etape == E.TETE and "Clic : prendre la tête (trophée)"
			or nil
		if msg then texte(msg, small, cx, y, MRP.Color.OverlaySoft) end
		return
	end

	if MRP.Sticker and MRP.Draw.Screen then
		local coups = carc:GetCoups()
		if coups ~= dernierCoups then
			if coups > dernierCoups then flash = RealTime() end
			dernierCoups = coups
		end
		MRP.Draw.Screen(stickerGlissiere, lp, carc, cx, y, font, small)
		return
	end

	 
	local w, h = MRP.S(260), MRP.S(6)
	local x0 = math.floor(cx - w / 2)
	MRP.Draw.RoundedBox(x0, y, w, h, h / 2, MRP.Color.OverlayTrack)

	local coups = carc:GetCoups()
	if coups ~= dernierCoups then
		if coups > dernierCoups then flash = RealTime() end
		dernierCoups = coups
	end
	local allume = RealTime() - flash < 0.18
	local bord = MRP.S(10)
	MRP.Draw.RoundedBox(x0 - bord - MRP.S(4), y - MRP.S(3), bord, h + MRP.S(6), MRP.S(3),
		(allume and lame < 0) and MRP.Color.Accent or MRP.Color.OverlayBorder)
	MRP.Draw.RoundedBox(x0 + w + MRP.S(4), y - MRP.S(3), bord, h + MRP.S(6), MRP.S(3),
		(allume and lame > 0) and MRP.Color.Accent or MRP.Color.OverlayBorder)

	local d = MRP.S(16)
	local lx = math.floor(cx + lame * (w / 2) - d / 2)
	MRP.Draw.RoundedBox(lx, y + h / 2 - d / 2, d, d, d / 2, lp:KeyDown(IN_ATTACK) and MRP.Color.OverlayText or MRP.Color.OverlayMuted)
	y = y + d + MRP.S(8)

	 
	local max = math.max(carc:GetCoupsMax(), 1)
	local q = carc:GetQualite()
	local qc = q >= 0.85 and MRP.Color.Success or (q >= 0.6 and MRP.Color.Warning or MRP.Color.Danger)

	local bw, bh = MRP.S(200), MRP.S(5)
	local bx = math.floor(cx - bw / 2)
	MRP.Draw.RoundedBox(bx, y, bw, bh, bh / 2, MRP.Color.OverlayGlass)
	MRP.Draw.RoundedBox(bx, y, math.max(math.floor(bw * coups / max), bh), bh, bh / 2, MRP.Color.OverlayText)
	y = y + bh + MRP.S(6)

	local e = C.ParId[carc:GetEspece()]
	y = y + texte(("%s - peau %d %% intacte"):format(e and e.nom or "Peau", math.Round(q * 100)), font, cx, y, qc)
	texte(lp:KeyDown(IN_ATTACK) and "Va-et-vient, sans vous précipiter" or "Clic tenu, puis va-et-vient (souris ou gauche/droite)",
		small, cx, y + MRP.S(2), MRP.Color.OverlaySoft)
end)


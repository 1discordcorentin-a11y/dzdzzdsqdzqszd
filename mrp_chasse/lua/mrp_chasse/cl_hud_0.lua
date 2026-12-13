-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_hud.lua









local C = MRP_Chasse

local function texte(lp)
	local fin = lp:GetNW2Float("mrp_chasse.suspendu", 0)
	if fin > CurTime() then
		return ("Licence suspendue - %d min"):format(math.ceil((fin - CurTime()) / 60)), "danger"
	end

	local enZone = C.ClientZoneAt(lp:GetPos()) ~= nil
	local places = lp:GetNW2Int("mrp_chasse.places", 0)
	local cap = C.Int("gibeciere")
	local sac = ("Gibecière %d/%d"):format(places, cap)
	if places > 0 then sac = sac .. " - " .. MRP.Money(lp:GetNW2Int("mrp_chasse.valeur", 0)) end

	if enZone then return "Zone de chasse - " .. sac, places >= cap and "warning" or "ok" end
	return "Hors zone : le fusil ne tire pas - " .. sac, "muted"
end






local SK_TON = "mrp_chasse.pastille"
local dernierTon

local function stickerPastille(txt, ton, font, tw)
	local St = MRP.Sticker
	local SH = MRP.SH
	local d = SH(10)
	local gap = SH(8)
	local x = math.floor(ScrW() / 2 - (d + gap + tw) / 2)
	local cy = ScrH() - MRP.S(122) - SH(12)

	if ton ~= dernierTon then
		if dernierTon then St.Mark(SK_TON) end
		dernierTon = ton
	end

	local dc = (ton == "danger" and MRP.Color.Danger) or (ton == "warning" and MRP.Color.Warning)
		or (ton == "ok" and MRP.Color.Success) or MRP.Color.OverlayBg
	local p = St.Push(x + d / 2, cy, 1 + 0.6 * St.Bounce(St.Since(SK_TON), 0.35))
	St.Circle(x + d / 2, cy, d / 2, dc)
	St.Pop(p)

	St.Text(txt, font, x + d + gap, cy, ton == "muted" and MRP.Color.OverlaySoft or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Chasse.Pastille", function()
	local lp = LocalPlayer()
	if not (IsValid(lp) and lp:Alive()) then return end
	 
	local wep = lp:GetActiveWeapon()
	local outil = IsValid(wep) and (wep:GetClass() == C.Classes.trompe or wep:GetClass() == C.Classes.jumelles)
	if not (C.FusilDeArme(wep) or outil) then return end
	if not (MRP.Draw and MRP.Font and MRP.Color) then return end

	local txt, ton = texte(lp)
	local font = MRP.Font.HudText or MRP.Font.Small
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(txt)

	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerPastille, txt, ton, font, tw)
		return
	end

	local pad, dot = MRP.S(14), MRP.S(8)
	local w, h = tw + pad * 2 + dot + MRP.S(10), th + MRP.S(14)
	local x, y = math.floor(ScrW() / 2 - w / 2), ScrH() - MRP.S(122) - h

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayGlass)

	local dc = (ton == "danger" and MRP.Color.Danger) or (ton == "warning" and MRP.Color.Warning)
		or (ton == "ok" and MRP.Color.Success) or MRP.Color.OverlayMuted
	MRP.Draw.RoundedBox(x + pad, y + h / 2 - dot / 2, dot, dot, dot / 2, dc)

	draw.SimpleText(txt, font, x + pad + dot + MRP.S(10), y + h / 2,
		ton == "muted" and MRP.Color.OverlaySoft or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

 
 
 
 
local function auHayon(lp, ent)
	if not (IsValid(ent) and ent:GetNW2Bool("mrp_chasse.pickup", false)) then return false end
	local I = MRP_Inventory
	if I and I.TrunkReach and I.TrunkStand then
		return I.TrunkReach(ent, lp) <= 220 and I.TrunkStand(ent, lp, true) == true
	end
	return lp:GetPos():DistToSqr(ent:GetPos()) < 370 * 370
end

local function stickerCoffre(touche)
	local St = MRP.Sticker
	local font = MRP.Font.HudText or MRP.Font.Small
	local txt = "fusils et munitions au coffre"
	local kw = MRP.TextWidth(touche, MRP.Font.HudStrong) + MRP.SH(6) * 2
	local gap = MRP.SH(8)
	local x = math.floor(ScrW() / 2 - (kw + gap + MRP.TextWidth(txt, font)) / 2)
	local cy = math.floor(ScrH() / 2 + MRP.S(60)) + MRP.SH(12)

	St.Key(touche, x, cy, false)
	St.Text(txt, font, x + kw + gap, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Chasse.Coffre", function()
	local lp = LocalPlayer()
	if not (IsValid(lp) and lp:Alive() and C.IsHunter and C.IsHunter(lp)) then return end
	if not (MRP.Draw and MRP.Font and MRP.Color) then return end
	local tr = lp:GetEyeTrace()
	local ent = tr.Entity
	if not (IsValid(ent) and tr.HitPos:DistToSqr(lp:EyePos()) < 300 * 300 and auHayon(lp, ent)) then return end

	local touche = MRP.Upper(MRP.Keys.Bind("+use"))

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(stickerCoffre, touche)
		return
	end

	local txt = touche .. " : fusils et munitions au coffre"
	local font = MRP.Font.HudText or MRP.Font.Small
	surface.SetFont(font)
	local tw, th = surface.GetTextSize(txt)
	local pad = MRP.S(14)
	local w, h = tw + pad * 2, th + MRP.S(14)
	local x, y = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() / 2 + MRP.S(60))
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayGlass)
	draw.SimpleText(txt, font, x + pad, y + h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)


-- oink.industries
-- lua source: addons/mrp_bes/lua/mrp_bes/cl_hud.lua



















local B = MRP_BES
local Draw = MRP.Draw

local function cache() return MRP.Overlay and MRP.Overlay.Active() end

 
 
 

local function sticker() return MRP.Sticker and MRP.Sticker.Card and MRP.Sticker end

local function jauge(x, y, w, frac, col)
	local h = MRP.SH(6)

	local St = sticker()
	if St then
		St.Bar(x, y, w, h, frac, col)
		return h
	end

	Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
	if frac > 0 then
		Draw.RoundedBox(x, y, math.max(h, w * math.Clamp(frac, 0, 1)), h, h / 2, col)
	end

	return h
end

 
 
 
 
 
 
 
 
function B.Carte(opts)
	local St = sticker()

	if St then
		local w = MRP.SH(300)
		local x = math.floor((ScrW() - w) / 2)
		local y = math.floor(opts.y or (ScrH() * 0.62))
		local tone = opts.tone or MRP.Color.Primary

		opts.tone, opts.fracCol = tone, tone

		local ch = St.Card(opts.id or "mrp_bes", x, y, w, opts)
		local ss = MRP.VifStyle and MRP.VifStyle.Sticker
		local lead = MRP.SH((ss and ss.CardIcon) or 34) + MRP.SH(10)

		 
		return x + lead / 2, y, w - lead, ch, y + ch + MRP.SH(8), lead / 2
	end

	local w = MRP.SH(300)
	local pad = MRP.SH(12)
	local box = MRP.SH(34)
	local sous = (opts.frac and MRP.SH(14) or 0) + (opts.extra and MRP.SH(opts.extra) or 0)
	local h = pad * 2 + box + sous
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(opts.y or (ScrH() * 0.62))
	local r = MRP.SH(MRP.Radius.LG)
	local tone = opts.tone or MRP.Color.Primary

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	Draw.RoundedBox(x + pad, y + pad, box, box, MRP.SH(MRP.Radius.MD), tone)
	local ic = MRP.SH(18)
	MRP.Icon(opts.icon or "info", x + pad + (box - ic) / 2, y + pad + (box - ic) / 2, ic, MRP.Color.OverlayInk)

	local tx = x + pad + box + MRP.SH(10)
	local tw = w - (tx - x) - pad

	draw.SimpleText(MRP.Truncate(opts.title or "", MRP.Font.HudTitle, tw), MRP.Font.HudTitle, tx, y + pad, MRP.Color.OverlayText)

	if opts.sub then
		draw.SimpleText(MRP.Truncate(opts.sub, MRP.Font.HudText, tw), MRP.Font.HudText, tx, y + pad + MRP.SH(18), MRP.Color.OverlayMuted)
	end

	local by = y + pad + box + MRP.SH(6)

	if opts.frac then
		jauge(x + pad, by, w - pad * 2, opts.frac, tone)
		by = by + MRP.SH(14)
	end

	return x, y, w, h, by, pad
end

 
local function aide(lignes)
	local font = MRP.Font.HudMicro
	local lh = draw.GetFontHeight(font) + MRP.SH(4)
	local y = ScrH() - MRP.SH(150) - #lignes * lh

	for i, l in ipairs(lignes) do
		draw.SimpleText(l, font, ScrW() / 2, y + (i - 1) * lh, MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
 
local function aideTouches(rangees)
	local St = MRP.Sticker
	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)
	local lh = MRP.SH(26)
	local y = ScrH() - MRP.SH(150) - #rangees * lh

	for r, liste in ipairs(rangees) do
		local total = 0

		for i, h in ipairs(liste) do
			total = total + MRP.TextWidth(h[1], keyFont) + MRP.SH(12) + inner + MRP.TextWidth(h[2], font) + (i > 1 and gap or 0)
		end

		local x = (ScrW() - total) / 2
		local cy = y + (r - 1) * lh + lh / 2

		for i, h in ipairs(liste) do
			if i > 1 then x = x + gap end
			x = x + St.Key(h[1], x, cy, false) + inner
			St.Text(h[2], font, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + MRP.TextWidth(h[2], font)
		end
	end
end

 
local TOUCHES_MENOTTES = {
	{ { "Clic gauche", "menotter, puis arrêter" }, { "Clic droit", "retirer les menottes" } },
	{ { "R", "fouiller une personne menottée" } },
}

local function cfg(section, cle, defaut)
	local t = BES and BES.CONFIG and BES.CONFIG[section]
	local v = t and t[cle]
	if v == nil then return defaut end
	return v
end

 
 
 

local function crochet(self)
	if cache() then return end
	if not self:GetIsLockpicking() or self:GetLockpickEndTime() == 0 then return end

	 
	 
	local etape = (self.ProgressStages or {})[self:GetStage() or 0] or 100
	local duree = math.max(0.01, self:GetLockpickEndTime() - self:GetLockpickStartTime())
	local ecoule = CurTime() - self:GetLockpickStartTime()
	local avant = (self.PreviousPercent or 0) / 100
	local frac = math.Clamp((ecoule / duree) * (etape / 100) + avant, 0, avant + etape / 100)

	if self:GetIsStuck() then
		local clic = math.max(0.01, cfg("Lockpick", "ClickTime", 2.5))
		local reste = math.Clamp((self:GetClickTime() - CurTime()) / clic, 0, 1)

		local x, _, w, _, by, pad = B.Carte({ id = "mrp_bes.crochet", icon = "warning", tone = MRP.Color.Warning,
			title = "Le crochet coince", sub = "Cliquez vite, ou il faudra recommencer.", frac = frac, extra = 10 })

		 
		local bh = MRP.SH(3)
		local bw = w - pad * 2

		if sticker() then
			MRP.Sticker.Bar(x + pad, by - MRP.SH(2), bw, MRP.SH(6), reste, MRP.Color.Danger)
			return
		end

		Draw.RoundedBox(x + pad, by - MRP.SH(4), bw, bh, bh / 2, MRP.Color.OverlayTrack)
		Draw.RoundedBox(x + pad, by - MRP.SH(4), math.max(bh, bw * reste), bh, bh / 2, MRP.Color.Danger)
	else
		B.Carte({ id = "mrp_bes.crochet", icon = "lock", tone = MRP.Color.Primary,
			title = "Crochetage", sub = ("%d %%"):format(math.floor(frac * 100)), frac = frac })
	end
end

 
 
 

local function belier(self)
	if cache() then return end

	local me = LocalPlayer()
	if cfg("DoorRam", "InstantAdmin", false) and (me:IsAdmin() or me:IsSuperAdmin()) then return end
	if cfg("DoorRam", "InstantOpen", false) or not IsValid(self:GetOwner()) then return end

	local tr = self:GetOwner():GetEyeTrace()
	local porte = tr.Entity
	if not IsValid(porte) or not porte.isDoor or not porte:isDoor() then return end
	if self:GetOwner():EyePos():DistToSqr(tr.HitPos) > 4000 then return end
	if porte:getKeysNonOwnable() or not porte:isKeysOwned() then return end

	 
	local blinde = porte:GetNWInt("MRP_DoorHPMax", 0)
	local pv = math.max(1, blinde > 0 and blinde or cfg("DoorRam", "DoorHealth", 100))
	local etat = math.Clamp(porte:GetNWInt("BES_DoorHP", pv) / pv, 0, 1)
	local nom = blinde > 0 and porte:GetNWString("MRP_Blindage", "") or ""

	local x, _, w, _, by, pad = B.Carte({ id = "mrp_bes.belier", icon = blinde > 0 and "shield" or "target", tone = MRP.Color.Danger,
		title = "Bélier", sub = ("%s : %d %%"):format(nom ~= "" and nom or "Porte", math.ceil(etat * 100)), frac = etat, extra = 22 })

	 
	 
	local bw = w - pad * 2
	local bh = MRP.SH(10)
	local bx = x + pad
	local yy = by

	if sticker() then
		 
		local St = MRP.Sticker
		local inset = bh * 0.18

		St.Pill(bx, yy, bw, bh, MRP.Color.OverlayBg)

		local zone = bw * 0.2
		Draw.RoundedBox(bx + (bw - zone) / 2, yy + inset, zone, bh - inset * 2, (bh - inset * 2) / 2, MRP.Alpha(MRP.Color.Success, 190))

		local p = math.Clamp(self:GetBarPercent() / 100, 0, 1)
		local cw = MRP.SH(5)
		Draw.RoundedBox(bx + p * (bw - cw), yy - MRP.SH(4), cw, bh + MRP.SH(8), cw / 2, MRP.Brand.Paper)
		return
	end

	Draw.RoundedBox(bx, yy, bw, bh, bh / 2, MRP.Color.OverlayTrack)

	local zone = bw * 0.2
	Draw.RoundedBox(bx + (bw - zone) / 2, yy, zone, bh, bh / 2, MRP.Alpha(MRP.Color.Success, 170))

	local p = math.Clamp(self:GetBarPercent() / 100, 0, 1)
	local cw = MRP.SH(4)
	local ch = bh + MRP.SH(6)
	Draw.RoundedBox(bx + p * (bw - cw), yy - MRP.SH(3), cw, ch, cw / 2, MRP.Color.OverlayText)
end

 
 
 

local PORTEE_REPERE = 300

local function repere(ply)
	local d2 = LocalPlayer():GetPos():DistToSqr(ply:GetPos())
	if d2 > PORTEE_REPERE * PORTEE_REPERE then return end

	local pos = ply:GetPos() + Vector(0, 0, ply:OBBMaxs().z * 0.5)
	local sp = pos:ToScreen()
	if not sp.visible then return end
	 
	if not (not (MRP.World and MRP.World.Visible) or MRP.World.Visible(pos, ply, ply)) then return end

	local a = 1 - d2 / (PORTEE_REPERE * PORTEE_REPERE)
	local font = MRP.Font.HudStrong
	local txt = "Menotté"
	local ic = MRP.SH(14)
	local padX = MRP.SH(10)
	local tw = MRP.TextWidth(txt, font)
	local w = padX * 2 + ic + MRP.SH(6) + tw
	local h = MRP.SH(26)
	local x, y = math.floor(sp.x - w / 2), math.floor(sp.y - h)

	local St = sticker()

	if St then
		 
		local d = MRP.SH(24)
		local sw = d + MRP.SH(6) + tw
		local sx, cy = sp.x - sw / 2, sp.y - d / 2

		surface.SetAlphaMultiplier(a)
			St.Icon("lock", sx + d / 2, cy, d, MRP.Color.Danger)
			St.Text(txt, font, sx + d + MRP.SH(6), cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
		return
	end

	surface.SetAlphaMultiplier(a)
		Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayBg)
		Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
		MRP.Icon("lock", x + padX, y + (h - ic) / 2, ic, MRP.Color.Danger)
		draw.SimpleText(txt, font, x + padX + ic + MRP.SH(6), y + h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function menottes()
	if cache() then return end

	local me = LocalPlayer()
	local wep = IsValid(me) and me:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "dsr_handcuffs" then return end

	if wep:GetCuffTime() ~= 0 and IsValid(wep:GetTarget()) then
		local total = math.max(0.01, cfg("HandCuffs", "CuffTime", 2))
		local frac = math.Clamp(1 - (wep:GetCuffTime() - CurTime()) / total, 0, 1)

		B.Carte({ id = "mrp_bes.menottes", icon = "lock", tone = MRP.Color.Primary,
			title = "Menottage", sub = wep:GetTarget():Nick(), frac = frac })
	end

	if cfg("HandCuffs", "ShowHint", true) and sticker() then
		TOUCHES_MENOTTES[2][1][1] = MRP.Keys.Bind("+reload")
		aideTouches(TOUCHES_MENOTTES)
	elseif cfg("HandCuffs", "ShowHint", true) then
		aide({
			"Clic gauche : menotter, puis arrêter ; clic droit : retirer les menottes",
			MRP.Keys.Bind("+reload") .. " : fouiller une personne menottée",
		})
	end

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= me and ply:Alive() and ply:GetNWBool("BES_CUFFED", false) then repere(ply) end
	end
end

 
 
 

local function soins()
	if cache() then return end

	local me = LocalPlayer()
	local wep = IsValid(me) and me:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "dsr_medkit" then return end

	local cible = wep:GetTarget()
	if wep:GetHealTime() == 0 or not IsValid(cible) then return end

	local soi = cible == me
	local total = math.max(0.01, soi and cfg("Medkit", "SelfHealTime", 4) or cfg("Medkit", "HealTime", 4))
	local frac = math.Clamp(1 - (wep:GetHealTime() - CurTime()) / total, 0, 1)

	B.Carte({ id = "mrp_bes.soins", icon = "medkit", tone = MRP.Color.Success,
		title = soi and "Vous vous soignez" or "Soins",
		sub = soi and "Restez immobile." or cible:Nick(), frac = frac })
end

 
 
 

local ARMES = {
	dsr_lockpick = crochet,
	dsr_battering_ram = belier,
}

 
 
local function enEcran(fn)
	return function(...)
		if MRP.Draw and MRP.Draw.Screen then return MRP.Draw.Screen(fn, ...) end
		return fn(...)
	end
end

function B.PoserHUD()
	hook.Remove("HUDPaint", "BESHooks_HUDPaint_DrawCuffed")
	hook.Remove("HUDPaint", "BESHooks_HUDPaint_DrawHealing")

	hook.Add("HUDPaint", "MRP_BES.Menottes", enEcran(menottes))
	hook.Add("HUDPaint", "MRP_BES.Soins", enEcran(soins))

	for class, fn in pairs(ARMES) do
		local swep = weapons.GetStored(class)
		if swep then swep.DrawHUD = enEcran(fn) end
	end

	 
	 
	 
	 
	BES_HINT_LOCKPICK = true

	local crochet_ = weapons.GetStored("dsr_lockpick")

	if crochet_ and not crochet_.mrpHolsterOrigine then
		crochet_.mrpHolsterOrigine = crochet_.Holster or function() return true end

		crochet_.Holster = function(self, ...)
			local ok = crochet_.mrpHolsterOrigine(self, ...)
			BES_HINT_LOCKPICK = true
			return ok
		end
	end
end


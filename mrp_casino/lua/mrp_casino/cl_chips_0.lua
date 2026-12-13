-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_chips.lua












local C = MRP_Casino
local D = C.Draw3D

C.Chip = C.Chip or {}
local CH = C.Chip

CH.RADIUS = 1.55
CH.THICK = 0.34
CH.MAX_STACK = 12

local function short(v)
	if v >= 1000 then return (v / 1000) .. "k" end
	return tostring(v)
end

CH.Short = short

 
 
 
function CH.DrawStacks(ent, pos, amount, spread)
	if not amount or amount <= 0 then return end

	spread = spread or Vector(0, 1, 0)
	local body = D.Cylinder(CH.RADIUS, CH.THICK, 20)
	local inlay = D.Cylinder(CH.RADIUS * 0.62, 0.03, 20)

	local i = 0
	for _, part in ipairs(C.Breakdown(amount)) do
		local n = math.min(part.count, CH.MAX_STACK)
		local base = pos + spread * (i * CH.RADIUS * 2.15)

		 
		 
		D.Draw(body, ent, base, nil, part.chip.color, Vector(1, 1, n))
		D.Draw(inlay, ent, base + Vector(0, 0, CH.THICK * n), nil, part.chip.edge)

		i = i + 1
		if i >= 4 then break end
	end
end

 
 
 
 
 
 
 
 
function CH.DrawPile(ent, pos, amount, scale, yaw)
	if not amount or amount <= 0 then return end

	scale = scale or 1
	local body = D.Cylinder(CH.RADIUS * scale, CH.THICK, 20)
	local inlay = D.Cylinder(CH.RADIUS * scale * 0.62, 0.03, 20)

	local z = 0
	local last
	for _, part in ipairs(C.Breakdown(amount)) do
		local n = math.min(part.count, CH.MAX_STACK)
		D.Draw(body, ent, pos + Vector(0, 0, z), nil, part.chip.color, Vector(1, 1, n))
		z = z + CH.THICK * n
		last = part.chip
	end

	if not last then return end
	D.Draw(inlay, ent, pos + Vector(0, 0, z), nil, last.edge)

	 
	if yaw then
		local text = MRP.Number(amount)
		 
		local font = MRP.Font.HudStrong
		local tw = math.max(1, MRP.TextWidth(text, font))
		local room = CH.RADIUS * scale * 0.62 * 2 * 0.84
		local s = math.min(0.05 * scale, room / tw)
		cam.Start3D2D(ent:LocalToWorld(pos + Vector(0, 0, z + 0.04)), ent:LocalToWorldAngles(Angle(0, yaw, 0)), s)
			draw.SimpleText(text, font, 0, 0, last.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end

 
 
function CH.Draw2D(x, y, r, chip, alpha)
	local UI = C.UI
	alpha = alpha or 255
	local col = ColorAlpha(chip.color, alpha)
	local edge = ColorAlpha(chip.edge, alpha)

	surface.SetAlphaMultiplier(alpha / 255)
	UI.Circle(x, y + r * 0.08, r, MRP.CasinoStyle.ChipShadow)      
	UI.Circle(x, y, r, col)

	 
	draw.NoTexture()
	surface.SetDrawColor(edge)
	for k = 0, 7 do
		local a0, a1 = (k + 0.3) / 8 * math.pi * 2, (k + 0.7) / 8 * math.pi * 2
		local p = {}
		for _, a in ipairs({ a0, a1 }) do p[#p + 1] = { x = x + math.cos(a) * r, y = y + math.sin(a) * r } end
		for _, a in ipairs({ a1, a0 }) do p[#p + 1] = { x = x + math.cos(a) * r * 0.76, y = y + math.sin(a) * r * 0.76 } end
		surface.DrawPoly(p)
	end

	UI.CircleRing(x, y, r * 0.66, math.max(1, r * 0.06), ColorAlpha(UI.Pal.gold, alpha))
	UI.Circle(x, y, r * 0.58, edge)
	draw.SimpleText(short(chip.value), MRP.Font.SmallStrong, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end


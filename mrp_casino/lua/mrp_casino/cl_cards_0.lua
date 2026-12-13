-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_cards.lua


















local C = MRP_Casino
local K = C.Cards

K.W, K.H = 3.2, 4.3           
local CW, CH = 152, 204       
local COLS = 13

local rt, mat, painted, paintedFor

local SUIT_MAT = Material(C.Mat.Suits, "smooth mips")
local SUIT_INITIAL = { "P", "C", "K", "T" }

 
local CARDS = MRP.CasinoStyle.Cards    
local INK_RED, INK_BLACK = CARDS.InkRed, CARDS.InkBlack
local PAPER, PAPER_EDGE = CARDS.Paper, CARDS.PaperEdge

local function cell(index)
	local col = (index - 1) % COLS
	local row = math.floor((index - 1) / COLS)
	return col * CW, row * CH
end

 
local BACK = 53

local function fontPx(px, weight)
	 
	 
	local k = MRP.S(100) / 100
	return MRP.FontCustom(math.max(8, math.floor(px / k)), weight)
end

local function drawSuit(suit, x, y, size, col)
	if SUIT_MAT and not SUIT_MAT:IsError() then
		surface.SetMaterial(SUIT_MAT)
		surface.SetDrawColor(col)
		local u0 = (suit - 1) / 4
		surface.DrawTexturedRectUV(x - size / 2, y - size / 2, size, size, u0, 0, u0 + 0.25, 1)
	else
		draw.SimpleText(SUIT_INITIAL[suit], fontPx(size * 0.9, "extrabold"), x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function paintFace(c)
	local x, y = cell(c)
	local rank, suit = K.Rank(c), K.Suit(c)
	local ink = K.SuitRed[suit] and INK_RED or INK_BLACK
	local r = 14

	draw.RoundedBox(r, x + 2, y + 2, CW - 4, CH - 4, PAPER_EDGE)
	draw.RoundedBox(r - 2, x + 4, y + 4, CW - 8, CH - 8, PAPER)

	local label = K.RankLabel[rank]
	local fRank = fontPx(40, "extrabold")

	 
	draw.SimpleText(label, fRank, x + 24, y + 26, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	drawSuit(suit, x + 24, y + 58, 26, ink)
	draw.SimpleText(label, fRank, x + CW - 24, y + CH - 58, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	drawSuit(suit, x + CW - 24, y + CH - 26, 26, ink)

	 
	if rank >= 11 or rank == 1 then
		drawSuit(suit, x + CW / 2, y + CH / 2 + (rank == 1 and 0 or 18), rank == 1 and 92 or 64, ink)
		if rank >= 11 then
			draw.SimpleText(label, fontPx(56, "extrabold"), x + CW / 2, y + CH / 2 - 32, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	else
		drawSuit(suit, x + CW / 2, y + CH / 2, 70, ink)
		draw.SimpleText(label, fontPx(30, "bold"), x + CW / 2, y + CH / 2 + 56, ColorAlpha(ink, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function paintBack()
	local x, y = cell(BACK)
	local r = 14

	draw.RoundedBox(r, x + 2, y + 2, CW - 4, CH - 4, PAPER)
	MRP.Draw.GradientRounded(x + 10, y + 10, CW - 20, CH - 20, r - 6, MRP.Grad.Brand)

	 
	 
	local size = 58
	local mw = MRP.Logo.MarkWidth(size)
	if mw > 0 then
		MRP.Logo.DrawMark(x + (CW - mw) / 2, y + (CH - size) / 2, size, MRP.Brand.Ink)
	else
		draw.SimpleText("M", fontPx(64, "extrabold"), x + CW / 2, y + CH / 2, MRP.Brand.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function paint()
	rt = rt or GetRenderTargetEx("mrp_casino_cards_v1", 2048, 1024,
		RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 16, 0, IMAGE_FORMAT_RGBA8888)

	render.PushRenderTarget(rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.ClearDepth()
	render.Clear(0, 0, 0, 0)

	cam.Start2D()
		for c = 1, 52 do paintFace(c) end
		paintBack()
	cam.End2D()

	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()

	mat = mat or CreateMaterial("mrp_casino_cards_mat_v1", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
		["$translucent"] = 1,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$nocull"] = 1,
	})
	mat:SetTexture("$basetexture", rt)

	painted = true
	paintedFor = ScrH() .. "|" .. tostring(SUIT_MAT and not SUIT_MAT:IsError())
end

 
 
hook.Add("HUDPaint", "MRP_Casino.Cards", function()
	local key = ScrH() .. "|" .. tostring(SUIT_MAT and not SUIT_MAT:IsError())
	if painted and paintedFor == key then return end
	paint()
end)

function K.Ready() return painted and mat ~= nil end

 
 
 

local TW, TH = 2048, 1024

 
 
 
 
 
function K.DrawWorld(origin, ang, c, flip, alpha, shade, scale)
	if not K.Ready() then return end

	flip = flip or 1
	local showFace = flip >= 0.5 and c and c ~= K.HIDDEN
	local width = math.abs(math.cos(flip * math.pi))
	if width < 0.02 then return end

	local index = showFace and c or BACK
	local x, y = cell(index)
	local u0, v0 = x / TW, y / TH
	local u1, v1 = (x + CW) / TW, (y + CH) / TH

	scale = scale or 1
	local right = ang:Right() * (K.W / 2 * width * scale)
	local fwd = ang:Forward() * (K.H / 2 * scale)
	local up = ang:Up()

	 
	local lift = up * (0.05 + math.sin(flip * math.pi) * 0.6)
	local o = origin + lift

	local light = render.ComputeLighting(o, up)
	local l = math.Clamp((light.x + light.y + light.z) / 3 * 1.6 + 0.35, 0.45, 1)
	local col = math.floor(255 * l * (shade or 1))

	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, 1)
		mesh.Position(o - right + fwd) mesh.TexCoord(0, u0, v0) mesh.Color(col, col, col, alpha or 255) mesh.AdvanceVertex()
		mesh.Position(o + right + fwd) mesh.TexCoord(0, u1, v0) mesh.Color(col, col, col, alpha or 255) mesh.AdvanceVertex()
		mesh.Position(o + right - fwd) mesh.TexCoord(0, u1, v1) mesh.Color(col, col, col, alpha or 255) mesh.AdvanceVertex()
		mesh.Position(o - right - fwd) mesh.TexCoord(0, u0, v1) mesh.Color(col, col, col, alpha or 255) mesh.AdvanceVertex()
	mesh.End()
end


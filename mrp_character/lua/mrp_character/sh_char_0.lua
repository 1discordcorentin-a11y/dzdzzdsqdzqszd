-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/sh_char.lua






local NW_ID = "mrp_char_id"

 
 
function MRP_Char.GetId(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end
	local id = ply:GetNW2Int(NW_ID, 0)
	return id > 0 and id or nil
end

MRP_Char.NW_ID = NW_ID








local function isLetter(cp)
	return (cp >= 65 and cp <= 90) or (cp >= 97 and cp <= 122)           
		or (cp >= 0xC0 and cp <= 0x24F and cp ~= 0xD7 and cp ~= 0xF7)     
end

local function isJoiner(cp)
	return cp == 45 or cp == 39 or cp == 0x2019                           
end

 
 
 
function MRP_Char.CleanName(text)
	if not isstring(text) then return nil, "Nom manquant." end
	text = string.Trim(text)
	if not utf8.len(text) then return nil, "Caractères invalides." end

	local cps = {}
	for _, cp in utf8.codes(text) do cps[#cps + 1] = cp end

	local cfg = MRP_Char.Config
	if #cps < cfg.NameMin then return nil, ("Au moins %d lettres."):format(cfg.NameMin) end
	if #cps > cfg.NameMax then return nil, ("Au plus %d caractères."):format(cfg.NameMax) end

	for i, cp in ipairs(cps) do
		if isJoiner(cp) then
			if i == 1 or i == #cps or isJoiner(cps[i - 1]) then
				return nil, "Un trait d'union ou une apostrophe doit être entre deux lettres."
			end
			if cp == 0x2019 then cps[i] = 39 end                            
		elseif not isLetter(cp) then
			return nil, "Lettres uniquement (accents, trait d'union et apostrophe acceptés)."
		end
	end

	 
	local out, upper = {}, true
	for _, cp in ipairs(cps) do
		local ch = utf8.char(cp)
		if isJoiner(cp) then
			upper = true
		else
			ch = upper and MRP_Char.Upper(ch) or MRP_Char.Lower(ch)
			upper = false
		end
		out[#out + 1] = ch
	end
	return table.concat(out)
end

 
local UP, LOW = {}, {}
for cp = 0xE0, 0xFE do
	if cp ~= 0xF7 then UP[utf8.char(cp)] = utf8.char(cp - 32) LOW[utf8.char(cp - 32)] = utf8.char(cp) end
end
UP["ÿ"] = "Ÿ" LOW["Ÿ"] = "ÿ"
UP["œ"] = "Œ" LOW["Œ"] = "œ"

function MRP_Char.Upper(ch) return UP[ch] or string.upper(ch) end
function MRP_Char.Lower(ch) return LOW[ch] or string.lower(ch) end

 
function MRP_Char.FullName(char)
	return (char.firstname or "?") .. " " .. (char.lastname or "?")
end

 
 
 
MRP_Char.NW_HEIGHT = "mrp_char_height"

 
function MRP_Char.CleanHeight(sex, cm)
	local H = MRP_Char.Config.Height
	cm = tonumber(cm)
	if not cm or cm ~= cm then return H.Default[sex] or H.Default.m end
	return math.Clamp(math.floor(cm + 0.5), H.Min, H.Max)
end

 
function MRP_Char.HeightScale(sex, cm)
	local H = MRP_Char.Config.Height
	local native = (H.Native[sex] or H.Native.m) * H.UnitCm
	return math.Clamp(MRP_Char.CleanHeight(sex, cm) / native, 0.75, 1.15)
end

 
function MRP_Char.HeightText(cm)
	cm = math.floor(tonumber(cm) or 0)
	return ("%d m %02d"):format(math.floor(cm / 100), cm % 100)
end






















function MRP_Char.ApplyBodyScale(ply, scale)
	if not IsValid(ply) then return end
	scale = scale or 1
	local w = 16 / scale
	ply:SetViewOffset(Vector(0, 0, 64 * scale))
	ply:SetViewOffsetDucked(Vector(0, 0, 28 * scale))
	ply:SetHull(Vector(-w, -w, 0), Vector(w, w, 72))
	ply:SetHullDuck(Vector(-w, -w, 0), Vector(w, w, 36))
end

 
function MRP_Char.BodyScaleApplied(ply, scale)
	local _, maxs = ply:GetHull()
	return math.abs(maxs.x - 16 / scale) < 0.01 and math.abs(maxs.z - 72) < 0.01
end

if CLIENT then
	local function wantedScale(ply)
		local cm = ply:GetNW2Int(MRP_Char.NW_HEIGHT, 0)
		if cm <= 0 then return 1 end
		return MRP_Char.HeightScale(ply:GetNW2String("mrp_char_sex", "m"), cm)
	end

	











	





	local seenH = setmetatable({}, { __mode = "k" })
	local seenM = setmetatable({}, { __mode = "k" })
	local nextOthers = 0
	hook.Add("Think", "MRP_Char.Height", function()
		local me = LocalPlayer()

		if IsValid(me) and not me.mrpProneHull then
			local scale = wantedScale(me)
			if not MRP_Char.BodyScaleApplied(me, scale) then MRP_Char.ApplyBodyScale(me, scale) end
		end

		local now = RealTime()
		if now < nextOthers then return end
		nextOthers = now + 0.1

		for _, ply in player.Iterator() do
			if ply ~= me then
				local h, m = ply:GetNW2Int(MRP_Char.NW_HEIGHT, 0), ply:GetModel()
				if seenH[ply] ~= h or seenM[ply] ~= m then
					seenH[ply], seenM[ply] = h, m
					MRP_Char.ApplyBodyScale(ply, wantedScale(ply))
				end
			end
		end
	end)
end


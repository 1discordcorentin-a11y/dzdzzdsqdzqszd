-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/sh_ivresse.lua









local B = MRP_Boissons

 
function B.Level(ply)
	if not IsValid(ply) then return 0 end
	local v = ply:GetNW2Float(B.NW_LEVEL, 0)
	if v <= 0 then return 0 end
	local since = CurTime() - ply:GetNW2Float(B.NW_TIME, 0)
	return math.max(0, v - math.max(since, 0) / (B.Minutes() * 60))
end

 
function B.Stage(ply, level)
	level = level or B.Level(ply)
	 
	 
	if level <= 0 then return 0 end
	local tipsy, drunk, sick = B.Thresholds()
	if level >= sick then return 3 end
	if level >= drunk then return 2 end
	if level >= tipsy then return 1 end
	return 0
end

 
 
function B.DrunkFactor(ply, level)
	level = level or B.Level(ply)
	if level <= 0 then return 0 end
	local _, drunk, sick = B.Thresholds()
	if level < drunk then return 0 end
	return math.min(1, 0.4 + 0.6 * (level - drunk) / (sick - drunk))
end

 
function B.Rate(ply)
	return B.Level(ply) * B.GLPerDrink()
end

function B.IsDown(ply)
	return IsValid(ply) and ply:GetNW2Bool(B.NW_DOWN, false)
end

 
function B.Bladder(ply)
	return IsValid(ply) and ply:GetNW2Float(B.NW_BLADDER, 0) or 0
end

function B.IsPeeing(ply) return IsValid(ply) and ply:GetNW2Bool(B.NW_PEE, false) end
function B.IsAsleep(ply) return IsValid(ply) and ply:GetNW2Bool(B.NW_ASLEEP, false) end
function B.IsWet(ply) return IsValid(ply) and ply:GetNW2Float(B.NW_WET, 0) > CurTime() end
function B.InHangover(ply) return IsValid(ply) and ply:GetNW2Float(B.NW_HANGOVER, 0) > CurTime() end

 
function B.IsVomiting(ply)
	if not IsValid(ply) then return false end
	local t = CurTime() - ply:GetNW2Float(B.NW_VOMIT, -100)
	for _, start in ipairs(B.VomitSpurts) do
		if t >= start and t <= start + B.VomitSpurtLen then return true end
	end
	return false
end

 
hook.Add("SetupMove", "MRP_Boissons.Gueule", function(ply, mv)
	if B.InHangover(ply) and B.On("hangover") then
		mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * 0.8)
	end
end)

 
function B.FormatRate(gl)
	return (("%.2f"):format(gl):gsub("%.", ","))
end


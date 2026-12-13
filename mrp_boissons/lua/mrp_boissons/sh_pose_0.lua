-- oink.industries
-- lua source: addons/mrp_boissons/lua/mrp_boissons/sh_pose.lua












local B = MRP_Boissons

B.PoseBones = {
	"ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine1", "ValveBiped.Bip01_Spine2",
	"ValveBiped.Bip01_Head1",
	"ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm",
	"ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm",
	"ValveBiped.Bip01_R_Hand",
}

 
B.PoseMaps = B.PoseMaps or {}

function B.PoseMap(ent)
	local model = ent:GetModel() or ""
	local map = B.PoseMaps[model]
	if map then return map end
	local n = ent:GetBoneCount()
	if not n or n <= 0 then return end
	map = { idx = {}, below = {}, n = n }
	 
	 
	 
	local complete = true
	for _, name in ipairs(B.PoseBones) do
		local i = ent:LookupBone(name)
		if i then
			local list, ok = MRP.BoneSubtree(ent, i)
			map.idx[name] = i
			map.below[i] = list or { i }
			complete = complete and ok
		end
	end
	if complete then B.PoseMaps[model] = map end
	return map
end

 
 
 
 
function B.PoseTurn(mats, map, name, axis, deg)
	if deg == 0 then return end
	local i = map.idx[name]
	if not i or not mats[i] then return end
	local pivot = mats[i]:GetTranslation()
	local q = Matrix()
	local a = math.rad(deg)
	local x, y, z = axis.x, axis.y, axis.z
	local c, s = math.cos(a), math.sin(a)
	local t = 1 - c
	q:SetField(1, 1, t * x * x + c)     q:SetField(1, 2, t * x * y - s * z) q:SetField(1, 3, t * x * z + s * y)
	q:SetField(2, 1, t * x * y + s * z) q:SetField(2, 2, t * y * y + c)     q:SetField(2, 3, t * y * z - s * x)
	q:SetField(3, 1, t * x * z - s * y) q:SetField(3, 2, t * y * z + s * x) q:SetField(3, 3, t * z * z + c)
	local m = Matrix()
	m:Translate(pivot)
	m = m * q
	m:Translate(-pivot)
	for _, b in ipairs(map.below[i]) do
		if mats[b] then mats[b] = m * mats[b] end
	end
end











B.SipPose = { shoulder = 75, inward = 30, elbow = -5, head = -18, cheers = 90, cheersIn = 20, cheersElbow = -30, tilt = 40 }

function B.PoseDrink(mats, map, yaw, b, kind)
	if b <= 0 then return end
	local A = Angle(0, yaw, 0)
	local right, up = A:Right(), vector_up
	local P = B.SipPose
	if kind == "sip" then
		B.PoseTurn(mats, map, "ValveBiped.Bip01_R_UpperArm", right, P.shoulder * b)
		B.PoseTurn(mats, map, "ValveBiped.Bip01_R_UpperArm", up, P.inward * b)
		B.PoseTurn(mats, map, "ValveBiped.Bip01_R_Forearm", right, P.elbow * b)
		B.PoseTurn(mats, map, "ValveBiped.Bip01_Head1", right, P.head * b)
	else
		B.PoseTurn(mats, map, "ValveBiped.Bip01_R_UpperArm", right, P.cheers * b)
		B.PoseTurn(mats, map, "ValveBiped.Bip01_R_UpperArm", up, (P.cheersIn or 0) * b)
		B.PoseTurn(mats, map, "ValveBiped.Bip01_R_Forearm", right, P.cheersElbow * b)
	end
end

 
function B.PoseMouth(mats, map, yaw)
	local i = map.idx["ValveBiped.Bip01_Head1"]
	if not i or not mats[i] then return end
	return mats[i]:GetTranslation() + Angle(0, yaw, 0):Forward() * 4 - Vector(0, 0, 3)
end


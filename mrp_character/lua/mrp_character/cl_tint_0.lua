-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/cl_tint.lua




































local made = {}             
local comps = {}            
local slots = {}            
local accum = {}            
local dirty = {}            
local refresh = {}          

 
local function poolSize(w, h)
	local area = w * h
	if area <= 512 * 512 then return 96 end
	if area <= 1024 * 512 then return 32 end
	return 20
end
local MASKS = "models/mrp/character/"

 
local TEXTURES = { "$basetexture", "$bumpmap", "$phongexponenttexture", "$lightwarptexture", "$detail", "$envmapmask" }
local NUMBERS = { "$phong", "$phongexponent", "$phongboost", "$phongalbedotint", "$basemapalphaphongmask",
	"$rimlight", "$rimlightexponent", "$rimlightboost", "$detailscale", "$detailblendfactor", "$detailblendmode",
	"$alphatestreference" }
local VECTORS = { "$phongfresnelranges", "$phongtint", "$color2" }
 
local FLAGS = { ["$alphatest"] = 256, ["$nocull"] = 8192, ["$translucent"] = 2097152, ["$halflambert"] = 134217728 }

local function rgb(n)
	return bit.rshift(n, 16), bit.band(bit.rshift(n, 8), 255), bit.band(n, 255)
end

 
local function linear(c)
	c = c / 255
	return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end

 
local function baseParams(base)
	local kv = {}
	for _, key in ipairs(TEXTURES) do
		 
		 
		 
		local defined = base:GetString(key)
		local tex = defined and defined ~= "" and base:GetTexture(key)
		 
		 
		if tex and not tex:IsError() and tex:GetName() ~= "error" then kv[key] = (tex:GetName():gsub("\\", "/")) end
	end
	for _, key in ipairs(NUMBERS) do
		local v = base:GetFloat(key)
		if v and v ~= 0 then kv[key] = v end
	end
	for _, key in ipairs(VECTORS) do
		local v = base:GetVector(key)
		if v and (v.x ~= 0 or v.y ~= 0 or v.z ~= 0) then kv[key] = ("[%f %f %f]"):format(v.x, v.y, v.z) end
	end
	local flags = base:GetInt("$flags") or 0
	for key, flag in pairs(FLAGS) do
		if bit.band(flags, flag) ~= 0 then kv[key] = 1 end
	end
	return kv
end

 
 
 

local origMat = CreateMaterial("mrp_char_tint_orig", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
local maskMat = CreateMaterial("mrp_char_tint_zone", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1 })
local flatMat = CreateMaterial("mrp_char_tint_flat", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
local accMat = CreateMaterial("mrp_char_tint_acc", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })

 
local function trace(v)
	return math.Round(math.Clamp(v, 0, 1) ^ (1 / 2.2) * 255)
end















local function quad(mat, w, h, r, g, b)
	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, 1)
	mesh.Position(Vector(0, 0, 0)) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
	mesh.Position(Vector(w, 0, 0)) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
	mesh.Position(Vector(w, h, 0)) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
	mesh.Position(Vector(0, h, 0)) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
	mesh.End()
end

local function target(name, w, h)
	 
	return GetRenderTargetEx(name, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 2, IMAGE_FORMAT_RGBA8888)
end

local function paint(c)
	local w, h = c.w, c.h
	local rt = slots[c.key][c.slot].rt
	accum[c.key] = accum[c.key] or target("mrp_char_tint10_acc_" .. c.key, w, h)
	local acc = accum[c.key]

	 
	 
	 
	 
	 
	 
	 
	 
	 
	render.PushRenderTarget(acc)
	local ok, err = pcall(function()
		render.Clear(0, 0, 0, 0)
		cam.Start2D()
		for i, z in ipairs(c.zones) do
			if i == 1 then
				render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
			else
				render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
			end
			maskMat:SetTexture("$basetexture", z.mask)
			quad(maskMat, w, h, 255, 255, 255)
		end
		cam.End2D()
	end)
	render.OverrideBlend(false)
	render.PopRenderTarget()
	if not ok then ErrorNoHalt("[mrp_character] teinture (retraits) : " .. tostring(err) .. "\n") return end

	render.PushRenderTarget(rt)
	ok, err = pcall(function()
		render.Clear(0, 0, 0, 255)        
		cam.Start2D()
		 
		render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		origMat:SetTexture("$basetexture", c.base)
		quad(origMat, w, h, 255, 255, 255)
		 
		render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
		accMat:SetTexture("$basetexture", acc)
		quad(accMat, w, h, 255, 255, 255)
		 
		 
		 
		 
		for _, z in ipairs(c.zones) do
			render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
			maskMat:SetTexture("$basetexture", z.mask)
			quad(maskMat, w, h, 255, 255, 255)
			render.OverrideBlend(true, BLEND_DST_ALPHA, BLEND_ONE, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
			local r, g, b = z.r, z.g, z.b
			while r > 0.001 or g > 0.001 or b > 0.001 do
				quad(flatMat, w, h, trace(r), trace(g), trace(b))
				r, g, b = math.max(r - 1, 0), math.max(g - 1, 0), math.max(b - 1, 0)
			end
		end
		 
		render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
		origMat:SetTexture("$basetexture", c.base)
		quad(origMat, w, h, 255, 255, 255)
		cam.End2D()
	end)
	render.OverrideBlend(false)
	if not ok then ErrorNoHalt("[mrp_character] teinture : " .. tostring(err) .. "\n") end
	render.PopRenderTarget()
end

 
local function takeSlot(name, key, w, h)
	slots[key] = slots[key] or {}
	local pool = slots[key]
	local best, bestT
	for i = 1, poolSize(w, h) do
		local s = pool[i]
		if not s then
			pool[i] = { rt = target(("mrp_char_tint10_%s_%d"):format(key, i), w, h) }
			best = i
			break
		end
		if not bestT or s.used < bestT then best, bestT = i, s.used end
	end
	local s = pool[best]
	if s.name then made[s.name], comps[s.name], dirty[s.name], refresh[s.name] = nil, nil, nil, nil end    
	s.name, s.used = name, RealTime()
	return best
end









local REFRESH_PER_FRAME = 3

hook.Add("PreRender", "MRP_Char.Tints", function()
	if next(dirty) then
		for name in pairs(dirty) do
			local c = comps[name]
			if c then paint(c) end
			refresh[name] = nil
		end
		dirty = {}
	end

	if not next(refresh) then return end

	local n = 0
	for name in pairs(refresh) do
		local c = comps[name]
		if c then paint(c) end
		refresh[name] = nil
		n = n + 1
		if n >= REFRESH_PER_FRAME then break end
	end
end)

local function repaintAll()
	for name in pairs(comps) do refresh[name] = true end
end
hook.Add("OnScreenSizeChanged", "MRP_Char.Tints", repaintAll)    
timer.Create("MRP_Char.Tints", 20, 0, repaintAll)                

 
 
 






local maskTex = {}
local function maskTexture(name)
	local t = maskTex[name]
	if t then return t end
	local path = MASKS .. name .. ".png"
	if not file.Exists("materials/" .. path, "GAME") then return nil end
	local m = Material(path)
	t = m and not m:IsError() and m:GetTexture("$basetexture")
	if not t or t:IsError() then return nil end
	maskTex[name] = t
	return t
end

 
MRP_Char.TintMask = maskTexture

 
 
function MRP_Char.EnsureTint(name)
	if made[name] ~= nil then
		local c = comps[name]
		if c then slots[c.key][c.slot].used = RealTime() end
		return made[name]
	end
	local id, k, tone, list = name:match("^!mrpct_v9_(%d+)_(%d+)_([bw])_([%x%-x]+)$")
	local it = id and MRP_Char.AllItems and MRP_Char.AllItems[tonumber(id)]
	local path = it and MRP_Char.LayerTexture(it, tonumber(k), tone)
	if not path then made[name] = false return false end
	local base = Material(path)
	if not base or base:IsError() then return false end       

	local neutral = MRP_Char.Neutral and MRP_Char.Neutral[path]
	local origin = neutral and neutral.zones or {}
	local masks = neutral and neutral.masks or {}
	local scale = MRP_Char.NeutralScale or 1
	local kv = baseParams(base)
	local tex = base:GetTexture("$basetexture")

	 
	local zones, z, missing = {}, 0, false
	for part in list:gmatch("[^%-]+") do
		z = z + 1
		local want = part ~= "x" and tonumber(part, 16)
		local need = want and origin[z] and want ~= origin[z] and masks[z]
		local mask = need and maskTexture(need)
		if need and not mask then missing = true end
		if mask then
			local r, g, b = rgb(want)
			zones[#zones + 1] = { mask = mask, r = linear(r) * scale, g = linear(g) * scale, b = linear(b) * scale }
		end
	end

	if #zones > 0 and not missing and tex and not tex:IsError() then
		 
		 
		local w, h = math.Clamp(tex:Width(), 16, 2048), math.Clamp(tex:Height(), 16, 2048)
		local key = w .. "x" .. h
		local slot = takeSlot(name, key, w, h)
		comps[name] = { key = key, w = w, h = h, slot = slot, base = tex, zones = zones }
		dirty[name] = true
		kv["$basetexture"] = slots[key][slot].rt:GetName()
		local mat = CreateMaterial(name:sub(2), "VertexLitGeneric", kv)
		 
		mat:SetTexture("$basetexture", slots[key][slot].rt)
	else
		 
		 
		 
		 
		local mat = CreateMaterial(name:sub(2), "VertexLitGeneric", kv)
		if tex and not tex:IsError() then mat:SetTexture("$basetexture", tex) end
		comps[name] = nil
		 
		if missing then return true end
	end
	made[name] = true
	return true
end

 
 
 
function MRP_Char.TintCapture(name, format)
	local c = comps[name]
	if not c then return nil end
	render.PushRenderTarget(slots[c.key][c.slot].rt)
	local data = render.Capture({ format = format or "jpeg", quality = 92, x = 0, y = 0, w = c.w, h = c.h })
	render.PopRenderTarget()
	return data
end

 
 
 
 
function MRP_Char.TintCheck()
	local n, multi, bad = 0, 0, {}
	local red = {}
	for z = 1, 4 do red[z] = 0xC0392B end
	for id, it in pairs(MRP_Char.AllItems or {}) do
		for k = 1, MRP_Char.LayerCount(it) do
			for _, tone in ipairs({ "w", "b" }) do
				local path = MRP_Char.LayerTexture(it, k, tone)
				local neutral = MRP_Char.Neutral and MRP_Char.Neutral[path]
				local tag = ("%d/%d/%s"):format(id, k, tone)
				n = n + 1
				if not neutral then
					bad[#bad + 1] = tag .. " : pas de zones"
				else
					if #neutral.zones > 1 then multi = multi + 1 end
					for z, mask in ipairs(neutral.masks) do
						if not file.Exists("materials/" .. MASKS .. mask .. ".png", "GAME") then bad[#bad + 1] = ("%s : masque de la zone %d absent"):format(tag, z) end
					end
					local name = MRP_Char.TintName(id, k, tone, red, #neutral.zones)
					if not MRP_Char.EnsureTint(name) then
						bad[#bad + 1] = tag .. " : pas de matériau"
					else
						local m = Material(name)
						for _, key in ipairs(TEXTURES) do
							local defined = m:GetString(key)
							if defined and defined ~= "" then
								local tex = m:GetTexture(key)
								if not tex or tex:IsError() or tex:GetName() == "error" then bad[#bad + 1] = tag .. " : " .. key end
							end
						end
					end
				end
			end
		end
	end
	return n, bad, multi
end

 
 
hook.Add("CreateClientsideRagdoll", "MRP_Char.Tints", function(ent, rag)
	if not IsValid(ent) or not IsValid(rag) then return end
	for i = 0, 31 do
		local s = ent:GetSubMaterial(i)
		if s and s ~= "" then
			if s:sub(1, 7) == MRP_Char.TintPrefix then MRP_Char.EnsureTint(s) end
			rag:SetSubMaterial(i, s)
		end
	end
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
local SCAN_PER_FRAME = 8
local BUILD_BUDGET = 0.003    
local scanList, scanIdx, nextScan = {}, 1, 0
local scanDist = {}
local function nearFirst(a, b) return scanDist[a] < scanDist[b] end

 
 
 
MRP_Char.TintClasses = MRP_Char.TintClasses or {}
MRP_Char.TintClasses["prop_ragdoll"] = true
MRP_Char.TintClasses[(MRP.Clients and MRP.Clients.Class) or "mrp_client"] = true

hook.Add("Think", "MRP_Char.Tints", function()
	if scanIdx > #scanList then
		if RealTime() < nextScan then return end
		nextScan = RealTime() + 0.5
		scanList = player.GetAll()
		for class in pairs(MRP_Char.TintClasses) do table.Add(scanList, MRP.EntsOfClass(class)) end
		scanIdx = 1

		 
		local lp = LocalPlayer()
		local eye = IsValid(lp) and lp:EyePos() or vector_origin
		for e in pairs(scanDist) do scanDist[e] = nil end
		for _, e in ipairs(scanList) do scanDist[e] = IsValid(e) and e:GetPos():DistToSqr(eye) or math.huge end
		table.sort(scanList, nearFirst)
	end

	local prefix = MRP_Char.TintPrefix
	local last = math.min(#scanList, scanIdx + SCAN_PER_FRAME - 1)
	local spent = 0

	for k = scanIdx, last do
		local ply = scanList[k]
		if IsValid(ply) and not ply:IsDormant() then
			for i = 0, 31 do
				local s = ply:GetSubMaterial(i)
				if s and s:sub(1, 7) == prefix then
					local fresh = made[s] == nil
					if fresh and spent >= BUILD_BUDGET then
						 
						 
						scanIdx = k
						return
					end
					local t0 = fresh and SysTime()
					if MRP_Char.EnsureTint(s) and fresh then
						 
						ply:SetSubMaterial(i, "")
						ply:SetSubMaterial(i, s)
					end
					if t0 then spent = spent + (SysTime() - t0) end
				end
			end
		end
	end

	scanIdx = last + 1
end)

 
 
 











local function forgetFailures()
	for name, ok in pairs(made) do
		if ok == false then made[name] = nil end
	end
end
hook.Add("MRP_Char.ItemsChanged", "MRP_Char.Tints", forgetFailures)

 
function MRP_Char.TintRebuild(list)
	forgetFailures()
	if not list then
		list = player.GetAll()
		for class in pairs(MRP_Char.TintClasses) do table.Add(list, MRP.EntsOfClass(class)) end
	end
	local prefix = MRP_Char.TintPrefix
	for _, ent in ipairs(list) do
		if IsValid(ent) then
			for i = 0, 31 do
				local s = ent:GetSubMaterial(i)
				if s and s ~= "" then
					if s:sub(1, 7) == prefix then
						 
						local c = comps[s]
						local slot = c and slots[c.key] and slots[c.key][c.slot]
						if slot and slot.name == s then slot.name, slot.used = nil, 0 end
						made[s], comps[s], dirty[s], refresh[s] = nil, nil, nil, nil
						MRP_Char.EnsureTint(s)
					end
					 
					ent:SetSubMaterial(i, "")
					ent:SetSubMaterial(i, s)
				end
			end
		end
	end
end

local KEY_ID = "char_textures"
local keyVar = CreateClientConVar("mrp_textures_key", "0", true, false,
	"Touche qui régénère les textures des vêtements (code KEY_*, 0 = aucune)")

local function registerKey()
	if not (MRP.Keys and MRP.Keys.Register) then return end
	MRP.Keys.Register({
		id = KEY_ID, group = "Personnage", label = "Régénérer les vêtements",
		help = "Un vêtement gris, sans texture ? Le refait sur tous les personnages, et le vôtre chez les autres.",
		convar = "mrp_textures_key", order = 90,
	})
end
registerKey()
hook.Add("InitPostEntity", "MRP_Char.TexturesKey", registerKey)

local nextAsk = 0
local function regenerate()
	MRP_Char.TintRebuild()
	 
	if RealTime() >= nextAsk then
		nextAsk = RealTime() + 10
		net.Start("mrp_char.Retexture") net.SendToServer()
	end
	MRP.Notify("Vêtements régénérés.", "success", 3)
end

concommand.Add("mrp_textures", regenerate, nil, "Régénère les textures des vêtements (vêtement gris, sans texture)")

hook.Add("PlayerButtonDown", "MRP_Char.TexturesKey", function(ply, button)
	local key = keyVar:GetInt()
	if key <= 0 or button ~= key or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) or ply:IsTyping() then return end
	if MRP.Keys.IsCapturing and MRP.Keys.IsCapturing() then return end
	regenerate()
end)

 
net.Receive("mrp_char.Retexture", function()
	local ply = net.ReadEntity()
	if IsValid(ply) then MRP_Char.TintRebuild({ ply }) end
end)

 
 
 






local calSrc, calDst, calMat
function MRP_Char.TintMeasure()
	calSrc = calSrc or GetRenderTargetEx("mrp_char_cal_src", 32, 4, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 1 + 4 + 8, 0, IMAGE_FORMAT_RGBA8888)
	calDst = calDst or GetRenderTargetEx("mrp_char_cal_dst", 32, 16, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 1 + 4 + 8, 0, IMAGE_FORMAT_RGBA8888)
	calMat = calMat or CreateMaterial("mrp_char_cal_mat", "UnlitGeneric", { ["$basetexture"] = calSrc:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
	calMat:SetTexture("$basetexture", calSrc)
	local out, order = {}, {}
	local function read(name, row)
		render.CapturePixels()
		local t = {}
		for i = 0, 15 do t[i + 1] = (render.ReadPixel(i * 2, row)) end
		out[name] = t
		order[#order + 1] = name
	end
	local function clearRow(row, v)
		render.SetViewPort(0, row, 32, 1)
		render.Clear(v, v, v, 255)
		render.SetViewPort(0, 0, 32, 16)
	end
	 
	render.PushRenderTarget(calSrc)
	for i = 0, 15 do
		render.SetViewPort(i * 2, 0, 2, 4)
		render.Clear(i * 17, i * 17, i * 17, 255)
	end
	render.SetViewPort(0, 0, 32, 4)
	read("source", 1)
	render.PopRenderTarget()

	render.PushRenderTarget(calDst)
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
	local function tex(row, base, src, dst, func, col)
		clearRow(row, base)
		render.OverrideBlend(true, src, dst, func, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
		surface.SetMaterial(calMat)
		surface.SetDrawColor(col, col, col, 255)
		surface.DrawTexturedRect(0, row, 32, 1)
		render.OverrideBlend(false)
	end
	local function flat(row, base, src, dst, func)
		clearRow(row, base)
		render.OverrideBlend(true, src, dst, func, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
		draw.NoTexture()
		for i = 0, 15 do
			surface.SetDrawColor(i * 17, i * 17, i * 17, 255)
			surface.DrawRect(i * 2, row, 2, 1)
		end
		render.OverrideBlend(false)
	end
	tex(0, 0, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, 255)                  
	tex(1, 128, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD, 255)                 
	tex(2, 255, BLEND_ONE, BLEND_ONE, BLENDFUNC_REVERSE_SUBTRACT, 255)    
	tex(3, 200, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD, 255)          
	tex(4, 0, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, 128)                  
	flat(5, 0, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)                      
	flat(6, 128, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)                     
	flat(7, 255, BLEND_ONE, BLEND_ONE, BLENDFUNC_REVERSE_SUBTRACT)        
	cam.End2D()
	for row, name in ipairs({ "copie", "add128", "sub255", "mul200", "col128", "trace", "tadd128", "tsub255" }) do
		read(name, row - 1)
	end
	render.PopRenderTarget()
	return out, order
end

 
 
 
concommand.Add("mrp_teinture_mesure", function()
	hook.Add("PostRender", "MRP_Char.TintMeasure", function()
		hook.Remove("PostRender", "MRP_Char.TintMeasure")
		local ok, out, order = pcall(MRP_Char.TintMeasure)
		if not ok then print("[mrp_character] mesure teinture : " .. tostring(out)) return end
		for _, name in ipairs(order) do print(("%-8s %s"):format(name, table.concat(out[name], ","))) end
	end)
end)

 
 
 











local FALLBACK = { m = "models/player/group01/male_07.mdl", f = "models/player/group01/female_02.mdl" }
local valid = {}
MRP_Char.FallbackForce = MRP_Char.FallbackForce or {}    








MRP_Char.ServerMdlSum = MRP_Char.ServerMdlSum or {}
local localSum, warned = {}, {}

local function fileSum(path)
	local v = localSum[path]
	if v ~= nil then return v end
	v = false
	local f = file.Open(path, "rb", "GAME")
	if f then
		if f:Size() > 12 then f:Seek(8) v = f:ReadULong() end
		f:Close()
	end
	localSum[path] = v
	return v
end

 
local function staleWhere(path)
	local where = {}
	local _, dirs = file.Find("addons/*", "MOD")
	for _, d in ipairs(dirs or {}) do
		if file.Exists("addons/" .. d .. "/" .. path, "MOD") then where[#where + 1] = "garrysmod/addons/" .. d end
	end
	if file.Exists("download/" .. path, "MOD") then where[#where + 1] = "garrysmod/download/" .. path end
	return where
end

local function stale(path)
	local want = MRP_Char.ServerMdlSum[path]
	if not want then return false end
	local have = fileSum(path)
	if not have or have == want then return false end
	if not warned[path] then
		warned[path] = true
		local where = staleWhere(path)
		local msg = "Ton contenu ModernlyRP n'est pas à jour : certains joueurs te paraissent en citoyen. "
			.. "Quitte le jeu, supprime "
			.. (#where > 0 and table.concat(where, " et ") or "les anciennes copies du contenu ModernlyRP dans garrysmod/addons et garrysmod/download")
			.. ", puis relance."
		if MRP and MRP.Notify then MRP.Notify({ title = "Contenu à mettre à jour", text = msg, kind = "danger", life = 30 }) end
		chat.AddText(msg)
		MsgN("[mrp_character] modèle périmé " .. path .. (" : local %08x, serveur %08x"):format(have, want))
	end
	return true
end

net.Receive("mrp_char_mdlsum", function()
	local n = net.ReadUInt(8)
	for _ = 1, n do
		local path = net.ReadString()
		local sum = net.ReadUInt(32)
		MRP_Char.ServerMdlSum[path] = sum
	end
end)

local function missing(model)
	if model == "" then return false end
	local v = valid[model]
	if v == nil then
		 
		 
		 
		v = util.IsValidModel(model)
			and file.Exists(string.StripExtension(model) .. ".vvd", "GAME")
			or false
		valid[model] = v
	end
	return not v or stale(string.lower(model))
end

 
 
hook.Add("MRP_Contenu.Monte", "MRP_Char.Fallback", function()
	valid, localSum = {}, {}
end)

 
 
 
MRP_Char.ModelMissing = missing

local function sexOf(model)
	for _, f in pairs(MRP_Char.Faces or {}) do
		if f.model == model then return f.sex end
	end
	return (model:find("fem", 1, true) or model:find("female", 1, true)) and "f" or "m"
end

timer.Create("MRP_Char.Fallback", 0.5, 0, function()
	for _, ply in player.Iterator() do
		local model = ply:GetModel() or ""
		if ply.mrpFallback and model == ply.mrpFallback then
			 
			for i = 0, 31 do
				if ply:GetSubMaterial(i) ~= "" then ply:SetSubMaterial(i, "") end
			end
		elseif missing(model) or MRP_Char.FallbackForce[ply] then
			local fb = FALLBACK[sexOf(model)]
			if missing(fb) then fb = FALLBACK.m end
			if not missing(fb) then
				ply:SetModel(fb)
				ply:SetSkin(0)
				for i = 0, 31 do ply:SetSubMaterial(i, "") end
				for i = 0, ply:GetNumBodyGroups() - 1 do ply:SetBodygroup(i, 0) end
				ply.mrpFallback = fb
			end
		else
			ply.mrpFallback = nil
		end
	end
end)

 
 
 






local DIAG_CHUNK = 30000

local function diagTex(m, key)
	local s = m:GetString(key)
	if not s or s == "" then return "-" end
	local t = m:GetTexture(key)
	if not t then return s .. " (nil)" end
	return ("%s %dx%d%s"):format(t:GetName(), t:Width(), t:Height(), t:IsError() and " ERREUR" or "")
end

local function diagReport(srv)
	local L = {}
	local function add(s, ...) L[#L + 1] = select("#", ...) > 0 and s:format(...) or s end
	local lp = LocalPlayer()

	add("== Jeu")
	add("arch=%s branche=%s os=%s écran=%dx%d lua=%.0f Mo", tostring(jit and jit.arch), tostring(BRANCH),
		system.IsWindows() and "windows" or system.IsLinux() and "linux" or system.IsOSX() and "mac" or "?",
		ScrW(), ScrH(), collectgarbage("count") / 1024)
	local cv = {}
	for _, n in ipairs({ "mat_dxlevel", "mat_picmip", "mat_queue_mode", "gmod_mcore_test", "r_rootlod", "mat_specular",
		"mat_bumpmap", "mat_fullbright", "mat_antialias", "gpu_level", "mat_hdr_level", "r_lod" }) do
		local c = GetConVar(n)
		cv[#cv + 1] = n .. "=" .. (c and c:GetString() or "?")
	end
	add(table.concat(cv, " "))
	local w = lp:GetActiveWeapon()
	add("vivant=%s vue_ext=%s arme=%s", tostring(lp:Alive()), tostring(lp:ShouldDrawLocalPlayer()), IsValid(w) and w:GetClass() or "aucune")

	 
	local mounted, ours = 0, {}
	for _, a in ipairs(engine.GetAddons()) do
		if a.mounted then mounted = mounted + 1 end
		if a.title and string.find(string.lower(a.title), "modernlyrp", 1, true) then
			ours[#ours + 1] = ("%s %s%s"):format(tostring(a.wsid), a.mounted and "monté" or "NON MONTÉ", a.downloaded and "" or " non téléchargé")
		end
	end
	add("addons montés : %d ; ModernlyRP : %s", mounted, #ours > 0 and table.concat(ours, ", ") or "aucun listé")
	local copies = {}
	local _, dirs = file.Find("addons/*", "MOD")
	for _, d in ipairs(dirs or {}) do
		if file.IsDir("addons/" .. d .. "/models/mrp", "MOD") or file.IsDir("addons/" .. d .. "/materials/models/sentry", "MOD") then
			copies[#copies + 1] = "garrysmod/addons/" .. d
		end
	end
	for _, p in ipairs({ "download/models/mrp", "download/materials/models/sentry", "download/materials/models/mrp" }) do
		if file.IsDir(p, "MOD") then copies[#copies + 1] = "garrysmod/" .. p end
	end
	add("copies locales du contenu : %s", #copies > 0 and table.concat(copies, ", ") or "aucune")

	 
	local nMade, nFail, nComp, nDirty, nRefresh, pools = 0, 0, 0, 0, 0, {}
	for _, v in pairs(made) do if v then nMade = nMade + 1 else nFail = nFail + 1 end end
	for _ in pairs(comps) do nComp = nComp + 1 end
	for _ in pairs(dirty) do nDirty = nDirty + 1 end
	for _ in pairs(refresh) do nRefresh = nRefresh + 1 end
	for key, pool in pairs(slots) do pools[#pools + 1] = key .. ":" .. #pool end
	add("== Teintures : fabriquées=%d échecs=%d composées=%d à peindre=%d ronde=%d cibles=%s",
		nMade, nFail, nComp, nDirty, nRefresh, table.concat(pools, " "))

	 
	local list = {}
	for _, p in player.Iterator() do
		if p ~= lp and not p:IsDormant() then list[#list + 1] = p end
	end
	local eye = lp:EyePos()
	table.sort(list, function(a, b) return a:GetPos():DistToSqr(eye) < b:GetPos():DistToSqr(eye) end)
	local tintShot
	for k = 1, math.min(#list, 8) do
		local p = list[k]
		local model = p:GetModel() or ""
		local lowered = string.lower(model)
		local s = srv[p]
		 
		add("== %s (%s) à %d u : %s%s", s and s.name or MRP.VraiNom(p), p:SteamID(), math.floor(math.sqrt(p:GetPos():DistToSqr(eye))), model,
			p.mrpFallback and (" REPLI " .. p.mrpFallback) or "")
		local want, have = MRP_Char.ServerMdlSum[lowered], fileSum(lowered)
		add("  empreinte mdl : serveur=%s ici=%s ; os ici=%d serveur=%s ; tête ici=%d serveur=%s ; valide=%s",
			want and ("%08x"):format(want) or "?", have and ("%08x"):format(have) or "?",
			p:GetBoneCount(), s and tostring(s.bones) or "?", p:LookupBone("ValveBiped.Bip01_Head1") or -1,
			s and tostring(s.head) or "?", tostring(util.IsValidModel(model)))
		local mats = p:GetMaterials()
		local errs = {}
		for i = 0, math.min(#mats - 1, 31) do
			local sub = p:GetSubMaterial(i)
			if sub ~= "" then
				local m = Material(sub)
				local st = ""
				if sub:sub(1, 7) == MRP_Char.TintPrefix then
					local c = comps[sub]
					local slot = c and slots[c.key] and slots[c.key][c.slot]
					st = (" fabrique=%s cible=%s"):format(tostring(made[sub]),
						slot and (slot.name == sub and slot.rt:GetName() or "PRISE PAR " .. tostring(slot.name)) or "aucune")
					if c and not tintShot then tintShot = sub end
				end
				add("  [%d] %s%s\n      base=%s relief=%s", i, sub, st, diagTex(m, "$basetexture"), diagTex(m, "$bumpmap"))
			else
				local m = Material(mats[i + 1] or "")
				local t = m:GetTexture("$basetexture")
				if m:IsError() or (t and t:IsError()) then errs[#errs + 1] = ("[%d] %s"):format(i, mats[i + 1]) end
			end
		end
		if #errs > 0 then add("  matériaux d'origine en ERREUR : %s", table.concat(errs, ", ")) end
		local bg = {}
		for i = 0, p:GetNumBodyGroups() - 1 do
			local v = p:GetBodygroup(i)
			if v ~= 0 then bg[#bg + 1] = i .. "=" .. v end
		end
		add("  bodygroups : %s", table.concat(bg, " "))
	end
	return table.concat(L, "\n"), tintShot
end

 
 
local function diagSend(token, queue)
	local seq = {}
	for _, q in ipairs(queue) do
		local kind, blob = q[1], q[2]
		local total = math.max(1, math.ceil(#blob / DIAG_CHUNK))
		for i = 1, total do seq[#seq + 1] = { kind, i, total, string.sub(blob, (i - 1) * DIAG_CHUNK + 1, i * DIAG_CHUNK) } end
	end
	for n, c in ipairs(seq) do
		timer.Simple((n - 1) * 0.25, function()
			net.Start("mrp_char.DiagPart")
			net.WriteUInt(token, 31)
			net.WriteUInt(c[1], 2)
			net.WriteUInt(c[2], 6)
			net.WriteUInt(c[3], 6)
			net.WriteUInt(#c[4], 16)
			net.WriteData(c[4], #c[4])
			net.SendToServer()
		end)
	end
end

net.Receive("mrp_char.DiagRun", function()
	local token = net.ReadUInt(31)
	local srv = {}
	for _ = 1, net.ReadUInt(7) do
		local ent, bones, head = net.ReadEntity(), net.ReadUInt(8), net.ReadInt(9)
		local name = MRP.Net.ReadString(64)
		if IsValid(ent) then srv[ent] = { bones = bones, head = head, name = name } end
	end
	 
	hook.Add("PostRender", "MRP_Char.Diag", function()
		hook.Remove("PostRender", "MRP_Char.Diag")
		local okR, text, tintName = pcall(diagReport, srv)
		if not okR then text, tintName = "rapport en échec : " .. tostring(text), nil end
		local shot = render.Capture({ format = "jpeg", quality = 35, x = 0, y = 0, w = ScrW(), h = ScrH() })
		local tint = tintName and MRP_Char.TintCapture(tintName, "jpeg")
		if tint then text = text .. "\n(image de teinture : " .. tintName .. ")" end
		 
		local queue = {}
		if shot and #shot <= 400000 then queue[#queue + 1] = { 1, shot } end
		if tint and #tint <= 110000 then queue[#queue + 1] = { 2, tint } end
		queue[#queue + 1] = { 0, string.sub(text, 1, 39000) }
		diagSend(token, queue)
	end)
end)


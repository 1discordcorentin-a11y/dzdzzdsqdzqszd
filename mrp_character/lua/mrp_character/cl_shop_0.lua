-- oink.industries
-- lua source: addons/mrp_character/lua/mrp_character/cl_shop.lua


































local ui
local MODES = {
	shop = { title = "Boutique de vêtements", subtitle = "Essayez, achetez, portez : tout s'essaie sur vous avant de payer." },
	wardrobe = { title = "Garde-robe", subtitle = "Portez et retirez les vêtements de votre personnage." },
	edit = { title = "Éditeur de vêtements", subtitle = "Nom, prix, type et mise en vente : les réglages valent pour tout le serveur." },
	vendor = { title = "Vendeur de vêtements", subtitle = "Ce que vend ce vendeur, à quel prix, et ce qu'il porte." },
	dressing = { title = "Dressing", subtitle = "Vos pièces premium, à porter gratuitement, et toute la collection." },
}
 
 
local function addonIcon(name, png, fallback)
	MRP.IconImage(name, MRP.IconFile(name, file.Exists("materials/modernlyrp/icons/" .. png, "GAME") and png or fallback))
end
addonIcon("clothes_top", "clothes_top.png", "user.png")
addonIcon("clothes_bottom", "clothes_bottom.png", "user.png")
addonIcon("clothes_cart", "clothes_cart.png", "bag_case.png")
local SLOT_ICON = { haut = "clothes_top", dessous = "layers", bas = "clothes_bottom" }
 
local SLOT_FRAME = { worn = "corps", haut = "buste", dessous = "buste", bas = "jambes" }
 
for _, c in ipairs({ "head", "eyes", "face" }) do SLOT_FRAME["acc:" .. c] = "tete" end
for _, c in ipairs({ "jewel", "torso", "back" }) do SLOT_FRAME["acc:" .. c] = "buste" end

MRP_Char.Shop = MRP_Char.Shop or {}
local Shop = MRP_Char.Shop
 
 
if IsValid(Shop.frame) then Shop.frame:Remove() end

local function sexOf(face) return MRP_Char.Faces[face] and MRP_Char.Faces[face].sex end
local function editing() return ui and ui.mode == "edit" or false end
local function vendoring() return ui and ui.mode == "vendor" or false end
 
local function staff() return editing() or vendoring() end
local function owned(id)
	if not ui then return false end
	if ui.owned[id] then return true end
	 
	local it = not staff() and MRP_Char.Item(id)
	return it and it.slot == "dessous" or false
end
 
local function isOpenTop(it)
	return it and it.slot == "haut" and MRP_Char.TakesUnder(it.sex, it.piece) or false
end
 
local function keepsInner(it)
	return it and it.slot == "haut" and MRP_Char.InnerTop(it.sex, it.piece) == "garde" or false
end
local function worn(id)
	for _, v in pairs(ui and ui.state.outfit or {}) do if v == id then return true end end
	return false
end
local function baseName(it) return it.name end
local function price(it)
	if editing() then return it.cur == "gold" and it.gold or it.price end
	return ui.state.prices[tostring(it.id)]
end
 
local function currency(it)
	if editing() then return it.cur == "gold" and "gold" or "money" end
	return ui.state.golds and ui.state.golds[tostring(it.id)] and "gold" or "money"
end
local function ultraOnly(it)
	if editing() then return it.ultra == true end
	return (ui.state.ultras and ui.state.ultras[tostring(it.id)]) or ui.state.shopUltra or false
end
local function goldText(v) return MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(v) or (("%.2f Gold"):format((v or 0) / 1e6)) end
 
local function priceText(it, v)
	v = v or price(it) or 0
	return currency(it) == "gold" and goldText(v) or MRP.Money(v)
end
local function isVIP() return MRP.HasUltraAccess(LocalPlayer()) end
local function dressing() return ui and ui.mode == "dressing" or false end

 
 
 
local function pmInfo(id)
	local p = ui and ui.state.premium
	return p and p.items and p.items[tostring(id)] or nil
end
 
 
local PM_CATS = { premium = true, premium_owned = true, premium_all = true }

 
 
 














local function inCart(id)
	for i, v in ipairs(ui and ui.cart or {}) do if v == id then return i end end
	return false
end

local function inLook(id)
	if inCart(id) then return true end
	local it = MRP_Char.Item(id)
	return it and ui and ui.look and ui.look[it.slot] == id or false
end

 
local function sellable(it)
	return ui.mode == "shop" and price(it) ~= nil and (isVIP() or not ultraOnly(it))
end

 
local function lookClear(it)
	for i = #ui.cart, 1, -1 do
		local o = MRP_Char.Item(ui.cart[i])
		if o and o.slot == it.slot then table.remove(ui.cart, i) end
	end
	if ui.look then ui.look[it.slot] = nil end
end

 
local function lookPut(it)
	if not ui or not ui.cart or not it or ui.mode ~= "shop" then return end
	lookClear(it)
	if owned(it.id) then
		if not worn(it.id) then
			ui.look = ui.look or {}
			ui.look[it.slot] = it.id
		end
	elseif sellable(it) then
		if #ui.cart >= MRP_Char.CartMax then
			return MRP.Notify(("La tenue est complète (%d pièces)."):format(MRP_Char.CartMax), "warning")
		end
		ui.cart[#ui.cart + 1] = it.id
	end
end

 
 
 

local function toneOf()
	local face = ui.state.face
	local f = MRP_Char.Faces[face and MRP_Char.ToneFace(LocalPlayer(), face) or ""] or MRP_Char.Faces[face or ""]
	return f and f.dark and "b" or "w"
end

 
local function tintOf(id, k, z)
	local p = ui.tints[id] and ui.tints[id][k]
	if p and p[z] ~= nil then return p[z] or nil end
	local s = ui.state.tints[id] and ui.state.tints[id][k]
	return s and s[z] or nil
end

 
local function tintsNow()
	local out = {}
	for id, layers in pairs(ui.state.tints or {}) do
		out[id] = {}
		for k, zones in pairs(layers) do out[id][k] = table.Copy(zones) end
	end
	for id, layers in pairs(ui.tints or {}) do
		out[id] = out[id] or {}
		for k, zones in pairs(layers) do
			out[id][k] = out[id][k] or {}
			for z, c in pairs(zones) do out[id][k][z] = c or nil end
		end
	end
	return out
end

 
local function tintDirty(it)
	local p = ui.tints[it.id]
	if not p then return false end
	local s = ui.state.tints[it.id] or {}
	for k, zones in pairs(p) do
		for z, c in pairs(zones) do
			if (c or nil) ~= (s[k] and s[k][z]) then return true end
		end
	end
	return false
end

 
local function tintAny(it)
	local tone = toneOf()
	for k = 1, MRP_Char.LayerCount(it) do
		for z = 1, #MRP_Char.LayerZones(it, k, tone) do
			if tintOf(it.id, k, z) ~= nil then return true end
		end
	end
	return false
end

local function sendTint(it)
	local n, tone = MRP_Char.LayerCount(it), toneOf()
	net.Start("mrp_char.Tint")
	net.WriteUInt(it.id, 16)
	net.WriteUInt(n, 3)
	for k = 1, n do
		local nz = #MRP_Char.LayerZones(it, k, tone)
		net.WriteUInt(nz, 3)
		for z = 1, nz do
			local c = tintOf(it.id, k, z)
			net.WriteBool(c ~= nil)
			if c then net.WriteUInt(c, 24) end
		end
	end
	net.SendToServer()
end

 
 
local function garmentsFor(sex, slot)
	local list = {}
	for _, it in ipairs(MRP_Char.ItemsFor(sex, slot, nil, editing())) do
		list[#list + 1] = { piece = it.piece, name = it.name, type = it.type, slot = slot, items = { it } }
	end
	return list
end

 
local function visibleItems(g)
	local out = {}
	if not ui then return out end                
	if staff() then return table.Copy(g.items) end
	for _, it in ipairs(g.items) do
		local pm = dressing() and pmInfo(it.id)
		if owned(it.id) or (ui.mode == "shop" and price(it)) or (pm and pm.s) then out[#out + 1] = it end
	end
	return out
end






local function premiumGarments(sex)
	local P = MRP_Char.PremiumData or {}
	local designs, brands = P.designs or {}, P.brands or {}
	local list = {}
	for _, slot in ipairs(MRP_Char.Slots) do
		for _, it in ipairs(MRP_Char.ItemsFor(sex, slot)) do
			if it.premium then
				local d = designs[it.premium] or {}
				local b = brands[d.brand or ""] or {}
				list[#list + 1] = { piece = it.piece, name = it.name, type = it.type, slot = slot, items = { it }, cat = "premium",
					brand = b.name or "", border = b.order or 99, order = d.order or 0 }
			end
		end
	end
	table.sort(list, function(a, b)
		if a.border ~= b.border then return a.border < b.border end
		if a.order ~= b.order then return a.order < b.order end
		return a.items[1].id < b.items[1].id
	end)
	return list
end

 
 
 

local SHOT = 256
local shotEnt
local shotBudget, shotFrame = 0, 0
 
 
 
local CAMERA = {
	haut = { z = 49, dist = 98 }, dessous = { z = 51, dist = 70 },
	bas = { z = 22, dist = 84 },
}

 
 
 
 
local function applySolo(ent, face, it)
	local f = MRP_Char.Faces[face]
	local cat, fm = MRP_Char.Catalog[f.sex], MRP_Char.FaceMat[face]
	local sdef = cat.slots[it.slot]
	local piece = sdef and sdef.pieces[it.piece]
	if not piece or not fm then return false end
	local tone = f.dark and "b" or "w"
	local sub, bgs = {}, {}
	local hide = it.slot == "haut" and MRP_Char.InnerTop(f.sex, it.piece) == "remplace" and MRP_Char.InnerLayer
	for k, layer in ipairs(piece.layers) do
		local c = layer.colors[it.color] or layer.colors[1]
		local mat = fm[it.slot .. "_" .. k]
		if c and mat and k ~= hide then sub[mat] = c[tone] end
	end
	 
	local fixed = it.slot == "bas" and piece.chaussures
	bgs[sdef.bodygroup] = (fixed and fixed.bas and sdef.pieces[fixed.bas] or piece).index
	local sshoe = fixed and cat.slots.chaussures
	local shoe = sshoe and sshoe.pieces[fixed.piece]
	if shoe then
		bgs[sshoe.bodygroup] = shoe.index
		local layer = shoe.layers[1]
		local c = layer and (layer.colors[fixed.color] or layer.colors[1])
		if c and fm.chaussures_1 then sub[fm.chaussures_1] = c[tone] end
		if fixed.sansPied then
			for key, i in pairs(fm) do
				if isstring(key) and key:sub(1, 10) == "peau_pied_" then sub[i] = MRP_Char.NoDraw end
			end
		end
	end
	 
	for i, mat in pairs(f.skins or {}) do
		if sub[i] == nil then sub[i] = mat end
	end
	for i = 0, fm.nmat - 1 do
		local want = sub[i] or ""
		if ent:GetSubMaterial(i) ~= want then ent:SetSubMaterial(i, want) end
	end
	for _, s in pairs(cat.slots) do
		local idx = bgs[s.bodygroup] or 0
		if ent:GetBodygroup(s.bodygroup) ~= idx then ent:SetBodygroup(s.bodygroup, idx) end
	end
	local head = ent:LookupBone("ValveBiped.Bip01_Head1")
	if head then ent:ManipulateBoneScale(head, vector_origin) end
	local seq = ent:LookupSequence("ragdoll")           
	if not seq or seq < 0 then seq = ent:LookupSequence("idle_all_01") end
	if seq and seq >= 0 then ent:ResetSequence(seq) ent:SetCycle(0) end
	return true
end






local SHOT_POOL = 72
local shotPool = {}            

local function rtFor(i)
	 
	local name = "mrp_char_shot_" .. i
	local rt = GetRenderTargetEx(name, SHOT, SHOT, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)
	local mat = CreateMaterial(name .. "_mat", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
	})
	return rt, mat
end

 
local function acquireShot(card)
	local frame = FrameNumber()
	local slot = card.shotSlot and shotPool[card.shotSlot]
	if slot and slot.owner == card then slot.used = frame return slot end
	local best
	for i = 1, SHOT_POOL do
		local s = shotPool[i]
		if not s then
			local rt, mat = rtFor(i)
			shotPool[i] = { rt = rt, mat = mat, used = 0 }
			best = i
			break
		end
		if not IsValid(s.owner) or s.owner.shotSlot ~= i then best = i break end
		if s.used < frame - 1 and (not best or s.used < shotPool[best].used) then best = i end
	end
	if not best then return nil end
	local s = shotPool[best]
	if IsValid(s.owner) and s.owner ~= card then s.owner.shot, s.owner.shotSlot = nil, nil end
	s.owner, s.used = card, frame
	card.shotSlot, card.shot = best, nil
	return s
end

 
local function snapshot(rt, face, it)
	local f = MRP_Char.Faces[face]
	if not f then return false end
	if not IsValid(shotEnt) then
		shotEnt = ClientsideModel(f.model, RENDERGROUP_OPAQUE)
		if not IsValid(shotEnt) then return false end
		shotEnt:SetNoDraw(true)
	end
	shotEnt:SetModel(f.model)
	if not applySolo(shotEnt, face, it) then return false end
	shotEnt:SetPos(vector_origin)
	shotEnt:SetAngles(angle_zero)
	shotEnt:SetupBones()

	 
	local view = CAMERA[it.slot] or CAMERA.haut
	local eye = Vector(view.dist, 0, view.z)
	 
	 
	 
	 
	local clip = DisableClipping(true)
	render.PushRenderTarget(rt)
	local started = false
	 
	 
	render.SetWriteDepthToDestAlpha(false)
	local ok, err = pcall(function()
		render.OverrideAlphaWriteEnable(true, true)
		render.ClearDepth()
		render.Clear(0, 0, 0, 0)
		cam.Start3D(eye, (Vector(0, 0, view.z) - eye):Angle(), 32, 0, 0, SHOT, SHOT, 1, 400)
		started = true
		render.SuppressEngineLighting(true)
		render.SetLightingOrigin(vector_origin)
		render.ResetModelLighting(0.32, 0.33, 0.37)
		render.SetModelLighting(BOX_TOP, 1, 0.98, 0.94)
		render.SetModelLighting(BOX_FRONT, 0.66, 0.68, 0.75)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
		shotEnt:DrawModel()
	end)
	render.SuppressEngineLighting(false)
	if started then cam.End3D() end
	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	DisableClipping(clip)
	if not ok then ErrorNoHalt("[mrp_character] vignette : " .. tostring(err) .. "\n") end
	return ok
end

 
 
 

local LIVE = {}

function LIVE:Init()
	self:SetFOV(32)
	self:SetAmbientLight(Color(80, 84, 96))
	self:SetDirectionalLight(BOX_TOP, Color(255, 250, 240))
	self:SetDirectionalLight(BOX_FRONT, Color(160, 170, 190))
	self:SetMouseInputEnabled(false)
	self.m_yaw = 0
end

function LIVE:SetGarment(face, it)
	local f = MRP_Char.Faces[face]
	if not f then return end
	self:SetModel(f.model)
	local ent = self.Entity
	if not IsValid(ent) then return end
	applySolo(ent, face, it)
	self.m_cam = CAMERA[it.slot] or CAMERA.haut
end

 
function LIVE:SetSpinning(on) self.m_spin = on end

function LIVE:LayoutEntity(ent)
	if self.m_spin ~= false then self.m_yaw = self.m_yaw + FrameTime() * 60 end
	ent:SetAngles(Angle(0, self.m_yaw, 0))
	local c = self.m_cam or CAMERA.haut
	self:SetLookAt(Vector(0, 0, c.z))
	self:SetCamPos(Vector(c.dist, 0, c.z))
end

vgui.Register("MRPCharLive", LIVE, "DModelPanel")

 
 
 









local HALO_PNG = table.concat({
	"iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAPnklEQVR42u1d2XLDOA4EKe7/f/BY5LxMtlQMjm6Q8pHEVS7LjmPL6sYNgmWMIX+333urf5fgd9/aL/mdJfl/448APw/oQoBefjox2g8EvCxqgRKA",
	"PJTPGn8EeB3o7HPZRASLEOOPAM8FvTiv7fABivF8/AQylDcPA1GgIxIgpmIEtl47HsDf3poI7QOBvz6WDUSQDcAP0GcYfwTAgEdBR0jBkgABfwSvfYF+fXxLp7F9APDzcfSc0QgoARDAteclAHv8dgLMwCBgR3+z",
	"CLRiAiwCDOe1mQTjHU1DezOpR4EvIClYLRBJfwS2dReACOO3EMADfn5ekySIfAIkCtgB/Ne9y/cM4wAijx9HgMi2e+BX8H0SmASEAJ7KFwPc4bxelPd5EcP4iQRg1HoljxlNwJgARPKrAni/ANkdEmiEeCoJ2otV",
	"vges9Wi9hpCAiQIYtd//O5d+IUWfwOwKCTrpkH4cASyVb6n362MFCeGZCs0csBpgJkJ3wNeAL5MGKJNPMBxC3K4N2gtVfgXBryQxVrQAI/3debyS4Qp8UV7rE5GeahLaC8BHAfdet8hgEQHxA1D73w0SzMf9cj7d",
	"IcFMuP5M57A9EfwZpAh47259BhIZoBog8vg1wOfnM/BlIoFMx31yKm8nQXsy+CzgB0GEyBzsMAEdlPz5fjqmSQP6akJuJUF7MvgZ0A9SK3j+gJUL8Io+CAEQ8BEyaNrgVhK0NwD/CI4RQng+QUQCAcFHJf9U1P8M",
	"/Kn4JNrtdhK0F4J/kI/eseYTeL6A5wQitl8jwHkB7FQIMBPhBHMTt5JgpwZAwfeAto4RQrBawEu8sNJ/XkA6JxJcCXAFXwjfxCPBSzVAIcCfgfOAz5Ah4wyiJiCy/Rr4dbL/RQH/BAtVHgmWiNA2qH6NDJHN90A/",
	"gvdEBPBIIIEW8DJ/nuNXlcfz8v2a43cGgA+DBJrjmjYFbRF8NNZHwWbIgIaJ1/NifQDL9nsEOKdziLz+mQwSVArrRIQlf6BtUv8VkH4E4JYgA2IKEDOAhn/dcPw6ATp608LTOcO4ZAbaIvBlA/DNed4IEkRaYJUA",
	"2v34D+xDkXzrHAQwRUhVsBOmYxsBCugEoj6ABnYjiJDVAgwBWOnPkC+KQubzmz8v7Q/coQEKKP0t+ciQ4C4CnID0I6loRoKvDShXIogsrEZqSemPgGdNQZuAXiFBJcFACMCqfrQsbTmfXj5CJiJokQGsBdom6Y/i",
	"fysKaAb4ESEYEkQZQQEygN3RAJU0PZGN//ruwyFCNUwB3WbeksALmfxBvP3m3I8FEuwmAAI+6vlbPYHXczlAEqSWre/wARDwKwk4QoTr8axpIolECGBJ/xX8r+NH8F2Mpz8mLcCQ4BYfIKP2M6Ggdv+fYxo0bYCY",
	"ASsEG0YSyFP/p1GHQFcjIQ2ndXr0SCCsFsiGgWhLFwr8YYCfMQezBkIiASQCOBUNsFJ8YhecVPneiKr9bWsYiKR8vdRvJgfggd9ApxCNBCKJnFV/d7x+Ru2jbebztfOcwDpFAVCKuJFSHxV9ohxADfIBjSADGhYW",
	"xwxYPkB3NADj9RdC4q/f5dn8bpiD2RmEtEEj4n7EH2D9gAaYAkQTIFogawK6o/orIPlofK+RzrqWQ+xmUw18kwiICUA7ftDunyMwBZ5DuGIGshpgrvqxYd8IogyryeRwvnPuHtZMArT8PJsHYKuAaELo2KgF0KKM",
	"ZZs7SQBU8nvwPQdBgmKAX1BnsJHOX6YSaHUDReHgAWiDwyEBQoASJIEiAkRhZaTyvf6CgyBBlHo2/QHUB4iqfwgh2OYP1BRoYWEF/ACWAKch9YgGQEBHCTdf5w5EOGkfYEci6NhAiGxIiGYDkSyg1+gRZRTR9QPa",
	"NfKcwQ5oAjoKKEQNwPIDCgB2JVPER2AavHBwJqvnBM7e+BlcYDazZwF/BFpAyzZq4ItDgm+EaID3LwvAI2FhTWiBA9ACVmEIBW+W/MjxG6D0H0pauQcdRVaupQdEkKhK2Aj1L4JP9qhBhHCQUUKmd2AXAebefiSt",
	"66n5w6gqHg7R0JSzhVUqDCyEL+BN8mAXiTB+wRFEApYfgJqAKwGsNm7Guz/IjiKruxklAe0EsqBns4LMSiEE/INwBCMNUA0CWH14KAE00A9C9a9MTDN7Bhth/708QQVCwpIkQ6advBGhoJUEQtq4RLC1AyzoJQj9",
	"kP4GyA9ATMBqUii7TNyLIipIBm39IEKAKt+Xc59A2vgAQjtmmXtZ0AIzdulaQKYwtFI3iJaH1yCcrAEBapAH6EqXTTFatK5lWi15syL1rMr3cFquBUSFIVlwDrNagckxME5gUQhwBV+A2j1r0zPOXoTDUkNIARJD",
	"sqAJrFlB3siXbJaR9QG0sS2ao4hk69DQeGU8boSNGwk0IAKIEkNCkqJKvLCkSG5YlEeUQjiBVqhXFQKURWlnwF/BRo0EolQwYwpEuKRRAYngaYzMVDHNDMw5ALlIdUSAGkg08ruyw69Z1Q+nglFzIEDdQDaZjezw",
	"aHSh5pj66mQqpXrVtwqec0lKuACJHgQjOhEkALui1zNaQRI+RQUlzooCipED0FqwVodWr466X8VrZKIAAUJCCcISZvNGVApQrxhZHSRKl83K94rwcwHK4jWmbpUAG2EY8lpGHTINKsi+AQJ+Hyq9aP6E+d1CXuPU",
	"jqnPGBa94/+jcActZiHh0gCBEDIEe+W1TGuAv9sPv91JgLHx/705/uj3D+f/rWkc6G+xPvOOa7H11pJfzGx4NJyLFe20JQ4oAvy/9rwABBPBt4XzfvNY+N1CXuORIU/bJJlD/J01BZTaSCI9kKO/dyPOF/F791e+",
	"l9FY1nVir/GSBhhitziPhJYQyW27hr63i71itk9pUOv1SEK76Is5ol3Dsr8pAnlFQ0smE4jaNUQKWHWorZlDtmubiRDF+V47GLtFnHfOjNlDtB+LEWQChmBDDYRUiwzgXeKWam93jq7E8H3KhEUdQUxPv0ca5Hdl",
	"tcIQbAdzkxDNAT768JGUcPQCZS68RYBrxIO2hPWFc7DehxA8oyEYbARJBXve8g51Phyp6YLvzHEd02518M6/i+0KPi936xwickQEHwmfYoDYuOaAiQJQrxix4RlpR/fj0VKj8/gUpCVMA/hU7ivn7l2PiAxIdLIt",
	"D4DuqbOy1UrUSatJ/rVEO2/Jop2rZR7EMUmn8niCGuIEtER3rk/GR0DyJxAB5iXFrBPnsToj5XNd/zqP32rdPkTv4GF9gC8AH4YWOA0NkdUKHbieDCGoplCrJQpJnPTAuWOlHpnAXY2iidXAmVkapgHukcEiR1Yb",
	"RCYVSV8PAdYGWpFANpTrSdCZ8euaPZ97/FeXhp0ACR4JEpxJnyETQtKJIJYMkbPHSDzSQ+/N4xGHAFkN0CegH0ltgJIg6xyiNQXYCWSSO0jIk1kli45lmcO9Owgwk0A7RvwELcJAooQufNqZdgK91mgt5doTTp4F",
	"ODKKzQNwXom7a0CEZQI0EjxITXBKLvHk5Q6g2kCUCkZiT4QI3viT+W8P4VunvPGqXfaMiLHsv0aC+XWPGGiOgQE+Kq3TxaBopCki6UhoV0Hpj84PGbLkEWAEMX0W7EgbMFlG1CSkE0GDuNgViALYlbJIB69V9z9u",
	"IEB3TMDX8T+byHCCUUAnG1QoH6CQzp8Hura1Kjt1Exnvzkz1jLQdQgBP+rP+AZNFzGYJ6VrAAKQfJYE3dMmz054GQGfsrY6KPUFfINICnj9wkuD3rPpnagHFAP+aW68ECbwl0R7wjAbaPSw6Sggx9yh/gFYZO+gM",
	"LvsAwyCBRQivasesfRdAXXsJpjvGxe/QAg8jocTUETKFoZQJ0ObPW7n16pRpi1HEQYYcMNu5dsDMZDaMWDUDXsgYFZXOINdCF4EYE1CUD+wGGa4NGQWo3Wf21UW2dLtzy5goJ2AR4R8H/EciJEQigqVycEQIrf1q",
	"PkYBZ6QS2dJt1gC7N43qQVFolvR/AFPAhISWDwBJfcYEeLayiL5mvieIEH2/lRv/Aj4aurhj2zjNU38sRgXngh9wWyII6RLySHAajyv76WmgHEph6e6NI5ESMUOER6JiiNQAZBcB5g8uQUiokUBTvWVB/aPbud61",
	"dSxKgodjGqIGEwZ8uSMP4Em/ECSQiRACaAHG62e3c0UJECW4OqEFTiIz2AH7n1b7WQIMsbtoRb4vvigOEbxED1KA8ppKnrV9/AoJ0A4itmUsjPt3+gAREZiJFegW6mwP4V0EYEkQEQAlA7LCSO7SAFqF0DIFIvZo",
	"lZNwMJF0bwcbSbIEiJpcIn8gAvsh6xlAyUj/Dg0gigYQ0MZ7HSuZ8evsbp4sAbJaYEdHMZMKlrsJoBFhrgqK5GfkoPafkf4K1BiGUxNgtQBDhizwfQX4VQJo+9ANgwhZsL0NnGcCRDN62ayjlXsYAAE6mNv33uOl",
	"flMp37s0QAkcQtT581SvNo7dI0BUcYwqjJEjiJqCSCN04ZtDt9j9XQSwvvgKDpNW1lbyVPne5nUYBGDm7We0kre+8UySgVkswrSAPY0AFrAeCaKw7xB9OPMM/vW4BLYf6TOIklzRkIozQQim9avvBH4nAax9aSMS",
	"aBf7UIC/Lu7oF49/RfpZE8Cscj4lXiEcLQhBwR/vQIBVEswX3NIANen4IduqoMvf0cEVCCEyK4W3gr+TAAwJEM//unhkCL/PTuT8FcI0IQQYJAlQ0G8FfzcBUBKw++0iO4VEI9wlaQIiXwAdXJUZMHU7+HcQICJB",
	"UbRBBewus8OWJ/1ecioawoSQYAg+RGoQUn8L+HcRwCOBTFqgTESwgB+G08fszrHDBETmYASS3YP/G88E/04CeNnCeesVzeufj+e4H91KRiQe5Y4kpkTwoZAoMbzPkmeAfzcBEHMwAzUDX5RHLRtYNkh/RgtEwzEi",
	"SUfU/bgToLsJgP6AeX5vdYAvSfCzGoAlAXo8XqHyX0EAxCRou13XiQB1en8HPH5P+iMn0NICXmSAzA9eGQ790QSInMOZEGMC1yJLl9zOW4WoU+yYf4zsZfBU8F9BAOsHWnv1DtmzwWIk/YwWyBJBXmnr34kAkTaY",
	"yTAkt4EyY/sZX0BAcJnJ3uNVILySANcfHhFhgHbeknqGBJEWEBDcERDopcC/CwEQCRiib+keSXx2Czd0L6GIEPLOwP//YozxNuciAWAI2KvgMySQhJS/3cVu8p43zzTMmiELfAG0EEuEjwH+3TVABFa0tSy78ydq",
	"mlig3/7ifgoBhAB3F/goqB8H+ieYABSQAlzwkSQCs1XbkA+9faIGYLRD5j1jgRwfd2vys24DAH1s+Dz5I8DPIMavv/1tH//Lb/8Ca7FnqleFLlUAAAAASUVORK5CYII=",
})
local SPOT_DARK = 42             
local SPOT_CORE = 22            
local haloMat









local function loadHalo()
	if haloMat == nil then
		haloMat = false
		file.CreateDir("mrp_character")
		file.Write("mrp_character/halo.png", util.Base64Decode(HALO_PNG))
		local m = Material("data/mrp_character/halo.png", "smooth")
		if m and not m:IsError() then haloMat = m end
	end
	return haloMat
end

local function showcase(x, y, w, h)
	MRP.Draw.RoundedBox(x, y, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Sunken)
	if not (MRP.IsDark and MRP.IsDark()) then return end
	if not loadHalo() then return end
	local paper = MRP.Color.Paper or MRP.Color.Text
	local cx, cy, radius = x + w / 2, y + h * 0.48, math.min(w, h) * 0.55
	surface.SetMaterial(haloMat)
	surface.SetDrawColor(paper.r, paper.g, paper.b, SPOT_DARK)
	surface.DrawTexturedRect(cx - radius, cy - radius, radius * 2, radius * 2)
	local inner = radius * 0.6
	surface.SetDrawColor(paper.r, paper.g, paper.b, SPOT_CORE)
	surface.DrawTexturedRect(cx - inner, cy - inner, inner * 2, inner * 2)
end






local function cardBegin(panel, w, h, opts)
	if MRP.Vif and MRP.Vif.CardBegin then return MRP.Vif.CardBegin(panel, w, h, opts) end

	local r = MRP.S(MRP.Radius.LG)
	local hover = MRP.Motion(panel, "hover", panel:IsHovered() and 1 or 0, MRP.Speed.Fast)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, opts.selected and 1 or hover))
	if opts.selected then MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text) end
end

local function cardEnd(panel, card)
	if card and MRP.Vif and MRP.Vif.CardEnd then MRP.Vif.CardEnd(panel, card) end
end

local function popBegin(panel, key, on, cx, cy, amount)
	return MRP.Vif and MRP.Vif.PopBegin and MRP.Vif.PopBegin(panel, key, on, cx, cy, amount) or false
end

local function popEnd(pushed)
	if pushed and MRP.Vif then MRP.Vif.EndPress(true) end
end

local CARD = {}
local cardCount = 0
local cardEpoch = 0             

function CARD:Init()
	self:SetText("")
	cardCount = cardCount + 1
	self.variant = 1
end






function CARD:EnsureArrows()
	if IsValid(self.prev) then return end
	local function arrow(icon, delta)
		local b = vgui.Create("MRPIconButton", self)
		b:SetIcon(icon)
		b:SetVariant("ghost")
		b:SetVisible(false)
		b.DoClick = function() self:Cycle(delta) end
		return b
	end
	self.prev = arrow("chevronleft", -1)
	self.next = arrow("chevronright", 1)
	self:InvalidateLayout(true)
end

 
function CARD:Stale() self.m_until = 0 end

 
 
 
function CARD:Items()
	local now = RealTime()
	if not self.m_items or self.m_epoch ~= cardEpoch or now >= (self.m_until or 0) then
		self.m_epoch = cardEpoch
		self.m_thinkAt = 0
		self.m_items = visibleItems(self.g)
		self.m_text = nil
		self.m_until = now + 0.3 + math.Rand(0, 0.2)     
	end
	return self.m_items
end

function CARD:Current()
	local items = self:Items()
	if #items == 0 then return nil end
	self.variant = math.Clamp(self.variant, 1, #items)
	return items[self.variant], #items
end

function CARD:SetGarment(g)
	self.g = g
	self.m_items, self.m_text = nil, nil
	 
	for i, it in ipairs(visibleItems(g)) do if worn(it.id) then self.variant = i end end
	self.shot = nil
end

function CARD:Cycle(delta)
	local _, n = self:Current()
	if not n or n < 2 then return end
	self.variant = (self.variant - 1 + delta) % n + 1
	self.shot, self.m_text = nil, nil
	if IsValid(self.live) then self.live:SetGarment(ui.state.face, self:Current()) end
	if MRP.Play then MRP.Play("Select") end
	Shop.Select(self.g, self:Current())
end

 
local CARD_TEXT = 36

function CARD:ImageRect(w, h)
	local pad = MRP.S(MRP.Space.XS)
	return pad, pad, w - pad * 2, h - MRP.S(CARD_TEXT) - pad
end

function CARD:PerformLayout(w, h)
	local x, y, iw, ih = self:ImageRect(w, h)
	local s = MRP.S(30)
	if IsValid(self.prev) then
		self.prev:SetSize(s, s)
		self.next:SetSize(s, s)
		self.prev:SetPos(x + MRP.S(4), y + ih / 2 - s / 2)
		self.next:SetPos(x + iw - s - MRP.S(4), y + ih / 2 - s / 2)
	end
	 
	 
	if IsValid(self.live) then
		local side = math.min(iw, ih)
		self.live:SetPos(x + (iw - side) / 2, y + (ih - side) / 2)
		self.live:SetSize(side, side)
	end
end

function CARD:Think()
	if not ui then return end
	local hovered = self:IsHovered() or self:IsChildHovered()
	 
	 
	local now = RealTime()
	if hovered == self.m_hovered and now < (self.m_thinkAt or 0) then return end
	self.m_hovered, self.m_thinkAt = hovered, now + 0.3 + math.Rand(0, 0.2)

	local cur, n = self:Current()
	if hovered and (n or 0) > 1 then self:EnsureArrows() end
	if IsValid(self.prev) then
		self.prev:SetVisible(hovered and (n or 0) > 1)
		self.next:SetVisible(hovered and (n or 0) > 1)
	end
	 
	 
	local locked = cur and dressing() and not owned(cur.id)
	if hovered and not IsValid(self.live) and cur and not locked then
		self.live = vgui.Create("MRPCharLive", self)
		self.live:SetGarment(ui.state.face, cur)
		if IsValid(self.prev) then self.prev:MoveToFront() self.next:MoveToFront() end
		self:InvalidateLayout(true)
	elseif not hovered and IsValid(self.live) then
		self.live:Remove()
	end
end

 
 
 
function CARD:Texts(w, it, n)
	local t = self.m_text
	if t and t.w == w and t.id == it.id then return t end
	local pad = MRP.S(MRP.Space.SM)
	local nameFont = MRP.Font.CaptionStrong or MRP.Font.SmallStrong or MRP.Font.BodyStrong
	local line, col
	local key = tostring(it.id)
	if vendoring() then
		local p = price(it)
		local own = ui.state.own[key] or (ui.state.ownGold and ui.state.ownGold[key])
		if not p then line, col = "Non vendu ici", "TextMuted"
		else
			line = priceText(it, p) .. (own and ", prix propre" or "") .. (ui.state.on and ui.state.on[key] and ", exclusif" or "")
			col = own and "Info" or "TextSoft"
		end
	elseif editing() then
		line = priceText(it, price(it))
		if it.hidden then line, col = line .. ", masqué", "Danger"
		elseif it.shop == false then line, col = line .. ", hors vente", "Warning"
		else col = it.edited and "Info" or "TextSoft" end
	elseif worn(it.id) then line, col = "Porté", "Success"
	elseif owned(it.id) then line, col = "Possédé", "Success"
	elseif dressing() then
		 
		local pm = pmInfo(it.id)
		line, col = pm and pm.g and ("Boutique Gold, " .. goldText(pm.g)) or "Boutique Gold", "TextMuted"
	elseif inCart(it.id) then line, col = priceText(it) .. ", dans la tenue", "Info"
	else line, col = priceText(it), currency(it) == "gold" and "Warning" or "TextSoft" end
	local right, rightCol
	local pm = it.premium and pmInfo(it.id)
	if (ultraOnly(it) or (pm and pm.u)) and not owned(it.id) then
		right, rightCol = "Ultra", "Warning"
	elseif it.premium and not staff() then
		 
		right, rightCol = (self.g.cat and pm and pm.b) or "Premium", self.g.cat and "TextMuted" or "Accent"
	elseif n > 1 then
		right = ui.scene and ("%d / %d"):format(self.variant, n) or ("%d / %d variantes"):format(self.variant, n)
		rightCol = "TextMuted"
	end
	 
	t = { w = w, id = it.id, name = MRP.Truncate(self.g.name, nameFont, w - pad * 2), font = nameFont,
		line = line, col = col, right = right, rightCol = rightCol }
	self.m_text = t
	return t
end

function CARD:Paint(w, h)
	local g = self.g
	if not g or not ui then return end
	local it, n = self:Current()
	if not it then return end
	local selected = ui.selected == it.id
	 
	 
	local card = cardBegin(self, w, h, { selected = selected })

	 
	local x, y, iw, ih = self:ImageRect(w, h)
	local side = math.min(iw, ih)
	showcase(x, y, iw, ih)
	local popped = popBegin(self, "vifImg", self.m_hovered or self:IsHovered(), x + iw / 2, y + ih / 2, 0.05)
	local slot = acquireShot(self)
	if slot and not self.shot then
		if shotFrame ~= FrameNumber() then shotFrame, shotBudget = FrameNumber(), 2 end
		if shotBudget > 0 then
			shotBudget = shotBudget - 1
			self.shot = snapshot(slot.rt, ui.state.face, it) and it.id
		end
	end
	 
	 
	local locked = dressing() and not owned(it.id)
	if slot and self.shot and not IsValid(self.live) then
		surface.SetMaterial(slot.mat)
		surface.SetDrawColor(255, 255, 255, locked and 110 or 255)
		surface.DrawTexturedRect(x + (iw - side) / 2, y + (ih - side) / 2, side, side)
	end
	popEnd(popped)
	if locked then
		local ls = MRP.S(22)
		MRP.Icon("lock", x + iw - ls - MRP.S(MRP.Space.XS), y + MRP.S(MRP.Space.XS), ls, MRP.Color.TextMuted)
	end

	local t = self:Texts(w, it, n)
	local pad = MRP.S(MRP.Space.SM)
	local ty = h - MRP.S(CARD_TEXT)
	local small = MRP.Font.Caption or MRP.Font.Small
	draw.SimpleText(t.name, t.font, pad, ty, MRP.Color.Text)
	draw.SimpleText(t.line, small, pad, ty + MRP.S(16), MRP.Color[t.col] or MRP.Color.TextSoft)
	if t.right then
		draw.SimpleText(t.right, small, w - pad, ty + MRP.S(16), MRP.Color[t.rightCol] or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	end
	cardEnd(self, card)
end

function CARD:DoClick()
	if not ui or not self.g then return end
	if MRP.Play then MRP.Play("Select") end
	Shop.Select(self.g, self:Current())
end

vgui.Register("MRPCharCard", CARD, "DButton")







local THUMB = {}
local THUMB_TEXT = 40

function THUMB:Init()
	self:SetText("")
	self:SetCursor("hand")
end

function THUMB:SetGarment(face, it)
	self.face, self.it, self.shot = face, it, nil
	if IsValid(self.live) then self.live:Remove() end
end

function THUMB:SetSelected(on) self.m_selected = on and true or false end

 
function THUMB:SetCompact(on) self.m_compact = on and true or false end
function THUMB:TextHeight() return MRP.S(self.m_compact and 24 or THUMB_TEXT) end

function THUMB:ImageRect(w, h)
	local pad = MRP.S(MRP.Space.XS)
	return pad, pad, w - pad * 2, h - self:TextHeight() - pad
end

function THUMB:PerformLayout(w, h)
	if IsValid(self.live) then
		local x, y, iw, ih = self:ImageRect(w, h)
		local side = math.min(iw, ih)
		self.live:SetPos(x + (iw - side) / 2, y + (ih - side) / 2)
		self.live:SetSize(side, side)
	end
end

function THUMB:Think()
	local hovered = self:IsHovered() or self:IsChildHovered()
	if hovered and self.it and not IsValid(self.live) then
		self.live = vgui.Create("MRPCharLive", self)
		self.live:SetGarment(self.face, self.it)
		self:InvalidateLayout(true)
	elseif not hovered and IsValid(self.live) then
		self.live:Remove()
	end
end

function THUMB:Paint(w, h)
	local card = cardBegin(self, w, h, { selected = self.m_selected })
	local x, y, iw, ih = self:ImageRect(w, h)
	local side = math.min(iw, ih)
	local it = self.it
	showcase(x, y, iw, ih)
	if it and MRP_Char.Faces[self.face or ""] then
		local slot = acquireShot(self)
		if slot and not self.shot then
			if shotFrame ~= FrameNumber() then shotFrame, shotBudget = FrameNumber(), 2 end
			if shotBudget > 0 then
				shotBudget = shotBudget - 1
				self.shot = snapshot(slot.rt, self.face, it) and it.id
			end
		end
		if slot and self.shot and not IsValid(self.live) then
			surface.SetMaterial(slot.mat)
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(x + (iw - side) / 2, y + (ih - side) / 2, side, side)
		end
	elseif not it then
		local sz = MRP.S(34)
		MRP.Icon("close", x + (iw - sz) / 2, y + (ih - sz) / 2, sz, MRP.Color.TextMuted)
	end
	local pad = MRP.S(MRP.Space.SM)
	local ty = h - self:TextHeight()
	local nameFont = MRP.Font.CaptionStrong or MRP.Font.SmallStrong or MRP.Font.BodyStrong
	draw.SimpleText(MRP.Truncate(it and it.name or "Rien", nameFont, w - pad * 2), nameFont, pad, ty, MRP.Color.Text)
	if not self.m_compact then
		draw.SimpleText(it and ("N° %d"):format(it.id) or "Aucune pièce", MRP.Font.Caption or MRP.Font.Small, pad, ty + MRP.S(16),
			self.m_selected and MRP.Color.Success or MRP.Color.TextMuted)
	end
	cardEnd(self, card)
end

vgui.Register("MRPCharThumb", THUMB, "DButton")

 
 
 








local function Acc()
	local A = MRP_Accessories
	return A and A.List and A.DrawSet and A.MyWorn and A or nil
end
local function accCatOf(id) return isstring(id) and id:match("^acc:(.+)$") or nil end

 
local function accWorn(id)
	local A = Acc()
	for _, e in pairs(A and A.MyWorn() or {}) do if e.id == id then return e end end
end

 
local function accAdj(id)
	local A = Acc()
	if not A then return nil end
	return A.MyAdjust and A.MyAdjust(id) or A.Mine.adjust[id]
end

 
local function accVisible(item)
	local A = Acc()
	if not A or not ui or not item.model then return false end
	if A.IsOwned(item.id) then return true end
	return ui.mode == "shop" and (A.Price(item, "money") or A.Price(item, "gold")) ~= nil
end






local function accLookClear(item)
	local A = Acc()
	if not A or not ui or not ui.accLook then return end
	local want = {}
	for _, s in ipairs(A.SlotsOf(item)) do want[s] = true end
	for i = #ui.accLook, 1, -1 do
		local o = A.Get(ui.accLook[i].id)
		local clash = not o or o.id == item.id
		for _, s in ipairs(o and A.SlotsOf(o) or {}) do if want[s] then clash = true end end
		if clash then table.remove(ui.accLook, i) end
	end
end

local function accLookPut(item, skin)
	local A = Acc()
	if not A or not ui or ui.mode ~= "shop" or not ui.cart then return end
	ui.accLook = ui.accLook or {}
	accLookClear(item)
	local e = accWorn(item.id)
	 
	if A.IsOwned(item.id) and e and (e.skin or 0) == (skin or 0) then return end
	ui.accLook[#ui.accLook + 1] = { id = item.id, skin = skin or 0 }
end

local function accInLook(id)
	for _, e in ipairs(ui and ui.accLook or {}) do if e.id == id then return true end end
	return false
end

 
 
 
local function accEntries()
	local A = Acc()
	if not A or not ui then return {} end
	local entries = {}
	for _, slot in ipairs(A.Slots) do
		local e = A.MyWorn()[slot]
		if e then entries[#entries + 1] = { id = e.id, skin = e.skin, adj = accAdj(e.id) or e.adj } end
	end
	local function put(item, skin, adj)
		local want, kept = {}, {}
		for _, s in ipairs(A.SlotsOf(item)) do want[s] = true end
		for _, e in ipairs(entries) do
			local other, clash = A.Get(e.id), false
			for _, s in ipairs(other and A.SlotsOf(other) or {}) do if want[s] then clash = true end end
			if not clash and e.id ~= item.id then kept[#kept + 1] = e end
		end
		kept[#kept + 1] = { id = item.id, skin = skin or 0, adj = adj or accAdj(item.id) }
		entries = kept
	end
	for _, e in ipairs(ui.accLook or {}) do
		local item = A.Get(e.id)
		if item and e.id ~= ui.accSel then put(item, e.skin) end
	end
	local item = ui.accSel and A.Get(ui.accSel)
	if item then
		 
		local live = ui.accLive and ui.accLive.id == item.id and ui.accLive.adj
		put(item, ui.accSkin or 0, live or nil)
	end
	return entries
end







local function closeAccAdjust()
	if not ui then return end
	if IsValid(ui.accAdjust) then ui.accAdjust:Remove() end
	ui.accAdjust, ui.accLive = nil, nil
end


local function accPrice(item)
	local A = Acc()
	 
	return (A.PriceFor or function(_, it, c) return A.Price(it, c) end)(LocalPlayer(), item, "money"), A.Price(item, "gold")
end

 
 
local ACARD = {}

function ACARD:Init()
	self:SetText("")
	self.icon = vgui.Create("MRPAccIcon", self)
	 
	if Acc() and Acc().PhotoIcon then Acc().PhotoIcon(self.icon) end
end

function ACARD:SetItem(item)
	self.item, self.m_text = item, nil
	self.icon:SetItem(item, 0)
	if MRP.Photo then MRP.Photo.Retake(self.icon) end
end

function ACARD:PerformLayout(w, h)
	local x, y, iw, ih = CARD.ImageRect(self, w, h)
	local side = math.min(iw, ih)
	self.icon:SetPos(x + (iw - side) / 2, y + (ih - side) / 2)
	self.icon:SetSize(side, side)
end

function ACARD:Think()
	if ui and self.item then self.icon:SetSpinning(self:IsHovered() or ui.accSel == self.item.id) end
end

function ACARD:Paint(w, h)
	local item, A = self.item, Acc()
	if not item or not ui or not A then return end
	local selected = ui.accSel == item.id
	local card = cardBegin(self, w, h, { selected = selected })
	local x, y, iw, ih = CARD.ImageRect(self, w, h)
	showcase(x, y, iw, ih)

	local line, col
	if accWorn(item.id) then line, col = "Porté", "Success"
	elseif A.IsOwned(item.id) then line, col = "Possédé", "Success"
	else
		local money, gold = accPrice(item)
		line = money and MRP.Money(money) or gold and goldText(gold) or "Pas en vente"
		col = money and "TextSoft" or "Warning"
	end
	local pad = MRP.S(MRP.Space.SM)
	local nameFont = MRP.Font.CaptionStrong or MRP.Font.SmallStrong or MRP.Font.BodyStrong
	if not self.m_text or self.m_text.w ~= w or self.m_text.id ~= item.id then
		self.m_text = { w = w, id = item.id, name = MRP.Truncate(item.name, nameFont, w - pad * 2) }
	end
	local ty = h - MRP.S(CARD_TEXT)
	local small = MRP.Font.Caption or MRP.Font.Small
	draw.SimpleText(self.m_text.name, nameFont, pad, ty, MRP.Color.Text)
	draw.SimpleText(line, small, pad, ty + MRP.S(16), MRP.Color[col] or MRP.Color.TextSoft)
	if (item.skins or 1) > 1 then
		draw.SimpleText(("%d coloris"):format(item.skins), small, w - pad, ty + MRP.S(16), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	end
	cardEnd(self, card)
end

function ACARD:DoClick()
	if not ui or not self.item then return end
	if MRP.Play then MRP.Play("Select") end
	Shop.SelectAcc(self.item)
end

vgui.Register("MRPCharAccCard", ACARD, "DButton")

 
 
 














local function extCatOf(id) return isstring(id) and id:match("^ext:") ~= nil end
local function extSame(a, b) return a ~= nil and b ~= nil and a.cat == b.cat and a.id == b.id end

local ECARD = {}

function ECARD:Init() self:SetText("") end

function ECARD:SetEntry(e) self.e, self.m_text = e, nil end

function ECARD:Paint(w, h)
	local e = self.e
	if not e or not ui then return end
	local card = cardBegin(self, w, h, { selected = extSame(ui.extSel, e) })
	local x, y, iw, ih = CARD.ImageRect(self, w, h)
	showcase(x, y, iw, ih)
	if e.PaintImage then
		local ok, err = pcall(e.PaintImage, x, y, iw, ih)
		if not ok and not self.m_err then self.m_err = true ErrorNoHalt("[mrp_character] carte " .. tostring(e.cat) .. " : " .. tostring(err) .. "\n") end
	end
	local line, col = "", "TextSoft"
	if e.Line then line, col = e.Line() end
	local pad = MRP.S(MRP.Space.SM)
	local nameFont = MRP.Font.CaptionStrong or MRP.Font.SmallStrong or MRP.Font.BodyStrong
	if not self.m_text or self.m_text.w ~= w then
		self.m_text = { w = w, name = MRP.Truncate(e.name or "", nameFont, w - pad * 2) }
	end
	local ty = h - MRP.S(CARD_TEXT)
	draw.SimpleText(self.m_text.name, nameFont, pad, ty, MRP.Color.Text)
	draw.SimpleText(line or "", MRP.Font.Caption or MRP.Font.Small, pad, ty + MRP.S(16), MRP.Color[col or "TextSoft"] or MRP.Color.TextSoft)
	cardEnd(self, card)
end

function ECARD:DoClick()
	if not ui or not self.e then return end
	if MRP.Play then MRP.Play("Select") end
	Shop.SelectExt(self.e)
end

vgui.Register("MRPCharExtCard", ECARD, "DButton")

 
 
 

 
local function tried()
	 
	if ui.savedPreview then return table.Copy(ui.savedPreview) end
	local o = table.Copy(ui.state.outfit or {})
	 
	for slot, id in pairs(ui.look or {}) do o[slot] = id end
	for _, id in ipairs(ui.cart or {}) do
		local c = MRP_Char.Item(id)
		if c then o[c.slot] = c.id end
	end
	local it = MRP_Char.Item(ui.selected, editing())
	 
	 
	if it and dressing() and not owned(it.id) then it = nil end
	if it then
		o[it.slot] = it.id
		 
		 
		if isOpenTop(it) and ui.tryDessous then o.dessous = ui.tryDessous ~= 0 and ui.tryDessous or nil
		elseif keepsInner(it) and not worn(it.id) then o.dessous = nil end
	end
	return o
end

function Shop.RefreshPreview()
	cardEpoch = cardEpoch + 1
	if not ui or not IsValid(ui.preview) then return end
	ui.preview:SetShowHidden(editing())
	local outfit = tried()
	ui.preview:SetCharacter(ui.state.face, outfit, tintsNow())
	if ui.preview.SetAccessories then ui.preview:SetAccessories(accEntries()) end
	local ent = ui.preview.ent or (ui.preview.GetEntity and ui.preview:GetEntity())
	if IsValid(ent) then hook.Run("MRP_Char.ShopPreview", ent, ui.state.face, ui.extSel) end
end


 
 
 

local buildBar, buildEditBar, buildVendorBar
local setTint, openPalette, closePalette

local function vendorSet(req)
	net.Start("mrp_char.VendorSet") MRP.Net.WriteTable(req) net.SendToServer()
end

function Shop.Select(g, item)
	if not ui then return end
	if not item or item.id ~= ui.selected then
		ui.tryDessous = nil
		if IsValid(ui.palette) and not (item and ui.palette.it and ui.palette.it.id == item.id) then ui.palette:Remove() ui.palette = nil end
	end
	closeAccAdjust()
	lookPut(item)
	ui.garment = g
	ui.selected = item and item.id or nil
	ui.accSel = nil
	ui.extSel = nil
	if item and IsValid(ui.preview) then ui.preview:SetFraming(SLOT_FRAME[item.slot] or "corps") end
	Shop.RefreshPreview()
	buildBar()
end

local buildCart

 
function Shop.AccLookDrop(item)
	if not ui then return end
	accLookClear(item)
	if ui.accSel == item.id then ui.accSel = nil end
	if MRP.Play then MRP.Play("Click") end
	Shop.RefreshPreview()
	buildBar()
	if buildCart then buildCart() end
end

 
function Shop.LookDrop(it)
	if not ui or not ui.cart then return end
	lookClear(it)
	if ui.selected == it.id then ui.selected, ui.garment = nil, nil end
	if MRP.Play then MRP.Play("Click") end
	Shop.RefreshPreview()
	buildBar()
	if buildCart then buildCart() end
end

local function button(parent, label, variant, icon, fn)
	local b = vgui.Create("MRPButton", parent)
	b:SetLabel(label)
	b:SetVariant(variant)
	if icon then b:SetIcon(icon) end
	b:SizeToLabel()
	b:Dock(RIGHT)
	b:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
	b.DoClick = fn
	return b
end

 
 
local function obtainButton(parent, p)
	local manque = MRP_Gold and MRP_Gold.ManqueLocal and MRP_Gold.ManqueLocal(p) or 0
	if not (manque > 0 and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir()) then return false end

	button(parent, "Obtenir du Gold", "primary", "gold", function() MRP_Gold.Obtenir("vestiaire", manque) end)

	return true
end

 
local CHIPS = {}
function CHIPS:Init() self.items = {} end
function CHIPS:SetItems(items, current) self.items, self.current = items, current self:InvalidateLayout() end
 
function CHIPS:Metrics()
	local s, gap = MRP.S(30), MRP.S(6)
	return s, gap, math.max(1, math.floor((self:GetWide() + gap) / (s + gap)))
end
function CHIPS:PerformLayout(w)
	if w <= 0 then return end
	local s, gap, per = self:Metrics()
	local rows = math.max(1, math.ceil(#self.items / per))
	local tall = rows * s + (rows - 1) * gap
	if self:GetTall() ~= tall then
		self:SetTall(tall)
		if self.OnResize then self:OnResize(tall) end
	end
end
function CHIPS:IndexAt(x, y)
	local s, gap, per = self:Metrics()
	local col, row = math.floor(x / (s + gap)), math.floor(y / (s + gap))
	if col >= per then return nil end
	local i = row * per + col + 1
	return self.items[i] and i
end
function CHIPS:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end
	local i = self:IndexAt(self:CursorPos())
	if i and self.OnPick then if MRP.Play then MRP.Play("Select") end self:OnPick(self.items[i], i) end
end
function CHIPS:Paint(w, h)
	local s, gap, per = self:Metrics()
	local hovered = self:IsHovered() and self:IndexAt(self:CursorPos())
	for i, it in ipairs(self.items) do
		local x = ((i - 1) % per) * (s + gap)
		local y = math.floor((i - 1) / per) * (s + gap)
		 
		 
		if it.id == self.current then
			MRP.Draw.RoundedBox(x, y, s, s, MRP.S(MRP.Radius.SM), MRP.Color.SurfaceHover)
			MRP.Draw.Outline(x, y, s, s, MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
		else
			MRP.Draw.RoundedBox(x, y, s, s, MRP.S(MRP.Radius.SM), hovered == i and MRP.Color.ControlBgHover or MRP.Color.ControlBg)
		end
		draw.SimpleText(tostring(i), MRP.Font.SmallStrong or MRP.Font.Small, x + s / 2, y + s / 2,
			it.id == self.current and MRP.Color.Text or MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end
vgui.Register("MRPCharChips", CHIPS, "Panel")








local function colorOf(n) return Color(bit.rshift(n, 16), bit.band(bit.rshift(n, 8), 255), bit.band(n, 255)) end
local function numberOf(c) return bit.bor(bit.lshift(math.Clamp(math.floor(c.r), 0, 255), 16), bit.lshift(math.Clamp(math.floor(c.g), 0, 255), 8), math.Clamp(math.floor(c.b), 0, 255)) end

 
local function innerHidden(it)
	local inner = it and it.slot == "haut" and MRP_Char.InnerTop(it.sex, it.piece)
	if not inner then return false end
	if inner == "remplace" then return true end
	if not ui then return false end
	local o = ui.selected == it.id and tried() or ui.state.outfit or {}
	return (tonumber(o.dessous) or 0) ~= 0
end

 
 
local function tintTargets(it)
	local out, tone = {}, toneOf()
	local skip = innerHidden(it) and MRP_Char.InnerLayer
	for k = 1, MRP_Char.LayerCount(it) do
		for z, orig in ipairs(k ~= skip and MRP_Char.LayerZones(it, k, tone) or {}) do
			out[#out + 1] = { k = k, z = z, orig = orig }
		end
	end
	return out
end

 
function setTint(it, t, color, quiet)
	if not ui or not t then return end
	ui.tints[it.id] = ui.tints[it.id] or {}
	ui.tints[it.id][t.k] = ui.tints[it.id][t.k] or {}
	ui.tints[it.id][t.k][t.z] = color or false
	Shop.RefreshPreview()
	if not quiet then buildBar() end
end

 
 
local function resetTints(it)
	if not ui or not it then return end
	local tone = toneOf()
	ui.tints[it.id] = {}
	for k = 1, MRP_Char.LayerCount(it) do
		ui.tints[it.id][k] = {}
		for z = 1, #MRP_Char.LayerZones(it, k, tone) do ui.tints[it.id][k][z] = false end
	end
	if owned(it.id) and tintDirty(it) then sendTint(it) end
	Shop.RefreshPreview()
	buildBar()
end

 
local function openMixer(it, t)
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Couleur libre")
	f:SetSubtitle("Le motif est gardé (carreaux, imprimés) ; seule la couleur de cette zone change.")
	f:SetSize(MRP.S(420), MRP.S(430))
	f:Center()
	local mix = vgui.Create("DColorMixer", f.Body)
	mix:Dock(FILL)
	mix:SetPalette(false)
	mix:SetAlphaBar(false)
	mix:SetWangs(true)
	mix:SetColor(colorOf(tintOf(it.id, t.k, t.z) or t.orig))
	local nextTry = 0
	mix.ValueChanged = function(_, c)
		if not ui then return end
		ui.tints[it.id] = ui.tints[it.id] or {}
		ui.tints[it.id][t.k] = ui.tints[it.id][t.k] or {}
		ui.tints[it.id][t.k][t.z] = numberOf(c)
		 
		if RealTime() >= nextTry then nextTry = RealTime() + 0.12 Shop.RefreshPreview() end
	end
	f.OnClose = function() if ui then Shop.RefreshPreview() buildBar() end end
	f:Open()
end







local PAL_HUES = 18
local PAL_ROWS = { { 0.14, 1 }, { 0.28, 1 }, { 0.45, 1 }, { 0.62, 0.98 }, { 0.82, 0.93 }, { 1, 0.82 }, { 0.92, 0.64 }, { 0.85, 0.46 }, { 0.8, 0.3 }, { 0.38, 0.62 }, { 0.3, 0.4 } }
local PAL_FABRIC = { 0xF3E9DC, 0xE6D5B8, 0xD8C3A5, 0xC2A27C, 0xA9825A, 0x8B5E3C, 0x6B4226, 0x4A2C17, 0x8A8F5C, 0x6B7043, 0x4B5320, 0x7A8CA3, 0x4F6D8F, 0x34495E, 0x1F2D44, 0x7B1E2B, 0x5A1420, 0x3B2F2F }
local palColors
local function paletteColors()
	if palColors then return palColors end
	palColors = {}
	for _, sv in ipairs(PAL_ROWS) do
		local row = {}
		for h = 0, PAL_HUES - 1 do row[#row + 1] = numberOf(HSVToColor(h * 360 / PAL_HUES, sv[1], sv[2])) end
		palColors[#palColors + 1] = row
	end
	local grey = {}
	for i = 0, PAL_HUES - 1 do
		local v = math.Round(255 - i * (255 - 18) / (PAL_HUES - 1))
		grey[#grey + 1] = v * 65536 + v * 256 + v
	end
	palColors[#palColors + 1] = grey
	palColors[#palColors + 1] = PAL_FABRIC
	return palColors
end

local PAL = {}
function PAL:Init()
	self:SetCursor("hand")
	local row = vgui.Create("Panel", self)
	row:Dock(BOTTOM)
	row:SetTall(MRP.S(40))
	row:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	self.row = row
	local function act(label, variant, icon, fn)
		local b = vgui.Create("MRPButton", row)
		b:Dock(RIGHT)
		b:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
		b:SetLabel(label)
		b:SetVariant(variant)
		if icon then b:SetIcon(icon) end
		b:SizeToLabel()
		b.DoClick = fn
	end
	act("Terminé", "primary", "check", function() closePalette() end)
	act("Couleur libre", "secondary", "palette", function() if self.it then openMixer(self.it, self:Target()) end end)
	act("Couleur d'origine", "secondary", "close", function()
		if self.it then setTint(self.it, self:Target(), nil) end
	end)
	act("Tout d'origine", "secondary", "refresh", function() if self.it then resetTints(self.it) end end)
end

function PAL:Setup(it, index)
	self.it = it
	self.targets = tintTargets(it)
	self.index = self.targets[index] and index or 1
end

function PAL:Target() return self.targets and self.targets[self.index] end

function PAL:Layout()
	local w, h = self:GetWide(), self:GetTall() - self.row:GetTall() - MRP.S(MRP.Space.SM)
	local head = MRP.S(64)
	local rows = paletteColors()
	local gap = MRP.S(4)
	local cw = math.floor((w - gap * (PAL_HUES - 1)) / PAL_HUES)
	local ch = math.min(cw, math.floor((h - head - gap * (#rows - 1)) / #rows))
	return head, gap, cw, ch, rows
end

 
function PAL:Hit(x, y)
	local head, gap, cw, ch, rows = self:Layout()
	if y < head then
		local s = MRP.S(34)
		local zx = 0
		for i = 1, #self.targets do
			if x >= zx and x <= zx + s and y >= head - s - MRP.S(8) and y <= head - MRP.S(8) then return "zone", i end
			zx = zx + s + MRP.S(8)
		end
		return nil
	end
	local r = math.floor((y - head) / (ch + gap)) + 1
	local c = math.floor(x / (cw + gap)) + 1
	if not rows[r] or not rows[r][c] then return nil end
	if (y - head) - (r - 1) * (ch + gap) > ch or x - (c - 1) * (cw + gap) > cw then return nil end
	return "couleur", rows[r][c]
end

function PAL:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.it then return end
	local what, v = self:Hit(self:CursorPos())
	if not what then return end
	if MRP.Play then MRP.Play("Select") end
	if what == "zone" then
		self.index = v
		ui.tintTargets[self.it.id] = v
		return
	end
	setTint(self.it, self:Target(), v)
end

function PAL:Paint(w, h)
	if not ui or not self.it then return end
	MRP.Draw.RoundedBox(0, 0, w, h, 0, MRP.Color.Elevated or MRP.Color.Surface)
	local head, gap, cw, ch, rows = self:Layout()
	local t = self:Target()
	if not t then return end
	local what, hv = nil, nil
	if self:IsHovered() then what, hv = self:Hit(self:CursorPos()) end
	draw.SimpleText(#self.targets > 1 and ("Couleur de la zone %d de %s"):format(self.index, self.it.name) or ("Couleur de %s"):format(self.it.name),
		MRP.Font.BodyStrong or MRP.Font.Body, 0, MRP.S(2), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	 
	local s, r = MRP.S(34), MRP.S(MRP.Radius.SM)
	local zx, zy = 0, head - s - MRP.S(8)
	for i, z in ipairs(self.targets) do
		if i == self.index then
			MRP.Draw.RoundedBox(zx - 3, zy - 3, s + 6, s + 6, r + 3, MRP.Color.Text)
		elseif what == "zone" and hv == i then
			MRP.Draw.RoundedBox(zx - 3, zy - 3, s + 6, s + 6, r + 3, MRP.Color.ControlBgHover)
		end
		MRP.Draw.RoundedBox(zx, zy, s, s, r, colorOf(tintOf(self.it.id, z.k, z.z) or z.orig))
		zx = zx + s + MRP.S(8)
	end
	 
	local cur = tintOf(self.it.id, t.k, t.z)
	for ri, row in ipairs(rows) do
		local y = head + (ri - 1) * (ch + gap)
		for ci, c in ipairs(row) do
			local x = (ci - 1) * (cw + gap)
			if c == cur then
				MRP.Draw.RoundedBox(x - 2, y - 2, cw + 4, ch + 4, r + 2, MRP.Color.Text)
			elseif what == "couleur" and hv == c then
				MRP.Draw.RoundedBox(x - 2, y - 2, cw + 4, ch + 4, r + 2, MRP.Color.TextMuted)
			end
			MRP.Draw.RoundedBox(x, y, cw, ch, r, colorOf(c))
		end
	end
end
vgui.Register("MRPCharPalette", PAL, "Panel")

function closePalette()
	if ui and IsValid(ui.palette) then ui.palette:Remove() end
	if ui then ui.palette = nil end
end

 
function openPalette(it, index)
	if not ui then return end
	local targets = tintTargets(it)
	if not targets[index or 1] then return end
	ui.tintTargets = ui.tintTargets or {}
	ui.tintTargets[it.id] = index or 1
	if not IsValid(ui.gridMid) then return openMixer(it, targets[index or 1]) end
	if not IsValid(ui.palette) then
		local pal = vgui.Create("MRPCharPalette", ui.gridMid)
		pal:SetZPos(100)
		pal.Think = function(self)
			 
			 
			if not ui or not IsValid(ui.gridMid) then return end
			local w, h = ui.gridMid:GetSize()
			if w ~= self:GetWide() or h ~= self:GetTall() then self:SetPos(0, 0) self:SetSize(w, h) end
		end
		pal:SetSize(ui.gridMid:GetSize())
		ui.palette = pal
	end
	ui.palette:Setup(it, index or 1)
	buildBar()
end

local SW = {}

function SW:Setup(it)
	self.it = it
	self.colors = MRP_Char.Config.TintPalette or {}
	self.targets = tintTargets(it)
	ui.tintTargets = ui.tintTargets or {}
	if not self.targets[ui.tintTargets[it.id] or 0] then ui.tintTargets[it.id] = 1 end
	self.rows = #self.targets > 1 and 2 or 1
	self:SetTall(MRP.S(24) * self.rows + (self.rows - 1) * MRP.S(MRP.Space.XS))
end

function SW:Metrics()
	return MRP.S(22), MRP.S(5), MRP.S(74), MRP.S(24) + MRP.S(MRP.Space.XS)
end

 
function SW:TargetX(i)
	local s, gap, lab = self:Metrics()
	local x = lab
	for j = 2, i do
		x = x + s + gap + (self.targets[j].k ~= self.targets[j - 1].k and MRP.S(10) or 0)
	end
	return x
end

function SW:Target() return self.targets[ui.tintTargets[self.it.id]] end

 
function SW:Hit(x, y)
	local s, gap, lab, rowH = self:Metrics()
	local row = math.floor(y / rowH) + 1
	if self.rows == 2 and row == 1 then
		for i = 1, #self.targets do
			local tx = self:TargetX(i)
			if x >= tx and x <= tx + s then return "zone", i end
		end
		return nil
	end
	if x < lab then return nil end
	local i = math.floor((x - lab) / (s + gap))
	if (x - lab) - i * (s + gap) > s or i > #self.colors + 1 then return nil end
	return "couleur", i
end

function SW:Pick(color)
	if not ui then return end
	setTint(self.it, self:Target(), color)
end

function SW:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end
	local what, i = self:Hit(self:CursorPos())
	if not what then return end
	if MRP.Play then MRP.Play("Select") end
	if what == "zone" then
		ui.tintTargets[self.it.id] = i
		if IsValid(ui.palette) then openPalette(self.it, i) end
		return
	end
	if i == 0 then return self:Pick(nil) end
	if i <= #self.colors then return self:Pick(self.colors[i]) end
	 
	openPalette(self.it, ui.tintTargets[self.it.id])
end

function SW:Paint(w, h)
	if not ui then return end
	local s, gap, lab, rowH = self:Metrics()
	local r = MRP.S(MRP.Radius.SM)
	local font = MRP.Font.Caption or MRP.Font.Small
	local what, hi = nil, nil
	if self:IsHovered() then what, hi = self:Hit(self:CursorPos()) end
	local y = (MRP.S(24) - s) / 2
	if self.rows == 2 then
		draw.SimpleText("Zone", font, 0, MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		for i, t in ipairs(self.targets) do
			local x = self:TargetX(i)
			 
			if i == ui.tintTargets[self.it.id] then
				MRP.Draw.RoundedBox(x - 2, y - 2, s + 4, s + 4, r + 2, MRP.Color.Text)
			elseif what == "zone" and hi == i then
				MRP.Draw.RoundedBox(x - 2, y - 2, s + 4, s + 4, r + 2, MRP.Color.ControlBgHover)
			end
			MRP.Draw.RoundedBox(x, y, s, s, r, colorOf(tintOf(self.it.id, t.k, t.z) or t.orig))
		end
		y = y + rowH
	end
	local t = self:Target()
	local cur = tintOf(self.it.id, t.k, t.z)
	draw.SimpleText(self.m_label or "Couleur", font, 0, y + s / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local known = cur == nil
	for i = 0, #self.colors + 1 do
		local x = lab + i * (s + gap)
		local c = self.colors[i]
		local hover = what == "couleur" and hi == i
		local selected = (i == 0 and cur == nil) or (c and c == cur)
		if c and c == cur then known = true end
		if i == #self.colors + 1 then selected = not known end
		if selected then MRP.Draw.RoundedBox(x - 2, y - 2, s + 4, s + 4, r + 2, MRP.Color.Text) end
		if c then
			MRP.Draw.RoundedBox(x, y, s, s, r, colorOf(c))
		elseif i == 0 then
			 
			MRP.Draw.RoundedBox(x, y, s, s, r, hover and MRP.Color.ControlBgHover or MRP.Color.ControlBg)
			MRP.Icon("close", x + s * 0.25, y + s * 0.25, s * 0.5, MRP.Color.TextMuted)
		else
			local free = not known and cur
			MRP.Draw.RoundedBox(x, y, s, s, r, free and colorOf(cur) or (hover and MRP.Color.ControlBgHover or MRP.Color.ControlBg))
			if not free then MRP.Icon("palette", x + s * 0.2, y + s * 0.2, s * 0.6, MRP.Color.TextSoft) end
		end
	end
end
vgui.Register("MRPCharSwatches", SW, "Panel")

 
 
local function premiumLockedBar(bar, it, extra)
	local info = vgui.Create("Panel", bar)
	info:Dock(FILL)
	local title = vgui.Create("MRPLabel", info)
	title:Dock(TOP)
	title:SetRole("Title")
	title:SetText(("%s   N° %d"):format(it.name, it.id))
	local sub = vgui.Create("MRPLabel", info)
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetWrap(true) sub:SetAutoHeight(true)
	local d = MRP_Char.PremiumDesign and MRP_Char.PremiumDesign(it.premium)
	sub:SetText(("Collection premium%s : prix et vente dans mrp_config (Personnages > Collection premium). "):format(
		d and (", " .. MRP_Char.PremiumBrandName(d.brand)) or "") .. (extra or ""))
	bar:SetTall(MRP.S(MRP.Space.SM) * 2 + title:GetTall() + sub:GetTall() + MRP.S(MRP.Space.XS) * 2)
	return info
end

 
function buildEditBar(bar, it)
	if it.premium then return premiumLockedBar(bar, it, "Vendue en Gold, en version Homme et Femme, jamais masquée.") end
	local items = ui.garment and visibleItems(ui.garment) or { it }
	local pos = 1
	for i, x in ipairs(items) do if x.id == it.id then pos = i end end

	local fields = {}
	local function send(reset)
		local o
		if not reset then
			local goldTxt = string.Trim((fields.gold:GetValue() or ""):gsub(",", "."))
			o = {
				name = fields.name:GetValue(),
				price = tonumber(fields.price:GetValue()) or it.price,
				type = select(2, fields.type:GetSelected()) or it.type,
				shop = fields.shop:GetChecked(),
				creator = fields.creator:GetChecked(),
				hidden = fields.hidden:GetChecked(),
				cur = select(2, fields.cur:GetSelected()) or it.cur,
				gold = math.max(0, math.floor((tonumber(goldTxt) or 0) * 1e6 + 0.5)),
				ultra = fields.ultra:GetChecked(),
			}
		end
		net.Start("mrp_char.EditItem")
		net.WriteUInt(it.id, 16)
		net.WriteBool(reset)
		if o then MRP.Net.WriteTable(o) end
		net.SendToServer()
	end

	button(bar, "Enregistrer", "primary", "check", function() send(false) end)
	if it.edited then
		button(bar, "Réinitialiser", "secondary", "refresh", function()
			MRP.Confirm("Réinitialiser " .. it.name, "L'article reprend le nom, le prix, le type et la mise en vente du catalogue.",
				function() send(true) end, { confirmLabel = "Réinitialiser", variant = "danger" })
		end)
	end

	local info = vgui.Create("Panel", bar)
	info:Dock(FILL)
	local title = vgui.Create("MRPLabel", info)
	title:Dock(TOP)
	title:SetRole("Title")
	title:SetText(("%s   N° %d"):format(it.name, it.id))
	local sub = vgui.Create("MRPLabel", info)
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	local def = MRP_Char.DefaultItems[it.id]
	sub:SetText(("Pièce %s, coloris %d. Catalogue : %s, %s.%s"):format(it.piece, it.color, def.name, MRP.Money(def.price),
		it.edited and " Modifié." or ""))
	sub:SetWrap(true) sub:SetAutoHeight(true)

	local S, gapS = MRP.S, MRP.S(MRP.Space.SM)
	local function line(tall)
		local r = vgui.Create("Panel", info)
		r:Dock(TOP)
		r:SetTall(S(tall))
		r:DockMargin(0, S(MRP.Space.XS), 0, 0)
		return r
	end
	 
	local function share(r, weights)
		r.PerformLayout = function(_, w, h)
			local kids = r:GetChildren()
			local total = 0
			for i = 1, #kids do total = total + (weights and weights[i] or 1) end
			local x, free = 0, w - gapS * (#kids - 1)
			for i, k in ipairs(kids) do
				local kw = math.floor(free * (weights and weights[i] or 1) / total)
				k:SetPos(x, 0) k:SetSize(kw, h)
				x = x + kw + gapS
			end
		end
	end

	 
	local row = line(40)
	fields.name = vgui.Create("MRPTextEntry", row)
	fields.name:Dock(FILL)
	fields.name:SetPlaceholder("Nom affiché")
	fields.name:SetMaximumCharCount(MRP_Char.MaxNameChars)
	fields.name:SetValue(it.name)

	 
	local row2 = line(40)
	fields.type = vgui.Create("MRPComboBox", row2)
	for _, t in ipairs(MRP_Char.Types) do fields.type:AddChoice(t.label, t.id, t.id == it.type) end
	fields.cur = vgui.Create("MRPComboBox", row2)
	fields.cur:AddChoice("Se paie en argent", "money", it.cur ~= "gold")
	fields.cur:AddChoice("Se paie en Gold", "gold", it.cur == "gold")
	fields.price = vgui.Create("MRPTextEntry", row2)
	fields.price:SetNumeric(true)
	fields.price:SetIcon("money")
	fields.price:SetPlaceholder("Prix en argent")
	fields.price:SetValue(tostring(it.price or 0))
	fields.gold = vgui.Create("MRPTextEntry", row2)
	fields.gold:SetIcon("gold")
	fields.gold:SetPlaceholder("Prix en Gold")
	fields.gold:SetValue((it.gold or 0) > 0 and string.format("%.2f", it.gold / 1e6) or "")
	share(row2, { 1.2, 1.4, 1, 1 })

	 
	local function toggle(parent, key, label, value)
		local t = vgui.Create("MRPToggle", parent)
		t:SetLabel(label)
		t:SetChecked(value, true)
		fields[key] = t
	end
	local t1 = line(38)
	toggle(t1, "shop", "En vente", it.shop ~= false)
	toggle(t1, "creator", "Proposé à la création", it.creator and true or false)
	share(t1)
	local t2 = line(38)
	toggle(t2, "hidden", "Masqué", it.hidden and true or false)
	toggle(t2, "ultra", "Réservé Ultra", it.ultra == true)
	share(t2)

	bar:SetTall(S(MRP.Space.SM) * 2 + title:GetTall() + sub:GetTall() + S(MRP.Space.XS) * 4 + S(40) * 2 + S(38) * 2)
end

 
function buildVendorBar(bar, it)
	local key = tostring(it.id)
	 
	if it.premium then
		local sold
		button(bar, "Enregistrer", "primary", "check", function()
			vendorSet({ op = "item", id = it.id, sold = sold:GetChecked() })
		end)
		local info = premiumLockedBar(bar, it, "Ici, seulement : vendue dans cette boutique ou non.")
		sold = vgui.Create("MRPToggle", info)
		sold:Dock(TOP)
		sold:SetTall(MRP.S(36))
		sold:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		sold:SetLabel("Vendu ici")
		sold:SetChecked(price(it) ~= nil or (ui.state.on and ui.state.on[key]) or false, true)
		bar:SetTall(bar:GetTall() + MRP.S(36) + MRP.S(MRP.Space.XS))
		return
	end
	local st = ui.state
	local curOwn = st.curs and st.curs[key]
	local eff = curOwn or it.cur or "money"
	local own = eff == "gold" and st.ownGold and st.ownGold[key] or (eff ~= "gold" and st.own[key])
	local auto = eff == "gold" and (it.gold or 0) or math.max(0, math.floor((it.price or 0) * (st.mult or 1) + 0.5))
	local soldNow = price(it) ~= nil or (st.on and st.on[key]) or false
	local sold, curCombo, priceEntry

	button(bar, "Enregistrer", "primary", "check", function()
		 
		 
		local v = string.Trim(((priceEntry:GetValue() or ""):gsub(",", ".")))
		local cur = select(2, curCombo:GetSelected())
		local chosen = cur or it.cur or "money"
		local p = v ~= "" and tonumber(v) or nil
		if p and chosen == "gold" then p = math.floor(p * 1e6 + 0.5) end
		vendorSet({ op = "item", id = it.id, sold = sold:GetChecked(), cur = cur or nil, price = p })
	end)

	local info = vgui.Create("Panel", bar)
	info:Dock(FILL)
	local title = vgui.Create("MRPLabel", info)
	title:Dock(TOP)
	title:SetRole("Title")
	title:SetText(("%s   N° %d"):format(it.name, it.id))
	local sub = vgui.Create("MRPLabel", info)
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetWrap(true) sub:SetAutoHeight(true)
	local catalog = it.cur == "gold" and ("Catalogue : %s en Gold"):format(goldText(it.gold or 0))
		or ("Catalogue %s, × %s ici = %s"):format(MRP.Money(it.price or 0), st.mult or 1, MRP.Money(auto))
	sub:SetText((it.shop == false and "Hors vente partout : cocher « Vendu ici » en fait une exclusivité de cette boutique. " or "")
		.. catalog .. (it.ultra and ". Réservé Ultra (éditeur)." or ". Laissez le prix vide pour suivre le catalogue."))

	local row = vgui.Create("Panel", info)
	row:Dock(TOP)
	row:SetTall(MRP.S(40))
	row:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	sold = vgui.Create("MRPToggle", row)
	sold:Dock(LEFT)
	sold:SetWide(MRP.S(170))
	sold:SetLabel("Vendu ici")
	sold:SetChecked(soldNow and true or false, true)
	curCombo = vgui.Create("MRPComboBox", row)
	curCombo:Dock(LEFT)
	curCombo:SetWide(MRP.S(210))
	curCombo:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
	curCombo:AddChoice(("Monnaie du catalogue (%s)"):format(it.cur == "gold" and "Gold" or "argent"), false, curOwn == nil)
	curCombo:AddChoice("En argent ici", "money", curOwn == "money")
	curCombo:AddChoice("En Gold ici", "gold", curOwn == "gold")
	priceEntry = vgui.Create("MRPTextEntry", row)
	priceEntry:Dock(LEFT)
	priceEntry:SetWide(MRP.S(170))
	priceEntry:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
	priceEntry:SetIcon(eff == "gold" and "gold" or "money")
	priceEntry:SetPlaceholder(eff == "gold" and string.format("%.2f", auto / 1e6) or tostring(auto))
	if own then priceEntry:SetValue(eff == "gold" and string.format("%.2f", own / 1e6) or tostring(own)) end

	bar:SetTall(MRP.S(MRP.Space.SM) * 2 + title:GetTall() + sub:GetTall() + MRP.S(MRP.Space.XS) + MRP.S(40))
end

 
function Shop.SelectAcc(item)
	if not ui then return end
	closePalette()
	if not item or item.id ~= ui.accSel then closeAccAdjust() end
	ui.selected, ui.garment, ui.tryDessous = nil, nil, nil
	ui.extSel = nil
	ui.accSel = item and item.id or nil
	local e = item and accWorn(item.id)
	ui.accSkin = e and e.skin or 0
	for _, l in ipairs(item and ui.accLook or {}) do if l.id == item.id then ui.accSkin = l.skin end end
	if item then accLookPut(item, ui.accSkin) end
	if item and IsValid(ui.preview) then
		ui.preview:SetFraming(SLOT_FRAME["acc:" .. tostring(item.cat)] or "corps")
		 
		if item.cat == "back" then ui.preview.m_yaw = 180 end
	end
	Shop.RefreshPreview()
	buildBar()
end

 
function Shop.SelectExt(e)
	if not ui then return end
	closePalette()
	closeAccAdjust()
	ui.selected, ui.garment, ui.tryDessous, ui.accSel = nil, nil, nil, nil
	ui.extSel = e
	if e and IsValid(ui.preview) then ui.preview:SetFraming(e.frame or "corps") end
	Shop.RefreshPreview()
	buildBar()
end

local function openAccAdjust(item)
	local A = Acc()
	if not ui or not A or not A.BuildMyAdjust or not IsValid(ui.gridMid) then return end
	closeAccAdjust()

	local host = vgui.Create("MRPPanel", ui.gridMid)
	host:SetZPos(100)
	host:SetVariant("elevated")
	host:SetPadding(MRP.Space.MD)
	host:SetSize(ui.gridMid:GetSize())
	host.Think = function(self)
		if not ui or not IsValid(ui.gridMid) then return end
		local w, h = ui.gridMid:GetSize()
		if w ~= self:GetWide() or h ~= self:GetTall() then self:SetPos(0, 0) self:SetSize(w, h) end
	end
	ui.accAdjust = host

	local scroll = vgui.Create("MRPScrollPanel", host)
	scroll:Dock(FILL)
	local col = scroll:Add("MRPColumn")
	col:SetGap(MRP.Space.SM)

	A.BuildMyAdjust(col, item, {
		onLive = function(adj)
			if not ui then return end
			ui.accLive = { id = item.id, adj = adj }
			Shop.RefreshPreview()
		end,
		onClose = function()
			closeAccAdjust()
			if not ui then return end
			Shop.RefreshPreview()
			buildBar()
		end,
	})
	buildBar()
end

 
 
 

 
local function lookCount()
	if not ui or not ui.cart then return 0 end
	local n = #ui.cart + #(ui.accLook or {})
	for _ in pairs(ui.look or {}) do n = n + 1 end
	return n
end






local function outfitTotals()
	local A = Acc()
	local money, gold, goldAcc = 0, 0, 0
	for _, id in ipairs(ui.cart) do
		local it = MRP_Char.Item(id)
		local p = ui.state.prices[tostring(id)] or 0
		if it and currency(it) == "gold" then gold = gold + p else money = money + p end
	end
	for _, e in ipairs(ui.accLook or {}) do
		local item = A and A.Get(e.id)
		if item and not A.IsOwned(item.id) then
			local m = accPrice(item)
			if m then money = money + m else goldAcc = goldAcc + 1 end
		end
	end
	return money, gold, goldAcc
end

local function outfitCost()
	local money, gold = outfitTotals()
	local parts = {}
	if money > 0 then parts[#parts + 1] = MRP.Money(money) end
	if gold > 0 then parts[#parts + 1] = goldText(gold) end
	return table.concat(parts, " + "), money, gold
end









local function sendOutfit()
	local A = Acc()
	if not ui then return end
	local accBuy, accWear = {}, {}
	for _, e in ipairs(A and ui.accLook or {}) do
		local item = A.Get(e.id)
		if item and A.IsOwned(item.id) then
			accWear[#accWear + 1] = e
		elseif item and accPrice(item) and #accBuy < 15 then
			accBuy[#accBuy + 1] = e
		end
	end
	if #ui.cart + #accBuy > 0 then
		net.Start("mrp_char.BuyCart")
		net.WriteUInt(#ui.cart, 5)
		for _, id in ipairs(ui.cart) do net.WriteUInt(id, 16) end
		for _ = 1, #ui.cart do net.WriteBool(true) end
		net.WriteUInt(#accBuy, 4)
		for _, e in ipairs(accBuy) do
			MRP.Net.WriteString(e.id, A.IdMax or 48)
			net.WriteUInt(math.Clamp(e.skin or 0, 0, 63), 6)
		end
		net.SendToServer()
	end
	local d = 0.2
	for slot, id in pairs(ui.look or {}) do
		timer.Simple(d, function()
			net.Start("mrp_char.Equip") MRP.Net.WriteString(slot, 16) net.WriteUInt(id, 16) net.SendToServer()
		end)
		d = d + 0.35
	end
	local w = 0
	for _, e in ipairs(accWear) do
		timer.Simple(w, function() A.SendWear(e.id, e.skin) end)
		w = w + 0.35
	end
end






function Shop.OrgCover()
	if not ui or not ui.cart or not (MRP_Gang and MRP_Gang.OutfitCover) then return 0 end
	local A, lines = Acc(), {}
	for _, id in ipairs(ui.cart) do
		local it = MRP_Char.Item(id)
		if it then
			lines[#lines + 1] = { kind = "vet", id = id, cur = currency(it), price = ui.state.prices[tostring(id)] or 0 }
		end
	end
	for _, e in ipairs(A and ui.accLook or {}) do
		local item = A.Get(e.id)
		local m = item and not A.IsOwned(item.id) and accPrice(item)
		if m then lines[#lines + 1] = { kind = "acc", id = item.id, cur = "money", price = m } end
	end
	return MRP_Gang.OutfitCover(lines) or 0
end

local function buyOutfit()
	if not ui then return end
	local cost = outfitCost()
	local _, _, goldAcc = outfitTotals()
	local n = lookCount() - goldAcc
	local text = cost ~= ""
		and ("%d pièce%s pour %s. Tout sera porté tout de suite."):format(n, n > 1 and "s" or "", cost)
		or "Vous avez déjà toutes ces pièces : elles seront portées tout de suite."
	if goldAcc > 0 then
		text = text .. (" %s en Gold seulement se paie%s à part, depuis sa fiche.")
			:format(goldAcc > 1 and (goldAcc .. " accessoires") or "Un accessoire", goldAcc > 1 and "nt" or "")
	end
	local cover = Shop.OrgCover()
	if cover > 0 then
		text = text .. (" Le coffre de votre organisation en paie jusqu'à %s."):format(MRP.Money(cover))
	end
	MRP.Confirm(cost ~= "" and "Acheter la tenue" or "Porter la tenue", text, sendOutfit,
		{ confirmLabel = cost ~= "" and "Acheter" or "Porter", variant = "primary" })
end

 
local function outfitButton(bar)
	local cost, money, gold = outfitCost()
	local b = button(bar, cost ~= "" and ("Acheter la tenue " .. cost) or "Porter la tenue", "primary",
		gold > 0 and money == 0 and "gold" or (cost ~= "" and "money" or "check"), buyOutfit)
	b:SetEnabled((((LocalPlayer():getDarkRPVar("money") or 0)) + math.max(0, istable(MRP_Bank) and tonumber(MRP_Bank.MyBalance) or 0)) >= money - Shop.OrgCover())
	return b
end

 
local function buildAccBar(bar, item)
	local A, S = Acc(), MRP.S
	local entry = accWorn(item.id)
	local skin = ui.accSkin or 0

	local sw
	if (item.skins or 1) > 1 then
		sw = vgui.Create("MRPAccSwatches", bar)
		sw:Dock(BOTTOM)
		sw:DockMargin(0, S(MRP.Space.XS), 0, 0)
		sw:SetItem(item, skin)
		sw.OnPick = function(_, i)
			if not ui then return end
			ui.accSkin = i
			accLookPut(item, i)
			for _, c in ipairs(ui.accCards or {}) do if c.item == item then c.icon:SetSkin(i) end end
			Shop.RefreshPreview()
			buildBar()
			if buildCart then buildCart() end
		end
	end

	 
	local function buy(cur, p)
		MRP.Confirm("Acheter " .. item.name,
			("%s pour %s. Il sera à vous sur tous vos personnages, et porté tout de suite.")
				:format(item.name, cur == "gold" and goldText(p) or MRP.Money(p)),
			function() A.SendBuy(item.id, cur, p, ui and ui.accSkin or 0) end,
			{ confirmLabel = "Acheter", variant = "primary" })
	end
	 
	if lookCount() > 1 and accInLook(item.id) then
		outfitButton(bar)
		local money, gold = accPrice(item)
		if not A.IsOwned(item.id) and gold and not money then
			button(bar, goldText(gold), "secondary", "gold", function() buy("gold", gold) end)
		end
		button(bar, "Retirer de la tenue", "secondary", "minus", function() Shop.AccLookDrop(item) end)
	elseif A.IsOwned(item.id) then
		if entry and (entry.skin or 0) == skin then
			button(bar, "Retirer", "secondary", "minus", function() A.SendRemove(item.slot) end)
		elseif A.CanWearHere(item, ui.mode == "shop") then
			button(bar, entry and "Porter ce coloris" or "Porter", "primary", "check", function() A.SendWear(item.id, skin) end)
		end
	elseif ui.mode == "shop" then
		local money, gold = accPrice(item)
		if money then
			local b = button(bar, "Acheter " .. MRP.Money(money), "primary", "money", function() buy("money", money) end)
			b:SetEnabled((((LocalPlayer():getDarkRPVar("money") or 0)) + math.max(0, istable(MRP_Bank) and tonumber(MRP_Bank.MyBalance) or 0)) >= money)
		end
		if gold then
			local short = obtainButton(bar, gold)
			button(bar, goldText(gold), (money or short) and "secondary" or "primary", "gold", function() buy("gold", gold) end)
		end
	end
	 
	if A.BuildMyAdjust and not item.bonemerge and not IsValid(ui.accAdjust)
		and (A.IsOwned(item.id) or ui.mode == "shop") then
		button(bar, "Ajuster", "ghost", "settings", function() openAccAdjust(item) end)
	end

	local info = vgui.Create("Panel", bar)
	info:Dock(FILL)
	local name = vgui.Create("MRPLabel", info)
	name:Dock(TOP)
	name:SetRole("Title")
	name:SetText(item.name)
	local sub = vgui.Create("MRPLabel", info)
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	local slots = {}
	for _, s in ipairs(A.SlotsOf(item)) do slots[#slots + 1] = string.lower(A.SlotNames[s] or s) end
	local tier = A.Tiers and A.Tiers[item.tier or ""]
	sub:SetText(("%sSe porte : %s.%s%s"):format(tier and (tier.name .. ".  ") or "", table.concat(slots, " et "),
		(item.skins or 1) > 1 and ("  Coloris %d sur %d."):format(skin + 1, item.skins) or "",
		not A.IsOwned(item.id) and ui.mode == "shop" and "  À vous sur tous vos personnages." or ""))
	bar:SetTall(S(MRP.Space.SM) * 2 + name:GetTall() + sub:GetTall() + (sw and sw:GetTall() + S(MRP.Space.XS) or 0))
end

 
 
 
local function buildVitrineBar(bar, it)
	local pm = pmInfo(it.id) or {}
	if MRP_Shop and MRP_Shop.Open then
		button(bar, "Voir dans la boutique", "primary", "external", function()
			local design = it.premium
			Shop.Close()
			MRP_Shop.Open({ key = "premium:" .. tostring(design) })
		end)
	end
	local info = vgui.Create("Panel", bar)
	info:Dock(FILL)
	local name = vgui.Create("MRPLabel", info)
	name:Dock(TOP)
	name:SetRole("Title")
	name:SetText(it.name)
	local sub = vgui.Create("MRPLabel", info)
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetWrap(true) sub:SetAutoHeight(true)
	sub:SetText(("%s%s. Pas encore à vous : elle s'achète à la boutique Gold%s, une fois pour tous vos personnages, en version Homme et Femme.%s")
		:format(pm.b or "Collection premium", it.type and MRP_Char.TypeLabel[it.type] and (", " .. string.lower(MRP_Char.TypeLabel[it.type])) or "",
			pm.g and (" (" .. goldText(pm.g) .. ")") or "", pm.u and " Réservée aux joueurs Ultra." or ""))
	bar:SetTall(MRP.S(MRP.Space.SM) * 2 + name:GetTall() + sub:GetTall())
end

function buildBar()
	if not ui or not IsValid(ui.bar) then return end
	local bar = ui.bar
	bar:Clear()
	local acc = ui.scene and ui.accSel and Acc() and Acc().Get(ui.accSel)
	if acc then
		bar:SetVisible(true)
		return buildAccBar(bar, acc)
	end
	local ext = ui.extSel
	if ext and ext.cat == ui.slot and ext.Bar and not editing() and not vendoring() then
		bar:SetVisible(true)
		local ok, err = pcall(ext.Bar, bar, button)
		if not ok then ErrorNoHalt("[mrp_character] fiche " .. tostring(ext.cat) .. " : " .. tostring(err) .. "\n") end
		return
	end
	local it = MRP_Char.Item(ui.selected, editing())
	bar:SetVisible(it ~= nil)
	if not it then return end
	if editing() then return buildEditBar(bar, it) end
	if vendoring() then return buildVendorBar(bar, it) end
	if dressing() and not owned(it.id) then return buildVitrineBar(bar, it) end

	local items = { it }
	local pos = 1

	 
	 
	local under
	ui.tintTall = 0
	if isOpenTop(it) and ui.scene then
		local list = MRP_Char.ItemsFor(it.sex, "dessous")
		 
		local keep = keepsInner(it)
		local cur = ui.tryDessous or (worn(it.id) and ui.state.outfit.dessous) or nil
		if cur == 0 then cur = nil end
		local curIt = MRP_Char.Item(cur) or (not keep and MRP_Char.BaseItem(it.sex, "dessous")) or nil
		if (curIt or keep) and #list > 0 then
			under = curIt
			local usw
			if curIt then
				usw = vgui.Create("MRPCharSwatches", bar)
				usw:Dock(BOTTOM)
				usw:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
				usw.m_label = "Dessous"
				usw:Setup(curIt)
			end
			local urow = vgui.Create("Panel", bar)
			urow:Dock(BOTTOM)
			urow:SetTall(MRP.S(34))
			urow:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
			local ulab = vgui.Create("MRPLabel", urow)
			ulab:Dock(LEFT)
			ulab:SetWide(MRP.S(74))
			ulab:SetRole("Caption")
			ulab:SetColor(MRP.Color.TextMuted)
			ulab:SetText("Sous-couche")
			local combo = vgui.Create("MRPComboBox", urow)
			combo:Dock(LEFT)
			combo:SetWide(MRP.S(260))
			if keep then combo:AddChoice("D'origine", 0, curIt == nil) end
			for _, u in ipairs(list) do combo:AddChoice(u.name, u.id, curIt ~= nil and u.id == curIt.id) end
			combo.OnSelect = function(_, _, id)
				if not id then return end
				ui.tryDessous = id
				if worn(it.id) then
					net.Start("mrp_char.Equip") MRP.Net.WriteString("dessous", 16) net.WriteUInt(id, 16) net.SendToServer()
				end
				Shop.RefreshPreview()
				buildBar()
			end
			ui.tintTall = urow:GetTall() + MRP.S(MRP.Space.XS) + (usw and usw:GetTall() + MRP.S(MRP.Space.XS) or 0)
		end
	end

	 
	local sw = vgui.Create("MRPCharSwatches", bar)
	sw:Dock(BOTTOM)
	sw:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	sw:Setup(it)
	ui.tintTall = ui.tintTall + sw:GetTall() + MRP.S(MRP.Space.XS)
	 
	if tintAny(it) then
		local all = vgui.Create("MRPButton", sw)
		all:SetLabel("Tout d'origine")
		all:SetVariant("ghost")
		all:SetIcon("refresh")
		all:SetButtonSize("sm")
		all:SizeToLabel()
		all:SetTall(MRP.S(24))
		all:MRPTooltip("Remet tout le vêtement à ses couleurs d'origine")
		all.DoClick = function() resetTints(it) end
		sw.PerformLayout = function(_, w, h) all:SetPos(w - all:GetWide(), h - all:GetTall()) end
	end

	 
	local base = MRP_Char.BaseItem(it.sex, it.slot)
	if under and tintDirty(under) then
		button(bar, "Garder ce dessous", "secondary", "palette", function() sendTint(under) end)
	end
	if owned(it.id) and tintDirty(it) then
		local tp = MRP_Char.TintPrice and MRP_Char.TintPrice(it, LocalPlayer()) or 0
		local label = tp > 0 and tintAny(it) and ("Teindre " .. MRP.Money(tp)) or "Garder la couleur"
		button(bar, label, "primary", "palette", function() sendTint(it) end)
	end
	 
	if ui.mode == "shop" and lookCount() > 1 and inLook(it.id) then
		outfitButton(bar)
		button(bar, "Retirer de la tenue", "secondary", "minus", function() Shop.LookDrop(it) end)
	elseif owned(it.id) then
		if worn(it.id) then
			if MRP_Char.CanBeBare(it.sex, it.slot) or not (MRP_Char.Required[it.slot] and base and base.id == it.id) then
				button(bar, "Retirer", "secondary", "minus", function()
					net.Start("mrp_char.Equip") MRP.Net.WriteString(it.slot, 16) net.WriteUInt(0, 16) net.SendToServer()
				end)
			end
		else
			button(bar, "Porter", "primary", "check", function()
				net.Start("mrp_char.Equip") MRP.Net.WriteString(it.slot, 16) net.WriteUInt(it.id, 16) net.SendToServer()
			end)
		end
	elseif ui.mode == "shop" and price(it) and ultraOnly(it) and not isVIP() then
		local b = button(bar, "Réservé Ultra", "secondary", "lock", function() end)
		b:SetEnabled(false)
		b:MRPTooltip("Ce vêtement s'obtient avec le rang Ultra.")
	elseif ui.mode == "shop" and price(it) then
		local p = price(it)
		local gold = currency(it) == "gold"
		local short = gold and obtainButton(bar, p)
		local b = button(bar, "Acheter " .. priceText(it, p), short and "secondary" or "primary", gold and "gold" or "money", function()
			MRP.Confirm("Acheter " .. it.name,
				("%s pour %s. Il sera porté tout de suite."):format(it.name, priceText(it, p)),
				function() net.Start("mrp_char.Buy") net.WriteUInt(it.id, 16) net.WriteBool(true) net.SendToServer() end,
				{ confirmLabel = "Acheter", variant = "primary" })
		end)
		 
		if not gold then b:SetEnabled((((LocalPlayer():getDarkRPVar("money") or 0)) + math.max(0, istable(MRP_Bank) and tonumber(MRP_Bank.MyBalance) or 0)) >= p) end
	end

	 
	local info = vgui.Create("Panel", bar)
	info:Dock(FILL)
	local name = vgui.Create("MRPLabel", info)
	name:Dock(TOP)
	name:SetRole("Title")
	name:SetText(("%s   N° %d"):format(baseName(it), it.id))
	local sub = vgui.Create("MRPLabel", info)
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	ui.barBase = MRP.S(MRP.Space.SM) * 2 + name:GetTall() + sub:GetTall() + (ui.tintTall or 0)
	bar:SetTall(ui.barBase)
	local note = not owned(it.id) and ui.tints[it.id] and "  La couleur choisie sera posée à l'achat."
		or (it.slot == "dessous" and "  Visible sous un haut ouvert." or "")
	local how = ui.mode == "shop" and price(it) and not owned(it.id)
		and ((currency(it) == "gold" and "  Se paie en Gold." or "") .. (ultraOnly(it) and "  Réservé Ultra." or "")) or ""
	 
	if it.premium then
		local pm = pmInfo(it.id)
		how = (pm and pm.b and ("  " .. pm.b .. ", collection premium.") or "  Collection premium.") .. how
			.. "  À vous sur tous vos personnages, en version Homme et Femme."
	end
	sub:SetText(("%s.%s%s"):format(MRP_Char.TypeLabel[it.type] or it.type, how, note))
	if false then
		local chips = vgui.Create("MRPCharChips", info)
		chips:Dock(TOP)
		chips:SetTall(MRP.S(30))
		chips:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		chips:SetItems(items, it.id)
		 
		chips.OnResize = function(_, t) if ui then bar:SetTall(ui.barBase + MRP.S(MRP.Space.XS) + t) end end
		chips.OnPick = function(_, pick, i)
			for _, card in ipairs(ui.cards) do
				if card.g == ui.garment then card.variant = i card.shot = nil end
			end
			Shop.Select(ui.garment, pick)
		end
	end
end

 
 
 

local function wornIn(g)
	for _, it in ipairs(g.items) do if worn(it.id) then return true end end
	return false
end

 
local function obtainable(it)
	local f = ui.obtain
	if not f then return true end
	if f == "money" then return price(it) ~= nil and currency(it) == "money" and not ultraOnly(it) end
	if f == "gold" then return price(it) ~= nil and currency(it) == "gold" end
	if f == "ultra" then return ultraOnly(it) end
	if f == "premium" then return it.premium ~= nil end
	if f == "offsale" then return it.shop == false end
	if f == "creator" then return it.creator == true end
	if f == "sold" then return price(it) ~= nil end
	return true
end

 
local function inCategory(g, id)
	 
	 
	if g.cat or PM_CATS[id] then
		if not (g.cat and PM_CATS[id]) then return false end
		if id == "premium_owned" then
			for _, it in ipairs(g.items) do if owned(it.id) then return true end end
			return false
		end
		return true
	end
	return g.slot == id
end

local function matches(g)
	if g.slot == "dessous" and ui.scene then return false end
	if g.cat and not PM_CATS[ui.slot] then return false end
	local items = visibleItems(g)
	if #items == 0 then return false end
	if ui.slot == "worn" then
		if not wornIn(g) then return false end
	elseif ui.slot == "owned" then
		local any = false
		for _, it in ipairs(items) do if owned(it.id) then any = true end end
		if not any then return false end
	elseif not inCategory(g, ui.slot) then
		return false
	end
	if ui.type and g.type ~= ui.type then return false end
	local okObtain = false
	for _, it in ipairs(items) do if obtainable(it) then okObtain = true end end
	if not okObtain then return false end
	if ui.ownedOnly then
		local any = false
		for _, it in ipairs(items) do if owned(it.id) then any = true end end
		if not any then return false end
	end
	if ui.search ~= "" then
		local fold = MRP.Fold or string.lower
		if not fold(g.name):find(fold(ui.search), 1, true) then
			local hit = false
			for _, it in ipairs(items) do if tostring(it.id):find(ui.search, 1, true) then hit = true end end
			if not hit then return false end
		end
	end
	return true
end

 
local function accMatches(item)
	if not accVisible(item) then return false end
	local A = Acc()
	if ui.slot == "worn" then
		if not accWorn(item.id) then return false end
	elseif ui.slot == "owned" then
		if not A.Mine.owned[item.id] then return false end
	elseif accCatOf(ui.slot) ~= item.cat then
		return false
	end
	if ui.type then return false end
	local f = ui.obtain
	if f == "money" or f == "gold" then
		if not A.Price(item, f) then return false end
	elseif f == "ultra" then
		return false
	end
	if ui.search ~= "" then
		local fold = MRP.Fold or string.lower
		if not fold(item.name):find(fold(ui.search), 1, true) then return false end
	end
	return true
end

local function refreshGrid()
	if not ui or not IsValid(ui.grid) then return end
	local shown = 0
	for _, card in ipairs(ui.cards) do
		local ok = card.g and matches(card.g) or false
		card:SetVisible(ok)
		if ok then shown = shown + 1 end
	end
	for _, card in ipairs(ui.accCards or {}) do
		local ok = card.item and accMatches(card.item) or false
		card:SetVisible(ok)
		if ok then shown = shown + 1 end
	end
	for _, card in ipairs(ui.extCards or {}) do
		local ok = card.e ~= nil and card.e.cat == ui.slot and not ui.cartOpen
		card:SetVisible(ok)
		if ok then shown = shown + 1 end
	end
	ui.grid:InvalidateLayout(true)
	if IsValid(ui.empty) then ui.empty:SetVisible(shown == 0) end
	if IsValid(ui.launchBanner) then
		local l = istable(ui.state.premium) and ui.state.premium.launch
		local on = ui.slot == "premium" and istable(l) and true or false
		if ui.launchBanner:IsVisible() ~= on then ui.launchBanner:SetVisible(on) ui.launchBanner:InvalidateParent() end
	end
end

local function refreshRail()
	for id, row in pairs(ui.rail or {}) do
		if IsValid(row) then
			row:SetSelected(ui.slot == id and not ui.cartOpen)
			local n = 0
			for _, card in ipairs(ui.cards) do
				local g = card.g
				local here = g and (g.cat and inCategory(g, id) or (not g.cat and ((id == "worn" and wornIn(g))
					or (id == "owned" and owned(g.items[1].id)) or inCategory(g, id))))
				if here and #visibleItems(g) > 0 then n = n + 1 end
			end
			if id == "saved" then n = #(ui.state.saved or {}) end
			if extCatOf(id) then
				for _, card in ipairs(ui.extCards or {}) do if card.e and card.e.cat == id then n = n + 1 end end
			end
			row:SetMeta(n > 0 and tostring(n) or nil)
		end
	end
end

local function refreshTypes()
	if not IsValid(ui.typeCombo) then return end
	ui.typeCombo:Clear()
	ui.typeCombo:AddChoice("Tous les types", false, not ui.type)
	local seen = {}
	for _, card in ipairs(ui.cards) do
		local g = card.g
		if g and (inCategory(g, ui.slot) or (not g.cat and ui.slot == "owned" and owned(g.items[1].id))) and not seen[g.type] and #visibleItems(g) > 0 then
			seen[g.type] = true
			ui.typeCombo:AddChoice(MRP_Char.TypeLabel[g.type] or g.type, g.type, ui.type == g.type)
		end
	end
	ui.typeCombo:SetVisible(ui.slot ~= "worn" and not accCatOf(ui.slot) and not extCatOf(ui.slot))
	 
	if IsValid(ui.empty) then
		ui.empty:SetDescription(accCatOf(ui.slot) and "Aucun accessoire ne correspond. Changez de filtre ou de catégorie."
			or ui.slot == "premium_owned" and "Vous n'avez encore aucune pièce premium. Elles s'achètent dans la boutique Gold, une fois pour tous vos personnages."
			or ui.slot == "premium_all" and "La collection premium n'est pas encore en vente."
			or ui.slot == "worn" and "Vous ne portez aucun vêtement : le corps en sous-vêtements est visible."
			or ui.slot == "owned" and "Vous ne possédez encore aucun vêtement. Ils s'achètent dans les boutiques de la ville."
			or ui.mode == "shop" and "Aucun vêtement ne correspond. Changez de type, de filtre ou de catégorie."
			or "Rien dans cette catégorie.")
	end
end

 
local function buildObtain(parent, dock, wide)
	local combo = parent:Add("MRPComboBox")
	if dock then combo:Dock(dock) combo:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0) end
	combo:SetWide(wide)
	combo:AddChoice("Toutes obtentions", false, not ui.obtain)
	if staff() then combo:AddChoice("Vendus ici", "sold", ui.obtain == "sold") end
	combo:AddChoice("En argent", "money", ui.obtain == "money")
	combo:AddChoice("En Gold", "gold", ui.obtain == "gold")
	combo:AddChoice("Réservés Ultra", "ultra", ui.obtain == "ultra")
	combo:AddChoice("Collection premium", "premium", ui.obtain == "premium")
	if editing() or vendoring() then combo:AddChoice("Hors vente (exclusifs)", "offsale", ui.obtain == "offsale") end
	if editing() then combo:AddChoice("Proposés à la création", "creator", ui.obtain == "creator") end
	combo.OnSelect = function(_, _, data) ui.obtain = data or nil refreshGrid() refreshRail() end
	ui.obtainCombo = combo
	return combo
end

 
 
 

local function buildRail(parent)
	local rail = parent:Add("MRPColumn")
	rail:Dock(TOP)
	rail:SetGap(MRP.Space.XXS)
	ui.rail = {}
	local function row(id, label, icon)
		local r = rail:Add("MRPListItem")
		r:SetLabel(label)
		r:SetIcon(icon)
		r.DoClick = function()
			if MRP.Play then MRP.Play("Tab") end
			ui.slot, ui.type = id, nil
			if IsValid(ui.catTitle) then ui.catTitle:SetText(id == "worn" and "Ma tenue" or MRP_Char.SlotLabel[id]) end
			 
			if IsValid(ui.preview) then ui.preview:SetFraming(SLOT_FRAME[id] or "corps") end
			refreshRail() refreshTypes() refreshGrid()
		end
		ui.rail[id] = r
	end
	if not staff() then
		row("worn", "Ma tenue", "user")
		local div = rail:Add("MRPDivider")
		div:SetTall(MRP.S(10))
	end
	for _, slot in ipairs(MRP_Char.Slots) do row(slot, MRP_Char.SlotLabel[slot], SLOT_ICON[slot]) end
end

local function buildCenter(parent)
	local top = parent:Add("MRPRow")
	top:Dock(TOP)
	top:SetGap(MRP.Space.SM)
	top:SetAlign("between")
	top:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	ui.catTitle = top:Add("MRPLabel")
	ui.catTitle:SetRole("H2")
	ui.catTitle:SetText(MRP_Char.SlotLabel[ui.slot] or "Ma tenue")
	ui.catTitle:SetWide(MRP.S(200))
	local search = top:Add("MRPSearch")
	search:SetWide(MRP.S(240))
	search:SetPlaceholder("Nom ou numéro…")

	search.OnSearch = function(_, t) ui.search = t or "" refreshGrid() end

	




	local function filterRow()
		local r = vgui.Create("Panel", parent)
		r:Dock(TOP)
		r:SetTall(MRP.S(40))
		r:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
		r.PerformLayout = function(_, w, h)
			local kids, gap = r:GetChildren(), MRP.S(MRP.Space.SM)
			if #kids == 0 then return end
			local kw = math.floor((w - gap * (#kids - 1)) / #kids)
			for i, k in ipairs(kids) do k:SetPos((i - 1) * (kw + gap), 0) k:SetSize(kw, h) end
		end
		return r
	end

	local filters = filterRow()
	ui.typeCombo = filters:Add("MRPComboBox")
	ui.typeCombo.OnSelect = function(_, _, data) ui.type = data or nil refreshGrid() end
	buildObtain(filters, nil, MRP.S(200))
	 
	local sex = sexOf(ui.state.face)
	local sexCombo = filters:Add("MRPComboBox")
	sexCombo:AddChoice("Hommes", "m", sex == "m")
	sexCombo:AddChoice("Femmes", "f", sex == "f")
	sexCombo.OnSelect = function(_, _, data)
		if data == sex then return end
		net.Start(vendoring() and "mrp_char.VendorEditor" or "mrp_char.Editor") MRP.Net.WriteString(data, 2) net.SendToServer()
	end

	if vendoring() then
		 
		local shopRow = filterRow()
		local ultra = shopRow:Add("MRPToggle")
		ultra:SetLabel("Réservée Ultra")
		ultra:SetChecked(ui.state.shopUltra == true, true)
		ultra.OnChange = function(_, v) vendorSet({ op = "ultra", value = v and true or false }) end
		local mult = shopRow:Add("MRPComboBox")
		local cur = ui.state.mult or 1
		for _, m in ipairs({ 0.5, 0.75, 1, 1.25, 1.5, 2, 2.5, 3 }) do
			mult:AddChoice(("Prix × %s"):format(m), m, math.abs(m - cur) < 0.001)
		end
		mult.OnSelect = function(_, _, data) if data then vendorSet({ op = "mult", value = data }) end end
		if ui.state.kind ~= "zone" then
			local faceCombo = shopRow:Add("MRPComboBox")
			local names = table.GetKeys(MRP_Char.Faces) table.sort(names)
			for i, n in ipairs(names) do
				if MRP_Char.Faces[n].sex == sex then faceCombo:AddChoice(("Visage %s"):format(n:match("%d+$") or i), n, n == ui.state.face) end
			end
			faceCombo.OnSelect = function(_, _, data)
				if not data or data == ui.state.face then return end
				ui.state.face = data
				Shop.RefreshPreview()
			end
		end
	end

	 
	local bar = vgui.Create("MRPPanel", parent)
	bar:Dock(BOTTOM)
	bar:SetTall(MRP.S(110))
	bar:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	bar:SetVariant("elevated")
	bar:DockPadding(MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM), MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM))
	bar:SetVisible(false)
	ui.bar = bar

	local scroll = parent:Add("MRPScrollPanel")
	scroll:Dock(FILL)
	ui.grid = scroll:Add("MRPGrid")
	ui.grid:SetColumns(3)
	ui.grid:SetGap(MRP.Space.SM)
	ui.cards = {}
	local sex = sexOf(ui.state.face)
	for _, slot in ipairs(MRP_Char.Slots) do
		for _, g in ipairs(garmentsFor(sex, slot)) do
			local card = vgui.Create("MRPCharCard", ui.grid)
			card:SetTall(MRP.S(210))
			card:SetGarment(g)
			ui.cards[#ui.cards + 1] = card
		end
	end
	ui.empty = scroll:Add("MRPEmptyState")
	ui.empty:SetTall(MRP.S(220))
	ui.empty:SetTitle("Rien ici")
	ui.empty:SetDescription(ui.mode == "shop" and "Aucun vêtement ne correspond. Changez de type ou d'emplacement."
		or "Rien dans cet emplacement. Les vêtements s'achètent dans les boutiques de la ville.")
	ui.empty:SetIcon("bag")
	ui.empty:SetVisible(false)
end

local function buildStage(parent)
	local stage = parent:Add("MRPPanel")
	stage:Dock(FILL)
	stage:SetVariant("sunken")
	stage:SetRadius(MRP.Radius.XL)
	 
	 
	local floor, serial
	local oldPaint = stage.Paint
	stage.Paint = function(self, w, h)
		oldPaint(self, w, h)
		if serial ~= MRP.ThemeSerial then
			serial = MRP.ThemeSerial
			floor = { angle = 90, { col = MRP.Alpha(MRP.Color.Text, 0), pos = 0 }, { col = MRP.Alpha(MRP.Color.Text, 16), pos = 1 } }
		end
		local fy = math.floor(h * 0.78)
		MRP.Draw.Clip(0, 0, w, h, MRP.S(MRP.Radius.XL), MRP.Draw.GradientBox, 0, fy, w, h - fy, floor, 90)
	end
	ui.preview = vgui.Create("MRPCharPreview", stage)
	ui.preview:Dock(FILL)
	ui.preview:SetFraming(SLOT_FRAME[ui.slot] or "corps")

	local bar = vgui.Create("MRPRow", stage)
	bar:SetGap(MRP.Space.XS)
	local function viewButton(icon, fn)
		local b = bar:Add("MRPIconButton")
		b:SetIcon(icon)
		b:SetSize(MRP.S(38), MRP.S(38))
		b.DoClick = fn
	end
	viewButton("user", function() ui.preview:SetFraming("corps") end)
	viewButton("search", function() ui.preview:SetFraming(SLOT_FRAME[ui.slot] or "corps") end)
	viewButton("refresh", function() ui.preview.m_yaw = 20 end)
	 
	local dress
	if vendoring() and ui.state.kind ~= "zone" then
		dress = vgui.Create("MRPButton", stage)
		dress:SetLabel("Faire porter au vendeur")
		dress:SetVariant("primary")
		dress:SetIcon("user")
		dress:SizeToLabel()
		dress.DoClick = function()
			vendorSet({ op = "look", face = ui.state.face, outfit = (tried()) })
		end
	end
	stage.PerformLayout = function(_, w, h)
		bar:SetSize(MRP.S(38) * 3 + MRP.S(MRP.Space.XS) * 2, MRP.S(38))
		bar:SetPos(w - bar:GetWide() - MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))
		if IsValid(dress) then dress:SetPos((w - dress:GetWide()) / 2, h - dress:GetTall() - MRP.S(MRP.Space.MD)) end
	end
end

function Shop.Close()
	if ui and IsValid(ui.frame) then ui.frame:Close() end
end

local openScene, buildLaunchBanner

local function open(state)
	local mode = MODES[state.mode] and state.mode or "wardrobe"
	 
	 
	if mode == "shop" or mode == "wardrobe" or mode == "dressing" then return openScene(state, mode) end
	ui = { mode = mode, state = state, owned = {}, slot = "haut", ownedOnly = false, search = "", cart = {}, tints = {},
		obtain = state.filter == "creator" and "creator" or nil }
	for _, id in ipairs(state.owned or {}) do ui.owned[id] = true end
	cardCount = 0                           

	local f = vgui.Create("MRPFrame")
	f:SetTitle(state.title or MODES[mode].title)
	f:SetSubtitle(mode == "vendor" and state.kind == "zone"
		and "Ce que vend cette zone, dans quelle monnaie et à quel prix." or MODES[mode].subtitle)
	f:SetResponsiveSize(0.84, 0.86, 1100, 660, 1760, 1040)
	ui.frame = f
	Shop.frame = f
	local body = f.Body
	local left = vgui.Create("Panel", body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(160))
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)
	buildRail(left)
	local right = vgui.Create("Panel", body)
	right:Dock(RIGHT)
	right:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)
	body.PerformLayout = function(_, w) right:SetWide(math.floor(w * 0.32)) end
	buildStage(right)
	local center = vgui.Create("Panel", body)
	center:Dock(FILL)
	buildCenter(center)

	local state0 = ui
	f.OnClose = function()
		if ui == state0 then ui = nil end
		net.Start("mrp_char.ShopClose") net.SendToServer()
	end
	f:Open()
	refreshRail() refreshTypes() refreshGrid() buildBar()
	Shop.RefreshPreview()
end


 
 
 










local WORLD = {}
local W_FOV = 50
 
local W_FRAMES = { corps = { z = 37, h = 92 }, buste = { z = 52, h = 46 }, jambes = { z = 22, h = 60 }, pieds = { z = 7, h = 26 },
	tete = { z = 63, h = 26 } }










local STUDIO = CreateClientConVar("mrp_char_studio", "1", true, false,
	"Boutique de vêtements : essayer dans un studio, sans la carte (0 : dans la carte).", 0, 1)

 
 
local STUDIO_LIGHTS = {
	{ dir = Vector(0.75, 0.45, 0.5), col = Vector(0.95, 0.92, 0.88) },   
	{ dir = Vector(0.6, -0.7, 0.1), col = Vector(0.34, 0.36, 0.42) },    
	{ dir = Vector(-0.8, 0, 0.6), col = Vector(0.42, 0.42, 0.44) },      
}
local STUDIO_AMBIENT = 0.2
local STUDIO_AXES = {
	[BOX_FRONT] = Vector(1, 0, 0), [BOX_BACK] = Vector(-1, 0, 0),
	[BOX_LEFT] = Vector(0, 1, 0), [BOX_RIGHT] = Vector(0, -1, 0),
	[BOX_TOP] = Vector(0, 0, 1), [BOX_BOTTOM] = Vector(0, 0, -1),
}

 
local function studioLighting(camAng)
	local fwd, right, up = camAng:Forward(), camAng:Right(), camAng:Up()
	local lights = {}
	for i, l in ipairs(STUDIO_LIGHTS) do
		local d = (-fwd * l.dir.x - right * l.dir.y + up * l.dir.z):GetNormalized()
		lights[i] = { d = d, c = l.col }
	end
	render.SuppressEngineLighting(true)
	render.SetLocalModelLights({})
	for box, axis in pairs(STUDIO_AXES) do
		local r, g, b = STUDIO_AMBIENT, STUDIO_AMBIENT, STUDIO_AMBIENT
		for _, l in ipairs(lights) do
			local k = math.max(0, axis:Dot(l.d))
			r, g, b = r + l.c.x * k, g + l.c.y * k, b + l.c.z * k
		end
		render.SetModelLighting(box, r, g, b)
	end
end

 
local function studioFloor(origin)
	if not loadHalo() then return end
	local dark = not MRP.IsDark or MRP.IsDark()
	local spot = dark and (MRP.Color.Paper or MRP.Color.Text) or (MRP.Color.Ink or MRP.Color.Text)
	cam.Start3D2D(origin + Vector(0, 0, 0.3), angle_zero, 1)
		surface.SetMaterial(haloMat)
		surface.SetDrawColor(spot.r, spot.g, spot.b, dark and 24 or 16)
		surface.DrawTexturedRect(-65, -65, 130, 130)
		 
		local ink = MRP.Color.Ink
		surface.SetDrawColor(ink.r, ink.g, ink.b, dark and 150 or 60)
		surface.DrawTexturedRect(-22, -22, 44, 44)
	cam.End3D2D()
end

function WORLD:Init()
	self:SetSize(0, 0)
	self:SetMouseInputEnabled(false)
	local ply = LocalPlayer()
	self.origin = ply:GetPos()
	self.m_yaw, self.m_zoom, self.m_frame = 0, 1, "corps"
	self.studio = STUDIO:GetBool()

	if self.studio then
		 
		self.dir, self.free = Angle(0, ply:EyeAngles().y, 0):Forward(), math.huge
	else
		 
		local chest = self.origin + Vector(0, 0, 50)
		local base = ply:EyeAngles().y
		local best, bestD = nil, -1
		for _, off in ipairs({ 0, 30, -30, 60, -60, 90, -90, 135, -135, 180 }) do
			local dir = Angle(0, base + off, 0):Forward()
			local tr = util.TraceHull({ start = chest, endpos = chest + dir * 170, mins = Vector(-10, -10, -10), maxs = Vector(10, 10, 10),
				mask = MASK_SOLID, filter = function(e) return not e:IsPlayer() end })
			local d = tr.Fraction * 170
			if d > bestD then best, bestD = dir, d end
			if d >= 150 then best, bestD = dir, d break end
		end
		self.dir, self.free = best, math.max(bestD, 40)
	end

	self.hookId = "MRP_Char.Scene" .. tostring(self)
	if self.studio then
		hook.Add("RenderScene", self.hookId, function(origin, angles, fov)
			if not IsValid(self) then return end
			return self:DrawStudio(origin, angles, fov)
		end)
	end
	hook.Add("PreDrawViewModel", self.hookId, function() return true end)
	hook.Add("HUDShouldDraw", self.hookId, function() return false end)
	 
	 
	hook.Add("PrePlayerDraw", self.hookId, function(p) if p ~= LocalPlayer() then return true end end)
	hook.Add("PreDrawPlayerHands", self.hookId, function() return true end)
	self:Aim(true)
end

function WORLD:Aim(first)
	local f = W_FRAMES[self.m_frame] or W_FRAMES.corps
	local tanV = math.tan(math.rad(W_FOV / 2)) * 0.75
	local want = (f.h / 2) / tanV * self.m_zoom
	local dist = math.min(want, self.free - 8)
	 
	 
	 
	local fov = W_FOV
	if dist < want - 1 then
		tanV = (f.h / 2) * self.m_zoom / math.max(dist, 20)
		fov = math.Clamp(math.deg(math.atan(tanV / 0.75)) * 2, W_FOV, 100)
		tanV = math.tan(math.rad(fov / 2)) * 0.75
	end
	local tanH = tanV * ScrW() / ScrH()
	 
	local center = (ScrW() - (ui and ui.sideW or 0)) / 2 / ScrW()
	local shift = (0.5 - center) * 2 * dist * tanH
	local fwd = -self.dir
	local look = self.origin + Vector(0, 0, f.z)
	local pos = look + self.dir * dist + fwd:Angle():Right() * shift
	local tr = not self.studio and util.TraceLine({ start = look, endpos = pos, mask = MASK_SOLID, filter = function(e) return not e:IsPlayer() end })
	if tr and tr.Hit then
		pos = tr.HitPos - (pos - look):GetNormalized() * 6
		 
		local real = math.max(pos:Distance(look), 20)
		if real < dist - 1 then
			fov = math.Clamp(math.deg(math.atan((f.h / 2) * self.m_zoom / real / 0.75)) * 2, fov, 100)
		end
	end
	local opts = { pos = pos, ang = fwd:Angle(), fov = fov, drawviewer = false, duration = first and 0.7 or 0.35 }
	if first then MRP.Cam.Take(opts) else MRP.Cam.MoveTo(opts) end
end

function WORLD:SetFraming(name)
	name = W_FRAMES[name] and name or "corps"
	 
	 
	if name == self.m_frame and self.m_zoom == 1 then return end
	self.m_frame, self.m_zoom = name, 1
	self:Aim()
end

function WORLD:SetShowHidden(state) self.m_all = state and true or nil end

function WORLD:SetCharacter(face, outfit, tints)
	local f = MRP_Char.Faces[face]
	if not f then return end
	if not IsValid(self.ent) then
		self.ent = ClientsideModel(f.model, RENDERGROUP_OPAQUE)
		if not IsValid(self.ent) then return end
		self.ent:SetPos(self.origin)
		 
		 
		local panel = self
		self.ent.RenderOverride = function(e, flags)
			e:DrawModel(flags)
			local A, set = Acc(), IsValid(panel) and panel.accSet
			if not A or not set or not set.entries[1] then return end
			if flags and bit.band(flags, (STUDIO_SHADOWDEPTHTEXTURE or 0x40000000) + (STUDIO_SSAODEPTHTEXTURE or 0x80000000)) ~= 0 then return end
			local ok, err = pcall(A.DrawSet, e, set, true)
			if not ok then ErrorNoHalt("[mrp_character] accessoires : " .. tostring(err) .. "\n") end
		end
	end
	MRP_Char.Apply(self.ent, face, outfit, self.m_all, tints)
	 
	local cm = LocalPlayer():GetNW2Int(MRP_Char.NW_HEIGHT, 0)
	self.ent:SetModelScale(cm > 0 and MRP_Char.HeightScale(f.sex, cm) or 1, 0)
	if self.m_model ~= f.model then
		self.m_model = f.model
		local seq = self.ent:LookupSequence("idle_all_01")
		if seq and seq >= 0 then self.ent:ResetSequence(seq) end
		self.ent:SetPlaybackRate(1)
	end
end

 
function WORLD:SetAccessories(entries)
	local A = Acc()
	if A and self.accSet then A.RemoveMerged(self.accSet) end
	self.accSet = { entries = entries or {} }
end

function WORLD:Think()
	local ent = self.ent
	if not IsValid(ent) then return end
	ent:SetPos(self.origin)
	ent:SetAngles(Angle(0, self.dir:Angle().y + self.m_yaw, 0))
	ent:FrameAdvance(FrameTime())
end

 
function WORLD:DrawStudio(origin, angles, fov)
	if self.m_studioFail then return end
	local bg = MRP.Color.Base
	render.Clear(bg.r, bg.g, bg.b, 255, true, true)
	local ent = self.ent
	 
	if not IsValid(ent) then return true end

	 
	 
	local started = false
	local ok, err = pcall(function()
		cam.Start3D(origin, angles, fov, 0, 0, ScrW(), ScrH(), 2, 2000)
		started = true
		studioFloor(self.origin)
		studioLighting(angles)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
		 
		if ent.RenderOverride then ent:RenderOverride(STUDIO_RENDER) else ent:DrawModel() end
	end)
	render.SuppressEngineLighting(false)
	if started then cam.End3D() end
	if not ok then
		 
		self.m_studioFail = true
		ErrorNoHalt("[mrp_character] studio : " .. tostring(err) .. "\n")
	end
	return true
end

function WORLD:OnRemove()
	local A = Acc()
	if A and self.accSet then A.RemoveMerged(self.accSet) end
	if IsValid(self.ent) then self.ent:Remove() end
	hook.Remove("RenderScene", self.hookId)
	hook.Remove("PreDrawViewModel", self.hookId)
	hook.Remove("HUDShouldDraw", self.hookId)
	hook.Remove("PrePlayerDraw", self.hookId)
	hook.Remove("PreDrawPlayerHands", self.hookId)
	MRP.Cam.Release()
end

vgui.Register("MRPCharWorld", WORLD, "Panel")

 
local TAB = {}
function TAB:Init() self:SetText("") self:SetCursor("hand") end
function TAB:SetIcon(name) self.m_icon = name end
function TAB:SetSelected(state) self.m_selected = state end
function TAB:SetMeta() end
function TAB:SetBadge(fn) self.m_badge = fn end
function TAB:Paint(w, h)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = MRP.S(MRP.Radius.MD)
	 
	 
	if self.m_selected then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.SurfaceHover)
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
	elseif hover > 0.01 then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
	end
	local sz = math.min(w, h) * 0.52
	local col = self.m_selected and MRP.Color.Text or MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hover)
	MRP.Icon(self.m_icon or "user", (w - sz) / 2, (h - sz) / 2, sz, col)
	local n = self.m_badge and self.m_badge()
	if n and n > 0 then
		 
		local d = MRP.S(18)
		MRP.Draw.RoundedBox(w - d, 0, d, d, d / 2, MRP.Color.Primary)
		draw.SimpleText(tostring(n), MRP.Font.Caption or MRP.Font.Small, w - d / 2, d / 2, MRP.Color.TextOnBrand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end
vgui.Register("MRPCharTab", TAB, "DButton")

 
function buildCart()
	if not ui or not IsValid(ui.cartPanel) then return end
	local p = ui.cartPanel
	p:Clear()
	if not ui.cartOpen then return end
	local S, A = MRP.S, Acc()

	local foot = vgui.Create("Panel", p)
	foot:Dock(BOTTOM)
	foot:SetTall(S(44))
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)
	local _, total = outfitCost()
	local money = LocalPlayer():getDarkRPVar("money") or 0
	local count = lookCount()
	local buy = outfitButton(foot)
	buy:DockMargin(0, 0, 0, 0)
	buy:SetEnabled(count > 0 and money >= total - Shop.OrgCover())
	local cover = Shop.OrgCover()
	if cover > 0 then
		local note = vgui.Create("MRPLabel", p)
		note:Dock(BOTTOM)
		note:DockMargin(0, S(MRP.Space.SM), 0, 0)
		note:SetRole("Caption")
		note:SetWrap(true)
		note:SetAutoHeight(true)
		note:SetColor(MRP.Color.TextMuted)
		note:SetText(("Le coffre de votre organisation paie jusqu'à %s des pièces de sa tenue."):format(MRP.Money(cover)))
	end
	local see = vgui.Create("MRPButton", foot)
	see:SetLabel("Voir la tenue")
	see:SetVariant("secondary")
	see:SetIcon("user")
	see:SizeToLabel()
	see:Dock(RIGHT)
	see:DockMargin(0, 0, S(MRP.Space.SM), 0)
	see.DoClick = function()
		ui.selected, ui.garment, ui.accSel = nil, nil, nil
		ui.savedPreview = nil
		if IsValid(ui.preview) then ui.preview:SetFraming("corps") end
		Shop.RefreshPreview()
		buildBar()
	end
	local sum = vgui.Create("MRPLabel", foot)
	sum:Dock(FILL)
	sum:SetRole("Small")
	sum:SetColor(money >= total and MRP.Color.TextSoft or (MRP.Color.Danger or MRP.Color.TextSoft))
	sum:SetText(money >= total and ("Vous avez %s."):format(MRP.Money(money))
		or ("Il vous manque %s."):format(MRP.Money(total - money)))

	local title = vgui.Create("MRPLabel", p)
	title:Dock(TOP)
	title:SetRole("Title")
	title:SetText(("La tenue (%d)"):format(count))
	title:DockMargin(0, 0, 0, S(MRP.Space.SM))

	if count == 0 then
		local empty = vgui.Create("MRPEmptyState", p)
		empty:Dock(TOP)
		empty:SetTall(S(220))
		empty:SetTitle("Aucune pièce choisie")
		empty:SetDescription("Choisissez un haut, un bas, un accessoire : chacun s'ajoute à la tenue et s'essaie sur vous. Vous payez le tout en une fois.")
		empty:SetIcon("clothes_cart")
		return
	end

	local scroll = vgui.Create("MRPScrollPanel", p)
	scroll:Dock(FILL)
	local function row(label, priceLabel, priceCol, drop)
		local r = vgui.Create("MRPPanel", scroll)
		r:Dock(TOP)
		r:SetTall(S(48))
		r:DockMargin(0, 0, 0, S(MRP.Space.XS))
		r:DockPadding(S(MRP.Space.SM), 0, S(MRP.Space.XS), 0)
		local rm = vgui.Create("MRPIconButton", r)
		rm:SetIcon("close")
		rm:Dock(RIGHT)
		rm:DockMargin(S(MRP.Space.SM), S(5), 0, S(5))
		rm:SetWide(S(38))
		rm:MRPTooltip("Retirer de la tenue")
		rm.DoClick = drop
		local pr = vgui.Create("MRPLabel", r)
		pr:Dock(RIGHT)
		pr:SetRole("BodyStrong")
		if priceCol then pr:SetColor(priceCol) end
		pr:SetText(priceLabel)
		pr:SizeToContents()
		pr:SetContentAlignment(6)
		local name = vgui.Create("MRPLabel", r)
		name:Dock(FILL)
		name:SetRole("Body")
		name:SetContentAlignment(4)
		name:SetText(label)
	end
	 
	for _, slot in ipairs(MRP_Char.Slots or {}) do
		for _, id in ipairs(ui.cart) do
			local it = MRP_Char.Item(id)
			if it and it.slot == slot then
				row(("%s   N° %d"):format(it.name, it.id), priceText(it, ui.state.prices[tostring(id)] or 0), nil,
					function() Shop.LookDrop(it) end)
			end
		end
		local mine = ui.look and MRP_Char.Item(ui.look[slot])
		if mine then
			row(("%s   N° %d"):format(mine.name, mine.id), "À vous", MRP.Color.Success, function() Shop.LookDrop(mine) end)
		end
	end
	for _, e in ipairs(ui.accLook or {}) do
		local item = A and A.Get(e.id)
		if item then
			local label, col
			if A.IsOwned(item.id) then label, col = "À vous", MRP.Color.Success
			else
				local m, g = accPrice(item)
				if m then label = MRP.Money(m)
				else label, col = (g and goldText(g) or "Gold") .. ", à part", MRP.Color.Warning end
			end
			row(item.name, label, col, function() Shop.AccLookDrop(item) end)
		end
	end
end

 
 
 

local buildSaved

local function savedSend(op, value)
	net.Start("mrp_char.Saved")
	net.WriteUInt(op, 2)
	if op == 1 then MRP.Net.WriteString(value, 64) else net.WriteUInt(value, 32) end
	net.SendToServer()
end

 
local function savedSummary(outfit)
	local parts = {}
	for _, slot in ipairs(MRP_Char.Slots) do
		local it = MRP_Char.Item(outfit[slot])
		if it then parts[#parts + 1] = it.name
		elseif MRP_Char.Required[slot] then parts[#parts + 1] = string.lower(MRP_Char.SlotLabel[slot]) .. " retiré" end
	end
	return table.concat(parts, ", ")
end

function buildSaved()
	if not ui or not IsValid(ui.savedPanel) then return end
	local p = ui.savedPanel
	p:Clear()
	if ui.slot ~= "saved" then return end
	local S = MRP.S
	local list = ui.state.saved or {}
	local max = ui.state.savedMax or 12

	local title = vgui.Create("MRPLabel", p)
	title:Dock(TOP)
	title:SetRole("Title")
	title:SetText(("Tenues sauvegardées (%d / %d)"):format(#list, max))
	title:DockMargin(0, 0, 0, S(MRP.Space.XS))
	local help = vgui.Create("MRPLabel", p)
	help:Dock(TOP)
	help:SetRole("Small")
	help:SetColor(MRP.Color.TextMuted)
	help:SetWrap(true) help:SetAutoHeight(true)
	help:SetText("Enregistrez ce que vous portez maintenant sous un nom, et remettez-le quand vous voulez, ici ou dans votre garde-robe.")
	help:DockMargin(0, 0, 0, S(MRP.Space.SM))

	 
	local add = vgui.Create("Panel", p)
	add:Dock(TOP)
	add:SetTall(S(44))
	add:DockMargin(0, 0, 0, S(MRP.Space.MD))
	local save = vgui.Create("MRPButton", add)
	save:SetLabel("Enregistrer ma tenue")
	save:SetVariant("primary")
	save:SetIcon("plus")
	save:SizeToLabel()
	save:Dock(RIGHT)
	save:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	local name = vgui.Create("MRPTextEntry", add)
	name:Dock(FILL)
	name:SetPlaceholder("Nom de la tenue (ex. Soirée, Travail)")
	name:SetMaximumCharCount(24)
	local function submit()
		local v = string.Trim(name:GetValue() or "")
		if v == "" then MRP.Notify("Donnez un nom à la tenue.", "warning") return end
		savedSend(1, v)
	end
	save.DoClick = submit
	name.OnEnter = submit
	save:SetEnabled(#list < max)

	if #list == 0 then
		local empty = vgui.Create("MRPEmptyState", p)
		empty:Dock(TOP)
		empty:SetTall(S(200))
		empty:SetTitle("Aucune tenue enregistrée")
		empty:SetDescription("Habillez-vous comme vous voulez, donnez un nom, puis « Enregistrer ma tenue ».")
		empty:SetIcon("star")
		return
	end
	local scroll = vgui.Create("MRPScrollPanel", p)
	scroll:Dock(FILL)
	for _, sv in ipairs(list) do
		local row = vgui.Create("MRPPanel", scroll)
		row:Dock(TOP)
		row:SetTall(S(64))
		row:DockMargin(0, 0, 0, S(MRP.Space.XS))
		row:DockPadding(S(MRP.Space.MD), S(MRP.Space.XS), S(MRP.Space.XS), S(MRP.Space.XS))
		local del = vgui.Create("MRPIconButton", row)
		del:SetIcon("trash")
		del:Dock(RIGHT)
		del:SetWide(S(40))
		del:DockMargin(S(MRP.Space.XS), S(6), 0, S(6))
		del:MRPTooltip("Supprimer cette tenue")
		del.DoClick = function()
			MRP.Confirm("Supprimer « " .. sv.name .. " »", "La tenue enregistrée est supprimée. Vos vêtements, eux, restent à vous.",
				function() savedSend(3, sv.id) end, { confirmLabel = "Supprimer", variant = "danger" })
		end
		local over = vgui.Create("MRPIconButton", row)
		over:SetIcon("refresh")
		over:Dock(RIGHT)
		over:SetWide(S(40))
		over:DockMargin(S(MRP.Space.XS), S(6), 0, S(6))
		over:MRPTooltip("Remplacer par ce que je porte")
		over.DoClick = function()
			MRP.Confirm("Remplacer « " .. sv.name .. " »", "La tenue enregistrée devient celle que vous portez maintenant. Le nom reste.",
				function() savedSend(0, sv.id) end, { confirmLabel = "Remplacer", variant = "primary" })
		end
		local share = vgui.Create("MRPIconButton", row)
		share:SetIcon("users")
		share:Dock(RIGHT)
		share:SetWide(S(40))
		share:DockMargin(S(MRP.Space.XS), S(6), 0, S(6))
		share:MRPTooltip("Partager cette tenue avec quelqu'un")
		share.DoClick = function()
			if MRP.Play then MRP.Play("Click") end
			Shop.sharing = sv.name
			net.Start("mrp_char.Share") net.WriteUInt(0, 2) net.WriteUInt(sv.id, 32) net.SendToServer()
		end
		local wear = vgui.Create("MRPButton", row)
		wear:SetLabel("Porter")
		wear:SetVariant("primary")
		wear:SetIcon("check")
		wear:SetButtonSize("sm")
		wear:SizeToLabel()
		wear:Dock(RIGHT)
		wear:DockMargin(S(MRP.Space.SM), S(8), 0, S(8))
		wear.DoClick = function() if MRP.Play then MRP.Play("Click") end savedSend(2, sv.id) end
		local see = vgui.Create("MRPIconButton", row)
		see:SetIcon("eye")
		see:Dock(RIGHT)
		see:SetWide(S(40))
		see:DockMargin(S(MRP.Space.SM), S(6), 0, S(6))
		see:MRPTooltip("Voir cette tenue sur moi")
		see.DoClick = function()
			ui.selected, ui.garment = nil, nil
			ui.savedPreview = sv.outfit
			if IsValid(ui.preview) then ui.preview:SetFraming("corps") end
			Shop.RefreshPreview()
		end
		local text = vgui.Create("Panel", row)
		text:Dock(FILL)
		local n = vgui.Create("MRPLabel", text)
		n:Dock(TOP)
		n:SetRole("BodyStrong")
		n:SetText(sv.name)
		local d = vgui.Create("MRPLabel", text)
		d:Dock(TOP)
		d:SetRole("Caption")
		d:SetColor(MRP.Color.TextMuted)
		d:SetText(MRP.Truncate and MRP.Truncate(savedSummary(sv.outfit), MRP.Font.Caption or MRP.Font.Small, S(420)) or savedSummary(sv.outfit))
	end
end

 
local function showSaved(state)
	if IsValid(ui.gridScroll) and not ui.cartOpen then ui.gridScroll:SetVisible(not state) end
	if IsValid(ui.savedPanel) then ui.savedPanel:SetVisible(state) end
	if IsValid(ui.bar) and state then ui.bar:SetVisible(false) end
	if not state then ui.savedPreview = nil end
	buildSaved()
end

local function showCart(state)
	ui.cartOpen = state
	if state then ui.savedPreview = nil Shop.RefreshPreview() end
	 
	local saved = ui.slot == "saved"
	if IsValid(ui.gridScroll) then ui.gridScroll:SetVisible(not state and not saved) end
	if IsValid(ui.savedPanel) then ui.savedPanel:SetVisible(not state and saved) end
	if IsValid(ui.cartPanel) then ui.cartPanel:SetVisible(state) end
	if IsValid(ui.cartTab) then ui.cartTab:SetSelected(state) end
	refreshRail()
	buildCart()
end







function Shop.OrgOutfit()
	if not ui or ui.mode ~= "shop" or not ui.cart then return end
	local data = MRP_Gang and MRP_Gang.OutfitForMe and MRP_Gang.OutfitForMe()
	if not data then return MRP.Notify("Votre organisation n'a pas de tenue pour vous.", "warning") end
	local libre, away, n = data.libre or {}, 0, 0
	for _, slot in ipairs(MRP_Char.Slots) do
		local it = data[slot] and not libre[slot] and MRP_Char.Item(data[slot])
		if it then
			if owned(it.id) or sellable(it) then
				lookPut(it)
				n = n + 1
			else
				away = away + 1
			end
		end
	end
	local A = Acc()
	for slot, e in pairs(data.acc or {}) do
		local item = not libre[slot] and A and A.Get(e.id)
		if item then
			if A.IsOwned(item.id) or accVisible(item) then
				accLookPut(item, e.skin)
				n = n + 1
			else
				away = away + 1
			end
		elseif not libre[slot] then
			away = away + 1
		end
	end
	ui.selected, ui.garment, ui.accSel, ui.savedPreview = nil, nil, nil, nil
	Shop.RefreshPreview()
	buildBar()
	showCart(true)
	if lookCount() == 0 then
		MRP.Notify(n > 0 and "Vous portez déjà la tenue de votre organisation." or "Rien de cette tenue ne se trouve ici.", "info")
	end
	if away > 0 then
		MRP.Notify(("%d pièce%s de la tenue ne se vend%s pas ici."):format(away, away > 1 and "s" or "", away > 1 and "ent" or ""), "warning")
	end
end








local function launchOf() return ui and istable(ui.state.premium) and istable(ui.state.premium.launch) and ui.state.premium.launch or nil end

function buildLaunchBanner(scroll)
	local S = MRP.S
	local b = scroll:Add("Panel")
	b:SetTall(S(118))
	b:DockMargin(0, 0, 0, S(MRP.Space.SM))
	b:SetVisible(false)

	local actions = vgui.Create("Panel", b)
	local function act(label, icon, fn)
		local btn = vgui.Create("MRPButton", actions)
		btn:SetLabel(label)
		btn:SetVariant("secondary")
		btn:SetIcon(icon)
		btn:SetButtonSize("sm")
		btn:SizeToLabel()
		btn:Dock(RIGHT)
		btn:DockMargin(S(MRP.Space.XS), 0, 0, 0)
		btn.DoClick = fn
		return btn
	end
	if MRP_Shop and MRP_Shop.Open then
		act("Voir le pack", "external", function()
			local l = launchOf()
			if not l then return end
			Shop.Close()
			MRP_Shop.Open({ key = isstring(l.k) and l.k or "premium:launch" })
		end)
	end
	act("Essayer la tenue", "user", function()
		local l = launchOf()
		if not l then return end
		local o = table.Copy(ui.state.outfit or {})
		local sex = sexOf(ui.state.face)
		for _, id in ipairs(istable(l.ids) and l.ids or {}) do
			local it = MRP_Char.Item(tonumber(id))
			if it and it.sex == sex then o[it.slot] = it.id end
		end
		ui.selected, ui.garment = nil, nil
		ui.savedPreview = o
		if IsValid(ui.preview) then ui.preview:SetFraming("corps") end
		if MRP.Play then MRP.Play("Select") end
		Shop.RefreshPreview()
		buildBar()
	end)

	b.PerformLayout = function(_, w, h)
		local pad = S(MRP.Space.MD)
		actions:SetSize(w - pad * 2, S(30))
		actions:SetPos(pad, h - pad - S(30))
	end

	b.Paint = function(_, w, h)
		local l = launchOf()
		if not l then return end
		local pad, r = S(MRP.Space.MD), S(MRP.Radius.LG)
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
		MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Thin), MRP.Color.Border)
		local y = pad - S(2)
		draw.SimpleText(MRP.Upper(("Lancement : -%d %%"):format(tonumber(l.off) or 0)), MRP.Font.Label, pad, y, MRP.Color.Accent)
		y = y + MRP.S(20)
		draw.SimpleText(MRP.Truncate(tostring(l.n or "Pack de lancement"), MRP.Font.Title, w - pad * 2), MRP.Font.Title, pad, y, MRP.Color.Text)
		y = y + MRP.S(26)
		local ends = tonumber(l.e)
		local date = ends and (MRP_Char.PremiumFormatDate and MRP_Char.PremiumFormatDate(ends) or os.date("%d/%m/%Y %H:%M", ends))
		local line
		if l.ow then
			line = "Vous avez déjà toute la tenue."
		elseif isstring(l.w) and l.w ~= "" then
			line = l.w
		else
			line = ("%s au lieu de %s, à la boutique Gold%s"):format(goldText(tonumber(l.p) or 0), goldText(tonumber(l.f) or 0),
				date and (", jusqu'au " .. date) or "")
		end
		draw.SimpleText(MRP.Truncate(line, MRP.Font.Small, w - pad * 2), MRP.Font.Small, pad, y, MRP.Color.TextSoft)
	end

	return b
end

function openScene(state, mode)
	local S = MRP.S
	 
	local launch = mode == "shop" and istable(state.premium) and state.premium.launch
	local slot0 = mode == "dressing" and "premium_owned" or mode == "wardrobe" and "owned"
		or (launch and not launch.ow and "premium") or "haut"
	ui = { mode = mode, state = state, owned = {}, slot = slot0, ownedOnly = false, search = "", cart = {}, tints = {}, scene = true,
		cols = math.Clamp(tonumber(cookie.GetString("mrp_char_grid_cols", "5")) or 5, 3, 5),
		rows = math.Clamp(tonumber(cookie.GetString("mrp_char_grid_rows", "4")) or 4, 3, 4) }
	for _, id in ipairs(state.owned or {}) do ui.owned[id] = true end
	cardCount = 0

	local root = vgui.Create("EditablePanel")
	root:SetSize(ScrW(), ScrH())
	root:MakePopup()
	ui.frame, Shop.frame = root, root
	local state0 = ui
	function root:Close()
		if self.m_closing then return end
		self.m_closing = true
		if ui == state0 then ui = nil end
		net.Start("mrp_char.ShopClose") net.SendToServer()
		self:Remove()
	end
	root.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then self:Close() return true end
	end
	 
	root.OnMousePressed = function(self, code)
		if code == MOUSE_LEFT then self.m_drag = gui.MouseX() self:MouseCapture(true) end
	end
	root.OnMouseReleased = function(self) self.m_drag = nil self:MouseCapture(false) end
	root.OnMouseWheeled = function(_, delta)
		if not IsValid(ui.preview) then return end
		ui.preview.m_zoom = math.Clamp(ui.preview.m_zoom - delta * 0.08, 0.6, 1.3)
		ui.preview:Aim()
	end
	root.Think = function(self)
		if self.m_drag and ui and IsValid(ui.preview) then
			local x = gui.MouseX()
			ui.preview.m_yaw = ui.preview.m_yaw + (x - self.m_drag) * 0.5
			self.m_drag = x
		end
	end

	local margin = S(24)
	local sideW = math.Clamp(math.floor(ScrW() * 0.40), math.min(S(700), ScrW() - margin * 2), S(860))
	ui.sideW = sideW + margin * 2
	local side = vgui.Create("MRPPanel", root)
	side:SetVariant("elevated")
	side:SetRadius(MRP.Radius.XL)
	side:SetPos(ScrW() - sideW - margin, margin)
	side:SetSize(sideW, ScrH() - margin * 2)
	side:DockPadding(S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD))
	side:SetAlpha(0)
	side:AlphaTo(255, 0.25, 0.15)

	 
	 
	local imm = hook.Run("MRP_Char.Cabine", root, side, mode)
	ui.preview = IsValid(imm) and imm or vgui.Create("MRPCharWorld", root)

	







	local head = vgui.Create("Panel", side)
	head:Dock(TOP)
	head:SetTall(S(42))
	head:DockMargin(0, 0, 0, S(MRP.Space.SM))
	local function tab(parent, dock, icon, tip, fn)
		local t = vgui.Create("MRPCharTab", parent)
		t:Dock(dock)
		t:SetWide(S(42))
		t:DockMargin(dock == RIGHT and S(MRP.Space.XS) or 0, 0, dock == LEFT and S(MRP.Space.XS) or 0, 0)
		t:SetIcon(icon)
		t:MRPTooltip(tip, "bottom")
		t.DoClick = fn
		return t
	end
	tab(head, RIGHT, "close", "Fermer", function() root:Close() end)
	if mode == "shop" then
		ui.cartTab = tab(head, RIGHT, "clothes_cart", "Panier", function()
			if MRP.Play then MRP.Play("Tab") end
			showCart(not ui.cartOpen)
		end)
		ui.cartTab:SetBadge(function() return ui and lookCount() or 0 end)
		 
		if MRP_Gang and MRP_Gang.OutfitForMe and MRP_Gang.OutfitForMe() then
			tab(head, RIGHT, "users", "Tenue de mon organisation", function()
				if MRP.Play then MRP.Play("Tab") end
				Shop.OrgOutfit()
			end)
		end
	end

	local GROUPS = {
		{ id = "wardrobe", label = "Garde-robe", icon = "user", cats = {
			{ "worn", "Ce que je porte", "user" },
			{ "owned", "Mes vêtements", "bag" },
			{ "saved", "Tenues sauvegardées", "star" },
		} },
		{ id = "shop", label = mode == "shop" and "Boutique" or "Par emplacement", icon = mode == "shop" and "clothes_cart" or "layers", cats = {} },
	}
	 
	 
	local pmOwned, pmSold = false, false
	for id, pm in pairs(istable(state.premium) and state.premium.items or {}) do
		if ui.owned[tonumber(id)] then pmOwned = true end
		if (state.prices or {})[tostring(id)] then pmSold = true end
		if pm.s then pmSold = true end
	end
	if pmOwned then table.insert(GROUPS[1].cats, 3, { "premium_owned", "Mes pièces premium", "sparkle" }) end
	 
	if mode == "dressing" then
		GROUPS = {
			{ id = "dressing", label = "Dressing", icon = "sparkle", cats = {
				{ "premium_owned", "Mes pièces premium", "sparkle" },
				{ "premium_all", "Toute la collection", "eye" },
			} },
		}
	end
	for _, slot in ipairs(mode == "dressing" and {} or MRP_Char.Slots) do
		 
		if slot ~= "dessous" then table.insert(GROUPS[2].cats, { slot, MRP_Char.SlotLabel[slot], SLOT_ICON[slot] }) end
	end
	 
	if mode == "shop" and (pmSold or pmOwned or launch) then table.insert(GROUPS[2].cats, { "premium", "Premium", "sparkle" }) end
	 
	 
	local A = Acc()
	if A and mode ~= "dressing" and (mode ~= "shop" or A.Setting("in_clothes_shop", true)) then
		local first = true
		for _, c in ipairs(A.Categories) do
			for _, item in ipairs(A.List()) do
				if item.cat == c.id and accVisible(item) then
					table.insert(GROUPS[2].cats, { "acc:" .. c.id, c.name, c.icon, first })
					first = false
					break
				end
			end
		end
	end

	 
	if mode ~= "dressing" and GROUPS[2] then hook.Run("MRP_Char.ShopCats", GROUPS[2].cats, mode, sexOf(ui.state.face)) end

	local family = vgui.Create("MRPTabs", head)
	family:Dock(FILL)
	family:DockMargin(0, 0, S(MRP.Space.SM), 0)
	for _, g in ipairs(GROUPS) do family:AddTab(g.id, g.label, g.icon) end

	local sub = vgui.Create("Panel", side)
	sub:Dock(TOP)
	sub:SetTall(S(42))
	sub:DockMargin(0, 0, 0, S(MRP.Space.SM))
	ui.rail = {}
	local function cat(id, label, icon, gap)
		ui.rail[id] = tab(sub, LEFT, icon, label, function()
			if MRP.Play then MRP.Play("Tab") end
			ui.slot, ui.type = id, nil
			if ui.cartOpen then showCart(false) end
			showSaved(id == "saved")
			if IsValid(ui.preview) then ui.preview:SetFraming(SLOT_FRAME[id] or "corps") end
			refreshRail() refreshTypes() refreshGrid()
			if id ~= "saved" then buildBar() Shop.RefreshPreview() end
		end)
		if gap then ui.rail[id]:DockMargin(S(MRP.Space.LG), 0, S(MRP.Space.XS), 0) end
	end
	 
	local function showFamily(gid, pick)
		for _, t in pairs(ui.rail) do if IsValid(t) then t:Remove() end end
		ui.rail = {}
		local group = GROUPS[1]
		for _, g in ipairs(GROUPS) do if g.id == gid then group = g end end
		for _, c in ipairs(group.cats) do cat(c[1], c[2], c[3], c[4]) end
		local target = pick and ui.rail[pick] or ui.rail[group.cats[1][1]]
		if target then target:DoClick() end
	end
	family.OnTabChanged = function(_, gid) showFamily(gid) end
	 
	local startFamily = GROUPS[1].id
	for _, g in ipairs(GROUPS) do
		for _, c in ipairs(g.cats) do if c[1] == ui.slot then startFamily = g.id end end
	end
	family:SetActiveTab(startFamily, true)
	for _, g in ipairs(GROUPS) do
		if g.id == startFamily then for _, c in ipairs(g.cats) do cat(c[1], c[2], c[3], c[4]) end end
	end
	 
	 
	local filters = vgui.Create("Panel", side)
	filters:Dock(TOP)
	filters:SetTall(S(40))
	filters:DockMargin(0, 0, 0, S(MRP.Space.SM))
	ui.typeCombo = vgui.Create("MRPComboBox", filters)
	ui.typeCombo:Dock(LEFT)
	ui.typeCombo:SetWide(S(190))
	ui.typeCombo:DockMargin(0, 0, S(MRP.Space.SM), 0)
	ui.typeCombo.OnSelect = function(_, _, data) ui.type = data or nil refreshGrid() end
	if mode == "shop" then buildObtain(filters, LEFT, S(200)) end
	 
	local colsCombo = vgui.Create("MRPComboBox", filters)
	colsCombo:Dock(LEFT)
	colsCombo:SetWide(S(130))
	colsCombo:DockMargin(0, 0, S(MRP.Space.SM), 0)
	colsCombo:MRPTooltip("Taille de la grille")
	for _, r in ipairs({ 4, 3 }) do
		for _, n in ipairs({ 5, 4, 3 }) do
			colsCombo:AddChoice(("Grille %d × %d"):format(n, r), n * 10 + r, n == ui.cols and r == ui.rows)
		end
	end
	colsCombo.OnSelect = function(_, _, data)
		if not data then return end
		local n, r = math.floor(data / 10), data % 10
		if n == ui.cols and r == ui.rows then return end
		ui.cols, ui.rows = n, r
		cookie.Set("mrp_char_grid_cols", tostring(n))
		cookie.Set("mrp_char_grid_rows", tostring(r))
		if IsValid(ui.grid) then ui.grid:SetColumns(n) end
		if IsValid(ui.gridMid) then ui.gridMid.m_lastTall = nil ui.gridMid:InvalidateLayout(true) end
	end
	local search = vgui.Create("MRPSearch", filters)
	search:Dock(FILL)
	search:SetPlaceholder("Rechercher…")
	search.OnSearch = function(_, t) ui.search = t or "" refreshGrid() end

	 
	local bar = vgui.Create("MRPPanel", side)
	bar:Dock(BOTTOM)
	bar:SetTall(S(96))
	bar:DockMargin(0, S(MRP.Space.SM), 0, 0)
	bar:SetVariant("sunken")
	bar:DockPadding(S(MRP.Space.MD), S(MRP.Space.SM), S(MRP.Space.MD), S(MRP.Space.SM))
	bar:SetVisible(false)
	ui.bar = bar

	 
	local mid = vgui.Create("Panel", side)
	mid:Dock(FILL)
	local scroll = vgui.Create("MRPScrollPanel", mid)
	scroll:Dock(FILL)
	ui.gridScroll = scroll
	if mode == "shop" then ui.launchBanner = buildLaunchBanner(scroll) end
	ui.grid = scroll:Add("MRPGrid")
	ui.grid:SetColumns(ui.cols)
	ui.grid:SetGap(MRP.Space.XS)
	ui.cards = {}
	local sex = sexOf(ui.state.face)
	for _, slot in ipairs(mode == "dressing" and {} or MRP_Char.Slots) do
		for _, g in ipairs(garmentsFor(sex, slot)) do
			local card = vgui.Create("MRPCharCard", ui.grid)
			card:SetTall(S(200))
			card:SetGarment(g)
			ui.cards[#ui.cards + 1] = card
		end
	end
	 
	 
	for _, g in ipairs(premiumGarments(sex)) do
		local card = vgui.Create("MRPCharCard", ui.grid)
		card:SetTall(S(200))
		card:SetGarment(g)
		ui.cards[#ui.cards + 1] = card
	end
	ui.accCards = {}
	for _, item in ipairs(A and mode ~= "dressing" and A.List() or {}) do
		if item.model then
			local card = vgui.Create("MRPCharAccCard", ui.grid)
			card:SetTall(S(200))
			card:SetItem(item)
			ui.accCards[#ui.accCards + 1] = card
		end
	end
	ui.extCards = {}
	local extList = {}
	if mode ~= "dressing" then hook.Run("MRP_Char.ShopCards", extList, mode, sex) end
	for _, e in ipairs(extList) do
		if istable(e) and isstring(e.cat) and extCatOf(e.cat) then
			local card = vgui.Create("MRPCharExtCard", ui.grid)
			card:SetTall(S(200))
			card:SetEntry(e)
			ui.extCards[#ui.extCards + 1] = card
		end
	end
	ui.gridMid = mid
	





	local BAR_RESERVE = S(140)
	mid.PerformLayout = function(_, _, h)
		local rows = ui and ui.rows or 4
		local barH = IsValid(ui.bar) and ui.bar:IsVisible() and (ui.bar:GetTall() + S(MRP.Space.SM)) or 0
		local avail = h + barH - BAR_RESERVE
		local tall = math.floor((avail - S(MRP.Space.XS) * (rows - 1)) / rows)
		if mid.m_lastTall and math.abs(tall - mid.m_lastTall) < S(40) then return end    
		if tall < S(90) then return end
		mid.m_lastTall = tall
		for _, card in ipairs(ui and ui.cards or {}) do card:SetTall(tall) end
		for _, card in ipairs(ui and ui.accCards or {}) do card:SetTall(tall) end
		for _, card in ipairs(ui and ui.extCards or {}) do card:SetTall(tall) end
		if ui and IsValid(ui.grid) then ui.grid:InvalidateLayout(true) end
	end
	ui.empty = scroll:Add("MRPEmptyState")
	ui.empty:SetTall(S(220))
	ui.empty:SetTitle("Rien ici")
	ui.empty:SetDescription(mode == "shop" and "Aucun vêtement ne correspond. Changez de type ou de catégorie."
		or mode == "dressing" and "Vous n'avez encore aucune pièce premium. Elles s'achètent dans la boutique Gold."
		or "Rien dans cette catégorie. Les vêtements s'achètent dans les boutiques de la ville.")
	ui.empty:SetIcon(mode == "dressing" and "sparkle" or "clothes_top")
	ui.empty:SetVisible(false)
	ui.cartPanel = vgui.Create("Panel", mid)
	ui.cartPanel:Dock(FILL)
	ui.cartPanel:SetVisible(false)
	ui.savedPanel = vgui.Create("Panel", mid)
	ui.savedPanel:Dock(FILL)
	ui.savedPanel:SetVisible(false)

	refreshRail() refreshTypes() refreshGrid() buildBar()
	Shop.RefreshPreview()
end

net.Receive("mrp_char.Shop", function()
	local st = MRP.Net.ReadTable(60000)
	if not istable(st) then return end
	st.outfit = st.outfit or {}
	for k, v in pairs(st.outfit) do st.outfit[k] = tonumber(v) end
	 
	local prices = {}
	for k, v in pairs(st.prices or {}) do prices[tostring(k)] = tonumber(v) end
	st.prices = prices
	st.own, st.off = MRP_Char.TextKeys(st.own), MRP_Char.TextKeys(st.off)
	st.ownGold, st.on, st.curs = MRP_Char.TextKeys(st.ownGold), MRP_Char.TextKeys(st.on), MRP_Char.TextKeys(st.curs)
	st.golds, st.ultras = MRP_Char.TextKeys(st.golds), MRP_Char.TextKeys(st.ultras)
	 
	if istable(st.premium) then
		local items = {}
		for k, v in pairs(istable(st.premium.items) and st.premium.items or {}) do
			if istable(v) then items[tostring(k)] = v end
		end
		st.premium.items = items
		if not istable(st.premium.launch) then st.premium.launch = nil end
	else
		st.premium = nil
	end
	local tints = {}
	for id, layers in pairs(istable(st.tints) and st.tints or {}) do
		local out = {}
		for k, zones in pairs(istable(layers) and layers or {}) do
			local o = {}
			for z, c in pairs(istable(zones) and zones or {}) do o[tonumber(z)] = tonumber(c) end
			out[tonumber(k)] = o
		end
		tints[tonumber(id)] = out
	end
	st.tints = tints

	if ui and IsValid(ui.frame) and ui.mode == st.mode and sexOf(ui.state.face) == sexOf(st.face) then
		 
		ui.state = st
		ui.owned = {}
		for _, id in ipairs(st.owned or {}) do ui.owned[id] = true end
		 
		 
		for slot, id in pairs(ui.look or {}) do
			if worn(id) or not ui.owned[id] then ui.look[slot] = nil end
		end
		for i = #(ui.cart or {}), 1, -1 do
			if ui.owned[ui.cart[i]] or not st.prices[tostring(ui.cart[i])] then table.remove(ui.cart, i) end
		end
		if buildCart then buildCart() end
		ui.savedPreview = nil
		if buildSaved then buildSaved() end
		 
		 
		 
		local pending
		for id in pairs(ui.tints) do
			local it = MRP_Char.Item(id)
			if not it or not tintDirty(it) then ui.tints[id] = nil
			elseif ui.owned[id] and not pending and ui.tintAuto ~= id then pending = it end
		end
		if pending then
			ui.tintAuto = pending.id           
			timer.Simple(0.5, function() if ui and ui.owned[pending.id] and tintDirty(pending) then sendTint(pending) end end)
		end
		refreshRail() refreshTypes() refreshGrid() buildBar()
		Shop.RefreshPreview()
		return
	end
	if ui and IsValid(ui.frame) then ui.frame:Remove() end
	open(st)
end)

 
function Shop.Rebuild()
	if not ui or not IsValid(ui.frame) then return end
	local keep = { slot = ui.slot, type = ui.type, search = ui.search, ownedOnly = ui.ownedOnly, selected = ui.selected }
	local st = ui.state
	ui.frame:Remove()                      
	open(st)
	ui.slot, ui.type, ui.ownedOnly = keep.slot, keep.type, keep.ownedOnly
	if IsValid(ui.catTitle) then ui.catTitle:SetText(keep.slot == "worn" and "Ma tenue" or MRP_Char.SlotLabel[keep.slot]) end
	if IsValid(ui.preview) then ui.preview:SetFraming(SLOT_FRAME[keep.slot] or "corps") end
	refreshRail() refreshTypes() refreshGrid()
	for _, card in ipairs(ui.cards) do
		for i, it in ipairs(visibleItems(card.g)) do
			if it.id == keep.selected then card.variant = i Shop.Select(card.g, it) return end
		end
	end
end

 
net.Receive("mrp_char.Items", function()
	local t = MRP.Net.ReadTable(60000)
	MRP_Char.SetOverrides(istable(t) and t or {})
end)

hook.Add("MRP_Char.ItemsChanged", "MRP_Char.Shop", function()
	if ui and IsValid(ui.frame) then Shop.Rebuild() end
end)

 
local function accChanged()
	if not ui or not ui.scene or not IsValid(ui.frame) then return end
	 
	local A = Acc()
	for i = #(ui.accLook or {}), 1, -1 do
		local e, w = ui.accLook[i], A and accWorn(ui.accLook[i].id)
		if not A or not A.Get(e.id) or (A.IsOwned(e.id) and w and (w.skin or 0) == e.skin) then table.remove(ui.accLook, i) end
	end
	if buildCart then buildCart() end
	cardEpoch = cardEpoch + 1
	refreshGrid() buildBar()
	Shop.RefreshPreview()
end
hook.Add("MRP_Accessories.MineChanged", "MRP_Char.Shop", accChanged)
hook.Add("MRP_Accessories.WornChanged", "MRP_Char.Shop", function(ply) if ply == LocalPlayer() then accChanged() end end)
hook.Add("MRP_Accessories.CatalogChanged", "MRP_Char.Shop", function()
	local A = Acc()
	if not ui or not A then return end
	for _, card in ipairs(ui.accCards or {}) do
		local fresh = card.item and A.Get(card.item.id)
		if fresh then card:SetItem(fresh) else card.item = nil card:SetVisible(false) end
	end
	accChanged()
end)

 
net.Receive("mrp_char.ShopKick", function()
	local why = MRP.Net.ReadString(200)
	if not ui or not IsValid(ui.frame) then return end
	ui.frame:Close()
	if why ~= "" then MRP.Notify(why, "warning") end
end)

concommand.Add("mrp_garderobe", function()
	net.Start("mrp_char.Wardrobe") net.SendToServer()
end)


 
 
 
 





local shareFrame

net.Receive("mrp_char.ShareList", function()
	local t = MRP.Net.ReadTable(8000)
	if not istable(t) or not istable(t.list) then return end
	if IsValid(shareFrame) then shareFrame:Close() end
	local S = MRP.S
	local f = vgui.Create("MRPFrame")
	shareFrame = f
	f:SetTitle("Partager « " .. tostring(Shop.sharing or "tenue") .. " »")
	f:SetSubtitle("Les personnes que vous avez rencontrées, et celles qui sont tout près. Elle accepte ou refuse ; les vêtements ne sont pas donnés.")
	f:SetSize(S(520), math.min(S(600), math.floor(ScrH() * 0.8)))
	f:Center()
	f:SetDrawOnTop(true)
	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)
	if #t.list == 0 then
		local empty = vgui.Create("MRPEmptyState", scroll)
		empty:Dock(TOP)
		empty:SetTall(S(220))
		empty:SetTitle("Personne à qui la proposer")
		empty:SetDescription("Personne que vous connaissez n'est connecté, et personne n'est près de vous.")
		empty:SetIcon("users")
	end
	for _, c in ipairs(t.list) do
		local row = vgui.Create("MRPPanel", scroll)
		row:Dock(TOP)
		row:SetTall(S(60))
		row:DockMargin(0, 0, 0, S(MRP.Space.XS))
		row:DockPadding(S(MRP.Space.MD), S(MRP.Space.XS), S(MRP.Space.XS), S(MRP.Space.XS))
		local go = vgui.Create("MRPButton", row)
		go:SetLabel("Proposer")
		go:SetVariant("primary")
		go:SetIcon("check")
		go:SetButtonSize("sm")
		go:SizeToLabel()
		go:Dock(RIGHT)
		go:DockMargin(S(MRP.Space.SM), S(8), 0, S(8))
		go:SetEnabled(c.sexOk == true)
		go.DoClick = function()
			if MRP.Play then MRP.Play("Click") end
			net.Start("mrp_char.Share") net.WriteUInt(1, 2) net.WriteUInt(t.saved, 32) net.WriteUInt(c.uid, 16) net.SendToServer()
			f:Close()
		end
		local text = vgui.Create("Panel", row)
		text:Dock(FILL)
		local n = vgui.Create("MRPLabel", text)
		n:Dock(TOP)
		n:SetRole("BodyStrong")
		n:SetText(c.name or "Personne inconnue")
		if not c.name then n:SetColor(MRP.Color.TextSoft) end
		local d = vgui.Create("MRPLabel", text)
		d:Dock(TOP)
		d:SetRole("Caption")
		d:SetColor(MRP.Color.TextMuted)
		local where = (tonumber(c.dist) or 0) <= 1 and "à côté de vous" or ("à %d m"):format(tonumber(c.dist) or 0)
		d:SetText(c.sexOk and (c.name and where or (where .. ", pas encore rencontrée")) or "Ces vêtements ne lui iraient pas")
	end
	f:Open()
end)

net.Receive("mrp_char.ShareOffer", function()
	local o = MRP.Net.ReadTable(4000)
	if not istable(o) or not tonumber(o.id) then return end
	local who = isstring(o.from) and o.from or "Une personne que vous ne connaissez pas"
	local items = {}
	for _, slot in ipairs(MRP_Char.Slots) do
		local it = istable(o.outfit) and MRP_Char.Item(tonumber(o.outfit[slot]))
		if it then items[#items + 1] = it.name end
	end
	local function answer(yes)
		net.Start("mrp_char.Share") net.WriteUInt(2, 2) net.WriteUInt(o.id, 16) net.WriteBool(yes) net.SendToServer()
	end
	if MRP.Play then MRP.Play("Notify") end
	MRP.Confirm("Tenue proposée",
		("%s vous propose sa tenue « %s » (%s). Elle s'ajoutera à vos tenues sauvegardées ; les vêtements que vous n'avez pas restent à acheter.")
			:format(who, tostring(o.name), #items > 0 and table.concat(items, ", ") or "vide"),
		function() answer(true) end,
		{ confirmLabel = "Ajouter à mes tenues", cancelLabel = "Refuser", variant = "primary", onCancel = function() answer(false) end })
end)


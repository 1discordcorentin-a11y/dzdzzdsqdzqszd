-- oink.industries
-- lua source: addons/mrp_bes/lua/mrp_bes/cl_menus.lua


















local B = MRP_BES

local function S(n) return MRP.S(n) end

 
 
 

 
 
local function confiscable(class)
	local cfg = GAMEMODE.Config
	local noire = BES and BES.CONFIG and BES.CONFIG.HandCuffs and BES.CONFIG.HandCuffs.Blacklist or {}

	if table.HasValue(cfg.DefaultWeapons or {}, class) then return false end
	if (cfg.DisallowDrop or {})[class] then return false end
	if table.HasValue(noire, string.lower(class)) then return false end

	return true
end

local function nomArme(class, info)
	local swep = weapons.GetStored(class)
	local nom = (swep and swep.PrintName) or (info and info.name) or class

	return language.GetPhrase(nom)
end

function B.OuvrirFouille(cible)
	if IsValid(B.Fouille) then return end
	if not IsValid(cible) then return end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Fouille")
	f:SetSubtitle(cible:Nick() .. (cible.getDarkRPVar and (" - " .. (cible:getDarkRPVar("job") or "")) or ""))
	f:SetResponsiveSize(0.3, 0.6, 460, 420, 640, 760)
	f:Open()

	B.Fouille = f

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)

	local page = body:Add("MRPColumn")
	page:Dock(TOP)
	page:SetGap(MRP.Space.XS)

	 
	if cible.getDarkRPVar then
		local t = page:Add("MRPSectionTitle")
		t:SetText("Argent sur lui")

		local portefeuille = page:Add("MRPLabel")
		portefeuille:SetRole("H2")
		portefeuille:SetText(MRP.Money(cible:getDarkRPVar("money") or 0))
	end

	local titre = page:Add("MRPSectionTitle")
	titre:SetText("Armes")

	local n = 0
	local vide

	local function compter(delta)
		n = n + delta
		if n <= 0 and not IsValid(vide) then
			vide = page:Add("MRPPlaceholder")
			vide:SetIcon("weapon")
			vide:SetTitle("Rien à confisquer")
			vide:SetText("Aucune arme qu'on puisse lui retirer")
		end
	end

	for class, info in SortedPairs(cible.OldSWEPs or {}) do
		if confiscable(class) then
			local row = page:Add("MRPRow")
			row:SetGap(MRP.Space.XS)
			row:SetAlign("between")

			local it = row:Add("MRPListItem")
			it:SetWide(S(300))
			it:SetLabel(nomArme(class, info))
			it:SetIcon("weapon")
			if it:GetTall() > row:GetTall() then row:SetTall(it:GetTall()) end

			local b = row:Add("MRPButton")
			b:SetLabel("Confisquer")
			b:SetVariant("secondary")
			b:SizeToLabel()
			if b:GetTall() > row:GetTall() then row:SetTall(b:GetTall()) end

			b.DoClick = function()
				if not IsValid(cible) then return end

				net.Start("BES_Net_Confiscate")
					net.WriteEntity(cible)
					net.WriteString(class)
				net.SendToServer()

				 
				 
				if cible.OldSWEPs then cible.OldSWEPs[class] = nil end

				row:Remove()
				compter(-1)
				page:InvalidateLayout(true)
			end

			n = n + 1
		end
	end

	compter(0)

	timer.Simple(0, function()
		if IsValid(page) then page:InvalidateLayout(true) body:InvalidateLayout(true) end
	end)
end

local function rechargerMenottes(self)
	if SERVER then return end

	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	local cible = util.QuickTrace(ply:EyePos(), ply:GetAimVector() * 90, { ply }).Entity

	if IsValid(cible) and cible:IsPlayer() and cible:GetNWBool("BES_CUFFED", false) then
		B.OuvrirFouille(cible)
	end
end

 
 
 

local function resultatDetecteur(self, ent)
	if not IsValid(ent) then return end

	local noms = {}
	self:GetStrippableWeapons(ent, function(wep)
		noms[#noms + 1] = wep:GetPrintName() and language.GetPhrase(wep:GetPrintName()) or wep:GetClass()
	end)

	if #noms == 0 then
		MRP.Notify({ title = "Détecteur de métaux", text = ("Rien d'illégal sur %s."):format(ent:Nick()),
			kind = "success", icon = "search" })
	else
		MRP.Notify({ title = "Détecteur de métaux", text = ("%s porte : %s."):format(ent:Nick(), table.concat(noms, ", ")),
			kind = "warning", icon = "weapon", life = 8 })
	end
end

 
 
 

local LOGO = "mrp_bes/cle_logo.png"
local GRAVE = "sterling/enhanced_brand"
local logoPose = false    
local logoVoulu = nil     
local logoDemande = nil   
local poserLogo

local function texture(mat)
	if not mat or mat:IsError() then return nil end

	local tex = mat:GetTexture("$basetexture")
	if not tex or tex:IsError() then return nil end

	return tex
end

local function monogramme()
	local tex = texture(Material(LOGO, "smooth mips"))
	if not tex then return false end

	Material(GRAVE):SetTexture("$basetexture", tex)

	return true
end

 
 
 
 
function poserLogo()
	local url = B.LogoURL and B.LogoURL() or nil

	if url ~= logoVoulu then
		logoVoulu = url
		logoPose = false
	end

	if logoPose then return true end

	if not url then
		logoPose = monogramme()
		return logoPose
	end

	local etat = MRP.ImageState(url)

	if etat == "error" then
		logoPose = monogramme()
		return logoPose
	end

	local tex = texture(MRP.Image(url))

	if not tex then
		 
		 
		monogramme()

		if logoDemande ~= url then
			logoDemande = url

			MRP.Image(url, function()
				if logoVoulu ~= url then return end

				logoPose = false
				poserLogo()
			end)
		end

		return false
	end

	Material(GRAVE):SetTexture("$basetexture", tex)
	logoPose = true

	return true
end

B.PoserLogo = poserLogo

 
 
local function cleAvantDessin() poserLogo() end

 
 
 
 
local function cleRecharger() end

 
 
 

function B.PoserMenus()
	local menottes = weapons.GetStored("dsr_handcuffs")
	if menottes then menottes.Reload = rechargerMenottes end

	local detecteur = weapons.GetStored("dsr_metal_detector")
	if detecteur then
		detecteur.PrintWeapons = function(self, ent) resultatDetecteur(self, ent) end
	end

	local cles = weapons.GetStored("dsr_keys")
	if cles then
		cles.PreDrawViewModel = cleAvantDessin
		cles.Reload = cleRecharger
	end

	poserLogo()

	 
	 
	if IsValid(BES_CUFF_MENU) then BES_CUFF_MENU:Remove() end
end


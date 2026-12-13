-- oink.industries
-- lua source: addons/mrp_bes/lua/mrp_bes/sh_textes.lua









MRP_BES = MRP_BES or {}

MRP_BES.Armes = {
	dsr_keys = {
		name = "Clés",
		help = "Clic gauche : verrouiller\nClic droit : déverrouiller\n{touche:+reload} : réglages de la porte, ou animations",
	},
	dsr_lockpick = {
		name = "Crochet",
		help = "Clic gauche ou droit : crocheter une porte ou des menottes. Cliquez quand le crochet coince.",
	},
	dsr_battering_ram = {
		name = "Bélier",
		help = "Clic gauche : frapper une porte. Le coup porte le plus quand le curseur passe au centre.",
		purpose = "Enfoncer les portes.",
	},
	dsr_handcuffs = {
		name = "Menottes",
		help = "Clic gauche : menotter, puis arrêter. Clic droit : retirer les menottes. {touche:+reload} : fouiller.",
	},
	dsr_medkit = {
		name = "Trousse de soins",
		help = "Clic gauche : soigner quelqu'un. Clic droit : se soigner.",
	},
	dsr_megaphone = {
		name = "Mégaphone",
		help = "Clic gauche ou droit : allumer ou couper le mégaphone.",
		purpose = "Porter la voix plus loin.",
	},
	dsr_taser = {
		name = "Taser",
		help = "Clic gauche : neutraliser une personne.",
	},
	dsr_metal_detector = {
		name = "Détecteur de métaux",
		help = "Clic gauche : chercher des armes sur une personne.",
	},
}

local function poserNoms()
	for class, t in pairs(MRP_BES.Armes) do
		local swep = weapons.GetStored(class)

		if swep then
			swep.PrintName = MRP_BES.NomArme and MRP_BES.NomArme(class) or t.name
			swep.Instructions = (CLIENT and MRP and MRP.Keys and MRP.Keys.Fill) and MRP.Keys.Fill(t.help) or t.help
			if t.purpose then swep.Purpose = t.purpose end
		end
	end
end

 
 
 
MRP_BES.Munitions = {
	stungun = "Cartouches de taser",
}

local function poserMunitions()
	for ammo, nom in pairs(MRP_BES.Munitions) do
		if CLIENT then language.Add(ammo .. "_ammo", nom) end

		local types = GAMEMODE and GAMEMODE.AmmoTypes

		if istable(types) then
			for _, t in pairs(types) do
				if istable(t) and t.ammoType == ammo then t.name = nom end
			end
		end
	end
end

function MRP_BES.PoserTextes()
	poserNoms()
	poserMunitions()
end


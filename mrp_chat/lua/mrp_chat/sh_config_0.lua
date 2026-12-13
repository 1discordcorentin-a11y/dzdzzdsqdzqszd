-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/sh_config.lua












MRP_Chat.Config = MRP_Chat.Config or {}

local Config = MRP_Chat.Config

















Config.Modes = {
	{ id = "local",  label = "Local",     icon = "message", prefix = "",        hear = "" },
	{ id = "w",      label = "Chuchoter", icon = "mic",     prefix = "/w ",     hear = "/w",   command = "w" },
	{ id = "y",      label = "Crier",     icon = "bell",    prefix = "/y ",     hear = "/y",   command = "y" },
	{ id = "me",     label = "Action",    icon = "user",    prefix = "/me ",    hear = "/me",  command = "me" },
	{ id = "ooc",    label = "HRP",       icon = "users",   prefix = "/ooc ",   hear = "/ooc", command = "ooc" },
	{ id = "o",      label = "Organisation", icon = "flag", prefix = "/o ",     hear = "/o",   command = "o" },
	{ id = "g",     label = "Groupe",    icon = "shield",  prefix = "/g ",     hear = "/g",   command = "g" },
}

 
 
Config.HardMax = 500

 
 
 
 
 
 
 
function MRP_Chat.ModeAvailable(mode)
	if mode.command then
		if not DarkRP or not DarkRP.getChatCommand then return false end
		if DarkRP.getChatCommand(mode.command) == nil then return false end
	end

	return hook.Run("MRP_Chat.ModeAvailable", mode) ~= false
end

 
 
 

local Settings = MRP.Settings

Settings.Addon("mrp_chat", "Tchat",
	"La boîte de discussion : longueur des messages, cadence, ce qui s'y affiche.", "message")

Settings.Register("mrp_chat", {
	key = "max_len", type = "number", default = 300,
	min = 60, max = Config.HardMax, decimals = 0, suffix = " car.",
	label = "Longueur maximale d'un message",
	help = "Au-delà, la saisie s'arrête et le serveur coupe. Le tchat du jeu s'arrêtait à 126",
})

Settings.Register("mrp_chat", {
	key = "cooldown", type = "number", default = 0.6,
	min = 0.2, max = 3, decimals = 1, suffix = " s",
	label = "Délai entre deux messages",
	help = "Un joueur qui envoie plus vite est ignoré (et prévenu). Les commandes DarkRP gardent leurs propres délais",
})

Settings.Register("mrp_chat", {
	key = "join_leave", type = "bool", default = true,
	label = "Annoncer les arrivées et départs",
	help = "« X a rejoint le serveur » : le message du moteur, mis aux couleurs du tchat",
})

Settings.Register("mrp_chat", {
	key = "links", type = "bool", default = true,
	label = "Liens cliquables",
	help = "Une adresse http(s) devient un lien. Le jeu demande toujours confirmation avant d'ouvrir",
})

Settings.Register("mrp_chat", {
	key = "emojis", type = "bool", default = true,
	label = "Emojis",
	help = "« :fire: » devient une image. Liste dans mrp_content/materials/modernlyrp/emoji",
})

Settings.Register("mrp_chat", {
	key = "hear", type = "bool", default = true,
	label = "Indiquer qui vous entend",
	help = "Pendant la saisie, une ligne au-dessus du champ : personne, tout le monde, ou les noms",
})

Settings.Register("mrp_chat", {
	key = "title", type = "text", default = "Tchat", maxlen = 24,
	label = "Titre de la boîte",
	help = "Écrit en haut à gauche quand le tchat est ouvert",
})

Settings.Register("mrp_chat", {
	key = "clear_on_death", type = "bool", default = false,
	label = "Vider la saisie à la mort",
	help = "Ce qu'un joueur était en train d'écrire disparaît quand il meurt, et la boîte se ferme",
})

 
function MRP_Chat.Setting(key, default)
	local v = Settings.Get("mrp_chat", key)
	if v == nil then return default end
	return v
end

 
 
 
 
 
 
 
 

MRP.RegisterPrivilege("mrp_chat_format", "superadmin",
	"Mise en forme dans le tchat (couleurs, arc-en-ciel, secousse)")

MRP_Chat.NW_FORMAT = "mrp_chat.fmt"
MRP_Chat.NW_TYPING = "mrp_chat.typing"

function MRP_Chat.CanFormat(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool(MRP_Chat.NW_FORMAT, false)
end

 
 
 
 
 
 
 
 

local PLAYER = FindMetaTable("Player")

MRP_Chat.EngineIsTyping = MRP_Chat.EngineIsTyping or PLAYER.IsTyping

function PLAYER:IsTyping()
	if CLIENT and self == LocalPlayer() and MRP_Chat.IsOpen then
		return MRP_Chat.IsOpen()
	end

	return self:GetNW2Bool(MRP_Chat.NW_TYPING, false)
end


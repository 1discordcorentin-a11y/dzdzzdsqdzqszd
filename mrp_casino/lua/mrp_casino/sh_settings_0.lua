-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_settings.lua








local C = MRP_Casino
local ID = "mrp_casino"

MRP.Settings.Addon(ID, "Casino", "Jetons, machines à sous, blackjack et jackpot", "money")

local function reg(def) MRP.Settings.Register(ID, def) end

 
 
MRP.Settings.PoseButton(ID,
	"La caisse, les machines à sous, l'îlot, la roue, les tables (blackjack, roulette, poker) et le décor se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

MRP.RegisterPrivilege(C.Privilege, "superadmin", "Casino : poser les jeux, voir les comptes, régler le jackpot")

local function get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end








 
 
 
for _, key in ipairs({ "slot_bets", "jackpot_steps", "bj_max_hands", "roul_max_spot" }) do
	if MRP.Settings.Defs[ID] then MRP.Settings.Defs[ID][key] = nil end
	if MRP.Settings.Order[ID] then table.RemoveByValue(MRP.Settings.Order[ID], key) end
end

local MISES_DEPART = { 50, 100, 250, 500, 1000, 2500 }
local PALIERS_DEPART = { 1000000, 2000000, 3000000, 4000000, 5000000 }

 
local function lignes(montants)
	local out = {}
	for _, n in ipairs(montants) do out[#out + 1] = { key = tostring(n), actif = true } end
	return out
end

 
local function lireTexte(texte)
	local out = {}
	if not isstring(texte) then return out end
	for part in string.gmatch(texte, "[^,;]+") do
		local n = math.floor(tonumber((string.gsub(part, "%s", ""))) or 0)
		if n >= 1 then out[#out + 1] = n end
	end
	return out
end

 
local function montants(key, depart, max, plafond)
	local v = get(key, nil)
	local seen, out = {}, {}

	for _, r in ipairs(istable(v) and v or lignes(depart)) do
		local n = math.floor(tonumber(r.key) or 0)
		if r.actif ~= false and n >= 1 and n <= plafond and not seen[n] then
			seen[n] = true
			out[#out + 1] = n
		end
	end

	table.sort(out)
	while #out > max do table.remove(out) end

	return out
end

reg({
	key = "stats", type = "action",
	label = "Comptes du casino",
	help = "Ce qui a été misé et rendu par jeu, le bénéfice de la ville, le jackpot en cours.",
	button = "Ouvrir", icon = "gauge", variant = "primary",
	onClick = CLIENT and function() C.OpenAdmin() end or nil,
})

reg({
	key = "enabled", type = "bool", default = true,
	label = "Casino ouvert",
	help = "Fermé, plus aucune mise n'est acceptée. La caisse continue de rendre les jetons.",
})

reg({
	key = "music", type = "bool", default = true,
	label = "Musique de salle",
	help = "Le lounge qui monte quand on approche des jeux. Coupée ici, personne ne l'entend ; ouverte, chaque joueur garde son volume (mrp_casino_music).",
})

 
 
 
 
 
 
 

MRP.Settings.Section(ID, "staff", "Interventions du staff")

local function staff(action, write)
	net.Start("mrp_casino.Staff")
		MRP.Net.WriteString(action, 12)
		if write then write() end
	net.SendToServer()
end

reg({
	key = "admin_jackpot", type = "action",
	label = "Imposer le jackpot",
	help = "Remet le pot commun des machines au montant voulu, dans la limite du plafond du jackpot.",
	button = "Imposer…", icon = "gold", variant = "secondary",
	onClick = CLIENT and function()
		MRP.Prompt("Imposer le jackpot", "Nouveau pot, en jetons", function(n)
			staff("jackpot", function() net.WriteUInt(math.floor(n), 32) end)
		end, { numeric = true, min = 0, max = C.JackpotCap(), confirmLabel = "Imposer" })
	end or nil,
})

reg({
	key = "admin_chips", type = "action",
	label = "Corriger les jetons d'un joueur",
	help = "Choisissez un joueur connecté, puis son nouveau solde (dix changes maximaux au plus).",
	button = "Choisir…", icon = "users", variant = "secondary",
	onClick = CLIENT and function() staff("players") end or nil,
})

reg({
	key = "admin_heist_reset", type = "action",
	label = "Remettre le braquage à zéro",
	help = "Pour débloquer un braquage coincé : il s'arrête, le butin en circulation ne vaut plus rien, "
		.. "le coffre et les portes sont remis en état et la recharge effacée.",
	button = "Remettre à zéro", icon = "refresh", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Remettre le casino à zéro ?",
			"Le braquage en cours s'arrête, le casino est remis en état et la recharge effacée.",
			function() staff("heist_reset") end,
			{ confirmLabel = "Remettre à zéro", variant = "danger" })
	end or nil,
})

reg({
	key = "admin_heist_alert", type = "action",
	label = "Signaler le braquage à la police",
	help = "Déclenche l'alerte d'un braquage en cours, comme si le personnel de caisse avait donné l'alarme.",
	button = "Signaler", icon = "bell", variant = "secondary",
	onClick = CLIENT and function() staff("heist_alert") end or nil,
})

if CLIENT then
	 
	net.Receive("mrp_casino.Staff", function()
		local list = MRP.Net.ReadTable() or {}

		if #list == 0 then return MRP.Notify("Aucun joueur connecté n'a de solde au casino.", "info") end

		local choices = {}

		for i, p in ipairs(list) do
			choices[i] = { label = ("%s - %s"):format(p.name, C.Format(p.chips)), icon = "user" }
		end

		MRP.Choose("Jetons d'un joueur", choices, function(index)
			local p = list[index]

			if not p then return end

			MRP.Prompt("Jetons de " .. p.name, "Nouveau solde, en jetons", function(n)
				staff("chips", function()
					net.WriteUInt(p.uid, 32)
					net.WriteUInt(math.floor(n), 32)
				end)
			end, { numeric = true, min = 0, max = C.CashierMax() * 10, default = p.chips, confirmLabel = "Corriger" })
		end)
	end)
end

 
 
 

MRP.Settings.Section(ID, "caisse", "Caisse et garde-fous")

reg({
	key = "cashier_max", type = "number", default = 250000, min = 100, max = 5000000,
	label = "Change maximal par opération",
	help = "Plafond d'un achat ou d'un encaissement à la caisse, en jetons.",
})

reg({
	key = "daily_loss_cap", type = "number", default = 0, min = 0, max = 10000000,
	label = "Perte nette maximale par jour",
	help = "Au-delà, le personnage ne peut plus miser jusqu'au lendemain. 0 : pas de plafond.",
})

 
 
 

MRP.Settings.Section(ID, "machines", "Machines à sous")

reg({
	key = "mises_machines", type = "rows", default = lignes(MISES_DEPART), depart = true, maxrows = 8, maxkey = 7,
	label = "Mises des machines",
	help = "Une mise par ligne (8 au plus), rangées de la plus petite à la plus grande quel que soit l'ordre "
		.. "des lignes. La plus grande emporte tout le jackpot, et fixe aussi le plus gros pot permis (voir le "
		.. "plafond du jackpot). Sans aucune mise en service, les six de départ.",
	addlabel = "Ajouter une mise…",
	allowfree = true,
	keylabel = "Montant de la mise ($, de 1 à 1 000 000), puis Entrée",
	columns = {
		{ key = "actif", label = "En service", type = "bool", default = true },
	},
	migrer = function(ancien)
		local m = lireTexte(ancien("slot_bets"))
		return #m > 0 and lignes(m) or nil
	end,
})

reg({
	key = "jackpot_share", type = "number", default = 2.5, min = 0, max = 8, decimals = 1,
	label = "Part de chaque mise versée au jackpot (%)",
	help = "Avec 2,5 %, les machines rendent 93,5 % des mises au total.",
})

reg({
	key = "jackpot_seed", type = "number", default = 500000, min = 0, max = 5000000,
	label = "Mise de départ du jackpot",
	help = "Remise dans le pot à chaque fois qu'il tombe. Seul argent que le casino crée.",
})

 
 
 
 
reg({
	key = "jackpot_cap", type = "number", default = 5000000, min = 1000, max = 10000000,
	label = "Plafond du jackpot",
	help = "Arrivé là, le pot cesse de grossir et la part des mises reste à la ville. Jamais plus de 2 196 fois "
		.. "la plus grande mise (5,49 M à 2 500) : au-delà, les machines rendraient plus de 98 % des mises.",
})

 
 
 
reg({
	key = "jackpot_announce", type = "bool", default = true,
	label = "Annoncer les paliers du jackpot",
	help = "Prévient tout le serveur quand le pot atteint un palier. Une annonce par palier, de nouveau possible quand le pot est retombé dessous.",
})

reg({
	key = "paliers_jackpot", type = "rows", default = lignes(PALIERS_DEPART), depart = true, maxrows = 10, maxkey = 8,
	label = "Paliers annoncés",
	help = "Un montant du pot par ligne (10 au plus), dans n'importe quel ordre.",
	addlabel = "Ajouter un palier…",
	allowfree = true,
	keylabel = "Montant du pot ($), puis Entrée",
	columns = {
		{ key = "actif", label = "Annoncé", type = "bool", default = true },
	},
	migrer = function(ancien)
		local m = lireTexte(ancien("jackpot_steps"))
		return #m > 0 and lignes(m) or nil
	end,
})

 
 
 

MRP.Settings.Section(ID, "blackjack", "Blackjack")

reg({
	key = "bj_min", type = "number", default = 25, min = 1, max = 100000,
	label = "Blackjack : mise minimale",
})

 
reg({
	key = "bj_max", type = "number", default = 25000, min = 1, max = 100000000,
	label = "Blackjack : mise maximale",
})

reg({
	key = "bj_side_max", type = "number", default = 2500, min = 0, max = 10000000,
	label = "Blackjack : mise 21+3 maximale",
	help = "Pari annexe sur les deux premières cartes et la carte visible de la banque. 0 : pari fermé.",
})

reg({
	key = "bj_bet_time", type = "number", default = 40, min = 5, max = 120,
	label = "Blackjack : temps des mises (s)",
	help = "Décompté à partir de la première mise posée.",
})

reg({
	key = "bj_all_in_wait", type = "number", default = 8, min = 0, max = 60,
	label = "Blackjack et hold'em : délai quand tout le monde a misé (s)",
	help = "Quand chaque joueur assis a posé au moins un jeton, la donne part ce délai après le dernier jeton posé (chaque jeton le relance), sans dépasser le temps des mises. 0 : on attend toujours la fin du temps des mises.",
})

reg({
	key = "bj_turn_time", type = "number", default = 15, min = 5, max = 60,
	label = "Blackjack : temps pour jouer sa main (s)",
	help = "Écoulé, le joueur reste sur ce qu'il a.",
})

reg({
	key = "bj_split", type = "bool", default = true,
	label = "Blackjack : séparer les paires",
	help = "Une paire se sépare une fois en deux mains, contre une seconde mise égale ; chaque main reçoit aussitôt sa deuxième carte. Les As séparés ne reçoivent qu'une carte.",
})

reg({
	key = "bj_insurance_time", type = "number", default = 10, min = 0, max = 60,
	label = "Blackjack : temps pour prendre l'assurance (s)",
	help = "Quand la banque montre un As, chacun peut s'assurer (la moitié de sa mise, payée 2 contre 1 si la banque a blackjack). 0 : pas d'assurance.",
})

 
 
 

MRP.Settings.Section(ID, "roulette", "Roulette et croupier")

reg({
	key = "roul_bet_time", type = "number", default = 25, min = 10, max = 90,
	label = "Roulette : temps des mises (s)",
	help = "Sans croupier, décompté à partir de la première mise. Avec croupier, c'est lui qui annonce « rien ne va plus ».",
})

 
 
reg({
	key = "roul_max_chance", type = "number", default = 25000, min = 1, max = 10000000,
	label = "Roulette : mise maximale sur une chance simple",
	help = "Rouge, noir, pair, impair, 1-18 et 19-36.",
})

reg({
	key = "roul_max_number", type = "number", default = 10000, min = 1, max = 10000000,
	label = "Roulette : mise maximale sur un numéro",
	help = "Un numéro seul, et les mises à cheval sur plusieurs numéros (2, 3, 4 ou 6).",
})

reg({
	key = "roul_max_dozen", type = "number", default = 25000, min = 1, max = 10000000,
	label = "Roulette : mise maximale sur une douzaine ou une colonne",
})

reg({
	key = "roul_max_total", type = "number", default = 0, min = 0, max = 50000000,
	label = "Roulette : mise maximale par joueur et par tour",
	help = "Toutes cases confondues. 0 : pas de plafond, seuls ceux de chaque mise comptent.",
})

reg({
	key = "croupier_mult", type = "number", default = 2, min = 1, max = 20,
	label = "Mises hautes avec un croupier (multiplicateur)",
	help = "Les mises maximales de la table sont multipliées tant qu'un croupier la tient.",
})

reg({
	key = "croupier_idle", type = "number", default = 25, min = 5, max = 120,
	label = "Croupier : délai avant que la table reprenne seule (s)",
	help = "Si le croupier ne fait pas son geste (fermer les jeux, lancer, distribuer), la table le fait à sa place.",
})

 
 
 

MRP.Settings.Section(ID, "poker", "Poker")

reg({
	key = "poker_sb", type = "number", default = 10, min = 1, max = 100000,
	label = "Hold'em entre joueurs : petite blinde",
})

reg({
	key = "poker_bb", type = "number", default = 20, min = 2, max = 200000,
	label = "Hold'em entre joueurs : grosse blinde",
	help = "Au moins le double de la petite.",
})

reg({
	key = "poker_buyin_min", type = "number", default = 20, min = 1, max = 500,
	label = "Hold'em : cave minimale (en grosses blindes)",
})

reg({
	key = "poker_buyin_max", type = "number", default = 100, min = 1, max = 1000,
	label = "Hold'em : cave maximale (en grosses blindes)",
})

reg({
	key = "poker_turn_time", type = "number", default = 25, min = 8, max = 90,
	label = "Poker : temps de parole (s)",
	help = "Écoulé, le joueur parle s'il le peut, sinon se couche. Vaut aussi pour la décision du Casino Hold'em.",
})

reg({
	key = "holdem_min", type = "number", default = 25, min = 1, max = 100000,
	label = "Casino Hold'em : ante minimale",
})

reg({
	key = "holdem_max", type = "number", default = 10000, min = 1, max = 1000000,
	label = "Casino Hold'em : ante maximale",
})

 
 
 

MRP.Settings.Section(ID, "roue", "Roue de la fortune")

reg({
	key = "wheel_factor", type = "number", default = 1, min = 0.1, max = 100, decimals = 1,
	label = "Roue : facteur des montants imprimés",
	help = "Les cases 50 à 1000 versent leur nombre en dollars, multiplié par ce facteur.",
})

reg({
	key = "wheel_base", type = "number", default = 100, min = 0, max = 100000,
	label = "Roue : base des cases x2, x3 et x5 ($)",
})

reg({
	key = "wheel_ace", type = "number", default = 5000, min = 0, max = 1000000,
	label = "Roue : gros lot ACE ($)",
})

 
 
reg({
	key = "wheel_min_hours", type = "number", default = 1, min = 0, max = 100, decimals = 1,
	label = "Roue : temps de jeu requis (h)",
	help = "Temps de jeu total du compte avant son premier tour. 0 : ouverte dès l'arrivée.",
})

 
 
reg({
	key = "wheel_jackpot", type = "number", default = 25000, min = 0, max = 1000000,
	label = "Roue : case JACKPOT ($)",
	help = "Versé en dollars. Ne touche pas au jackpot des machines.",
})

 
 
 

 
function C.Enabled()
	if get("enabled", true) ~= true then return false end

	return not (C.Heist and C.Heist.Closed and C.Heist.Closed())
end

function C.MusicEnabled() return get("music", true) ~= false end

function C.CashierMax() return math.Clamp(math.floor(tonumber(get("cashier_max", 250000)) or 250000), 100, 5000000) end

function C.DailyLossCap() return math.Clamp(math.floor(tonumber(get("daily_loss_cap", 0)) or 0), 0, 10000000) end

 
function C.SlotBets()
	local out = montants("mises_machines", MISES_DEPART, 8, 1000000)

	if #out == 0 then out = table.Copy(MISES_DEPART) end

	return out
end

function C.JackpotShare() return math.Clamp(tonumber(get("jackpot_share", 2.5)) or 2.5, 0, 8) / 100 end

 
 
 
function C.JackpotLimit()
	local bets = C.SlotBets()
	local ratio = C.Slot and C.Slot.SafeRatio and C.Slot.SafeRatio()
	if not ratio then return 10000000 end
	return math.floor(bets[#bets] * ratio)
end

function C.JackpotSeed()
	local seed = math.Clamp(math.floor(tonumber(get("jackpot_seed", 500000)) or 500000), 0, 5000000)
	return math.min(seed, C.JackpotLimit())
end

function C.JackpotCap()
	local cap = math.Clamp(math.floor(tonumber(get("jackpot_cap", 5000000)) or 5000000), 1000, 10000000)
	return math.max(C.JackpotSeed(), math.min(cap, C.JackpotLimit()))
end

function C.JackpotAnnounce() return get("jackpot_announce", true) ~= false end

 
function C.JackpotSteps()
	return montants("paliers_jackpot", PALIERS_DEPART, 10, 100000000)
end

function C.BJMin() return math.Clamp(math.floor(tonumber(get("bj_min", 25)) or 25), 1, 100000) end

function C.BJMax() return math.max(C.BJMin(), math.Clamp(math.floor(tonumber(get("bj_max", 25000)) or 25000), 1, 100000000)) end

function C.BJSideMax() return math.Clamp(math.floor(tonumber(get("bj_side_max", 2500)) or 2500), 0, 10000000) end

function C.BJBetTime() return math.Clamp(math.floor(tonumber(get("bj_bet_time", 40)) or 40), 5, 120) end

function C.BJAllInWait() return math.Clamp(math.floor(tonumber(get("bj_all_in_wait", 8)) or 8), 0, 60) end

function C.BJTurnTime() return math.Clamp(math.floor(tonumber(get("bj_turn_time", 15)) or 15), 5, 60) end

 
function C.BJMaxHands() return get("bj_split", true) ~= false and 2 or 1 end

function C.BJInsuranceTime() return math.Clamp(math.floor(tonumber(get("bj_insurance_time", 10)) or 10), 0, 60) end

function C.RoulBetTime() return math.Clamp(math.floor(tonumber(get("roul_bet_time", 25)) or 25), 10, 90) end

local function roulMax(key, def) return math.Clamp(math.floor(tonumber(get(key, def)) or def), 1, 10000000) end

 
local CHANCES = { rouge = true, noir = true, pair = true, impair = true, manque = true, passe = true }
function C.RoulMaxKind(kind)
	if CHANCES[kind] then return roulMax("roul_max_chance", 25000) end
	if kind == "douzaine" or kind == "colonne" then return roulMax("roul_max_dozen", 25000) end
	return roulMax("roul_max_number", 10000)
end

 
function C.RoulMaxSpot()
	return math.max(C.RoulMaxKind("rouge"), C.RoulMaxKind("douzaine"), C.RoulMaxKind("plein"))
end

 
function C.RoulMaxTotal() return math.Clamp(math.floor(tonumber(get("roul_max_total", 0)) or 0), 0, 50000000) end

function C.CroupierMult() return math.Clamp(math.floor(tonumber(get("croupier_mult", 2)) or 2), 1, 20) end

function C.CroupierIdle() return math.Clamp(math.floor(tonumber(get("croupier_idle", 25)) or 25), 5, 120) end

function C.PokerBlinds()
	local sb = math.Clamp(math.floor(tonumber(get("poker_sb", 10)) or 10), 1, 100000)
	local bb = math.Clamp(math.floor(tonumber(get("poker_bb", 20)) or 20), 2, 200000)
	return sb, math.max(bb, sb * 2)
end

 
function C.PokerBuyIn()
	local _, bb = C.PokerBlinds()
	local lo = math.Clamp(math.floor(tonumber(get("poker_buyin_min", 20)) or 20), 1, 500)
	local hi = math.Clamp(math.floor(tonumber(get("poker_buyin_max", 100)) or 100), 1, 1000)
	return lo * bb, math.max(lo, hi) * bb
end

function C.PokerTurnTime() return math.Clamp(math.floor(tonumber(get("poker_turn_time", 25)) or 25), 8, 90) end

function C.HoldemMin() return math.Clamp(math.floor(tonumber(get("holdem_min", 25)) or 25), 1, 100000) end
function C.HoldemMax() return math.max(C.HoldemMin(), math.Clamp(math.floor(tonumber(get("holdem_max", 10000)) or 10000), 1, 1000000)) end

function C.WheelFactor() return math.Clamp(tonumber(get("wheel_factor", 1)) or 1, 0.1, 100) end
function C.WheelBase() return math.Clamp(math.floor(tonumber(get("wheel_base", 100)) or 100), 0, 100000) end
function C.WheelAce() return math.Clamp(math.floor(tonumber(get("wheel_ace", 5000)) or 5000), 0, 1000000) end
function C.WheelMinHours() return math.Clamp(tonumber(get("wheel_min_hours", 1)) or 1, 0, 100) end
function C.WheelJackpot() return math.Clamp(math.floor(tonumber(get("wheel_jackpot", 25000)) or 25000), 0, 1000000) end


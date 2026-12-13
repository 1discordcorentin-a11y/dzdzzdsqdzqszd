-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_heist_guide.lua












local H = MRP_Heist
local CH = MRP_Casino.Heist

if not (H and H.RegisterGuideChapter) then return end

local function money(n) return MRP.Money and MRP.Money(n) or (tostring(n) .. " $") end
local function minutes(s) return math.max(1, math.Round(s / 60)) end

 
local function count(n, word) return ("%d %s%s"):format(n, word, n > 1 and "s" or "") end

H.RegisterGuideChapter({
	id = "casino", title = "Le casino", icon = "money", order = 4,
	pages = {
		{
			image = "casino_holdup_02.jpg",
			title = "À la brutale",
			text = function()
				return ("Il faut %s dans la salle, %s en service, et un casino au calme : %d minutes " ..
					"après le dernier coup.\n\n"):format(count(CH.MinRobbers(), "braqueur"),
						count(CH.MinPolice(), "policier"), minutes(CH.Cooldown())) ..
					("Arme au poing, tenez {touche:+use} sur %s : %s lève les mains, et le casino ferme "):format(CH.Clerk().le, CH.Clerk().il) ..
					"sur-le-champ. Les tables s'arrêtent, les clients voient tout.\n\n" ..
					("Ne %s lâchez pas des yeux : %d secondes sans personne pour %s tenir en joue, et " ..
					"%s donne l'alarme : la sirène hurle et la police arrive. %s retient aussi les " ..
					"visages découverts.\n\n"):format(CH.Clerk().lo, math.Round(CH.ClerkGrace()), CH.Clerk().lo,
						CH.Clerk().il, CH.Clerk().Il) ..
					("Et s'il y avait du monde, les clients appellent la police au bout de %d secondes. " ..
					"Le compte à rebours est dans votre panneau."):format(CH.WitnessDelay())
			end,
		},
		{
			image = "casino_service_02.jpg",
			title = "En douceur",
			text = function()
				local tool = MRP_Heist.RequireCracker() and "un cracker de digicode" or "un peu de patience"

				return ("Derrière, la porte de service donne sur la salle de comptage. Son digicode cède avec %s : " ..
					"le code tombe chiffre par chiffre.\n\n"):format(tool) ..
					("Personne ne vous voit entrer. Le casino continue de tourner, %s sert ses "):format(CH.Clerk().le) ..
					"clients, la police ne sait rien.\n\n" ..
					"Ça ne dure que jusqu'au coffre : il a son propre capteur. Tout le temps gagné à " ..
					"l'entrée, vous le passerez devant la combinaison." ..
					((CH.AlertDeadline and CH.AlertDeadline() or 0) > 0
						and ("\n\nEt même sans bruit, quelqu'un finit par remarquer l'intrusion : la police est " ..
							"prévenue au plus tard %s après le début du coup. Le compte à rebours est dans votre panneau.")
							:format(MRP.FormatDuration(CH.AlertDeadline()))
						or "")
			end,
		},
		{
			image = "casino_safe_02.jpg",
			title = "La combinaison",
			text = function()
				local delay = CH.SafeAlarmDelay()

				return ("Le coffre de la salle de comptage s'ouvre à la combinaison : {touche:+use}, puis %d manches " ..
					"de trois crans, de plus en plus vifs. Pas d'outil, de l'oreille.\n\n"):format(CH.SafeRounds()) ..
					"La combinaison tient au coffre, pas à vous : à plusieurs, chacun fait avancer la " ..
					"même. Un raté ne la fait pas perdre, il fait perdre du temps.\n\n" ..
					(delay > 0 and ("Quand la porte s'ouvre, son capteur prévient la police %d secondes " ..
						"plus tard, et l'alarme hurle. Si elle sait déjà, il ne change plus rien."):format(delay)
					or "Quand la porte s'ouvre, son capteur prévient la police sur-le-champ, et l'alarme hurle.")
			end,
		},
		{
			image = "casino_cash_02.jpg",
			title = "Les liasses, et la revente",
			text = function()
				local bundles = CH.LootBundles()

				return ("Sac en main, tenez {touche:+use} sur le coffre ouvert : une liasse à la fois, %s chacune. " ..
					"Il y en a %d, %s en tout : un sac seul ne suffira peut-être pas.\n\n"):format(
						money(CH.LootValue()), bundles, money(bundles * CH.LootValue())) ..
					"Les jetons ne valent rien : ils ne se changent qu'à la caisse, et pas pour vous.\n\n" ..
					"Le receleur de la banque rachète les liasses et partage entre ceux qui sont avec " ..
					"vous. Abattu ou arrêté, le porteur perd son sac, et la police le saisit. " ..
					("Au bout de %d minutes, les billets sont signalés : ce qui n'est pas vendu ne vaut " ..
					"plus rien."):format(minutes(CH.MaxDuration()))
			end,
		},
	},
})


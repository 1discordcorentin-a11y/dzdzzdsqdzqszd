-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/sh_config.lua








local C = MRP_Casino

C.Privilege = "mrp_casino_manage"

 
 
C.Class = C.Class or {}
C.Class.Cashier   = "mrp_casino_cashier"
C.Class.Slot      = "mrp_casino_slot"
C.Class.Blackjack = "mrp_casino_blackjack"
C.Class.Roulette  = "mrp_casino_roulette"
C.Class.Island    = "mrp_casino_island"      
C.Class.Wheel     = "mrp_casino_wheel"       
C.Class.Poker     = "mrp_casino_poker"       
C.Class.Holdem    = "mrp_casino_holdem"      
C.Class.Decor     = "mrp_casino_decor"       

C.NET = {
	Wallet   = "mrp_casino.Wallet",      
	Cashier  = "mrp_casino.Cashier",     
	SlotSeat = "mrp_casino.SlotSeat",    
	SlotSpin = "mrp_casino.SlotSpin",    
	BJ       = "mrp_casino.BJ",          
	BJState  = "mrp_casino.BJState",     
	BJSeat   = "mrp_casino.BJSeat",      
	Admin    = "mrp_casino.Admin",       
	Roul     = "mrp_casino.Roul",        
	RoulState = "mrp_casino.RoulState",  
	Croupier = "mrp_casino.Croupier",    
	Announce = "mrp_casino.Announce",    
	Poker    = "mrp_casino.Poker",       
	PokerState = "mrp_casino.PokerState",  
	Holdem   = "mrp_casino.Holdem",      
	HoldemState = "mrp_casino.HoldemState",  
	Wheel    = "mrp_casino.Wheel",       
}

C.SYNC_JACKPOT = "mrp_casino.jackpot"

 
C.Reach = {
	Cashier = 110,
	Slot    = 110,
	Table   = 170,    
	Roulette = 150,   
	Wheel   = 170,    
	Croupier = 160,   
	Watch   = 900,    
}






C.Chips = {
	{ value = 100000 }, { value = 25000 },
	{ value = 5000 }, { value = 1000 }, { value = 500 }, { value = 100 },
	{ value = 25 }, { value = 5 }, { value = 1 },
}

if CLIENT and MRP.CasinoStyle then
	for _, chip in ipairs(C.Chips) do
		 
		 
		local look = MRP.CasinoStyle.Chips[chip.value] or MRP.CasinoStyle.Chips[5000]
		if look then chip.color, chip.edge = look.color, look.edge end
	end
end

 
 
function C.Breakdown(amount)
	amount = math.max(0, math.floor(tonumber(amount) or 0))
	local out = {}

	for _, chip in ipairs(C.Chips) do
		local n = math.floor(amount / chip.value)
		if n > 0 then
			out[#out + 1] = { chip = chip, count = n }
			amount = amount - n * chip.value
		end
	end

	return out
end

 
function C.Format(n)
	return MRP.Number(math.floor(tonumber(n) or 0)) .. " jetons"
end







local SND = "modernlyrp/casino/"

C.Sounds = {
	 
	 
	Button      = { SND .. "lever_ratchet_a_01.ogg", SND .. "lever_ratchet_b_01.ogg", SND .. "lever_ratchet_c_01.ogg" },
	SpinPress   = SND .. "lever_release_01.ogg",
	ReelStop    = { SND .. "reel_stop_a_01.ogg", SND .. "reel_stop_b_01.ogg", SND .. "reel_stop_c_01.ogg" },
	Win         = SND .. "win_small_01.ogg",
	BigWin      = SND .. "win_big_01.ogg",
	Jackpot     = SND .. "jackpot_01.ogg",
	Chip        = { SND .. "chip_a_01.ogg", SND .. "chip_b_01.ogg", SND .. "chip_c_01.ogg" },
	Card        = { SND .. "card_deal_a_01.ogg", SND .. "card_deal_b_01.ogg" },
	CardFlip    = SND .. "card_flip_01.ogg",
	Payout      = SND .. "chips_payout_01.ogg",
	BallBounce  = { SND .. "ball_bounce_a_01.ogg", SND .. "ball_bounce_b_01.ogg" },
	BallDrop    = SND .. "ball_drop_01.ogg",
	Bell        = SND .. "bell_01.ogg",
}

 
C.SoundLoop = { ReelSpin = SND .. "reel_spin_loop_01.wav", BallRoll = SND .. "ball_roll_loop_01.wav" }
C.Music = "sound/" .. SND .. "lounge_01.ogg"

 
C.Mat = {
	Suits   = "modernlyrp/casino/card_suits_01.png",
	 
	 
	Symbols = "modernlyrp/casino/slot_symbols_01.png",
	 
	 
	Hidden  = "modernlyrp/casino/hidden",
}


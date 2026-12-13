-- oink.industries
-- lua source: addons/mrp_casino/lua/mrp_casino/cl_music.lua


















local C = MRP_Casino

local cvar = CreateClientConVar("mrp_casino_music", "0.35", true, false,
	"Volume de la musique du casino (0 a 1, 0 la coupe)", 0, 1)

C.MusicState = C.MusicState or { vol = 0 }
local M = C.MusicState

local NEAR, FAR = 250, 900

local CLASSES = { C.Class.Slot, C.Class.Island, C.Class.Blackjack, C.Class.Roulette, C.Class.Poker, C.Class.Holdem, C.Class.Wheel, C.Class.Cashier }
local cached, cachedAt = {}, 0

local function nearestDistance()
	if RealTime() - cachedAt > 2 then
		cached = {}
		for _, class in ipairs(CLASSES) do
			for _, e in ipairs(ents.FindByClass(class)) do cached[#cached + 1] = e end
		end
		cachedAt = RealTime()
	end

	local eye = EyePos()
	local best = math.huge
	for _, e in ipairs(cached) do
		if IsValid(e) then best = math.min(best, eye:Distance(e:GetPos())) end
	end
	return best
end

local function open()
	if M.pending or (M.retryAt or 0) > RealTime() then return end
	M.pending = true

	sound.PlayFile(C.Music, "noplay noblock", function(ch)
		M.pending = false
		if not IsValid(ch) then
			M.retryAt = RealTime() + 30
			return
		end
		ch:EnableLooping(true)
		ch:SetVolume(0)
		ch:Play()
		M.ch = ch
	end)
end

local function stop()
	if IsValid(M.ch) then M.ch:Stop() end
	M.ch = nil
	M.vol = 0
end

hook.Add("Think", "MRP_Casino.Music", function()
	local want = cvar:GetFloat()
	local target = 0

	if want > 0 and (not C.MusicEnabled or C.MusicEnabled()) then
		local d = nearestDistance()
		if d < FAR then
			local k = math.Clamp((FAR - d) / (FAR - NEAR), 0, 1)
			target = want * k * k * (3 - 2 * k)    
			if (C.MusicDuckUntil or 0) > RealTime() then target = target * 0.2 end
		end
	end

	if target > 0 and not IsValid(M.ch) then open() end

	M.vol = math.Approach(M.vol, target, FrameTime() * 0.6)

	if IsValid(M.ch) then
		if M.vol <= 0 and target <= 0 then return stop() end
		M.ch:SetVolume(M.vol)
	end
end)

 
if IsValid(M.ch) then stop() end


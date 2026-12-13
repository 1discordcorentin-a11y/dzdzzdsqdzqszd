-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_hear.lua
















local T = MRP.Chat

MRP_Chat.Receivers = MRP_Chat.Receivers or {}

local R = MRP_Chat.Receivers

local function install()
	if not DarkRP then return end

	function DarkRP.addChatReceiver(prefix, text, hearFunc)
		R[string.lower(prefix)] = { text = text, fn = hearFunc }
	end

	function DarkRP.removeChatReceiver(prefix)
		R[string.lower(prefix)] = nil
	end

	 
	hook.Remove("StartChat", "DarkRP_StartFindChatReceivers")
	hook.Remove("FinishChat", "DarkRP_StopFindChatReceivers")
	hook.Remove("ChatTextChanged", "DarkRP_FindChatRecipients")

	local cfg = GAMEMODE and GAMEMODE.Config or {}

	local function within(dist)
		return function(ply)
			local d = cfg[dist] or 250
			return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < d * d
		end
	end

	DarkRP.addChatReceiver("", "parler", function(ply)
		if cfg.alltalk then return nil end
		return within("talkDistance")(ply)
	end)

	local ooc = function() return true end
	DarkRP.addChatReceiver("/ooc", "parler en HRP", ooc)
	DarkRP.addChatReceiver("//", "parler en HRP", ooc)
	DarkRP.addChatReceiver("/a", "parler en HRP", ooc)

	DarkRP.addChatReceiver("/w", "chuchoter", within("whisperDistance"))
	DarkRP.addChatReceiver("/y", "crier", within("yellDistance"))
	DarkRP.addChatReceiver("/me", "faire une action", within("meDistance"))

	DarkRP.addChatReceiver("/g", "parler à votre groupe", function(ply)
		for _, fn in pairs(GAMEMODE.DarkRPGroupChats or {}) do
			if fn(LocalPlayer()) and fn(ply) then return true end
		end

		return false
	end)

	DarkRP.addChatReceiver("/pm", "message privé", function(ply, split)
		local q = split[2]
		if not isstring(q) or q == "" then return false end

		q = string.lower(q)

		return string.find(string.lower(ply:Nick()), q, 1, true) ~= nil
			or string.find(string.lower(ply:SteamName()), q, 1, true) ~= nil
			or string.lower(ply:SteamID()) == q
	end)
end

install()

 
 
hook.Add("DarkRPFinishedLoading", "MRP_Chat.Hear", install)

 
 
 
function MRP_Chat.Hearing(text, mode)
	if not MRP_Chat.Setting("hear", true) then return nil end
	if hook.Call("HUDShouldDraw", GAMEMODE, "DarkRP_ChatReceivers") == false then return nil end

	text = text or ""

	local split = string.Explode(" ", text)
	local first = string.lower(split[1] or "")
	local cfg

	if string.sub(first, 1, 1) == "/" or string.sub(first, 1, 1) == "!" then
		 
		 
		cfg = R[first]
		if not cfg then return nil end
	else
		cfg = R[mode and mode.hear or ""] or R[""]

		 
		if mode and mode.prefix ~= "" then
			split = string.Explode(" ", mode.prefix .. text)
		end
	end

	if not cfg or not isfunction(cfg.fn) then return nil end

	local me = LocalPlayer()
	local names, others = {}, 0

	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) and ply ~= me and not ply:GetNoDraw() and not hook.Run("chatHideRecipient", ply) then
			others = others + 1

			local ok, val = pcall(cfg.fn, ply, split)

			if not ok or val == nil then return nil end
			if val == true then names[#names + 1] = ply:Nick() end
		end
	end

	if #names == 0 then
		return { text = "Personne ne vous entend " .. (cfg.text and ("- " .. cfg.text) or ""), col = T.Warning, icon = "eye" }
	end

	if #names == others then
		return { text = "Tout le monde vous entend", col = T.Join, icon = "users" }
	end

	table.sort(names)

	return {
		text = (#names == 1 and "1 personne vous entend : " or (#names .. " personnes vous entendent : "))
			.. table.concat(names, ", "),
		col = T.Soft, icon = "users",
	}
end


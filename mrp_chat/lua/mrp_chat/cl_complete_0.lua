-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_complete.lua





















local MAX = 40

local lower, sub, find = string.lower, string.sub, string.find

local function startsWith(s, prefix)
	return sub(s, 1, #prefix) == prefix
end

 
 
 

local function darkrpCommands(prefix, out)
	if not DarkRP or not DarkRP.getChatCommands then return end

	local me = LocalPlayer()

	for _, cmd in pairs(DarkRP.getChatCommands()) do
		local text = "/" .. cmd.command

		if startsWith(text, prefix) then
			local ok = true

			if isfunction(cmd.condition) then
				local s, r = pcall(cmd.condition, me)
				ok = not s or r ~= false
			end

			if ok then
				out[#out + 1] = { label = text, desc = cmd.description, icon = "chevronright", insert = text .. " " }
			end
		end
	end
end

 
local function ulxCommands()
	local list = {}

	if not ulx or not ulx.cmdsByCategory or not ULib or not ULib.ucl then return list end

	local me = LocalPlayer()

	for _, cat in pairs(ulx.cmdsByCategory) do
		for _, cmd in ipairs(cat) do
			 
			if cmd.say_cmd and (MRP.Mod and MRP.Mod.Query and MRP.Mod.Query(me, cmd.cmd)) then
				for _, say in ipairs(istable(cmd.say_cmd) and cmd.say_cmd or { cmd.say_cmd }) do
					if isstring(say) and sub(say, 1, 1) == "!" and #say > 1 then
						list[#list + 1] = { say = lower(say), cmd = cmd }
					end
				end
			end
		end
	end

	return list
end

 
local function ulxArgs(cmd)
	local out = {}

	for _, a in ipairs(cmd.args or {}) do
		if not (ULib.cmds and a.type == ULib.cmds.CallingPlayerArg) then
			out[#out + 1] = a
		end
	end

	return out
end

local function isPlayerArg(a)
	return ULib and ULib.cmds and a and (a.type == ULib.cmds.PlayerArg or a.type == ULib.cmds.PlayersArg)
end

local function players(query, from, out, prefix)
	query = lower(query or "")

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= LocalPlayer() then
			local nick = ply:Nick()

			if query == "" or find(lower(nick), query, 1, true) then
				out[#out + 1] = { label = nick, desc = team.GetName(ply:Team()), icon = "user",
					insert = (prefix or "") .. nick .. " ", from = from, col = team.GetColor(ply:Team()) }
			end
		end
	end
end

local function emojis(query, from, out)
	query = lower(query)

	 
	local starts, contains = {}, {}

	for _, name in ipairs(MRP_Chat.EmojiList) do
		if startsWith(name, query) then
			starts[#starts + 1] = name
		elseif find(name, query, 1, true) then
			contains[#contains + 1] = name
		end
	end

	for _, list in ipairs({ starts, contains }) do
		for _, name in ipairs(list) do
			out[#out + 1] = { label = ":" .. name .. ":", mat = MRP_Chat.GetEmoji(name),
				insert = ":" .. name .. ": ", from = from }
		end
	end
end

 
 
 

 
 
 
function MRP_Chat.Complete(before)
	local out = {}

	if not before or before == "" then return out end

	 
	local head = string.match(before, "^([/!][^%s]*)$")

	if head then
		head = lower(head)

		if sub(head, 1, 1) == "/" then
			darkrpCommands(head, out)
		else
			for _, c in ipairs(ulxCommands()) do
				if startsWith(c.say, head) then
					out[#out + 1] = { label = c.say, desc = c.cmd.helpStr, icon = "shield", insert = c.say .. " " }
				end
			end
		end

		table.sort(out, function(a, b) return a.label < b.label end)

		for _, s in ipairs(out) do s.from = 1 end

		while #out > MAX do table.remove(out) end

		return out
	end

	 
	local wordStart = (string.match(before, "^.*()%s") or 0) + 1
	local word = sub(before, wordStart)

	 
	 
	local say = string.match(before, "^(![^%s]+)%s")

	if say then
		say = lower(say)

		for _, c in ipairs(ulxCommands()) do
			if c.say == say then
				local args = ulxArgs(c.cmd)
				local _, spaces = string.gsub(before, "%s+", "")
				local current = args[spaces]

				local hint = {}
				for i, a in ipairs(args) do
					local h = "<" .. tostring(a.hint or "valeur") .. ">"
					hint[#hint + 1] = (i == spaces) and string.upper(h) or h
				end

				out[#out + 1] = { label = c.say .. " " .. table.concat(hint, " "), desc = c.cmd.helpStr, icon = "info", hint = true }

				if isPlayerArg(current) and not startsWith(word, "\"") then
					players(word, wordStart, out)
				end

				break
			end
		end

		if #out > 0 then
			while #out > MAX do table.remove(out) end
			return out
		end
	end

	 
	if string.match(before, "^/pm%s+[^%s]*$") then
		players(word, wordStart, out)
		return out
	end

	 
	 
	if sub(word, 1, 1) == "@" then
		players(sub(word, 2), wordStart, out)

	 
	elseif MRP_Chat.Setting("emojis", true) and string.match(word, "^:[%w_][%w_]+$") then
		emojis(sub(word, 2), wordStart, out)
	end

	while #out > MAX do table.remove(out) end

	return out
end


-- oink.industries
-- lua source: addons/mrp_chat/lua/mrp_chat/cl_parse.lua
























local T = MRP.Chat

 
 
 
 
 
 
 

local EMOJI_DIR = "materials/modernlyrp/emoji/"

MRP_Chat.Emoji = MRP_Chat.Emoji or {}       
MRP_Chat.EmojiList = MRP_Chat.EmojiList or {}

local emojiKnown = {}

function MRP_Chat.LoadEmojis()
	table.Empty(MRP_Chat.EmojiList)
	emojiKnown = {}

	for _, file_ in ipairs(file.Find(EMOJI_DIR .. "*.png", "GAME") or {}) do
		local name = string.lower(string.StripExtension(file_))

		emojiKnown[name] = true
		MRP_Chat.EmojiList[#MRP_Chat.EmojiList + 1] = name
	end

	table.sort(MRP_Chat.EmojiList)
end

 
function MRP_Chat.GetEmoji(name)
	if not emojiKnown[name] then return nil end

	local mat = MRP_Chat.Emoji[name]

	if not mat then
		mat = Material(EMOJI_DIR .. name .. ".png", "smooth mips")
		MRP_Chat.Emoji[name] = mat
	end

	return mat
end

MRP_Chat.LoadEmojis()

 
 
 

 
local URL_PATTERN = "https?://[%w%-%._~:/%?#%[%]@!%$&'%*%+,;=%%]+"

local function push(out, seg)
	 
	 
	local last = out[#out]

	if last and last.t == "text" and seg.t == "text" and not last.url and not seg.url
		and last.col == seg.col and last.fx == seg.fx and last.amp == seg.amp then
		last.s = last.s .. seg.s
		return
	end

	out[#out + 1] = seg
end

local function emitEmojis(out, text, style)
	if text == "" then return end

	if not MRP_Chat.Setting("emojis", true) then
		push(out, { t = "text", s = text, col = style.col, fx = style.fx, amp = style.amp })
		return
	end

	local pos = 1

	while true do
		local s, e, name = string.find(text, ":([%w_]+):", pos)
		if not s then break end

		local mat = MRP_Chat.GetEmoji(string.lower(name))

		if mat then
			if s > pos then
				push(out, { t = "text", s = string.sub(text, pos, s - 1), col = style.col, fx = style.fx, amp = style.amp })
			end

			out[#out + 1] = { t = "emoji", name = string.lower(name), mat = mat }
			pos = e + 1
		else
			 
			 
			push(out, { t = "text", s = string.sub(text, pos, s), col = style.col, fx = style.fx, amp = style.amp })
			pos = s + 1
		end
	end

	if pos <= #text then
		push(out, { t = "text", s = string.sub(text, pos), col = style.col, fx = style.fx, amp = style.amp })
	end
end

local function emitPlain(out, text, style)
	if text == "" then return end

	if not MRP_Chat.Setting("links", true) then
		return emitEmojis(out, text, style)
	end

	local pos = 1

	while true do
		local s, e = string.find(text, URL_PATTERN, pos)
		if not s then break end

		local url = string.sub(text, s, e)

		 
		 
		local trail = string.match(url, "[%.,;:!%?'%)]+$")

		if trail then
			url = string.sub(url, 1, #url - #trail)
			e = e - #trail
		end

		emitEmojis(out, string.sub(text, pos, s - 1), style)

		if #url > 10 and #url <= 512 then
			out[#out + 1] = { t = "text", s = url, col = T.Link, url = url }
		else
			emitEmojis(out, url, style)
		end

		pos = e + 1
	end

	emitEmojis(out, string.sub(text, pos), style)
end

 
 
 
 
 
 
 
 

local OFF = { none = true, ["0"] = true, off = true, fin = true, ["end"] = true, stop = true }

local TAGS = {}

 
TAGS.clr = function(style, arg)
	local col = arg and T.Palette[string.lower(arg)]
	if not col then return false end

	style.col, style.fx = col, nil
	return true
end

 
TAGS.rgb = function(style, arg)
	if not arg then return false end

	local r, g, b = string.match(arg, "^(%d+),(%d+),(%d+)")
	if not r then return false end

	style.col = Color(math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255))
	style.fx = nil
	return true
end

 
TAGS.rainbow = function(style, arg)
	if arg and OFF[string.lower(arg)] then
		if style.fx == "rainbow" then style.fx = nil end
		return true
	end

	style.fx, style.amp = "rainbow", nil
	return true
end

 
TAGS.shake = function(style, arg)
	local v = arg and tonumber(arg)

	if (arg and OFF[string.lower(arg)]) or v == 0 then
		if style.fx == "shake" then style.fx, style.amp = nil, nil end
		return true
	end

	if arg and not v then return false end

	style.fx, style.amp = "shake", math.Clamp(v or 0.5, 0.1, 1)
	return true
end

 
TAGS.reset = function(style, _, base)
	style.col, style.fx, style.amp = base, nil, nil
	return true
end

MRP_Chat.Tags = TAGS

local function emitRich(out, text, style)
	local base = style.col
	local pos = 1

	while true do
		local s, e, inner = string.find(text, "<([%w_]+:?[^<>]-)>", pos)
		if not s then break end

		 
		local escaped = s > 1 and string.sub(text, s - 1, s - 1) == "\\"

		local name, arg = string.match(inner, "^([%w_]+):?(.*)$")
		local fn = name and TAGS[string.lower(name)]

		if escaped then
			emitPlain(out, string.sub(text, pos, s - 2), style)
			emitPlain(out, string.sub(text, s, e), style)
		else
			emitPlain(out, string.sub(text, pos, s - 1), style)

			if not (fn and fn(style, arg ~= "" and arg or nil, base)) then
				emitPlain(out, string.sub(text, s, e), style)
			end
		end

		pos = e + 1
	end

	emitPlain(out, string.sub(text, pos), style)
end

 
 
 

local function lowerPlain(s)
	return string.lower(s or "")
end

 
 
 
local function mentions(body)
	local me = LocalPlayer()
	if not IsValid(me) or not body or body == "" then return false end

	local hay = " " .. lowerPlain(body) .. " "

	for _, name in ipairs({ me:Nick(), me.SteamName and me:SteamName() or nil }) do
		name = lowerPlain(name)

		if #name >= 3 then
			local s, e = string.find(hay, name, 1, true)

			while s do
				local before = string.sub(hay, s - 1, s - 1)
				local after = string.sub(hay, e + 1, e + 1)

				 
				 
				if not string.find(before, "[%w\128-\255]") and not string.find(after, "[%w\128-\255]") then
					return true
				end

				s, e = string.find(hay, name, e + 1, true)
			end
		end
	end

	return false
end

 
local function HRPPrefix()
	local phrase = DarkRP and DarkRP.getPhrase and DarkRP.getPhrase("ooc")
	return isstring(phrase) and phrase ~= "" and ("(" .. phrase .. ") ") or nil
end

 
 
 

 
 
 
 
 
 
function MRP_Chat.Build(args, opts)
	opts = opts or {}

	local ctx = opts.ctx
	local out = {}
	local style = { col = T.Text }
	local bodyDone = false
	local isMention = false

	local rich = ctx and IsValid(ctx.ply) and MRP_Chat.CanFormat(ctx.ply)

	for i = 1, #args do
		local v = args[i]

		if IsColor(v) or (istable(v) and isnumber(v.r) and isnumber(v.g) and isnumber(v.b)) then
			style = { col = Color(v.r, v.g, v.b, 255) }

		elseif isstring(v) then
			if opts.localize and string.sub(v, 1, 1) == "#" and not string.find(v, "%s") then
				v = language.GetPhrase(string.sub(v, 2))
			end

			local body = (not bodyDone) and ctx and ctx.text

			 
			 
			local at = body and body ~= "" and #v >= #body
				and string.sub(v, -#body) == body and (#v - #body + 1)

			if at then
				bodyDone = true

				emitPlain(out, string.sub(v, 1, at - 1), style)

				if rich then
					emitRich(out, body, table.Copy(style))
				else
					emitPlain(out, body, style)
				end

				if ctx.ply ~= LocalPlayer() and mentions(body) then
					isMention = true
				end
			else
				emitPlain(out, v, style)
			end

		elseif isentity(v) and IsValid(v) and v:IsPlayer() then
			local col = MRP.JobColor and MRP.JobColor(v) or team.GetColor(v:Team())
			local name = v:Nick()

			push(out, { t = "text", s = (name ~= "" and name or v:SteamName()), col = Color(col.r, col.g, col.b) })

		elseif v ~= nil then
			emitPlain(out, tostring(v), style)
		end
	end

	 
	 
	 
	 
	 
	 
	if ctx and IsValid(ctx.ply) and #out > 0 then
		local first = out[1]
		local hrp = HRPPrefix() ~= nil and first.t == "text"
			and string.StartWith(first.s or "", HRPPrefix())

		local badge, col = hook.Run("MRP_Chat.Badge", ctx.ply, { hrp = hrp })

		if isstring(badge) and badge ~= "" then
			table.insert(out, 1, { t = "text", s = " ", col = T.Text })
			table.insert(out, 1, { t = "tag", s = utf8.sub(badge, 1, 24) or badge, col = IsColor(col) and col or T.Text })
		end
	end

	 
	local plain = {}

	for _, seg in ipairs(out) do
		plain[#plain + 1] = seg.t == "emoji" and (":" .. seg.name .. ":") or seg.s
	end

	return {
		segs = out,
		plain = table.concat(plain),
		mention = isMention,
		time = RealTime(),
		stamp = os.date("%H:%M"),
		sender = ctx and ctx.ply or nil,
	}
end

 
function MRP_Chat.BuildSystem(text, col)
	return MRP_Chat.Build({ col or T.System, text })
end


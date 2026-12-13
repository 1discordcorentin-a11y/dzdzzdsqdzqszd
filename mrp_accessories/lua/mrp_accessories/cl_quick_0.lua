-- oink.industries
-- lua source: addons/mrp_accessories/lua/mrp_accessories/cl_quick.lua

















local A = MRP_Accessories

local frame

 
 
 
local KEY_ID = "accessories_quick"
local keyVar = CreateClientConVar("mrp_accessories_quick_key", "0", true, false,
	"Touche du menu rapide des accessoires et vêtements (code KEY_*, 0 = aucune)")

local function registerKey()
	if not (MRP.Keys and MRP.Keys.Register) then return end
	MRP.Keys.Register({
		id = KEY_ID, group = "Personnage", label = "Accessoires et vêtements",
		help = "Ouvre le menu rapide : retirer ou remettre ses accessoires et ses vêtements.",
		convar = "mrp_accessories_quick_key", order = 20,
	})
end
registerKey()
hook.Add("InitPostEntity", "MRP_Accessories.QuickKey", registerKey)

 
 
A.LastSkin = A.LastSkin or {}

local function remember()
	for _, e in pairs(A.MyWorn()) do A.LastSkin[e.id] = e.skin or 0 end
end

local function slotNames(item)
	local out = {}
	for _, s in ipairs(A.SlotsOf(item)) do out[#out + 1] = A.SlotNames[s] end
	return table.concat(out, " + ")
end

 
local function wouldLose(item)
	local want = {}
	for _, s in ipairs(A.SlotsOf(item)) do want[s] = true end

	local lost = {}

	for _, e in pairs(A.MyWorn()) do
		local other = A.Get(e.id)

		if other and other.id ~= item.id and not A.CanWearHere(other, false) then
			for _, s in ipairs(A.SlotsOf(other)) do
				if want[s] then lost[#lost + 1] = other.name break end
			end
		end
	end

	return lost
end

 
 
 

local ROW = {}

function ROW:Init()
	self:SetTall(MRP.S(76))

	self.icon = A.PhotoIcon(vgui.Create("MRPAccIcon", self))

	self.button = vgui.Create("MRPButton", self)
	self.button:SetButtonSize("sm")
end

function ROW:Setup(item, skin, line, label, variant, icon, fn)
	self.item, self.line = item, line

	self.icon:SetItem(item, skin)

	self.button:SetLabel(label)
	self.button:SetVariant(variant)
	self.button:SetIcon(icon)
	self.button:SizeToLabel()
	self.button.DoClick = fn
end

function ROW:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.XS)
	local side = h - pad * 2

	self.icon:SetPos(pad, pad)
	self.icon:SetSize(side, side)

	self.button:SetPos(w - self.button:GetWide() - MRP.S(MRP.Space.SM), (h - self.button:GetTall()) / 2)
end

function ROW:Think()
	self.icon:SetSpinning(self:IsHovered() or self:IsChildHovered())
end

function ROW:Paint(w, h)
	if not self.item then return end

	MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.Surface)

	local x = h + MRP.S(MRP.Space.XS)
	local room = w - x - self.button:GetWide() - MRP.S(MRP.Space.MD)

	draw.SimpleText(MRP.Truncate(self.item.name, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
		x, h / 2 - MRP.S(11), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	draw.SimpleText(MRP.Truncate(self.line, MRP.Font.Small, room), MRP.Font.Small,
		x, h / 2 + MRP.S(13), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPAccQuickRow", ROW, "Panel")

 
 
 

local function title(col, text)
	local l = col:Add("MRPLabel")
	l:SetRole("SmallStrong")
	l:SetColor(MRP.Color.TextSoft)
	l:SetText(text)
end

 
 
 
local function note(col, text) MRP.UI.Note(col, text) end

local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

local function wear(item)
	A.SendWear(item.id, A.LastSkin[item.id] or 0)
	MRP.Play("Click")
end

local function build()
	if not IsValid(frame) then return end

	remember()

	local col = frame.list
	col:Clear()

	 
	local worn, wornIds = {}, {}

	for _, slot in ipairs(A.Slots) do
		local e = A.MyWorn()[slot]
		local item = e and A.Get(e.id)

		if item then
			worn[#worn + 1] = { item = item, skin = e.skin or 0, slot = slot }
			wornIds[item.id] = true
		end
	end

	 
	local spare = {}

	for _, item in ipairs(A.List()) do
		if item.model and not wornIds[item.id] and A.IsOwned(item.id) and A.CanWearHere(item, false) then
			spare[#spare + 1] = item
		end
	end

	title(col, "Porté")

	if #worn == 0 then
		if #spare > 0 then
			placeholder(col, "hat", "Rien de porté", "Choisissez un accessoire plus bas")
		else
			placeholder(col, "hat", "Aucun accessoire", "Ils s'achètent chez le vendeur d'accessoires")
		end
	end

	for _, w in ipairs(worn) do
		local item, slot = w.item, w.slot
		local here = A.CanWearHere(item, false)

		local row = col:Add("MRPAccQuickRow")
		row:Setup(item, w.skin,
			slotNames(item) .. (here and "" or ", se remet chez le vendeur"),
			"Retirer", "secondary", "minus",
			function()
				A.SendRemove(slot)
				MRP.Play("Click")
			end)
	end

	if #spare > 0 then
		title(col, "Mes accessoires à mettre")

		for _, item in ipairs(spare) do
			local row = col:Add("MRPAccQuickRow")
			row:Setup(item, A.LastSkin[item.id] or 0, slotNames(item), "Mettre", "primary", "check", function()
				local lost = wouldLose(item)
				if #lost == 0 then return wear(item) end

				MRP.Confirm("Mettre " .. item.name,
					("Cela retire %s, qui ne se remet que chez le vendeur d'accessoires."):format(table.concat(lost, ", ")),
					function() wear(item) end,
					{ confirmLabel = "Mettre quand même" })
			end)
		end
	end

	 
	 
	hook.Run("MRP_Accessories.QuickBuild", col, title, note)

	col:InvalidateLayout(true)
end

 
function A.RefreshQuick() build() end

 
 
 

function A.QuickFrame() return IsValid(frame) and frame or nil end

function A.CloseQuick()
	if IsValid(frame) then frame:Close() end
end

function A.OpenQuick()
	if IsValid(frame) then return A.CloseQuick() end

	if A.Setting("enabled", true) == false then
		return MRP.Notify and MRP.Notify("Les accessoires sont désactivés pour le moment.", "warning", 4)
	end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Mes accessoires et vêtements")
	f:SetSubtitle(A.Setting("wardrobe", true) and "Retirez ou mettez ce que vous possédez, où que vous soyez."
		or "Retirer se fait partout. Les vêtements se remettent ici, les accessoires chez leur vendeur.")
	f:SetSize(MRP.S(500), math.min(MRP.S(620), math.floor(ScrH() * 0.8)))
	f:Center()
	frame = f

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)

	f.list = scroll:Add("MRPColumn")
	f.list:SetGap(MRP.Space.SM)

	 
	if A.Setting("wardrobe", true) or MRP.HasAccess(LocalPlayer(), A.PRIV_MANAGE) then
		local foot = vgui.Create("MRPRow", f.Body)
		foot:Dock(BOTTOM)
		foot:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		foot:SetGap(MRP.Space.SM)

		 
		if MRP.Keys and MRP.Keys.Open then
			local code = keyVar:GetInt()
			local keyBtn = foot:Add("MRPButton")
			keyBtn:SetLabel(code > 0 and ("Touche : " .. (MRP.Keys.Name and MRP.Keys.Name(code) or input.GetKeyName(code) or "?")) or "Choisir une touche")
			keyBtn:SetVariant("ghost")
			keyBtn:SetIcon("keyboard")
			keyBtn:SizeToLabel()
			keyBtn.DoClick = function()
				f:Close()
				MRP.Keys.Open(KEY_ID)
			end
		end

		local more = foot:Add("MRPButton")
		more:SetLabel("Garde-robe et réglages")
		more:SetVariant("ghost")
		more:SetIcon("settings")
		more:SizeToLabel()
		more.DoClick = function()
			f:Close()
			RunConsoleCommand("mrp_accessories")
		end

		foot:SetTall(more:GetTall())
	end

	f.OnClose = function()
		if frame == f then frame = nil end
	end

	f:Open()

	build()
end

concommand.Add("mrp_accessories_quick", function() A.OpenQuick() end)

 
hook.Add("PlayerButtonDown", "MRP_Accessories.QuickKey", function(ply, button)
	local key = keyVar:GetInt()
	if key <= 0 or button ~= key or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) or ply:IsTyping() then return end
	A.OpenQuick()
end)

hook.Add("MRP_Accessories.MineChanged", "MRP_Accessories.Quick", build)

hook.Add("MRP_Accessories.WornChanged", "MRP_Accessories.Quick", function(ply)
	if ply == LocalPlayer() then build() end
end)

hook.Add("MRP_Accessories.CatalogChanged", "MRP_Accessories.Quick", build)


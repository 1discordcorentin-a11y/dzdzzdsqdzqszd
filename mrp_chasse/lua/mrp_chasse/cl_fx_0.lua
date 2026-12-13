-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/cl_fx.lua









local ALLOWED = { Money = true, Stamp = true, FloatText = true, Combo = true, Stars = true, Card = true, Burst = true, Shake = true }

net.Receive("mrp_chasse.Fx", function()
	local nom = MRP.Net.ReadString(16)
	local data = net.ReadTable() or {}
	if not ALLOWED[nom] then return end

	if MRP.Fx and isfunction(MRP.Fx[nom]) then
		local ok, err = pcall(MRP.Fx[nom], unpack(data))
		if not ok then ErrorNoHalt("[mrp_chasse] effet " .. nom .. " : " .. tostring(err) .. "\n") end
		return
	end

	if nom == "Stamp" and isstring(data[1]) then
		MRP.Notify(data[1], data[2] == "ko" and "danger" or "success", 3)
	elseif nom == "FloatText" and isstring(data[2]) then
		MRP.Notify(data[2], "info", 3)
	elseif nom == "Money" and isnumber(data[1]) then
		MRP.Notify("+" .. MRP.Money(data[1]), "success", 4)
	end
end)



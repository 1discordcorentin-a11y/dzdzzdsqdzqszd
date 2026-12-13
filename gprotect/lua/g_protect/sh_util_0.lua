-- oink.industries
-- lua source: addons/gprotect/lua/g_protect/sh_util.lua
gProtect.returnStatements = function(fallback, bad, ...)
    local args = {...}

    for k, v in pairs(args) do
        if isfunction(v) then v = v() end
        if v == bad then return bad end
    end

    return fallback
end


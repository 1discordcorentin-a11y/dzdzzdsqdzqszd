-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/maybach_s650_pullman/cl_pullman.lua














local Clamp, Abs = math.Clamp, math.abs
local DEG = 180 / math.pi
local IsValid = IsValid
local CurTime = CurTime

local STEER_DEG = 30
local TRAVEL = 6.66

 
 
 
 
 
 
 
local VITRE_INDEX = 0
local VITRE_TEINTEE = "!mrp_maybach_vitre_teintee"
CreateMaterial( "mrp_maybach_vitre_teintee", "VertexLitGeneric", {
    ["$basetexture"] = "models/rwcars/shared/black",
    ["$bumpmap"] = "models/rwcars/shared/skin_shiny",
    ["$nodecal"] = 1,
    ["$phong"] = 1,
    ["$phongboost"] = 1,
    ["$phongexponent"] = 2,
    ["$phongfresnelranges"] = "[0.01 0.35 3.0]",
    ["$envmap"] = "env_cubemap",
    ["$envmapfresnel"] = 1,
} )

 
 
local PLAQUE_PIECE, PLAQUE_INDEX = 1, 10
local RIEN = "!mrp_maybach_rien"
CreateMaterial( "mrp_maybach_rien", "VertexLitGeneric", { ["$basetexture"] = "models/rwcars/shared/black", ["$no_draw"] = 1 } )

 
 
function ENT:S2G_OnThink()
    local part = self.s2gParts and self.s2gParts[PLAQUE_PIECE]
    if IsValid( part ) and not part.mrpSansPlaque then
        part.mrpSansPlaque = true
        part:SetSubMaterial( PLAQUE_INDEX, RIEN )
    end
end

local POSE_SPIN = {
    fl = "vehicle_wheel_fl_spin", fr = "vehicle_wheel_fr_spin",
    rl = "vehicle_wheel_rl_spin", rr = "vehicle_wheel_rr_spin",
}

local POSE_HEIGHT = {
    fl = "vehicle_wheel_fl_height", fr = "vehicle_wheel_fr_height",
    rl = "vehicle_wheel_rl_height", rr = "vehicle_wheel_rr_height",
}

 
local function WheelKey( wheel )
    local key = wheel.mrpPullmanKey
    if key then return key end

    local lp = wheel:GetLocalPos()
    if lp:IsZero() then return end

    key = ( lp[1] > 0 and "f" or "r" ) .. ( lp[2] > 0 and "l" or "r" )
    wheel.mrpPullmanKey = key
    return key
end

function ENT:OnUpdateAnimations()
    local t = self:GetTable()

    local me = LocalPlayer()
    local vitre = ( IsValid( me ) and me:GlideGetVehicle() == self ) and "" or VITRE_TEINTEE
    if t.mrpVitre ~= vitre then
        t.mrpVitre = vitre
        self:SetSubMaterial( VITRE_INDEX, vitre )
    end

    local maxSteer = self:GetMaxSteerAngle()
    self:SetPoseParameter( "vehicle_steer", Clamp( self:GetSteering() * maxSteer / STEER_DEG, -1, 1 ) )

    local wheels = t.wheels
    if wheels then
         
        local now = CurTime()
        local pos = self:GetPos()
        local travelled, dt = 0, 0
        if t.mrpLastPos then
            travelled = ( pos - t.mrpLastPos ):Dot( self:GetForward() )
            dt = now - t.mrpLastTime
        end
        t.mrpLastPos, t.mrpLastTime = pos, now

         
        if Abs( travelled ) > 200 then travelled = 0 end

        local spin = t.mrpSpin or {}
        t.mrpSpin = spin

        for _, wheel in pairs( wheels ) do
            local key = IsValid( wheel ) and WheelKey( wheel )

            if key then
                local radius = wheel:GetRadius()
                if radius < 1 then radius = 17.8 end

                 
                 
                local rad = travelled / radius - wheel:GetForwardSlip() * dt
                spin[key] = ( ( spin[key] or 0 ) + rad * DEG ) % 360
                self:SetPoseParameter( POSE_SPIN[key], spin[key] - 180 )

                 
                local sink = wheel:GetBaseZPos() - wheel:GetLocalPos()[3]
                self:SetPoseParameter( POSE_HEIGHT[key], Clamp( sink / TRAVEL, 0, 1 ) )
            end
        end
    end

    self:InvalidateBoneCache()
end


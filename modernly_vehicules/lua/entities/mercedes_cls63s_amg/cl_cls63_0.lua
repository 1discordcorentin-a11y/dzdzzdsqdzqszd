-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/mercedes_cls63s_amg/cl_cls63.lua







local Clamp, Max = math.Clamp, math.max
local FrameTime = FrameTime

local P = "models/mustanskiy/mercedes_cls63s_amg/"
local GAUGE_DIST = 1200 * 1200

 
local function Smooth( current, target, a, dt, hz )
    return Lerp( 1 - ( 1 - a ) ^ ( dt * hz ), current, target )
end

 
local BaseStates = ENT.S2G_ComputeStates

function ENT:S2G_ComputeStates( selfTbl )
    local st = BaseStates( self, selfTbl )
    st.rear_lit = st.tail ~= 0 or st.brake ~= 0
    return st
end

function ENT:S2G_OnThink()
    local t = self:GetTable()
    local dt = FrameTime()
    if dt <= 0 then return end

     
    local pos = self:GetPos()
    if t.clsLastPos then
        t.clsSpeed = Smooth( t.clsSpeed or 0, pos:Distance( t.clsLastPos ) / dt, 0.25, dt, 60 )
    end
    t.clsLastPos = pos

     
    t.clsGas = Smooth( t.clsGas or 0, self:GetEngineThrottle(), 0.1, dt, 60 )
    t.clsBrake = Smooth( t.clsBrake or 0, self:GetBrakeValue(), 0.2, dt, 60 )
    self:SetPoseParameter( "gas", t.clsGas )
    self:SetPoseParameter( "brake", t.clsBrake )
    self:InvalidateBoneCache()

    local engineOn = self:IsEngineOn()
    local lights = self:GetHeadlightState() > 0

     
    local gauges = ( engineOn and lights ) and "gauges_on" or ( engineOn or lights ) and "gauges" or "gauges_off"
    if t.clsGaugesMat ~= gauges then
        t.clsGaugesMat = gauges
        self:SetSubMaterial( 15, P .. gauges )
    end

     
    if EyePos():DistToSqr( pos ) > GAUGE_DIST then return end

    local live = engineOn or lights
    local rpm = self:GetEngineRPM()

    local fuel = 1
    local cap = self:GetNW2Float( "MRPFuelMax", 0 )
    if cap > 0 then fuel = self:GetNW2Float( "MRPFuel", 0 ) / cap end

     
    local temp = Clamp( 60 / Max( self:GetEngineHealth(), 0.5 ), 0, 120 )
    local fuelAng = fuel * 90
    if not live then temp, fuelAng = 0, 0 end

    t.clsTacho = Smooth( t.clsTacho or 0, rpm / Max( self:GetMaxRPM(), 1 ) * 273, 0.1, dt, 60 )
    t.clsTemp = Smooth( t.clsTemp or 0, temp, 0.0002, dt, 60 )
    t.clsFuel = Smooth( t.clsFuel or 0, fuelAng, 0.009, dt, 60 )

    t.clsBones = t.clsBones or {}
    local function Set( name, ang )
        local id = t.clsBones[name]
        if id == nil then id = self:LookupBone( name ) or false t.clsBones[name] = id end
        if id then self:ManipulateBoneAngles( id, ang ) end
    end

    Set( "tachometer", Angle( 0, 0, t.clsTacho ) )
    Set( "speedometer", Angle( 0, 1, ( t.clsSpeed or 0 ) * 0.062 ) )
    Set( "temp", Angle( 0, 0, -t.clsTemp ) )
    Set( "fuel", Angle( 0, 0, t.clsFuel ) )
end


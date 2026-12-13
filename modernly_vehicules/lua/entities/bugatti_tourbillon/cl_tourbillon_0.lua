-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/bugatti_tourbillon/cl_tourbillon.lua







local Clamp, Min, Max, Round = math.Clamp, math.min, math.max, math.Round
local FrameTime, CurTime = FrameTime, CurTime

local DASH = ENT.S2G.dash
local KMH = 0.09144 * 0.75  

surface.CreateFont( "S2G_Tourbillon_Dash", { font = "Arial", size = 60, weight = 1000, scanlines = 1, antialias = true } )

 
local function Smooth( current, target, a, dt, hz )
    return Lerp( 1 - ( 1 - a ) ^ ( dt * hz ), current, target )
end

local GAUGES = { "tachometer", "speedometer", "temp_maslo", "temp_eng", "charge", "fuel", "puissance", "puissance_ev" }
local GAUGE_DIST = 1200 * 1200

function ENT:S2G_OnThink()
    local t = self:GetTable()
    local dt = FrameTime()
    if dt <= 0 then return end

     
    local pos = self:GetPos()
    if t.tbLastPos then
        local v = pos:Distance( t.tbLastPos ) / dt
        t.tbSpeed = Smooth( t.tbSpeed or 0, v, 0.25, dt, 60 )
    end
    t.tbLastPos = pos
    local speed = t.tbSpeed or 0
    local braking = self:IsBraking()

     
     
    if speed > 1080 or ( braking and speed > 500 ) then
        t.tbSpoiler = 1
    elseif speed < 840 and not braking then
        t.tbSpoiler = 0
    end

    local tilt = 0
    if braking and speed > 500 then
        tilt = -23
    elseif speed > 1080 then
        tilt = -Min( ( speed - 1080 ) / 100, 18 )
    end
    if speed < 840 and not braking then tilt = 0 end

    t.tbSpoilerPose = Smooth( t.tbSpoilerPose or 0, t.tbSpoiler or 0, 0.02, dt, 66 )
    self:SetPoseParameter( "spoiler", t.tbSpoilerPose )

    t.tbTilt = Smooth( t.tbTilt or 0, tilt, 0.1, dt, 66 )
    t.tbBones = t.tbBones or {}
    local function Bone( name )
        local id = t.tbBones[name]
        if id == nil then id = self:LookupBone( name ) or false t.tbBones[name] = id end
        return id
    end
    local lift = Bone( "spoiler_lift" )
    if lift then self:ManipulateBoneAngles( lift, Angle( 0, t.tbTilt, 0 ) ) end

     
    t.tbGas = Smooth( t.tbGas or 0, self:GetEngineThrottle(), 0.1, dt, 60 )
    t.tbBrake = Smooth( t.tbBrake or 0, self:GetBrakeValue(), 0.2, dt, 60 )
    self:SetPoseParameter( "gas", t.tbGas )
    self:SetPoseParameter( "brake", t.tbBrake )

    self:InvalidateBoneCache()

     
    if EyePos():DistToSqr( pos ) > GAUGE_DIST then return end

    local live = self:IsEngineOn() or self:GetHeadlightState() > 0
    local rpm = self:GetEngineRPM()
    local maxRPM = Max( self:GetMaxRPM(), 1 )
    local throttle = self:GetEngineThrottle()

    local engineHealth = self:GetEngineHealth()
    local chassis = self:GetChassisHealth() / Max( self.MaxChassisHealth or 1000, 1 )

    local fuel = 1
    local cap = self:GetNW2Float( "MRPFuelMax", 0 )
    if cap > 0 then fuel = self:GetNW2Float( "MRPFuel", 0 ) / cap end

    local tacho = rpm / maxRPM * 270
    local temp, charge, fuelAng = engineHealth * 55, chassis * 171, fuel * 267

     
    local power, powerEv = 0, 0
    if rpm > 0 then
        local base = rpm / maxRPM * throttle * 290
        local gear = self:GetGear()
        if gear ~= ( t.tbLastGear or 0 ) and throttle > 0.7 then t.tbDrop = CurTime() + 0.2 end
        t.tbLastGear = gear

        if t.tbDrop and CurTime() < t.tbDrop then
            power, powerEv = base * 0.95, base * 0.3 * 2
        else
            power = base
            if rpm / maxRPM * throttle > 0.8 then
                t.tbMaxEv = Max( t.tbMaxEv or 0, base )
                powerEv = Clamp( t.tbMaxEv * 0.65, base * 0.7, t.tbMaxEv )
            else
                powerEv = base * 0.9
                t.tbMaxEv = base
            end
            t.tbDrop = nil
        end
    else
        t.tbMaxEv = 0
    end

    if not live then fuelAng, temp, charge, power, powerEv = 0, 0, 0, 0, 0 end

    local g = t.tbGauge or { 0, 0, 0, 0, 0, 0, 0 }
    t.tbGauge = g
    g[1] = Smooth( g[1], tacho, 0.2, dt, 60 )
    g[2] = Clamp( speed * 0.045, -5, 260 )
    g[3] = Smooth( g[3], temp, 0.0005, dt, 60 )
    g[4] = Smooth( g[4], charge, 0.005, dt, 60 )
    g[5] = Smooth( g[5], fuelAng, 0.007, dt, 60 )
    g[6] = Smooth( g[6], power, power > g[6] and 0.04 or 0.015, dt, 60 )
    g[7] = Smooth( g[7], powerEv, powerEv > g[7] and 0.03 or 0.01, dt, 60 )

    local M = self.ManipulateBoneAngles
    local function Set( name, roll ) local id = Bone( name ) if id then M( self, id, Angle( 0, 0, roll ) ) end end
    Set( "tachometer", g[1] )
    Set( "speedometer", g[2] )
    Set( "temp_maslo", g[3] )
    Set( "temp_eng", -g[3] )
    Set( "charge", g[4] )
    Set( "fuel", g[5] )
    Set( "puissance", g[6] )
    Set( "puissance_ev", g[7] )
end

 
local DIM, BRIGHT = Color( 136, 158, 172 ), Color( 255, 255, 255 )
local GEAR_COLOR = Color( 250, 250, 250 )
local DASH_DIST = 260 * 260

function ENT:S2G_OnDrawTranslucent()
    local st = self.s2gStates
    if not ( st and st.dashboard ) then return end
    if EyePos():DistToSqr( self:GetPos() ) > DASH_DIST then return end

    local kmh = Round( ( self.tbSpeed or 0 ) * KMH )
    local text = string.format( "%03d", math.Clamp( kmh, 0, 999 ) )

    cam.Start3D2D( self:LocalToWorld( DASH.speed.pos ), self:LocalToWorldAngles( DASH.speed.ang ), DASH.speed.scale )
    for i = 1, 3 do
         
        local lit = kmh >= 100 or ( kmh >= 10 and i >= 2 ) or i == 3
        draw.SimpleText( text:sub( i, i ), "S2G_Tourbillon_Dash", ( i - 2 ) * 25, 0, lit and BRIGHT or DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    cam.End3D2D()

    local gear = self:GetGear()
    local letter = not self:IsEngineOn() and "P" or gear < 0 and "R" or gear == 0 and "N" or "D"

    cam.Start3D2D( self:LocalToWorld( DASH.gear.pos ), self:LocalToWorldAngles( DASH.gear.ang ), DASH.gear.scale )
    draw.SimpleText( letter, "S2G_Tourbillon_Dash", 0, 0, GEAR_COLOR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    cam.End3D2D()
end


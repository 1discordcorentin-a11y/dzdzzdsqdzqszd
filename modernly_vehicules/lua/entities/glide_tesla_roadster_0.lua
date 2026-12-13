-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/glide_tesla_roadster.lua

















AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Tesla Roadster"
ENT.Author = "Glide port, ModernlyRP"

ENT.GlideCategory = "ModernlyRP 5"  

ENT.ChassisModel = "models/glide_tesla/roadster.mdl"

 
ENT.MRPElectric = true

DEFINE_BASECLASS( "base_glide_car" )

 
 
ENT.DashCooldown = 10
ENT.DashPower = 45

 
 
ENT.LiftDuration = 3
ENT.LiftCooldown = 10

 
local KMH_TO_UPS = 1 / ( 0.01905 * 3.6 )

local SETTINGS_ID = "mrp_glide"

if MRP and MRP.Settings and MRP.Settings.Register then
    MRP.Settings.Section( SETTINGS_ID, "tesla_roadster", "Tesla Roadster",
        "Le dash part sur la touche du klaxon, une fois par délai." )

    MRP.Settings.Register( SETTINGS_ID, {
        key = "tesla_dash_cooldown", type = "number", default = ENT.DashCooldown,
        min = 1, max = 120, decimals = 1, suffix = " s",
        label = "Délai entre deux dash",
        help = "Temps d'attente après un dash avant de pouvoir relancer le suivant.",
    } )

    MRP.Settings.Register( SETTINGS_ID, {
        key = "tesla_dash_power", type = "number", default = ENT.DashPower,
        min = 10, max = 100, decimals = 0, suffix = " km/h",
        label = "Puissance du dash",
        help = "Vitesse ajoutée par un dash, en une demi-seconde.",
    } )

    MRP.Settings.Register( SETTINGS_ID, {
        key = "tesla_lift_duration", type = "number", default = ENT.LiftDuration,
        min = 0.5, max = 15, decimals = 1, suffix = " s",
        label = "Durée du vol",
        help = "Temps de poussée vers le haut au clic droit avant que les propulseurs se coupent.",
    } )

    MRP.Settings.Register( SETTINGS_ID, {
        key = "tesla_lift_cooldown", type = "number", default = ENT.LiftCooldown,
        min = 1, max = 120, decimals = 1, suffix = " s",
        label = "Délai entre deux vols",
        help = "Temps d'attente après un vol (ou un saut) avant de pouvoir repartir.",
    } )
end

local function SettingNumber( key, fallback, lo, hi )
    if MRP and MRP.Settings and MRP.Settings.Get then
        local v = tonumber( MRP.Settings.Get( SETTINGS_ID, key ) )
        if v then return math.Clamp( v, lo, hi ) end
    end

    return fallback
end

function ENT:GetLiftDuration()
    return SettingNumber( "tesla_lift_duration", self.LiftDuration, 0.5, 15 )
end

function ENT:GetLiftCooldown()
    return SettingNumber( "tesla_lift_cooldown", self.LiftCooldown, 1, 120 )
end

function ENT:GetDashSpeed()
    local kmh = self.DashPower

    if MRP and MRP.Settings and MRP.Settings.Get then
        local v = tonumber( MRP.Settings.Get( SETTINGS_ID, "tesla_dash_power" ) )
        if v then kmh = math.Clamp( v, 10, 100 ) end
    end

    return kmh * KMH_TO_UPS
end

function ENT:GetDashCooldown()
    if MRP and MRP.Settings and MRP.Settings.Get then
        local v = tonumber( MRP.Settings.Get( SETTINGS_ID, "tesla_dash_cooldown" ) )
        if v then return math.Clamp( v, 1, 120 ) end
    end

    return self.DashCooldown
end

function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Float", "JetFuel" )
    self:NetworkVar( "Bool", "JetLifting" )
    self:NetworkVar( "Bool", "JetDashing" )
    self:NetworkVar( "Bool", "JetRetro" )

    self:NetworkVar( "Int", "RcsMask" )

    self:NetworkVar( "Bool", "FanOn" )
    self:NetworkVar( "Bool", "FanStuck" )

    self:NetworkVar( "Int", "SpoilerMode" )

     
    self:NetworkVar( "Float", "DashReadyAt" )

     
    self:NetworkVar( "Float", "LiftReadyAt" )
end

ENT.SpoilerUpSpeed = 1166
ENT.SpoilerDownSpeed = 729

local UP = Vector( 0, 0, 1 )
local DOWN = Vector( 0, 0, -1 )
local FORWARD = Vector( 1, 0, 0 )
local BACKWARD = Vector( -1, 0, 0 )

ENT.JetLiftOffsets = { Vector( 38, 22, -6 ), Vector( 38, -22, -6 ), Vector( -42, 22, -6 ), Vector( -42, -22, -6 ) }
ENT.JetRetroOffsets = { Vector( 90, 20, 6 ), Vector( 90, -20, 6 ) }

ENT.Nozzles = {
    { group = "rear", pos = Vector( -92, 16.6, 4.4 ), dir = FORWARD },
    { group = "rear", pos = Vector( -92, 5.6, 4.4 ), dir = FORWARD },
    { group = "rear", pos = Vector( -92, -5.6, 4.4 ), dir = FORWARD },
    { group = "rear", pos = Vector( -92, -16.6, 4.4 ), dir = FORWARD },

    { group = "rcs", pos = Vector( 25, 30, -5 ), dir = UP },
    { group = "rcs", pos = Vector( 25, -30, -5 ), dir = UP },
    { group = "rcs", pos = Vector( -25, 30, -5 ), dir = UP },
    { group = "rcs", pos = Vector( -25, -30, -5 ), dir = UP },

    { group = "rcs", pos = Vector( 84, 33, 6 ), dir = Vector( 0, -0.866, 0.5 ) },
    { group = "rcs", pos = Vector( 84, -33, 6 ), dir = Vector( 0, 0.866, 0.5 ) }
}

do
    local function AddNozzles( group, list, dir )
        for _, pos in ipairs( list ) do
            ENT.Nozzles[#ENT.Nozzles + 1] = { group = group, pos = pos, dir = dir }
        end
    end

    AddNozzles( "lift", ENT.JetLiftOffsets, UP )
    AddNozzles( "retro", ENT.JetRetroOffsets, BACKWARD )
end

ENT.RcsRollRight = { 5, 7 }
ENT.RcsRollLeft = { 6, 8 }
ENT.RcsLeftSideUp = { 10 }
ENT.RcsRightSideUp = { 9 }
ENT.RcsPushForward = { 1, 4 }

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[1] = localEyePos[1] + 15
    localEyePos[3] = localEyePos[3] + 8
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -240, 0, 50 )
    ENT.HornSound = "glide/horns/car_horn_med_9.wav"

    ENT.StartSound = ""
    ENT.StartTailSound = ""
    ENT.StartedSound = "glide_tesla/power_on.wav"
    ENT.StoppedSound = "glide_tesla/power_off.wav"
    ENT.ExhaustPopSound = ""
    ENT.ExternalGearSwitchSound = ""
    ENT.InternalGearSwitchSound = ""
    ENT.ExhaustOffsets = {}

    ENT.MotorSoundTopSpeed = 2900

    ENT.JetLoopSound = "glide/aircraft/thrust.wav"
    ENT.FanLoopSound = "glide/engines/car_cooling_fan.wav"

    ENT.EngineSmokeMaxZVel = 5
    ENT.EngineSmokeStrips = {
        { offset = Vector( -92, 11, 4.4 ), angle = Angle( 0, 180, 0 ), width = 15 },
        { offset = Vector( -92, -11, 4.4 ), angle = Angle( 0, 180, 0 ), width = 15 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( -46, 0, 20 ), angle = Angle() }
    }

    ENT.Headlights = {
        { offset = Vector( 86, 28, 9 ) },
        { offset = Vector( 86, -28, 9 ) }
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 87.6, 26, 8 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 84.5, 30, 11.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 87.6, -26, 8 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 84.5, -30, 11.5 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 91, 18, 5.4 ), dir = Vector( 1, 0, 0 ), size = 10 },
        { type = "headlight", offset = Vector( 91, -18, 5.4 ), dir = Vector( 1, 0, 0 ), size = 10 },

        { type = "reverse", offset = Vector( -91, 27, 15.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -91, -27, 15.5 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( -91, 32, 15.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -91, -32, 15.5 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( 85, 32, 9 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 85, -32, 9 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
    }

    ENT.JetStyles = {
        rcs = { length = 95, startWidth = 5, endWidth = 13, alpha = 230, fade = 35 },
        lift = { length = 150, startWidth = 11, endWidth = 28, alpha = 240, fade = 35 },
        dash = { length = 210, startWidth = 10, endWidth = 30, alpha = 255, fade = 50 },
        retro = { length = 160, startWidth = 8, endWidth = 24, alpha = 250, fade = 50 }
    }

    ENT.JetColor = 240
    ENT.JetScrollSpeed = 3

    ENT.JetSmokeLifetime = 0.5
    ENT.JetSplashCount = 3
    ENT.JetSplashSpeed = { 180, 340 }
    ENT.JetSplashEndSize = { 30, 55 }
    ENT.JetSplashAlpha = 140
    ENT.JetSplashRise = { 10, 40 }

    ENT.LiftSplash = {
        count = 8,
        lifetime = 1.0,
        sizeScale = 1.8,
        alpha = 185,
        speedScale = 1.2,
        rise = { 20, 70 }
    }

    ENT.FanOffset = Vector( 0, 0, -8 )

    function ENT:OnCreateEngineStream( stream )
        stream.volume = 0.8
        stream.wobbleStrength = 0
        stream.redlineStrength = 0

        stream:AddLayer( "whine", "glide_tesla/motor_whine.wav", {
            { "rpmFraction", 0, 1, "pitch", 0.35, 2.0 },
            { "rpmFraction", 0, 0.08, "volume", 0, 1 },
            { "throttle", 0, 1, "volume", 0.45, 1 }
        }, false )

        stream:AddLayer( "hum", "glide_tesla/motor_hum.wav", {
            { "rpmFraction", 0, 1, "pitch", 0.6, 1.6 },
            { "rpmFraction", 0, 0.05, "volume", 0, 1 },
            { "throttle", 0, 1, "volume", 0.15, 0.7 }
        }, false )

        stream:AddLayer( "inverter", "glide_tesla/inverter.wav", {
            { "rpmFraction", 0, 0.4, "pitch", 0.8, 1.3 },
            { "rpmFraction", 0, 0.35, "volume", 1, 0 },
            { "throttle", 0, 1, "volume", 0, 0.5 }
        }, false )
    end

    function ENT:DoExhaustPop() end

    local Clamp = math.Clamp
    local Floor = math.floor
    local Abs = math.abs
    local Max = math.max
    local RandomInt = math.random
    local RandomFloat = math.Rand
    local FrameTime = FrameTime
    local ExpDecay = Glide.ExpDecay

    local SMOKE_MATERIAL = "particles/smokey"
    local TWO_PI = math.pi * 2

    function ENT:GetJetSmokeEmitter()
        if not IsValid( self.jetSmokeEmitter ) then
            self.jetSmokeEmitter = ParticleEmitter( self:GetPos(), false )
        end

        return self.jetSmokeEmitter
    end

    local JET_MATERIAL = Material( "trails/smoke" )

    local function JetProfile( f, style, a )
        local width = style.startWidth + ( style.endWidth - style.startWidth ) * f
        return width, f < 0.5 and a * ( 1 - 0.8 * f ) or a * 1.2 * ( 1 - f )
    end

    local function DrawJetBeam( startPos, dir, len, style, a, c, scroll, cut )
        local e = cut or 1
        local midWidth, midAlpha = JetProfile( e * 0.5, style, a )
        local endWidth, endAlpha = JetProfile( e, style, a )

        render.StartBeam( 3 )
        render.AddBeam( startPos, style.startWidth, scroll, Color( c, c, c, a ) )
        render.AddBeam( startPos + dir * len * e * 0.5, midWidth, scroll - 0.5 * e, Color( c, c, c, midAlpha ) )
        render.AddBeam( startPos + dir * len * e, endWidth, scroll - e, Color( c, c, c, endAlpha ) )
        render.EndBeam()
    end

    local jetTraceResult = {}
    local jetTrace = { mask = MASK_SOLID, output = jetTraceResult }

    function ENT:DrawThrusterJets()
        local powers = self.jetPower or {}
        self.jetPower = powers

        self.jetTraceFilter = self.jetTraceFilter or function( ent )
            return ent ~= self and ent:GetParent() ~= self
        end

        jetTrace.filter = self.jetTraceFilter

        local ownJob = { lift = self:GetJetLifting(), rear = self:GetJetDashing(), retro = self:GetJetRetro() }
        local dt, mask, styles = FrameTime(), self:GetRcsMask(), self.JetStyles
        local scroll = ( CurTime() * self.JetScrollSpeed ) % 1
        local origin, c = self:GetPos(), self.JetColor
        local hits, hitCount, materialSet = self.jetHits or {}, 0, false

        for i, nozzle in ipairs( self.Nozzles ) do
            local group = nozzle.group
            local own = ownJob[group]
            local style = styles[group == "rear" and ( own and "dash" or "rcs" ) or group]
            local firing = own or bit.band( mask, bit.lshift( 1, i - 1 ) ) ~= 0
            local power = math.Approach( powers[i] or 0, firing and 1 or 0, style.fade * dt )

            powers[i] = power

            if power > 0.01 then
                if not materialSet then
                    render.SetMaterial( JET_MATERIAL )
                    materialSet = true
                end

                local startPos = self:LocalToWorld( nozzle.pos )
                local dir = self:LocalToWorld( -nozzle.dir ) - origin
                local len = style.length * power * RandomFloat( 0.94, 1.0 )
                local a = style.alpha * power
                local cut

                jetTrace.start = startPos
                jetTrace.endpos = startPos + dir * len
                util.TraceLine( jetTrace )

                if jetTraceResult.Hit then
                    cut = Max( jetTraceResult.Fraction, 0.02 )
                    hitCount = hitCount + 1

                    local hit = hits[hitCount] or {}
                    hits[hitCount] = hit

                    local width, alpha = JetProfile( cut, style, a )

                    hit.group = nozzle.group
                    hit.pos = startPos + dir * len * cut
                    hit.normal = Vector( jetTraceResult.HitNormal )
                    hit.dir = dir
                    hit.width = width
                    hit.strength = alpha / 255
                end

                DrawJetBeam( startPos, dir, len, style, a, c, scroll, cut )
            end
        end

        for i = hitCount + 1, #hits do
            hits[i] = nil
        end

        self.jetHits = hits
        self.jetHitsTime = RealTime()
    end

    function ENT:DrawTranslucent( flags )
        if BaseClass.DrawTranslucent then
            BaseClass.DrawTranslucent( self, flags )
        else
            self:DrawModel( flags )
        end

        self:DrawTailBarGlow()
        self:DrawThrusterJets()
    end

    function ENT:RemoveJetSmokeEmitter()
        if IsValid( self.jetSmokeEmitter ) then
            self.jetSmokeEmitter:Finish()
        end

        self.jetSmokeEmitter = nil
    end

    ENT.SteerModel = "models/glide_tesla/roadster_steer.mdl"
    ENT.SteerOrigin = Vector( 24.6, 17.44, 14.9 )
    ENT.SteerPitch = 20.7
    ENT.SteerMaxRoll = 110

    ENT.SpoilerModel = "models/glide_tesla/roadster_spoiler.mdl"
    ENT.SpoilerOrigin = Vector( -86.6, 0, 21.6 )
    ENT.SpoilerTravel = Vector( -6.04, 0, 7.97 )
    ENT.SpoilerPitch = 30
    ENT.SpoilerRate = 1.5

    ENT.TailBarMaterials = { "", "models/glide_tesla/tesla_tailbar_on", "models/glide_tesla/tesla_tailbar_brake" }
    ENT.TailBarProfile = {
        Vector( -90.6, -33, 20.11 ), Vector( -91.8, -26, 20.11 ), Vector( -93.8, -6.5, 20.11 ), Vector( -93.75, 0, 20.11 ),
        Vector( -93.8, 6.5, 20.11 ), Vector( -91.8, 26, 20.11 ), Vector( -90.6, 33, 20.11 )
    }

    ENT.StrutBodyModel = "models/glide_tesla/roadster_strut_body.mdl"
    ENT.StrutRodModel = "models/glide_tesla/roadster_strut_rod.mdl"
    ENT.StrutBase = { Vector( -80.5, 18, 12 ), Vector( -80.5, -18, 12 ) }
    ENT.StrutTop = { Vector( -1.4, 18, 0.3 ), Vector( -1.4, -18, 0.3 ) }
    ENT.StrutLength = 12

    ENT.ScreenCenter = Vector( 26.76, 0, 16.73 )
    ENT.ScreenAngle = Angle( 0, 180, 0 )
    ENT.ScreenSize = { 15.9, 8.59 }
    ENT.ScreenScale = 0.02
    ENT.ScreenDrawDistance = 600

    local KMH = 1 / 14.58

    local function CreatePart( model )
        local ent = ClientsideModel( model, RENDERGROUP_OPAQUE )
        if not IsValid( ent ) then return end

        ent:SetNoDraw( true )
        ent:DrawShadow( false )

        return ent
    end

    function ENT:RemoveParts()
        for _, part in pairs( self.parts or {} ) do
            if IsValid( part ) then part:Remove() end
        end

        self.parts = nil
    end

    function ENT:EnsureParts()
        local parts = self.parts

        if parts and IsValid( parts.spoiler ) then return parts end

        self:RemoveParts()

        parts = {
            steer = CreatePart( self.SteerModel ),
            spoiler = CreatePart( self.SpoilerModel ),
            strutBody1 = CreatePart( self.StrutBodyModel ),
            strutBody2 = CreatePart( self.StrutBodyModel ),
            strutRod1 = CreatePart( self.StrutRodModel ),
            strutRod2 = CreatePart( self.StrutRodModel )
        }

        self.parts = parts

        local stretch = Matrix()
        stretch:Scale( Vector( self.StrutLength / 6.5, 1, 1 ) )

        for i = 1, 2 do
            for _, key in ipairs( { "strutBody", "strutRod" } ) do
                local part = parts[key .. i]
                if IsValid( part ) then part:EnableMatrix( "RenderMultiply", stretch ) end
            end
        end

        return parts
    end

    function ENT:GetTailBarIndex()
        if self.tailBarIndex == nil then
            self.tailBarIndex = false

            for i, m in ipairs( self:GetMaterials() ) do
                if string.find( m, "tesla_tailbar", 1, true ) then
                    self.tailBarIndex = i - 1
                    break
                end
            end
        end

        return self.tailBarIndex
    end

    function ENT:UpdateTailBar()
        local lights = self:GetHeadlightState() > 0
        local state = ( ( self:IsEngineOn() or lights ) and self:IsBraking() ) and 2 or ( lights and 1 or 0 )

        if state == self.tailBarState then return end

        self.tailBarState = state

        local index = self:GetTailBarIndex()
        if index then
            self:SetSubMaterial( index, self.TailBarMaterials[state + 1] )
        end
    end

    local BAR_MATERIAL = Material( "trails/laser" )
    local BAR_TAIL = Color( 255, 20, 15, 140 )
    local BAR_BRAKE = Color( 255, 35, 25, 255 )
    local BAR_HALO_TAIL = Color( 255, 15, 10, 35 )
    local BAR_HALO_BRAKE = Color( 255, 25, 15, 90 )

    local function BarStrip( points, width, color )
        local total = 0
        for i = 2, #points do
            total = total + points[i]:Distance( points[i - 1] )
        end

        render.StartBeam( #points )

        local run = 0
        for i, p in ipairs( points ) do
            if i > 1 then run = run + p:Distance( points[i - 1] ) end
            render.AddBeam( p, width, run / total, color )
        end

        render.EndBeam()
    end

    function ENT:DrawTailBarGlow()
        local state = self.tailBarState or 0
        if state == 0 then return end

        local brake = state == 2
        local points = {}

        for i, p in ipairs( self.TailBarProfile ) do
            points[i] = self:LocalToWorld( p )
        end

        render.SetMaterial( BAR_MATERIAL )
        BarStrip( points, brake and 9 or 6, brake and BAR_HALO_BRAKE or BAR_HALO_TAIL )
        BarStrip( points, brake and 2.6 or 1.8, brake and BAR_BRAKE or BAR_TAIL )
    end

    function ENT:GetSpoilerPose()
        local f = self.spoilerFrac or 0
        f = f * f * ( 3 - 2 * f )

        return self.SpoilerOrigin + self.SpoilerTravel * f, Angle( self.SpoilerPitch * f, 0, 0 )
    end

    local function SpoilerPoint( pos, ang, localPoint )
        local v = Vector( localPoint )
        v:Rotate( ang )
        return pos + v
    end

    function ENT:OnUpdateMisc()
        BaseClass.OnUpdateMisc( self )

        local dt = FrameTime()

        self.steerRoll = ExpDecay( self.steerRoll or 0, self:GetSteering() * self.SteerMaxRoll, 12, dt )

        local mode = self:GetSpoilerMode()

        if mode == 1 then
            self.spoilerUp = true
        elseif mode == 2 then
            self.spoilerUp = false
        else
            local speed = self:GetVelocity():Length()

            if speed > self.SpoilerUpSpeed then
                self.spoilerUp = true
            elseif speed < self.SpoilerDownSpeed then
                self.spoilerUp = false
            end
        end

        self.spoilerFrac = math.Approach( self.spoilerFrac or 0, self.spoilerUp and 1 or 0, dt * self.SpoilerRate )

        self:UpdateTailBar()
    end

    local function PlacePart( self, part, localPos, localAng )
        if not IsValid( part ) then return end

        part:SetPos( self:LocalToWorld( localPos ) )
        part:SetAngles( self:LocalToWorldAngles( localAng ) )
        part:SetupBones()
        part:DrawModel()
    end

    ENT.SteerGrips = { Vector( -1.5, 7.5, -1 ), Vector( -1.5, -7.5, -1 ) }
    ENT.SeatCenters = { 17.4, -17.4 }
    ENT.FootTarget = Vector( 33, 4, -3 )

    local IK_ARMS = {
        { "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand", 1 },
        { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand", -1 }
    }

    local IK_LEGS = {
        { "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot", 1 },
        { "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot", -1 }
    }

    local IK_GAIN = 0.6

    local function DirToLocal( matrix, dir )
        local rot = Matrix()
        rot:SetAngles( matrix:GetAngles() )

        local v = rot:GetInverseTR() * dir
        v:Normalize()

        return v
    end

    local function AlignBone( pose, name, matrix, fromDir, toDir )
        local a = DirToLocal( matrix, fromDir )
        local b = DirToLocal( matrix, toDir )
        local axis = a:Cross( b )
        local len = axis:Length()

        if len < 0.0001 then return end

        axis = axis / len

        local delta = Angle()
        delta:RotateAroundAxis( axis, math.deg( math.atan2( len, a:Dot( b ) ) ) * IK_GAIN )

        local current = Matrix()
        current:SetAngles( pose[name] or Angle() )

        local step = Matrix()
        step:SetAngles( delta )

        local result = ( current * step ):GetAngles()

        if Abs( result.p ) > 170 or Abs( result.y ) > 170 or Abs( result.r ) > 170 then
            result = Angle()
        end

        pose[name] = result
    end

    local function SolveChain( ply, pose, chain, target, pole )
        local i1, i2, i3 = ply:LookupBone( chain[1] ), ply:LookupBone( chain[2] ), ply:LookupBone( chain[3] )
        if not ( i1 and i2 and i3 ) then return end

        local m1, m2, m3 = ply:GetBoneMatrix( i1 ), ply:GetBoneMatrix( i2 ), ply:GetBoneMatrix( i3 )
        if not ( m1 and m2 and m3 ) then return end

        local a, b, c = m1:GetTranslation(), m2:GetTranslation(), m3:GetTranslation()
        local l1, l2 = a:Distance( b ), b:Distance( c )

        local dir = target - a
        local dist = Clamp( dir:Length(), Abs( l1 - l2 ) + 0.1, l1 + l2 - 0.05 )
        dir:Normalize()

        local bend = pole - dir * pole:Dot( dir )
        if bend:LengthSqr() < 0.0001 then return end
        bend:Normalize()

        local along = ( l1 * l1 - l2 * l2 + dist * dist ) / ( 2 * dist )
        local height = math.sqrt( Max( l1 * l1 - along * along, 0 ) )
        local joint = a + dir * along + bend * height
        local tip = a + dir * dist

        AlignBone( pose, chain[1], m1, b - a, joint - a )
        AlignBone( pose, chain[2], m2, c - b, tip - joint )
    end

    function ENT:GetSeatPlayer( seatIndex )
        if seatIndex == 1 then return self:GetDriver() end

        for _, ply in ipairs( player.GetAll() ) do
            if ply:GlideGetVehicle() == self and ply:GlideGetSeatIndex() == seatIndex then
                return ply
            end
        end
    end

    function ENT:GetSeatBoneManipulations( seatIndex )
        local center = self.SeatCenters[seatIndex]
        if not center then return end

        local ply = self:GetSeatPlayer( seatIndex )
        if not IsValid( ply ) then return end

        self.ikPoses = self.ikPoses or {}

        local state = self.ikPoses[seatIndex]
        if not state or state.ply ~= ply then
            state = { ply = ply, pose = {} }
            self.ikPoses[seatIndex] = state
        end

        local pose = state.pose

        ply:SetupBones()

        local up = self:GetUp()
        local left = -self:GetRight()
        local foot = self.FootTarget

        for _, leg in ipairs( IK_LEGS ) do
            local side = leg[4]
            local target = self:LocalToWorld( Vector( foot.x, center + foot.y * side, foot.z ) )

            SolveChain( ply, pose, leg, target, up + left * ( side * 0.25 ) )
        end

        if seatIndex == 1 then
            local steerPos = self:LocalToWorld( self.SteerOrigin )
            local steerAng = self:LocalToWorldAngles( Angle( self.SteerPitch, 0, self.steerRoll or 0 ) )

            for i, arm in ipairs( IK_ARMS ) do
                local target = LocalToWorld( self.SteerGrips[i], Angle(), steerPos, steerAng )

                SolveChain( ply, pose, arm, target, -up + left * ( arm[4] * 0.6 ) )
            end
        end

        return pose
    end

    function ENT:DrawParts()
        local parts = self:EnsureParts()

        PlacePart( self, parts.steer, self.SteerOrigin, Angle( self.SteerPitch, 0, self.steerRoll or 0 ) )

        local pos, ang = self:GetSpoilerPose()

        if IsValid( parts.spoiler ) then
            local c = self:GetColor()
            render.SetColorModulation( c.r / 255, c.g / 255, c.b / 255 )
            PlacePart( self, parts.spoiler, pos, ang )
            render.SetColorModulation( 1, 1, 1 )
        end

        for i = 1, 2 do
            local base = self.StrutBase[i]
            local top = SpoilerPoint( pos, ang, self.StrutTop[i] )

            PlacePart( self, parts["strutBody" .. i], base, ( top - base ):Angle() )
            PlacePart( self, parts["strutRod" .. i], top, ( base - top ):Angle() )
        end
    end

    surface.CreateFont( "TeslaScreenHuge", { font = "Roboto", size = 150, weight = 700, antialias = true } )
    surface.CreateFont( "TeslaScreenMed", { font = "Roboto", size = 46, weight = 600, antialias = true } )
    surface.CreateFont( "TeslaScreenSmall", { font = "Roboto", size = 30, weight = 500, antialias = true } )

    local SCR_BG = Color( 8, 10, 14, 255 )
    local SCR_PANEL = Color( 24, 28, 36, 255 )
    local SCR_TEXT = Color( 235, 240, 245, 255 )
    local SCR_DIM = Color( 110, 118, 130, 255 )
    local SCR_ACCENT = Color( 60, 150, 255, 255 )
    local SCR_GREEN = Color( 90, 230, 130, 255 )
    local SCR_RED = Color( 255, 70, 60, 255 )
    local SCR_OFF = Color( 2, 2, 3, 255 )
    local SCR_INK = Color( 15, 15, 20, 255 )

     
     
    local logoMat

    local function ScreenLogo()
        if logoMat then return logoMat end

        local m = MRP and MRP.Logo and MRP.Logo.Wordmark
        if not m or m:IsError() then
            m = Material( "modernlyrp/logo26_word_dark.png", "smooth mips" )
        end

        logoMat = m
        return m
    end

    local function Indicator( x, y, w, label, on, color )
        draw.RoundedBox( 8, x, y, w, 44, on and color or SCR_PANEL )
        draw.SimpleText( label, "TeslaScreenSmall", x + w * 0.5, y + 22, on and SCR_BG or SCR_DIM, 1, 1 )
    end

    function ENT:DrawScreen()
        local eye = EyePos()
        local center = self:LocalToWorld( self.ScreenCenter )
        if eye:DistToSqr( center ) > self.ScreenDrawDistance * self.ScreenDrawDistance then return end

        local ang = self:LocalToWorldAngles( self.ScreenAngle )
        if ( eye - center ):Dot( ang:Forward() ) < 0 then return end

        local sw, sh = self.ScreenSize[1], self.ScreenSize[2]
        local corner = center + ang:Up() * ( sh * 0.5 ) + ang:Right() * ( sw * 0.5 ) + ang:Forward() * 0.05

        ang:RotateAroundAxis( ang:Up(), 90 )
        ang:RotateAroundAxis( ang:Forward(), 90 )

        local scale = self.ScreenScale
        local W, H = sw / scale, sh / scale

        cam.Start3D2D( corner, ang, scale )

        if not self:IsEngineOn() then
            surface.SetDrawColor( SCR_OFF )
            surface.DrawRect( 0, 0, W, H )
            draw.SimpleText( "T E S L A", "TeslaScreenMed", W * 0.5, H * 0.42, SCR_DIM, 1, 1 )
            draw.SimpleText( "JET  " .. Floor( Clamp( self:GetJetFuel(), 0, 1 ) * 100 ) .. "%", "TeslaScreenSmall", W * 0.5, H * 0.62, SCR_DIM, 1, 1 )
            cam.End3D2D()
            return
        end

        surface.SetDrawColor( SCR_BG )
        surface.DrawRect( 0, 0, W, H )

        local speed = Floor( Abs( self:GetForward():Dot( self:GetVelocity() ) ) * KMH + 0.5 )
        local gear = self:GetGear()
        local gearText = gear < 0 and "R" or ( gear == 0 and "N" or "D" )

        draw.SimpleText( gearText, "TeslaScreenMed", 40, 30, SCR_ACCENT, 0, 0 )
        draw.SimpleText( tostring( speed ), "TeslaScreenHuge", W * 0.28, H * 0.43, SCR_TEXT, 1, 1 )
        draw.SimpleText( "km/h", "TeslaScreenSmall", W * 0.28, H * 0.43 + 82, SCR_DIM, 1, 1 )

        local fuel = Clamp( self:GetJetFuel(), 0, 1 )
        local bx, by, bw, bh = 40, H - 56, W * 0.42, 26
        draw.SimpleText( "JET  " .. Floor( fuel * 100 ) .. "%", "TeslaScreenSmall", bx, by - 22, SCR_DIM, 0, 1 )
        draw.RoundedBox( 13, bx, by, bw, bh, SCR_PANEL )
        draw.RoundedBox( 13, bx, by, Max( bh, bw * fuel ), bh, fuel < 0.25 and SCR_RED or SCR_GREEN )

        local pw = 340
        local ph = Floor( pw * 383 / 709 )
        local px, py = W - 26 - pw, 36

        draw.RoundedBox( 6, px - 4, py - 4, pw + 8, ph + 8, SCR_PANEL )
        draw.RoundedBox( 4, px, py, pw, ph, SCR_INK )

        local logo = ScreenLogo()
        if logo and not logo:IsError() then
             
            local lw = pw - 24
            local lh = lw * 0.25

            surface.SetMaterial( logo )
            surface.SetDrawColor( 255, 255, 255, 255 )
            surface.DrawTexturedRect( px + 12, py + ( ph - lh ) * 0.5, lw, lh )
        end

        local iy, iw, gap = H - 62, 84, 8
        local ix = W - 26 - ( iw * 4 + gap * 3 )
        local dashing = self:GetJetDashing()
        local dashReady = CurTime() >= self:GetDashReadyAt()

        Indicator( ix, iy, iw, "FAN", self:GetFanOn(), SCR_GREEN )
        Indicator( ix + ( iw + gap ), iy, iw, "LIFT", self:GetJetLifting(), SCR_ACCENT )
        Indicator( ix + ( iw + gap ) * 2, iy, iw, "DASH", dashing or dashReady, dashing and SCR_RED or SCR_GREEN )
        Indicator( ix + ( iw + gap ) * 3, iy, iw, "WING", ( self.spoilerFrac or 0 ) > 0.5, SCR_TEXT )

        cam.End3D2D()
    end

    function ENT:Draw( flags )
        self:DrawModel( flags )
        self:DrawParts()
        self:DrawScreen()
    end

    function ENT:OnRemove( fullUpdate )
        self:RemoveJetSmokeEmitter()
        self:RemoveParts()
        BaseClass.OnRemove( self, fullUpdate )
    end

    function ENT:OnDeactivateMisc()
        BaseClass.OnDeactivateMisc( self )
        self:RemoveJetSmokeEmitter()
        self.jetPower = nil
        self.jetHits = nil
    end

    local SPLASH_X = Vector( 1, 0, 0 )

    function ENT:EmitJetSplashes( emitter )
        local hits = self.jetHits

        if not hits or #hits == 0 or RealTime() - ( self.jetHitsTime or 0 ) > 0.1 then return end

        local speed, endSize, lift = self.JetSplashSpeed, self.JetSplashEndSize, self.LiftSplash

        for _, hit in ipairs( hits ) do
            local strength = hit.strength

            if strength > 0.03 then
                local isLift = hit.group == "lift"
                local count = isLift and lift.count or self.JetSplashCount
                local lifetime = isLift and lift.lifetime or self.JetSmokeLifetime
                local alpha = math.min( ( isLift and lift.alpha or self.JetSplashAlpha ) * strength, 255 )
                local rise = isLift and lift.rise or self.JetSplashRise
                local groupScale = isLift and lift.sizeScale or 1

                local n = hit.normal
                local side1 = n:Cross( Abs( n[3] ) < 0.9 and UP or SPLASH_X )
                side1:Normalize()

                local side2 = n:Cross( side1 )

                local slide = hit.dir - n * hit.dir:Dot( n )
                local sizeScale = Clamp( hit.width / 10, 0.5, 2.5 ) * groupScale
                local speedScale = ( 0.4 + 0.6 * strength ) * ( isLift and lift.speedScale or 1 )

                emitter:SetPos( hit.pos )

                for _ = 1, count do
                    local ang = RandomFloat( 0, TWO_PI )
                    local radial = side1 * math.cos( ang ) + side2 * math.sin( ang )
                    local p = emitter:Add( SMOKE_MATERIAL, hit.pos + n * 2 + radial * hit.width * 0.3 )

                    if p then
                        local gray = RandomInt( 170, 215 )

                        p:SetDieTime( lifetime )
                        p:SetStartAlpha( alpha )
                        p:SetEndAlpha( 0 )
                        p:SetStartSize( hit.width * 0.8 * groupScale )
                        p:SetEndSize( RandomFloat( endSize[1], endSize[2] ) * sizeScale )
                        p:SetRoll( RandomFloat( 0, 360 ) )
                        p:SetRollDelta( RandomFloat( -1.5, 1.5 ) )
                        p:SetAirResistance( 250 )
                        p:SetVelocity( ( radial * RandomFloat( speed[1], speed[2] ) + slide * 150 ) * speedScale + n * RandomFloat( rise[1], rise[2] ) )
                        p:SetColor( gray, gray, gray )
                        p:SetCollide( true )
                        p:SetBounce( 0.2 )
                    end
                end
            end
        end
    end

    function ENT:EmitFanDust( emitter, velocity )
        local origin = self:LocalToWorld( self.FanOffset )
        local down = -self:GetUp()

        emitter:SetPos( origin )

        for _ = 1, 2 do
            local offset = VectorRand( -1, 1 )
            offset = offset - down * offset:Dot( down )
            offset:Normalize()

            local p = emitter:Add( "particle/smokesprites_000" .. RandomInt( 9 ), origin + down * 12 + offset * RandomFloat( 50, 80 ) )

            if p then
                p:SetDieTime( 0.35 )
                p:SetStartAlpha( 25 )
                p:SetEndAlpha( 0 )
                p:SetStartSize( RandomFloat( 6, 10 ) )
                p:SetEndSize( 2 )
                p:SetRoll( RandomFloat( -1, 1 ) )
                p:SetVelocity( velocity - offset * RandomFloat( 150, 220 ) )
                p:SetColor( 120, 115, 105 )
            end
        end
    end

    function ENT:OnUpdateParticles()
        BaseClass.OnUpdateParticles( self )

        local emitter = self:GetJetSmokeEmitter()
        if not IsValid( emitter ) then return end

        if self:GetFanStuck() then
            self:EmitFanDust( emitter, self:GetVelocity() )
        end

        self:EmitJetSplashes( emitter )
    end

    function ENT:UpdateLoop( id, path, level, volume, pitch )
        local snd = self.sounds[id]

        if volume > 0.01 then
            if not snd then
                snd = self:CreateLoopingSound( id, path, level )
                snd:PlayEx( 0, pitch )
            end

            snd:ChangeVolume( volume )
            snd:ChangePitch( pitch )
        elseif snd then
            snd:Stop()
            self.sounds[id] = nil
        end
    end

    function ENT:OnUpdateSounds()
        BaseClass.OnUpdateSounds( self )

        if self.stream then
            local speed = Abs( self:GetForward():Dot( self:GetVelocity() ) )
            self.stream.inputs.rpmFraction = Clamp( speed / self.MotorSoundTopSpeed, 0, 1 )
        end

        local dt = FrameTime()

        local jetTarget = ( self:GetJetLifting() and 0.7 or 0 ) + ( self:GetRcsMask() ~= 0 and 0.4 or 0 )
            + ( self:GetJetDashing() and 1 or 0 ) + ( self:GetJetRetro() and 0.7 or 0 )

        self.jetSoundVolume = ExpDecay( self.jetSoundVolume or 0, Clamp( jetTarget, 0, 1 ), 8, dt )
        self:UpdateLoop( "teslaJet", self.JetLoopSound, 85, self.jetSoundVolume, 85 + self.jetSoundVolume * 35 )

        local fanTarget = self:GetFanOn() and ( self:GetFanStuck() and 1 or 0.5 ) or 0

        self.fanSoundVolume = ExpDecay( self.fanSoundVolume or 0, fanTarget, 4, dt )
        self:UpdateLoop( "teslaFan", self.FanLoopSound, 75, self.fanSoundVolume * 0.8, 80 + self.fanSoundVolume * 70 )
    end

    local HUD_BG_COLOR = Color( 20, 20, 20, 200 )
    local HUD_TEXT_COLOR = Color( 255, 255, 255, 255 )
    local HUD_LOW_COLOR = Color( 255, 70, 50, 255 )
    local HUD_FULL_COLOR = Color( 70, 170, 255, 255 )
    local HUD_OFF_COLOR = Color( 120, 120, 120, 255 )
    local HUD_ON_COLOR = Color( 120, 255, 140, 255 )

    function ENT:DrawVehicleHUD( screenW, screenH )
        local result = BaseClass.DrawVehicleHUD( self, screenW, screenH )

        if not Glide.Config.showHUD then return result end

        local fuel = Clamp( self:GetJetFuel(), 0, 1 )
        local w = Floor( screenH * 0.25 )
        local h = Floor( screenH * 0.012 )
        local x = Floor( ( screenW - w ) * 0.5 )
        local y = screenH - Floor( screenH * 0.05 )
        local pad = Floor( h * 0.4 )

        draw.RoundedBox( h * 0.5, x - pad, y - pad, w + pad * 2, h + pad * 2, HUD_BG_COLOR )
        draw.RoundedBox( h * 0.5, x, y, Floor( w * fuel ), h, fuel < 0.25 and HUD_LOW_COLOR or HUD_FULL_COLOR )
        draw.SimpleText( "JET", "GlideHUD", x - pad * 3, y + h * 0.5, HUD_TEXT_COLOR, 2, 1 )
        draw.SimpleText( "FAN", "GlideHUD", x + w + pad * 3, y + h * 0.5, self:GetFanOn() and HUD_ON_COLOR or HUD_OFF_COLOR, 0, 1 )

        local liftWait = ( self.GetLiftReadyAt and self:GetLiftReadyAt() or 0 ) - CurTime()
        local liftText = liftWait > 0 and ( "LIFT " .. math.ceil( liftWait ) .. " s" ) or "LIFT"
        draw.SimpleText( liftText, "GlideHUD", x + w + pad * 3 + Floor( screenH * 0.05 ), y + h * 0.5, liftWait > 0 and HUD_OFF_COLOR or HUD_ON_COLOR, 0, 1 )

        local wait = self:GetDashReadyAt() - CurTime()
        local dashText = wait > 0 and ( "DASH " .. math.ceil( wait ) .. " s" ) or "DASH"
        draw.SimpleText( dashText, "GlideHUD", x - pad * 3 - Floor( screenH * 0.05 ), y + h * 0.5, wait > 0 and HUD_OFF_COLOR or HUD_ON_COLOR, 2, 1 )

        return result
    end
end

if SERVER then
    include( "glide_tesla/sv_roadster.lua" )
end


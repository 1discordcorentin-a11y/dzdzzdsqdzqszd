-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/glide_ninja_h2r.lua
AddCSLuaFile()

 
 
 
 

ENT.Type = "anim"
ENT.Base = "base_glide_motorcycle"
ENT.PrintName = "Kawasaki Ninja H2R"
ENT.GlideCategory = "ModernlyRP 8"
ENT.ChassisModel = "models/modernlyrp/ninja_h2r/ninja_h2r.mdl"
ENT.Author = "ModernlyRP"
ENT.IconOverride = "materials/gui/glide/modernlyrp/ninja_h2r.png"

DEFINE_BASECLASS( "base_glide_motorcycle" )

 
local FRONT_AXLE = Vector( 33.04, 0, 13.32 )
local REAR_AXLE = Vector( -32.18, 0, 14.15 )
local SWINGARM_LEN = 24.09             
local STEER_AXIS_UP = 0.9076           
local MOUNT_RAISE = 4                  

function ENT:GetFirstPersonOffset( _, localEyePos )
    localEyePos[3] = localEyePos[3] - 4
    return localEyePos
end

if CLIENT then
    ENT.CameraOffset = Vector( -175, 0, 52 )

     
     
    ENT.StartSound = "modernlyrp/ninja_h2r/start.wav"
    ENT.StartedSound = "modernlyrp/ninja_h2r/started.wav"
    ENT.StoppedSound = "modernlyrp/ninja_h2r/stop.wav"
    ENT.HornSound = "glide/horns/car_horn_light_1.wav"

     
     
    ENT.TurboLoopSound = ""
    ENT.TurboBlowoffSound = ""

    ENT.ExhaustOffsets = {
        { pos = Vector( -26.6, -10.2, 22.4 ), ang = Angle( 18, 0, 0 ), scale = 0.7 }  
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 12, 0, 18 ), angle = Angle( 40, 0, 0 ), width = 14 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 4, 6, 22 ), angle = Angle( 90, 130, 0 ), scale = 0.5 },
        { offset = Vector( 4, -6, 22 ), angle = Angle( 90, 230, 0 ), scale = 0.5 }
    }

     
     
    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 40.3, 0, 34.5 ), dir = Vector( 1, 0, -0.15 ), size = 24 },  
        { type = "brake", offset = Vector( -33.6, 1.9, 43.4 ), dir = Vector( -1, 0, 0.3 ), size = 18 },
        { type = "brake", offset = Vector( -33.6, -1.9, 43.4 ), dir = Vector( -1, 0, 0.3 ), size = 18 },
        { type = "taillight", offset = Vector( -33.6, 1.9, 43.4 ), dir = Vector( -1, 0, 0.3 ), size = 10 },
        { type = "taillight", offset = Vector( -33.6, -1.9, 43.4 ), dir = Vector( -1, 0, 0.3 ), size = 10 },
        { type = "signal_left", offset = Vector( 35.6, 17.2, 41.3 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 11 },
        { type = "signal_right", offset = Vector( 35.6, -17.2, 41.3 ), dir = Vector( 1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 11 },
        { type = "signal_left", offset = Vector( -33.2, 3.4, 42.6 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 },
        { type = "signal_right", offset = Vector( -33.2, -3.4, 42.6 ), dir = Vector( -1, 0, 0 ), color = Glide.DEFAULT_TURN_SIGNAL_COLOR, size = 10 }
    }

    ENT.Headlights = {
        { offset = Vector( 42, 0, 34.4 ) }
    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "modernlyrp_ninja_h2r" )
        stream.offset = Vector( 0, 0, 18 )
    end

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )

        self.boneSteer = self:LookupBone( "steer" )
        self.boneFork = self:LookupBone( "fork" )
        self.boneSwingarm = self:LookupBone( "swingarm" )
        self.boneWheelF = self:LookupBone( "wheel_f" )
        self.boneWheelR = self:LookupBone( "wheel_r" )
        self.whistleInertia = 0
        self.tripDistance = 0
    end

    local Clamp = math.Clamp
    local Asin = math.asin
    local Deg = math.deg
    local angSteer, angSwing, angSpin = Angle(), Angle(), Angle()
    local posFork = Vector()

    function ENT:OnUpdateAnimations()
        BaseClass.OnUpdateAnimations( self )
        if not self.boneSteer then return end

         
        local speed = self:GetVelocity():Length()
        local maxSteer = 26 - Clamp( speed / 900, 0, 1 ) * 18
         
        angSteer[2] = -self:GetSteering() * maxSteer
        self:ManipulateBoneAngles( self.boneSteer, angSteer, false )

         
        local dzF = MOUNT_RAISE + self:GetWheelOffset( 1 )
        posFork[3] = Clamp( dzF / STEER_AXIS_UP, -3, 5 )
        self:ManipulateBonePosition( self.boneFork, posFork, false )

         
        local dzR = MOUNT_RAISE + self:GetWheelOffset( 2 )
        angSwing[1] = Deg( Asin( Clamp( dzR / SWINGARM_LEN, -0.3, 0.3 ) ) )
        self:ManipulateBoneAngles( self.boneSwingarm, angSwing, false )

        angSpin[1] = -self:GetWheelSpin( 1 )
        self:ManipulateBoneAngles( self.boneWheelF, angSpin, false )
        angSpin[1] = -self:GetWheelSpin( 2 )
        self:ManipulateBoneAngles( self.boneWheelR, angSpin, false )
    end

     
    local GetVolume = Glide.Config.GetVolume
    local ExpDecay = Glide.ExpDecay

    function ENT:OnUpdateSounds()
        BaseClass.OnUpdateSounds( self )

        local sounds = self.sounds
        if not sounds then return end

        local dt = FrameTime()
        local throttle = self:GetEngineThrottle()
        local rpm = self.rpmFraction or 0
        local running = self:GetEngineState() == 2

         
         
        local last = self.whistleInertia or 0
        local inertia = ExpDecay( last, throttle, 1.2, dt )

        if running and throttle < 0.15 and last > 0.55 and rpm > 0.4 then
            if sounds.h2rWhistle then sounds.h2rWhistle:Stop() end
            local snd = CreateSound( self, "modernlyrp/ninja_h2r/decel_whistle.wav" )
            snd:SetSoundLevel( 85 )
            snd:PlayEx( Clamp( 0.35 + rpm * 0.65, 0, 1 ) * last * GetVolume( "carVolume" ), 100 )
            sounds.h2rWhistle = snd
            inertia = 0
        elseif sounds.h2rWhistle and ( throttle > 0.35 or not running ) then
            sounds.h2rWhistle:FadeOut( 0.25 )
            sounds.h2rWhistle = nil
        end

        self.whistleInertia = inertia
    end

     
     
    local DASH_O = Vector( 28.794, 3.929, 45.201 )
    local DASH_U = Vector( -0.003, -7.766, -0.004 )
    local DASH_V = Vector( -4.317, 0, -6.454 )
    local DASH_N = DASH_U:GetNormalized():Cross( DASH_V:GetNormalized() ) * -1  
    local DASH_POS = DASH_O + DASH_N * 0.02
    local DASH_ANG = DASH_U:GetNormalized():AngleEx( DASH_N )
    local DASH_SCALE = DASH_U:Length() / 512  

     
    local HUB_X, HUB_Y = 184, 254
    local TACH = { 71.9, 97.4, 123.4, 149.2, 175.6, 205.0, 232.2, 262.7, 293.2 }

    local function tachAngle( rpm )
        local k = Clamp( rpm / 2000, 0, 8 )
        local i = math.min( math.floor( k ), 7 )
        return math.rad( Lerp( k - i, TACH[i + 1], TACH[i + 2] ) )
    end

     
    local SEGS = {
        ["0"] = "abcdef", ["1"] = "bc", ["2"] = "abged", ["3"] = "abgcd", ["4"] = "fgbc", ["5"] = "afgcd",
        ["6"] = "afgedc", ["7"] = "abc", ["8"] = "abcdefg", ["9"] = "abcdfg", ["-"] = "g", ["R"] = "efg"
    }
    local SetDrawColor, DrawRect = surface.SetDrawColor, surface.DrawRect

     
    local function DrawPoly( p )
        local a = 0
        for i = 1, #p do
            local q, r = p[i], p[i % #p + 1]
            a = a + q.x * r.y - r.x * q.y
        end
        if a < 0 then
            local rev = {}
            for i = #p, 1, -1 do rev[#rev + 1] = p[i] end
            p = rev
        end
        surface.DrawPoly( p )
    end
    local NoTexture = draw.NoTexture

    local function seg( x, y, w, h, t, s, skew )
         
        local hh = h / 2
        local function quad( x0, y0, x1, y1 )
            local k0, k1 = ( hh - ( y0 - y ) ) / h * skew, ( hh - ( y1 - y ) ) / h * skew
            DrawPoly( {
                { x = x0 + k0, y = y0 }, { x = x1 + k0, y = y0 }, { x = x1 + k1, y = y1 }, { x = x0 + k1, y = y1 }
            } )
        end
        if s == "a" then quad( x + t, y, x + w - t, y + t )
        elseif s == "d" then quad( x + t, y + h - t, x + w - t, y + h )
        elseif s == "g" then quad( x + t, y + hh - t / 2, x + w - t, y + hh + t / 2 )
        elseif s == "f" then quad( x, y + t * 0.6, x + t, y + hh - t * 0.4 )
        elseif s == "e" then quad( x, y + hh + t * 0.4, x + t, y + h - t * 0.6 )
        elseif s == "b" then quad( x + w - t, y + t * 0.6, x + w, y + hh - t * 0.4 )
        elseif s == "c" then quad( x + w - t, y + hh + t * 0.4, x + w, y + h - t * 0.6 ) end
    end

    local function drawDigit( ch, x, y, w, h, t )
        if ch == "N" then  
            seg( x, y, w, h, t, "f", 4 ) seg( x, y, w, h, t, "e", 4 ) seg( x, y, w, h, t, "b", 4 ) seg( x, y, w, h, t, "c", 4 )
            DrawPoly( { { x = x + t + 4, y = y + t * 0.6 }, { x = x + t * 2.2 + 4, y = y + t * 0.6 }, { x = x + w - t + 0, y = y + h - t * 0.6 }, { x = x + w - t * 2.2 + 0, y = y + h - t * 0.6 } } )
            return
        end
        local s = SEGS[ch]
        if not s then return end
        for i = 1, #s do seg( x, y, w, h, t, s:sub( i, i ), 4 ) end
    end

    local LCD = Color( 214, 236, 255, 245 )
    local LCD_GHOST = Color( 120, 170, 230, 40 )
    local NEEDLE = Color( 255, 40, 25 )
    local Cos, Sin = math.cos, math.sin

    function ENT:DrawDash()
        local state = self:GetEngineState()
        local on = state == 1 or state == 2
        local rpm = on and self:GetEngineRPM() or 0
        self.dashNeedle = ExpDecay( self.dashNeedle or 0, rpm, 12, FrameTime() )

        cam.Start3D2D( self:LocalToWorld( DASH_POS ), self:LocalToWorldAngles( DASH_ANG ), DASH_SCALE )
            NoTexture()
            if not on then
                 
                SetDrawColor( 0, 0, 0, 215 )
                DrawRect( 36, 100, 450, 320 )
            end

             
            local a = tachAngle( self.dashNeedle )
            local dx, dy = Cos( a ), Sin( a )
            local px, py = -dy, dx
            SetDrawColor( 255, 60, 30, 60 )
            DrawPoly( { { x = HUB_X + px * 5, y = HUB_Y + py * 5 }, { x = HUB_X + dx * 112 + px * 2.5, y = HUB_Y + dy * 112 + py * 2.5 }, { x = HUB_X + dx * 112 - px * 2.5, y = HUB_Y + dy * 112 - py * 2.5 }, { x = HUB_X - px * 5, y = HUB_Y - py * 5 } } )
            SetDrawColor( NEEDLE )
            DrawPoly( { { x = HUB_X - dx * 14 + px * 3, y = HUB_Y - dy * 14 + py * 3 }, { x = HUB_X + dx * 110 + px * 1.2, y = HUB_Y + dy * 110 + py * 1.2 }, { x = HUB_X + dx * 110 - px * 1.2, y = HUB_Y + dy * 110 - py * 1.2 }, { x = HUB_X - dx * 14 - px * 3, y = HUB_Y - dy * 14 - py * 3 } } )
             
            draw.RoundedBox( 13, HUB_X - 13, HUB_Y - 13, 26, 26, Color( 38, 39, 42 ) )
            draw.RoundedBox( 9, HUB_X - 9, HUB_Y - 9, 18, 18, Color( 62, 64, 68 ) )

            if on then
                 
                local gear = self:GetGear()
                local g = gear == 0 and "N" or ( gear < 0 and "R" or tostring( math.min( gear, 9 ) ) )
                SetDrawColor( LCD )
                drawDigit( g, 248, 268, 34, 50, 6 )

                 
                local mph = math.floor( self:GetVelocity():Length() * 0.05682 + 0.5 )
                local txt = tostring( math.min( mph, 999 ) )
                local x = 422
                for i = #txt, 1, -1 do
                    x = x - 30
                    drawDigit( txt:sub( i, i ), x, 268, 26, 50, 6 )
                end

                 
                local trip = string.format( "%.1f", ( self.tripDistance or 0 ) / 63360 )
                local tx = 424
                for i = #trip, 1, -1 do
                    local ch = trip:sub( i, i )
                    if ch == "." then
                        DrawRect( tx - 4, 254, 3, 3 ) tx = tx - 5
                    else
                        tx = tx - 12
                        drawDigit( ch, tx, 236, 10, 20, 2.5 )
                    end
                end

                 
                local boost = Clamp( ( self.rpmFraction or 0 ) * self:GetEngineThrottle() * 1.15, 0, 1 )
                local n = math.floor( boost * 8 + 0.5 )
                for i = 1, 8 do
                    SetDrawColor( i <= n and LCD or LCD_GHOST )
                    DrawRect( 270 + ( i - 1 ) * 8, 243, 6, 6 )
                end

                 
                if rpm > 13200 and CurTime() % 0.2 < 0.1 then
                    SetDrawColor( 255, 255, 255, 200 )
                    DrawRect( 255, 115, 18, 18 )
                end
            end
        cam.End3D2D()
    end

    function ENT:Draw()
        self:DrawModel()

        local pos = self:LocalToWorld( DASH_POS )
        local eye = EyePos()
        if eye:DistToSqr( pos ) > 300 * 300 then return end
         
        if ( eye - pos ):Dot( self:LocalToWorld( DASH_N ) - self:GetPos() ) <= 0 then return end

        self:DrawDash()
    end

    function ENT:OnUpdateMisc()
        BaseClass.OnUpdateMisc( self )
        self.tripDistance = ( self.tripDistance or 0 ) + self:GetVelocity():Length() * FrameTime()
    end

     
     
     
    local DRIVER_POSE_DATA = {
        ["ValveBiped.Bip01_Spine"] = Angle( 0, 11.5, 0 ),
        ["ValveBiped.Bip01_Spine1"] = Angle( 0, 11.5, 0 ),
        ["ValveBiped.Bip01_Spine2"] = Angle( 0, 5.75, 0 ),
        ["ValveBiped.Bip01_Neck1"] = Angle( 0, -11.5, 0 ),
        ["ValveBiped.Bip01_Head1"] = Angle( 0, -11.5, 0 ),

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -17.5, -21, -5 ),
        ["ValveBiped.Bip01_L_Forearm"] = Angle( -4, 18.5, 0 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 15, -23, 2.5 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( 0.5, 13.5, 0 ),

        ["ValveBiped.Bip01_L_Thigh"] = Angle( -6, -10, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( -20, 75, 0 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 6, -10, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 20, 75, 0 ),
        ["ValveBiped.Bip01_L_Foot"] = Angle( 0, -25, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( 0, -25, 0 )
    }

    local FrameTime = FrameTime
    local ExpDecayAngle = Glide.ExpDecayAngle

    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex > 1 then
            return BaseClass.GetSeatBoneManipulations( self, seatIndex )
        end

        local dt = FrameTime()
        local resting = self:GetVelocity():Length() < 50

         
        local thigh = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Thigh"]
        local calf = DRIVER_POSE_DATA["ValveBiped.Bip01_L_Calf"]

        thigh[1] = ExpDecayAngle( thigh[1], resting and -30 or -6, 5, dt )
        thigh[2] = ExpDecayAngle( thigh[2], resting and 45 or -10, 5, dt )
        thigh[3] = ExpDecayAngle( thigh[3], resting and -5 or 0, 5, dt )

        calf[1] = ExpDecayAngle( calf[1], resting and 5 or -20, 5, dt )
        calf[2] = ExpDecayAngle( calf[2], resting and -30 or 75, 5, dt )

        return DRIVER_POSE_DATA
    end
end

if SERVER then
    ENT.SpawnPositionOffset = Vector( 0, 0, 12 )
    ENT.StartupTime = 0.45  
    ENT.BurnoutForce = 55
    ENT.TiltForce = 680
    ENT.WheelieMaxAng = 40
    ENT.WheelieForce = 600

    function ENT:GetSpawnColor()
         
        return Color( 118, 122, 128 )
    end

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, -6 ) )
    end

    function ENT:GetGears()
        return {
            [-1] = 2.9,
            [0] = 0,
            [1] = 3.0,
            [2] = 2.38,
            [3] = 1.96,
            [4] = 1.68,
            [5] = 1.48,
            [6] = 1.32
        }
    end

    function ENT:CreateFeatures()
        self:SetHeadlightColor( Vector( 1, 1, 1 ) )
        self:SetTurboCharged( true )

        self:SetSteerConeMaxAngle( 0.32 )
        self:SetForwardTractionMax( 2900 )
        self:SetSideTractionMax( 3000 )

        self:SetSuspensionLength( 7 )
        self:SetSpringStrength( 620 )
        self:SetSpringDamper( 1700 )

        self:SetTransmissionEfficiency( 0.75 )
        self:SetDifferentialRatio( 0.62 )
        self:SetBrakePower( 2700 )

        self:SetMinRPM( 1100 )
        self:SetMaxRPM( 14000 )
        self:SetMinRPMTorque( 1700 )
        self:SetMaxRPMTorque( 2500 )

         
        self:CreateSeat( Vector( -19.5, 0, 36.5 ), Angle( 0, 270, -35 ), Vector( 0, 60, 0 ), true )

        self:CreateWheel( FRONT_AXLE + Vector( 0, 0, MOUNT_RAISE ), { steerMultiplier = 1, radius = 13.3 } )
        self:CreateWheel( REAR_AXLE + Vector( 0, 0, MOUNT_RAISE ), { radius = 14.2 } )

        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end
    end
end


-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/glide_towtruck.lua
AddCSLuaFile()

 
 
 

DEFINE_BASECLASS( "base_glide_car" )
ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "International S1900 - Dépanneuse"
ENT.GlideCategory = "ModernlyRP - Engins de chantier"  
ENT.Author = "Fritas"
ENT.ChassisModel = "models/towtruck/chassis.mdl"
ENT.CanSwitchSiren = true
local WHEEL_MODEL_FRONT = "models/towtruck/wheel_front.mdl"
local WHEEL_MODEL_REAR = "models/towtruck/wheel_rear.mdl"

local TRAVEL = 15.70

local MOUNT_Z_FRONT = -14.90
local MOUNT_Z_REAR = -14.67
local AXLE_FRONT, AXLE_MID, AXLE_REAR = 116.3, -54.5, -107.9
local TRACK_FRONT, TRACK_REAR = 46.3, 48.4
local BOOM_REST = 0.329  

if CLIENT then
    ENT.CameraOffset = Vector( -480, 0, 160 )

    ENT.HornSound = ")glide/horns/large_truck_horn_1.wav"
    ENT.ReverseSound = ")glide/alarms/reverse_warning.wav"
    ENT.ExhaustPopSound = ""

    ENT.ExhaustOffsets = {
        { pos = Vector( -81.2, 17.6, -18.8 ), angle = Angle( 0, 0, 0 ) }
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 118.0, 0, 22 ), angle = Angle(), width = 60 }
    }
    ENT.EngineFireOffsets = {
        { offset = Vector( 118.0, 0, 18 ), angle = Angle() }
    }
    ENT.Headlights = {
        { offset = Vector( 149.0, 44.6, 9.7 ) },
        { offset = Vector( 149.0, -44.6, 9.7 ) }
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 150.9, 44.6, 9.7 ), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector( 150.9, -44.6, 9.7 ), dir = Vector( 1, 0, 0 ) },
        { type = "taillight", offset = Vector( -148.2, 50.6, 1.9 ), dir = Vector( -1, 0, 0 ), size = 18 },
        { type = "taillight", offset = Vector( -148.2, -50.6, 1.9 ), dir = Vector( -1, 0, 0 ), size = 18 },

        { type = "brake", offset = Vector( -148.2, 50.6, 1.9 ), dir = Vector( -1, 0, 0 ), size = 22 },
        { type = "brake", offset = Vector( -148.2, -50.6, 1.9 ), dir = Vector( -1, 0, 0 ), size = 22 },
        { type = "reverse", offset = Vector( -148.2, 50.6, -9.0 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -148.2, -50.6, -9.0 ), dir = Vector( -1, 0, 0 ) },
        { type = "signal_left", offset = Vector( 145.4, 45.6, 24.1 ), dir = Vector( 1, 0, 0 ),
          color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( 145.4, -45.6, 24.1 ), dir = Vector( 1, 0, 0 ),
          color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_left", offset = Vector( -148.5, 60.4, -1.8 ), dir = Vector( -1, 0, 0 ),
          color = Glide.DEFAULT_TURN_SIGNAL_COLOR },
        { type = "signal_right", offset = Vector( -148.5, -60.4, -1.8 ), dir = Vector( -1, 0, 0 ),
          color = Glide.DEFAULT_TURN_SIGNAL_COLOR }
    }

    local BEACON = Color( 255, 146, 30 )
    ENT.SirenCycle = 0.9
    ENT.SirenLights = {
        { offset = Vector( 18.9, 53.3, 89.2 ), dir = Vector( 0, 0, 1 ),
          time = 0.0, duration = 0.45, bodygroup = 6,
          color = BEACON, size = 44, lightRadius = 220 },
        { offset = Vector( 18.9, -53.3, 89.2 ), dir = Vector( 0, 0, 1 ),
          time = 0.45, duration = 0.45, bodygroup = 7,
          color = BEACON, size = 44, lightRadius = 220 }
    }

    function ENT:OnUpdateAnimations()
        BaseClass.OnUpdateAnimations( self )
        self:SetPoseParameter( "tow_lift", BOOM_REST )
        self:InvalidateBoneCache()
    end

     
     
    local BADGE_MAT = Material( "models/towtruck/badge_international" )
    local BADGE_X, BADGE_Z, BADGE_W, BADGE_H = 156.7, 20.5, 22, 2.75
    local BADGE_CORNERS = {
        Vector( BADGE_X, -BADGE_W / 2, BADGE_Z + BADGE_H / 2 ), Vector( BADGE_X, BADGE_W / 2, BADGE_Z + BADGE_H / 2 ),
        Vector( BADGE_X, BADGE_W / 2, BADGE_Z - BADGE_H / 2 ), Vector( BADGE_X, -BADGE_W / 2, BADGE_Z - BADGE_H / 2 )
    }
    local badgeColor = Color( 255, 255, 255 )
    function ENT:DrawBadge()
        local center = self:LocalToWorld( Vector( BADGE_X, 0, BADGE_Z ) )
        if EyePos():DistToSqr( center ) > 1500 * 1500 then return end
         
        local light = render.GetLightColor( center )
        local k = math.Clamp( math.max( light.x, light.y, light.z ) * 1.6, 0.08, 1 )
        badgeColor.r, badgeColor.g, badgeColor.b = 255 * k, 255 * k, 255 * k
        render.SetMaterial( BADGE_MAT )
        render.DrawQuad( self:LocalToWorld( BADGE_CORNERS[1] ), self:LocalToWorld( BADGE_CORNERS[2] ),
            self:LocalToWorld( BADGE_CORNERS[3] ), self:LocalToWorld( BADGE_CORNERS[4] ), badgeColor )
    end
    function ENT:Draw()
        self:DrawModel()
        self:DrawBadge()
    end
    function ENT:DrawTranslucent()
        self:DrawModel()
    end

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 118.0, 0, 14 )
        stream:LoadPreset( "hauler" )
    end
end

function ENT:ChangeSirenState( state )
    if not self.CanSwitchSiren then return end
    self:SetSirenState( math.floor( state ) % 2 )

    if SERVER and WireLib then
        WireLib.TriggerOutput( self, "SirenState", self:GetSirenState() )
    end
end

if SERVER then
    ENT.ChassisMass = 5000
    ENT.SpawnPositionOffset = Vector( 0, 0, 60 )

    function ENT:GetSpawnColor()
        return Color( 238, 238, 234 )
    end
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake_or_taillight", bodyGroupId = 2, subModelId = 1 },
        { type = "reverse", bodyGroupId = 3, subModelId = 1 },
        { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 5, subModelId = 1 }
    }
    function ENT:GetGears()
        return {
            [-1] = 3.0,
            [0] = 0,
            [1] = 3.2,
            [2] = 1.9,
            [3] = 1.3,
            [4] = 0.95
        }
    end

    function ENT:CreateFeatures()
        self:SetMaxSteerAngle( 40 )
        self:SetBrakePower( 14286 )
        self:SetCounterSteer( 0.2 )
        self:SetDifferentialRatio( 1.3 )

        self:SetMinRPMTorque( 5000 )
        self:SetMaxRPMTorque( 6500 )

        self:SetPowerDistribution( -1 )
        self:SetForwardTractionMax( 12381 )
        self:SetSideTractionMultiplier( 95 )
        self:SetSideTractionMaxAng( 18.5 )
        self:SetSideTractionMax( 11429 )
        self:SetSideTractionMin( 10358 )
        self:SetSuspensionLength( TRAVEL )
        self:SetSpringStrength( 929 )
        self:SetSpringDamper( 5948 )

        self:CreateSeat( Vector( 34.5, 24.1, 16.0 ), Angle( 0, 270, -5 ),
            Vector( 0, 105, -25 ), true )
        self:CreateSeat( Vector( 34.5, -24.1, 16.0 ), Angle( 0, 270, -5 ),
            Vector( 0, -105, -25 ), true )
        local function wheel( x, y, z, model, steers )
            self:CreateWheel( Vector( x, y, z ), {
                model = model,
                modelAngle = Angle( 0, y > 0 and 90 or -90, 0 ),
                useModelSize = true,
                steerMultiplier = steers and 1 or 0
            } )
        end
        wheel( AXLE_FRONT, TRACK_FRONT, MOUNT_Z_FRONT, WHEEL_MODEL_FRONT, true )
        wheel( AXLE_FRONT, -TRACK_FRONT, MOUNT_Z_FRONT, WHEEL_MODEL_FRONT, true )
        wheel( AXLE_MID, TRACK_REAR, MOUNT_Z_REAR, WHEEL_MODEL_REAR, false )
        wheel( AXLE_MID, -TRACK_REAR, MOUNT_Z_REAR, WHEEL_MODEL_REAR, false )
        wheel( AXLE_REAR, TRACK_REAR, MOUNT_Z_REAR, WHEEL_MODEL_REAR, false )
        wheel( AXLE_REAR, -TRACK_REAR, MOUNT_Z_REAR, WHEEL_MODEL_REAR, false )
    end
end


-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/brute_stockade_gruppe6.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "International 4300 Brinks (transport de fonds)"
ENT.GlideCategory = "Rockford - Services"
ENT.ChassisModel = "models/props_vehicles/lcp/brute_stockade/brute_stockade.mdl"
ENT.ExplosionGibs = { "models/props_vehicles/lcp/brute_stockade/brute_stockade.mdl" }
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/glide/lcp/brute_stockade_brinks.png"

if CLIENT then
     
     
     
     
     
    ENT.StartSound = "Glide.Engine.TruckStart"
    ENT.StartedSound = "glide/engines/start_tail_truck.wav"
    ENT.StoppedSound = "glide/engines/shut_down_truck_1.wav"
    ENT.ExhaustPopSound = ""
    ENT.HornSound = "glide/horns/large_truck_horn_2.wav"
    ENT.ReverseSound = "glide/alarms/reverse_warning.wav"
    ENT.BrakeLoopSound = "glide/wheels/rig_brake_disc_1.wav"
    ENT.BrakeReleaseSound = "glide/wheels/rig_brake_release.wav"
    ENT.BrakeSqueakSound = "Glide.Brakes.Squeak"
    ENT.CameraOffset = Vector( -450, 0, 110 )
    ENT.CameraAngleOffset = Angle( 5, 0, 0 )
    ENT.ExhaustAlpha = 30
    ENT.ExhaustOffsets = {
        { pos = Vector( -60,-54,-13 ), angle = Angle( -10, 90, 0 ), scale = 2 },
        { pos = Vector( -56,-54,-13 ), angle = Angle( -10, 90, 0 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 146, 0, 28 ), angle = Angle( -20, 0, 0 ), width = 50 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 146, 0, 28 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 135,43,20 ) },
        { offset = Vector( 135,-43,20 ) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector( -159,46,25 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },
        { type = "reverse", offset = Vector( -159,-46,25 ), dir = Vector( -1, 0, 0 ), size = 40, color = COLOR_REARLIGHT },	
 
        { type = "brake", offset = Vector( -159,46,84 ), dir = Vector( -1, 0, 0 ), size = 60 },
        { type = "brake", offset = Vector( -159,-46,84 ), dir = Vector( -1, 0, 0 ), size = 60 },             		
 
		{ type = "taillight", offset = Vector( -159,46,36 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50 },   
		{ type = "taillight", offset = Vector( -159,-46,36 ), dir = Vector( -1, 0, 0 ), color = COLOR_REARLIGHT, size = 50},	
 
        { type = "headlight", offset = Vector( 135,43,20 ), dir = Vector( 1, 0, 0 ), size = 30 },
        { type = "headlight", offset = Vector( 135,-43,20 ), dir = Vector( 1, 0, 0 ), size = 30  },	
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "hauler" )
    end
end

if SERVER then

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 10, 0, -15 ) )
    end
	
    ENT.LightBodygroups = {
        { type = "headlight", bodyGroupId = 1, subModelId = 1 },
        { type = "brake", bodyGroupId = 2, subModelId = 1 },
        { type = "reverse", bodyGroupId = 3, subModelId = 1 },
    }
	
    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1300
    ENT.IsHeavyVehicle = true
     
    ENT.SuspensionHeavySound = "Glide.Suspension.CompressTruck"
    ENT.SuspensionDownSound = "Glide.Suspension.Stress"
    ENT.BurnoutForce = 15
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 2,
            [0] = 0,
            [1] = 1.54,
            [2] = 1.15,
            [3] = 0.8,
            [4] = 0.6,
            [5] = 0.5,
            [6] = 0.3
        }
    end

     
     
     
     
    local LIVREE = "models/props_vehicles/lcp/brute_stockade/stockade_brinks"

    function ENT:CreateFeatures()
		self:SetColor( Color( 255, 255, 255, 255 ) )

        for i, mat in ipairs( self:GetMaterials() ) do
            if string.find( mat, "stockade_sign_1", 1, true ) then
                self:SetSubMaterial( i - 1, LIVREE )
            end
        end

        self.engineBrakeTorque = 600
		
        self:SetSuspensionLength( 17 )
        self:SetSpringStrength( 600 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.75 )
        self:SetPowerDistribution( -0.9 )
        self:SetBrakePower( 2500 )

        self:SetMinRPMTorque( 2500 )
        self:SetMaxRPMTorque( 3100 )
        self:SetMinRPM( 2000 ) 
        self:SetMaxRPM( 18000 ) 

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1000 )
        self:SetSteerConeMaxAngle( 0.30 )
		self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 3800 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 2400 )
        self:SetSideTractionMin( 800 )
		
		self:SetTurboCharged( false )
		self:SetFastTransmission( false ) 

        self:CreateSeat( Vector( 20,31,29 ), Angle( 0, -90, 0 ), Vector( 40.0,100,50 ), true )
		
        self:CreateSeat( Vector( 38, -31, 31 ), Angle( 0, -90, 18 ), Vector( 40.0,-100,50 ), true )       
		self:CreateSeat( Vector( -130, -39, 29 ), Angle( 0, 0, 0 ), Vector( -240.0,-30,50 ), true )
		self:CreateSeat( Vector( -130, 39, 29 ), Angle( 0, 180, 0 ), Vector( -240.0,30,50  ), true )
		self:CreateSeat( Vector( -80, -39, 29 ), Angle( 0, 0, 0 ), Vector( -240.0,-30,50 ), true )
		self:CreateSeat( Vector( -80, 39, 29 ), Angle( 0, 180, 0 ), Vector( -240.0,30,50  ), true )

        self:CreateWheel( Vector( 101,44,6 ), {
            model = "models/props_vehicles/lcp/wheel26.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( 101,-44,6 ), {
            model = "models/props_vehicles/lcp/wheel26.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),
            steerMultiplier = 1,
        } )

        self:CreateWheel( Vector( -99,44,6 ), {
            model = "models/props_vehicles/lcp/wheel26.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),

        } )

        self:CreateWheel( Vector(-99,-44,6 ), {
            model = "models/props_vehicles/lcp/wheel26.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            modelScale = Vector( 1, 0.4, 1 ),

        } )        

        self:ChangeWheelRadius( 25  )
    end
	
end



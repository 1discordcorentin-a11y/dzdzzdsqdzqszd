-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/camaro_zl1_rpd.lua
 
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car" 
ENT.PrintName = "Chevrolet Camaro ZL1 RPD"
ENT.GlideCategory = "Rockford - Urgences"
ENT.CanSwitchSiren = true
ENT.ChassisModel = "models/modernlyrp/camaro_rpd/camaro_zl1_rpd.mdl"
ENT.ExplosionGibs = { "models/modernlyrp/camaro_rpd/camaro_zl1_rpd.mdl" }
ENT.Author = "Turn 10,MoonLight"
ENT.IconOverride = "materials/entities/camaro_zl1_rpd.png"
ENT.StartSound = "camaro5/checamaross10/start.wav"
ENT.StartTailSound = "camaro5/checamaross10/startup.wav"
    local POSE_DATA = {

        ["ValveBiped.Bip01_L_Forearm"] = Angle( -1, -35, 0 ),			

        ["ValveBiped.Bip01_R_Forearm"] = Angle( 2, -35, 0 ),				

        ["ValveBiped.Bip01_L_UpperArm"] = Angle( 0, 15, 0 ),			
		
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 0, 15, 0 ),
    }

	
    function ENT:GetSeatBoneManipulations( seatIndex )
        if seatIndex == 1 then
            return POSE_DATA
		else
			return POSE_DATA_PASS
        end
    end
if CLIENT then

    ENT.HornSound = "glide/horns/police_horn_1.wav"
	
    ENT.CameraOffset = Vector( -245, 0, 61 )
    ENT.CameraAngleOffset = Angle( 4, 0, 0 )
    ENT.ExhaustAlpha = 20
    ENT.ExhaustOffsets = {
        { pos = Vector( -101.472,28.1515,6.78799 ), scale = 2 },
        { pos = Vector( -102.765,23.5635,6.78794 ), scale = 2 },
        { pos = Vector( -101.472,-28.1515,6.78799 ), scale = 2 },
        { pos = Vector( -102.765,-23.5635,6.78794 ), scale = 2 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 107, 0, 2 ), angle = Angle( -20, 0, 0 ), width = 45 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 107, 0, 2 ), angle = Angle( 0, 90, 0 ) }, 
    }

    ENT.Headlights = {
        { offset = Vector( 97, 28, 4 ),color = Color(255,255,255) },
        { offset = Vector( 97, -28, 4 ),color = Color(255,255,255) },
    }

    ENT.LightSprites = {
 
        { type = "reverse", offset = Vector(-102.147,22.7422,20.3804), dir = Vector( -1, 0, 0 ), size = 15, color  = Color(255,255,255,100) },
        { type = "reverse", offset = Vector(-102.147,-22.7422,20.3804), dir = Vector( -1, 0, 0 ), size = 15, color  = Color(255,255,255,100) },
 
	{ type = "taillight", offset = Vector(-96.7313,30.7128,31.9053), dir = Vector( -1, 0, 0 ), size = 35, color  = Color(255,0,0,100), lightRadius = 15 },
        { type = "taillight", offset = Vector(-100.0623,20.8425,31.8961), dir = Vector( -1, 0, 0 ), size = 35, color  = Color(255,0,0,100), lightRadius = 15 },	
	{ type = "taillight", offset = Vector(-96.7313,-30.7128,31.9053), dir = Vector( -1, 0, 0 ), size = 35, color  = Color(255,0,0,100), lightRadius = 15 },
        { type = "taillight", offset = Vector(-100.0623,-20.8425,31.8961), dir = Vector( -1, 0, 0 ), size = 35, color  = Color(255,0,0,100), lightRadius = 15 },	

	{ type = "taillight", offset = Vector(-95.7313,30.7128,31.9053), dir = Vector( -1, 0, 0 ), size = 10, color  = Color(255,0,0), lightRadius = 15 },
        { type = "taillight", offset = Vector(-99.0623,20.8425,31.8961), dir = Vector( -1, 0, 0 ), size = 10, color  = Color(255,0,0), lightRadius = 15 },	
	{ type = "taillight", offset = Vector(-95.7313,-30.7128,31.9053), dir = Vector( -1, 0, 0 ), size = 10, color  = Color(255,0,0), lightRadius = 15 },
        { type = "taillight", offset = Vector(-99.0623,-20.8425,31.8961), dir = Vector( -1, 0, 0 ), size = 10, color  = Color(255,0,0), lightRadius = 15 },	
 
	{ type = "brake", offset = Vector(-101.624,0,38.2465), dir = Vector( -1, 0, 0 ), size = 10, color  = Color(255,0,0), lightRadius = 15 },
        { type = "brake", offset = Vector(-100.0623,20.8425,31.8961), dir = Vector( -1, 0, 0 ), size = 35, color  = Color(255,0,0,100), lightRadius = 15 },	
        { type = "brake", offset = Vector(-100.0623,-20.8425,31.8961), dir = Vector( -1, 0, 0 ), size = 35, color  = Color(255,0,0,100), lightRadius = 15 },	
 
	 
        { type = "headlight", offset = Vector(93.6298,28.2033,24.9499),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,28.045,24.6086),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,27.8995,24.2605),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,27.8025,23.881),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,27.7255,23.5187),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,27.6798,23.1563),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,27.6827,22.7768),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6059,27.7283,22.4202),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.5649,27.8253,22.0435),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.4653,27.9709,21.6384),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.4174,28.1506,21.3074),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.3105,28.3874,20.965),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.1922,28.6756,20.634),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.0881,29.0094,20.3601),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.0069,29.3946,20.1147),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.2914,33.6347,25.2574),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.2049,33.8525,24.8917),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.1314,34.0609,24.5215),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.0611,34.1998,24.1256),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9997,34.2762,23.7505),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9787,34.3248,23.3476),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9427,34.3457,22.9516),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9111,34.3179,22.5487),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.8918,34.2276,22.1806),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9212,34.1164,21.7985),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9272,33.9567,21.4165),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9258,33.7552,21.0691),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9344,33.5468,20.7357),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9896,33.2273,20.4648),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-28.2033,24.9499),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-28.045,24.6086),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-27.8995,24.2605),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-27.8025,23.881),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-27.7255,23.5187),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-27.6798,23.1563),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6298,-27.6827,22.7768),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.6059,-27.7283,22.4202),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.5649,-27.8253,22.0435),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.4653,-27.9709,21.6384),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.4174,-28.1506,21.3074),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.3105,-28.3874,20.965),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.1922,-28.6756,20.634),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.0881,-29.0094,20.3601),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(93.0069,-29.3946,20.1147),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.2914,-33.6347,25.2574),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.2049,-33.8525,24.8917),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.1314,-34.0609,24.5215),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(92.0611,-34.1998,24.1256),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9997,-34.2762,23.7505),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9787,-34.3248,23.3476),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9427,-34.3457,22.9516),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9111,-34.3179,22.5487),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.8918,-34.2276,22.1806),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9212,-34.1164,21.7985),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9272,-33.9567,21.4165),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9258,-33.7552,21.0691),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9344,-33.5468,20.7357),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
        { type = "headlight", offset = Vector(91.9896,-33.2273,20.4648),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 7  },
	 
        { type = "headlight", offset = Vector(94.7716,31.0192,23.0233),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 45, beamType = "high"  },
        { type = "headlight", offset = Vector(94.7716,-31.0192,23.0233),color = Color(255,255,255,100), dir = Vector( 1, 0, 0 ), size = 45, beamType = "high"   },
        { type = "headlight", offset = Vector(94.7716,31.0192,23.0233),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 13, beamType = "high"  },
        { type = "headlight", offset = Vector(94.7716,-31.0192,23.0233),color = Color(255,255,255), dir = Vector( 1, 0, 0 ), size = 13, beamType = "high"   },
 
        { type = "taillight", offset = Vector( 20.3499,17.6509,35.1058), dir = Vector( -1, 0, 0 ), size = 0, color  = (Color(35,141,239)), lightRadius = 35 },
 
 
        { type = "signal_left", offset = Vector(-95.7313,30.7128,31.9053), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
        { type = "signal_left", offset = Vector(96.8949,23.4189,23.5584), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_left", offset = Vector(96.3963,23.6671,20.4261), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
 
        { type = "signal_right", offset = Vector(-95.7313,-30.7128,31.9053), dir = Vector( -1, 0, 0 ), color = Color(255,0,0), size = 15 },
        { type = "signal_right", offset = Vector(96.8949,-23.4189,23.5584), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
        { type = "signal_right", offset = Vector(96.3963,-23.6671,20.4261), dir = Vector( 1, 0, 0 ), color = Color(255,93,0), size = 15 },
    }

    ENT.SirenLights = {
         
        { offset = Vector( -10.2803, -22.8555, 56.2727 ), time = 0, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -10.2803, -9.9585, 56.2727 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -10.2803, -3.38175, 56.2727 ), time = 0, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -22.905, -22.8555, 56.2727 ), time = 0, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -22.905, -9.9585, 56.2727 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_B },
        { offset = Vector( -22.905, -3.38175, 56.2727 ), time = 0, color = Glide.DEFAULT_SIREN_COLOR_B },

         
        { offset = Vector( -10.2803, 22.8555, 56.2727 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -10.2803, 9.9585, 56.2727 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -10.2803, 3.38175, 56.2727 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -22.905, 22.8555, 56.2727 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -22.905, 9.9585, 56.2727 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_A },
        { offset = Vector( -22.905, 3.38175, 56.2727 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_A },

         
        { offset = Vector( 113.45, -10.4166, 18.2639 ), dir = Vector( 1, 0, 0 ), time = 0, color = Glide.DEFAULT_SIREN_COLOR_A, lightRadius = 0 },
        { offset = Vector( 105.775, -12.3684, 7.84472 ), dir = Vector( 1, 0, 0 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A, lightRadius = 0 },
        { offset = Vector( -103.58, -22.9866, 23.1244 ), dir = Vector( -1, 0, 0 ), time = 0.25, color = Glide.DEFAULT_SIREN_COLOR_A, lightRadius = 0 },

         
        { offset = Vector( 113.45, 10.4166, 18.2639 ), dir = Vector( 1, 0, 0 ), time = 0.5, color = Glide.DEFAULT_SIREN_COLOR_B, lightRadius = 0 },
        { offset = Vector( 105.775, 12.3684, 7.84472 ), dir = Vector( 1, 0, 0 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B, lightRadius = 0 },
        { offset = Vector( -103.58, 22.9866, 23.1244 ), dir = Vector( -1, 0, 0 ), time = 0.75, color = Glide.DEFAULT_SIREN_COLOR_B, lightRadius = 0 },
    }

    function ENT:OnCreateEngineStream( stream )
        stream.offset = Vector( 50, 0, 50 )
        stream:LoadPreset( "checamarozl112" )
    end
end

    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

         
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_gauge", self._SmoothSpeed)


         
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)

        self:SetPoseParameter( "vehicle_steer", self:GetSteering() )
        self:InvalidateBoneCache()

    end

if SERVER then


local function SetupMaterialChangeChecker(ent)
    if not IsValid(ent) then return end


    ent._LastEngineState = ent:GetEngineState()
    ent._LastHeadlightState = ent:GetHeadlightState()

    timer.Create("CheckEngineState" .. ent:EntIndex(), 0.3, 0, function()
        if not IsValid(ent) then
            timer.Remove("CheckEngineState" .. ent:EntIndex())
            return
        end

        local currentEngineState = ent:GetEngineState()
        local currentHeadlightState = ent:GetHeadlightState()


        if ent._LastEngineState ~= currentEngineState or ent._LastHeadlightState ~= currentHeadlightState then
            ent._LastEngineState = currentEngineState
            ent._LastHeadlightState = currentHeadlightState

            if currentEngineState == 2 and currentHeadlightState == 2 then
                 
                ent:SetSubMaterial( 15, "checamarozl112/priborka_on" )   


            elseif currentEngineState == 2 and currentHeadlightState == 1 then
                 
                ent:SetSubMaterial( 15, "checamarozl112/priborka_on" )  

            else
                 
                ent:SetSubMaterial( 15, "checamarozl112/priborka" )  

           
            end
        end
    end)
end

function ENT:Initialize()
    self.BaseClass.Initialize(self)
    SetupMaterialChangeChecker(self)
end

    ENT.LightBodygroups = {
    { type = "reverse", bodyGroupId = 17, subModelId = 1 },	
    { type = "brake", bodyGroupId = 12, subModelId = 1 },
    { type = "brake_or_taillight", bodyGroupId = 12, subModelId = 1 },
    { type = "headlight", bodyGroupId = 15, subModelId = 1, signal = "left" },
    { type = "headlight", bodyGroupId = 16, subModelId = 1, signal = "right" },
    { type = "headlight", bodyGroupId = 11, subModelId = 1 },	
    { type = "signal_right", bodyGroupId = 14, subModelId = 1 },
    { type = "signal_left", bodyGroupId = 13, subModelId = 1 },
    }

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 0, 0, 0 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 1700
    ENT.IsHeavyVehicle = false
    ENT.BurnoutForce = 30
    ENT.UnflipForce = 50
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 )
    ENT.AirMaxAngularVelocity = Vector( 50, 100, 50 )

    function ENT:GetGears()
        return {

            [-1] = 2.0,
            [0] = 0,
            [1] = 2.6,
            [2] = 1.6,
            [3] = 1.2,
            [4] = 1.0,
            [5] = 0.8,
            [6] = 0.6
        }
    end

    function ENT:CreateFeatures()

        self.engineBrakeTorque = 700
		
        self:SetSuspensionLength( 8 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2000 )


        self:SetDifferentialRatio( 2 ) 
        self:SetTransmissionEfficiency( 0.4 )
        self:SetPowerDistribution( -0.6 )
        self:SetBrakePower( 3500 )

        self:SetMinRPMTorque( 4000 )
        self:SetMaxRPMTorque( 8500 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 19500 ) 

        self:SetMaxSteerAngle( 30 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 800 )
        self:SetSteerConeMaxAngle( 0.30 )
	self:SetCounterSteer ( 0.2 )

        self:SetForwardTractionMax( 4800 )
        self:SetSideTractionMultiplier( 55 )
        self:SetSideTractionMaxAng( 45 )
        self:SetSideTractionMax( 4200 )
        self:SetSideTractionMin( 2500 )
		
		self:SetTurboCharged( true )
		self:SetFastTransmission( false )  

        self:CreateSeat( Vector( -12,18,3), Angle( 0, -90, 5 ), Vector( 20.0,80,50 ), true )

        self:CreateWheel( Vector( 68.0721,35.1208,13 ), {
            model = "models/wheels/camaro5/wheel_checamarozl112.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector( 68.0721,-35.1208,13 ), {
            model = "models/wheels/camaro5/wheel_checamarozl112.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            steerMultiplier = 1,
            radius = 17
        } )

        self:CreateWheel( Vector( -59.4613,35.8411,12 ), {
            model = "models/wheels/camaro5/wheel_checamarozl112.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            radius = 18
        } )

        self:CreateWheel( Vector( -59.4613,-35.8411,12 ), {
            model = "models/wheels/camaro5/wheel_checamarozl112.mdl",
            modelAngle = Angle( 0, -180, 0 ),
            modelScale = Vector( 1.07, 0.5, 1.07 ),
           useModelSize = false,
            radius = 18
        } )        
    end	
end
function ENT:GetSpawnColor()
    return Color( 255, 255, 255 )
end



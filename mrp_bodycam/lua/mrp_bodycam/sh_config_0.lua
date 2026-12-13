-- oink.industries
-- lua source: addons/mrp_bodycam/lua/mrp_bodycam/sh_config.lua




local B = MRP_Bodycam

B.Version = "0.1.0"

B.Net = {
	Toggle  = "mrp_bodycam.Toggle",    

	List      = "mrp_bodycam.List",        
	ListReply = "mrp_bodycam.ListReply",   
	Open      = "mrp_bodycam.Open",        
	Data      = "mrp_bodycam.Data",        
	View      = "mrp_bodycam.View",        
	Clock     = "mrp_bodycam.Clock",       

	ExportStart = "mrp_bodycam.ExportStart",   
	ExportChunk = "mrp_bodycam.ExportChunk",   
	ExportAck   = "mrp_bodycam.ExportAck",     
	ExportState = "mrp_bodycam.ExportState",   
	ExportData  = "mrp_bodycam.ExportData",    

	LiveList  = "mrp_bodycam.LiveList",    
	LiveWatch = "mrp_bodycam.LiveWatch",   
}

B.ExportChunk = 30000   

 
 
 
B.ExportRate = 150 * 1024   

 
B.Model = "models/bodycam/axon_body.mdl"

 
B.NW_ON = "mrp_bodycam_on"

 
B.NW_SERVICE = "mrp_bodycam_service"

 
 
 
 
 
 
 
 
 
 
 

B.Magic = "MRPBC"
 
 
 
B.FormatVersion = 4

B.Kind = {
	PLAYER  = 1,
	VEHICLE = 2,
	PROP    = 3,
	NPC     = 4,
}

 
 
B.Pose = {
	"move_x", "move_y", "aim_yaw", "aim_pitch",
	"head_yaw", "head_pitch", "vertical_velocity", "vehicle_steer",
}

 
B.Flag = {
	ALIVE      = 1,
	CROUCH     = 2,
	IN_VEHICLE = 4,
	FLASHLIGHT = 8,
	WEARER     = 16,   
}

 
B.Event = {
	SOUND = 1,
	ANIM  = 2,   
	DEATH = 3,
	RADIO = 4,   
}

B.Dir = "mrp_bodycam"   

 
 
 
 
 
 
 
 
 
 
 
B.ChestBone     = "ValveBiped.Bip01_Spine4"
B.ChestLocalPos = Vector(-1.34, 10.18, -1.12)
B.ChestLocalAng = Angle(7.85, 75.06, 87.07)

 
 
 
B.ViewModelLift = 0      
B.ViewModelBelow = 8     
B.ViewModelForward = 7.5   
B.ViewDrop     = 7      
B.ViewUp       = 4      
B.ChestRight   = 4      
 
 
B.LongGunHoldTypes = { ar2 = true, smg = true, shotgun = true, crossbow = true, rpg = true }
 
 
 
 
B.LongGunFacing = 1
B.LongGunPitchUp = 8   

 
 
 
 
 
 
B.AimFade      = 0
B.AimVMRight   = 0
B.AimVMYaw     = 0
B.AimVMForward = B.ViewModelForward
B.AimVMZnear   = 1
B.LongGunShift = 0      
B.AimShift     = 0

 
 
 
 
 
B.LongGunRight = 0
B.LongGunUp    = 0
B.AimRight     = 0
B.AimUp        = 0
B.ShiftSmoothing = 6    
B.ViewPitchUp  = 5      
B.ChestYaw     = 6      

 
B.Sounds = {
	on     = "modernlyrp/bodycam/bodycam_on.ogg",       
	off    = "modernlyrp/bodycam/bodycam_off.ogg",      
	rappel = "modernlyrp/bodycam/bodycam_rappel.ogg",   
}
B.ReminderSeconds = 120
B.StopTail        = 0.8   
B.ChestPitch   = 0.25   
B.CameraFOV    = 100    
B.StampScale   = 1.7    
B.StampFamily  = "Consolas"   







B.SegmentSeconds = 60   

 
 
 
 
 
 
 

B.LiveW, B.LiveH = 768, 432
B.LiveFPS = 15
B.LiveHold = 3    


-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/maybach_s650_pullman/cl_init.lua
 
 
 

include( "shared.lua" )

ENT.S2G = {
    class = "maybach_s650_pullman",
     
    groups = {
        { state = "lowbeam", mat = "sprites/light_ignorez", bone = nil, anchor = { 153.35, 36.4, 49.96 }, seq = false, s = { 151.35, 36.4, 49.96, 70, 1 }, lod = { 1 }, pal = { { 255, 255, 255, 255 } } },
        { state = "lowbeam", mat = "sprites/light_ignorez", bone = nil, anchor = { 153.35, -36.4, 49.96 }, seq = false, s = { 151.35, -36.4, 49.96, 70, 1 }, lod = { 1 }, pal = { { 255, 255, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { 152.9, 41.047, 51.147 }, seq = false, s = { 150.9, 40.82, 49.47, 40, 1 }, lod = { 1 }, pal = { { 255, 255, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { 152.9, -41.047, 51.147 }, seq = false, s = { 150.9, -40.82, 49.47, 40, 1 }, lod = { 1 }, pal = { { 255, 255, 255, 255 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -160.63, 37.349, 56.583 }, seq = false, s = { -158.63, 31.24, 52.27, 40, 1, -156.51, 34.02, 56.25, 40, 1, -153.14, 38.19, 56.59, 40, 1, -145.09, 39.91, 60.42, 35, 1 }, lod = { 1 }, pal = { { 255, 30, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -160.63, -37.349, 56.587 }, seq = false, s = { -158.63, -31.24, 52.27, 40, 1, -156.51, -34.02, 56.25, 40, 1, -153.14, -38.19, 56.59, 40, 1, -145.09, -39.91, 60.42, 35, 1 }, lod = { 1 }, pal = { { 255, 30, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -160.63, 37.349, 56.583 }, seq = false, s = { -158.63, 31.24, 52.27, 42, 1, -156.51, 34.02, 56.25, 42, 1, -153.14, 38.19, 56.59, 42, 1, -145.09, 39.91, 60.42, 37, 1 }, lod = { 1 }, pal = { { 255, 30, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -160.63, -37.349, 56.587 }, seq = false, s = { -158.63, -31.24, 52.27, 42, 1, -156.51, -34.02, 56.25, 42, 1, -153.14, -38.19, 56.59, 42, 1, -145.09, -39.91, 60.42, 37, 1 }, lod = { 1 }, pal = { { 255, 30, 0, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -162.63, -34.68, 50.587 }, seq = false, s = { -156.81, -38.06, 50.94, 35, 1, -160.63, -29.49, 50, 35, 1 }, lod = { 1 }, pal = { { 255, 255, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -162.63, 34.68, 50.587 }, seq = false, s = { -160.63, 29.49, 50, 35, 1, -155.65, 39.51, 51.45, 25, 1 }, lod = { 1 }, pal = { { 255, 255, 255, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { -154.68, 38.825, 60.242 }, seq = false, s = { -152.68, 37.28, 60.17, 35, 1 }, lod = { 1 }, pal = { { 255, 140, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { 71.39, 56.25, 68.11 }, seq = false, s = { 71.39, 54.25, 68.11, 30, 1 }, lod = { 1 }, pal = { { 255, 140, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { 152.9, 41.047, 51.147 }, seq = false, s = { 150.9, 40.82, 49.47, 40, 1 }, lod = { 1 }, pal = { { 255, 140, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { -154.68, -38.825, 60.242 }, seq = false, s = { -152.68, -37.28, 60.17, 35, 1 }, lod = { 1 }, pal = { { 255, 140, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/maybach_pullman/light_ignorez_new2", bone = nil, anchor = { 152.9, -41.047, 51.147 }, seq = false, s = { 150.9, -40.82, 49.47, 40, 1 }, lod = { 1 }, pal = { { 255, 140, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 71.39, -56.25, 68.11 }, seq = false, s = { 71.39, -54.25, 68.11, 30, 1 }, lod = { 1 }, pal = { { 255, 140, 0, 255 } } }
    },
    submaterials = {},
     
     
    parts = {
        { model = "models/modernlyrp/maybach_pullman/maybach_pullman_other.mdl", pos = { 0, 0, 0 }, ang = { 0, -90, 0 }, paint = true, color = { 255, 255, 255, 255 } },
        { model = "models/modernlyrp/maybach_pullman/maybach_pullman_other_2.mdl", pos = { 0, 0, 0 }, ang = { 0, -90, 0 }, paint = true, color = { 255, 255, 255, 255 } },
    },
    dynLights = { { state = "brake", pos = { -156, 0, 55 }, color = { 255, 30, 0 }, size = 90 },
        { state = "reverse", pos = { -162, 0, 50 }, color = { 255, 255, 255 }, size = 80 },
        { state = "signal_left", pos = { -152, 38, 58 }, color = { 255, 120, 0 }, size = 70 },
        { state = "signal_right", pos = { -152, -38, 58 }, color = { 255, 120, 0 }, size = 70 } },
     
    idle = nil,
    pops = nil,
}

for _, p in ipairs( ENT.S2G.parts ) do p.pos = Vector( unpack( p.pos ) ) p.ang = Angle( unpack( p.ang ) ) p.color = Color( unpack( p.color ) ) end
for _, l in ipairs( ENT.S2G.dynLights ) do l.pos = Vector( unpack( l.pos ) ) l.color = Color( unpack( l.color ) ) end

 
ENT.CameraOffset = Vector( -340, 0, 90 )
ENT.CameraAngleOffset = Angle( 5, 0, 0 )

 
 
 
 
 
local EYE_X = { 47, 52, -82, -82, 5, 5 }
local EYE_Z_AVANT = 76

function ENT:GetFirstPersonOffset( seatIndex, localEyePos )
    localEyePos[1] = EYE_X[seatIndex] or localEyePos[1]
    if seatIndex <= 2 then localEyePos[3] = EYE_Z_AVANT end
    return localEyePos
end

 
ENT.HornSound = "glide/horns/car_horn_med_3.wav"

 
ENT.ExhaustAlpha = 15
ENT.ExhaustOffsets = {
    { pos = Vector( -164.4, -31.21, 30.75 ), scale = 1.2 },
    { pos = Vector( -164.4, 31.21, 30.75 ), scale = 1.2 },
    { pos = Vector( -165.96, -24.67, 30.82 ), scale = 1.2 },
    { pos = Vector( -165.96, 24.67, 30.82 ), scale = 1.2 },
}

ENT.EngineSmokeStrips = {
    { offset = Vector( 128, 0, 58 ), angle = Angle( -15, 0, 0 ), width = 40 },
}
ENT.EngineFireOffsets = {
    { offset = Vector( 128, 0, 56 ), angle = Angle( 0, 90, 0 ) },
}

 
ENT.Headlights = {
    { offset = Vector( 151.35, 36.4, 49.96 ), color = Color( 215, 240, 255 ) },
    { offset = Vector( 151.35, -36.4, 49.96 ), color = Color( 215, 240, 255 ) },
}
ENT.LightSprites = {}

 
function ENT:OnCreateEngineStream( stream )
    stream.offset = Vector( 95, 0, 30 )
    stream:LoadPreset( "cumtinentalsuperpuper" )
end

include( "cl_s2g.lua" )
include( "cl_pullman.lua" )


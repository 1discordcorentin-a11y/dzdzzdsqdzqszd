-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/maybach_s650_pullman/cl_s2g.lua

















local S2G = ENT.S2G

local IsValid = IsValid
local RealTime = RealTime
local CurTime = CurTime
local Clamp = math.Clamp
local PixelVisible = util.PixelVisible
local SetMaterial = render.SetMaterial
local DrawSprite = render.DrawSprite

local DETAIL_DIST = 900 * 900    
local FAR_DIST = 6000 * 6000     

local materials = {}
for _, g in ipairs( S2G.groups ) do
    materials[g.mat] = materials[g.mat] or Material( g.mat )
    g.palColors = {}
    for i, c in ipairs( g.pal ) do g.palColors[i] = Color( c[1], c[2], c[3], c[4] ) end
end

local active = setmetatable( {}, { __mode = "k" } )
local tmp = Vector()
local drawColor = Color( 255, 255, 255, 255 )

 
function ENT:S2G_ComputeStates( selfTbl )
    local st = selfTbl.s2gStates or {}
    selfTbl.s2gStates = st

    local hs = self:GetHeadlightState()
    local engineOn = self:IsEngineOn()
    local allow = engineOn or hs > 0
    local signal = self:GetTurnSignalState()
    local left, right = signal == 1 or signal == 3, signal == 2 or signal == 3

    local cycle = selfTbl.TurnSignalCycle
    local phase = CurTime() % cycle
    local blink = phase > cycle * 0.5

    st.lowbeam = hs > 0 and 1 or 0
    st.highbeam = hs == 2 and 1 or 0
    st.tail = hs > 0 and 1 or 0
    st.brake = ( allow and self:IsBraking() ) and 1 or 0
    st.reverse = ( allow and self:IsReversing() ) and 1 or 0
    st.signal_left = ( left and blink ) and 1 or 0
    st.signal_right = ( right and blink ) and 1 or 0
    st.signal_left_blink = st.signal_left == 1
    st.signal_right_blink = st.signal_right == 1
     
    st.signal_left_seq = st.signal_left
    st.signal_right_seq = st.signal_right
    st.seqTime = blink and ( phase - cycle * 0.5 ) or 0

     
    local dt = FrameTime()
    local function Fade( key, on )
        local v = selfTbl[key] or 0
        v = on and math.min( 1, v + dt * 2 ) or 0
        selfTbl[key] = v
        return v
    end

    st.drl_left = Fade( "s2gDrlL", engineOn and not left )
    st.drl_right = Fade( "s2gDrlR", engineOn and not right )
    st.drl = engineOn
    st.dashboard = engineOn or hs > 0

    local any = false
    for _, g in ipairs( S2G.groups ) do
        local v = st[g.state]
        if v and v ~= 0 then any = true break end
    end
    st.any = any

    return st
end

 
function ENT:S2G_UpdateSubMaterials( selfTbl, st )
    local cache = selfTbl.s2gSubCache or {}
    selfTbl.s2gSubCache = cache

    for i, sm in ipairs( S2G.submaterials ) do
        local v = st[sm.state]
        local want = ( v and v ~= 0 ) and sm.on or sm.off or ""

        if cache[i] ~= want then
            cache[i] = want
            self:SetSubMaterial( sm.index, want )

            if sm.parts and selfTbl.s2gParts then
                for p, part in ipairs( selfTbl.s2gParts ) do
                    local idx = IsValid( part ) and sm.parts[p]
                    if idx then part:SetSubMaterial( idx, want ) end
                end
            end
        end
    end
end

DEFINE_BASECLASS( "base_glide_car" )

function ENT:UpdateLights( selfTbl )
    BaseClass.UpdateLights( self, selfTbl )

    local st = self:S2G_ComputeStates( selfTbl )
    self:S2G_UpdateSubMaterials( selfTbl, st )

     
    for _, dl in ipairs( S2G.dynLights ) do
        local v = st[dl.state]
        if v and v ~= 0 then
            Glide.DrawLight( self:LocalToWorld( dl.pos ), dl.color, dl.size, dl.brightness )
        end
    end

    selfTbl.s2gSeen = RealTime()
    active[self] = true
end

 
function ENT:S2G_DrawLights( eye )
    local selfTbl = self:GetTable()
    local st = selfTbl.s2gStates
    if not st or not st.any then return end

    local origin = self:GetPos()
    local dist = eye:DistToSqr( origin )
    if dist > FAR_DIST then return end
    local detail = dist < DETAIL_DIST

    local ang = self:GetAngles()
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
    local ox, oy, oz = origin:Unpack()
    local fx, fy, fz = f:Unpack()
    local lx, ly, lz = -r[1], -r[2], -r[3]
    local ux, uy, uz = u:Unpack()

    local pix = selfTbl.s2gPix or {}
    selfTbl.s2gPix = pix
    local bones = selfTbl.s2gBones or {}
    selfTbl.s2gBones = bones

    for gi, g in ipairs( S2G.groups ) do
        local level = st[g.state]

        if level and level ~= 0 then
             
            local bx, by, bz, Fx, Fy, Fz, Lx, Ly, Lz, Ux, Uy, Uz = ox, oy, oz, fx, fy, fz, lx, ly, lz, ux, uy, uz

            if g.bone then
                local id = bones[g.bone]
                if id == nil then id = self:LookupBone( g.bone ) or false bones[g.bone] = id end
                local m = id and self:GetBoneMatrix( id )

                if m then
                    local t, bf, br, bu = m:GetTranslation(), m:GetForward(), m:GetRight(), m:GetUp()
                    bx, by, bz = t:Unpack()
                    Fx, Fy, Fz = bf:Unpack()
                    Lx, Ly, Lz = -br[1], -br[2], -br[3]
                    Ux, Uy, Uz = bu:Unpack()
                end
            end

            local a = g.anchor
            tmp:SetUnpacked( bx + Fx * a[1] + Lx * a[2] + Ux * a[3], by + Fy * a[1] + Ly * a[2] + Uy * a[3], bz + Fz * a[1] + Lz * a[2] + Uz * a[3] )

            local handle = pix[gi]
            if not handle then handle = util.GetPixelVisibleHandle() pix[gi] = handle end

            local vis = PixelVisible( tmp, 3, handle ) or 0
            vis = Clamp( ( vis - 0.1 ) * 2, 0, 1 ) * ( level == true and 1 or level )

            if vis > 0 then
                SetMaterial( materials[g.mat] )

                local s, pal = g.s, g.palColors
                local stride = g.seq and 6 or 5
                local seqTime = g.seq and st.seqTime or 0
                local list = not detail and g.lod or nil
                local count = list and #list or #s / stride

                for n = 1, count do
                    local o = ( ( list and list[n] or n ) - 1 ) * stride

                    if not g.seq or s[o + 6] <= seqTime then
                        local x, y, z = s[o + 1], s[o + 2], s[o + 3]
                        tmp:SetUnpacked( bx + Fx * x + Lx * y + Ux * z, by + Fy * x + Ly * y + Uy * z, bz + Fz * x + Lz * y + Uz * z )
                        local c = pal[s[o + 5]]
                        drawColor.r, drawColor.g, drawColor.b, drawColor.a = c.r, c.g, c.b, c.a * vis
                        DrawSprite( tmp, s[o + 4], s[o + 4], drawColor )
                    end
                end
            end
        end
    end
end

hook.Add( "PostDrawTranslucentRenderables", "S2G.Lights." .. S2G.class, function( depth, skybox, skybox3d )
    if depth or skybox or skybox3d then return end

    local now = RealTime()
    local eye = EyePos()

    for ent in pairs( active ) do
        if not IsValid( ent ) or now - ( ent.s2gSeen or 0 ) > 0.3 then
            active[ent] = nil
        else
            ent:S2G_DrawLights( eye )
        end
    end
end )

 
 
function ENT:S2G_EnsureParts()
    local selfTbl = self:GetTable()
    local parts = selfTbl.s2gParts

    if not parts then
        parts = {}
        selfTbl.s2gParts = parts
    end

    for i, def in ipairs( S2G.parts ) do
        if not IsValid( parts[i] ) then
            local part = ClientsideModel( def.model, RENDERGROUP_BOTH )
            if not IsValid( part ) then return end

            part:SetNoDraw( true )
            part:DrawShadow( false )
            part:SetPos( self:LocalToWorld( def.pos ) )
            part:SetAngles( self:LocalToWorldAngles( def.ang ) )
            parts[i] = part
            selfTbl.s2gSubCache = nil  
        end
    end
end

function ENT:S2G_DrawParts( flags )
    local parts = self.s2gParts
    if not parts then return end

     
     
    render.MaterialOverrideByIndex()

    local color = self:GetColor()
    local skin = self:GetSkin()

    for i, part in ipairs( parts ) do
        if IsValid( part ) then
             
            local def = S2G.parts[i]
            local want = def.paint and color or def.color

             
             
             
             
            part:SetPos( self:LocalToWorld( def.pos ) )
            part:SetAngles( self:LocalToWorldAngles( def.ang ) )
            if part:GetColor() ~= want then part:SetColor( want ) end
            if part:GetSkin() ~= skin then part:SetSkin( skin ) end
            part:DrawModel( flags )
        end
    end
end

function ENT:Think()
    local result = BaseClass.Think( self )

    self:S2G_EnsureParts()
    if self.S2G_OnThink then self:S2G_OnThink() end

    return result
end

function ENT:S2G_RemoveParts()
    for _, part in ipairs( self.s2gParts or {} ) do
        if IsValid( part ) then part:Remove() end
    end

    self.s2gParts = nil
end

 
function ENT:Draw( flags )
    self:DrawModel( flags )
    self:S2G_DrawParts( flags )
end

function ENT:DrawTranslucent( flags )
    self:DrawModel( flags )
    self:S2G_DrawParts( flags )
    if self.S2G_OnDrawTranslucent then self:S2G_OnDrawTranslucent( flags ) end
end









local IDLE = S2G.idle
local GetVolume = Glide.Config.GetVolume
local ExpDecay = Glide.ExpDecay

function ENT:OnEngineStateChange( name, old, new )
    BaseClass.OnEngineStateChange( self, name, old, new )
    if new == 1 then self.s2gStartedAt = CurTime() end
end









local POPS = S2G.pops
if POPS then Glide.AddSoundSet( POPS.set, 90, 92, 108, POPS.sounds ) end

function ENT:S2G_UpdatePops()
    local t = CurTime()
    local throttle = self:GetEngineThrottle()
    local rpm = self.rpmFraction or 0
    local gear = self:GetGear()
    local queue = self.s2gPopQueue or 0

    if ( self.s2gPopThrottle or 0 ) > 0.6 and throttle < 0.15 and rpm > 0.45 and gear > 0 then
        queue = queue + math.random( 2, 5 )
        self.s2gPopNext = t + math.Rand( 0.03, 0.12 )
    end

    if self.s2gPopGear and gear > self.s2gPopGear and gear > 1 and throttle > 0.7 and rpm > 0.5 then
        queue = queue + math.random( 1, 2 )
        self.s2gPopNext = t + 0.08
    end

    if throttle < 0.05 and rpm > 0.35 and gear > 0 and queue == 0 and t > ( self.s2gPopCD or 0 ) then
        self.s2gPopCD = t + math.Rand( 0.4, 1.4 ) / rpm
        if math.random() < 0.35 then queue = 1 self.s2gPopNext = t end
    end

    self.s2gPopThrottle, self.s2gPopGear = throttle, gear

    if queue > 0 and t >= ( self.s2gPopNext or 0 ) then
        self:DoExhaustPop()
        queue = queue - 1
        self.s2gPopNext = t + math.Rand( 0.05, 0.16 )
    end

    self.s2gPopQueue = queue
end

function ENT:OnUpdateSounds()
    BaseClass.OnUpdateSounds( self )
    if POPS and self:IsEngineOn() then self:S2G_UpdatePops() end
    if not IDLE then return end

    local state = self:GetEngineState()
    local sounds = self.sounds
    local snd = sounds.s2gIdle

    if state ~= 1 and state ~= 2 then
        if snd then snd:Stop() sounds.s2gIdle = nil end
        return
    end

    if not snd then
        local fresh = IDLE.intro > 0 and self.s2gStartedAt and CurTime() - self.s2gStartedAt < 1
        snd = self:CreateLoopingSound( "s2gIdle", fresh and IDLE.full or IDLE.loop, 80, self )
        snd:PlayEx( fresh and 1 or 0, 100 )
        self.s2gIntroAt = fresh and CurTime() or nil
        self.s2gNatural = fresh and 1 or 0
        self.s2gRPM, self.s2gThrottle = nil, nil
    end

     
     
     
    local dt = FrameTime()
    local idleRPM = math.max( self:GetMinRPM(), 1 )
    self.s2gRPM = ExpDecay( self.s2gRPM or idleRPM, math.max( self:GetEngineRPM(), idleRPM ), 8, dt )
    self.s2gThrottle = ExpDecay( self.s2gThrottle or 0, self:GetEngineThrottle(), 4, dt )
    local rpm, throttle = self.s2gRPM, self.s2gThrottle

    local function Pitch( r ) return ( 20 + r / 50 ) * IDLE.pitch * 3 end
    local function Volume( r, g ) return Clamp( math.min( r / idleRPM * 3, 1.5 + g * 0.5 ) * 0.7 - r / 2000, 0, 1 ) end

    local pitch, volume = Pitch( rpm ), Volume( rpm, throttle )

     
     
     
    local natural = 0

    if self.s2gIntroAt then
        local elapsed = CurTime() - self.s2gIntroAt
        local left = IDLE.intro - elapsed

        if left > 0 then
            local idling = rpm < idleRPM * 1.3 and throttle < 0.3
            natural = ( elapsed < IDLE.introHold or idling ) and Clamp( left / 2, 0, 1 ) or 0
        else
            self.s2gIntroAt = nil
        end
    end

    self.s2gNatural = ExpDecay( self.s2gNatural or natural, natural, 2, dt )
    local k = self.s2gNatural

    pitch = Lerp( k, pitch, 100 )
    volume = Lerp( k, volume, 1 )

    snd:ChangePitch( Clamp( pitch, 0, 255 ) )
    snd:ChangeVolume( volume * GetVolume( "carVolume" ) )
end

 
if IDLE then
    util.PrecacheSound( IDLE.full )
    util.PrecacheSound( IDLE.loop )
end

function ENT:OnRemove( fullUpdate )
    BaseClass.OnRemove( self, fullUpdate )
    self:S2G_RemoveParts()
end


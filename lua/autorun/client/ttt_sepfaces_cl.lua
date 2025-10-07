-- lua/autorun/client/ttt_sepfaces_cl.lua
if not CLIENT then return end

local FACE_TEX = "vgui/ttt/sep-face-icontrail"   
local FACE_SIZE_MUL  = 1.6

local function Reflect(v, n, energy)
    local r = v - 2 * v:Dot(n) * n
    return r * (energy or 0.9)
end

net.Receive("ttt_sepgren_faceburst", function()
    local pos   = net.ReadVector()
    local count = net.ReadUInt(8)
    local base  = net.ReadFloat()

    count = math.Clamp(count or 36, 36, 96)

    if count < 36 then
        count = math.random(36, 84)
    end
    base  = (base > 0) and base or 900

    pos = pos + Vector(0, 0, 8)

    local emitter = ParticleEmitter(pos, true)
    if not emitter then return end

    for i = 1, count do
        local horiz = VectorRand()
        horiz.z = 0
        horiz:Normalize()

        local upSpeed    = math.Rand(base * 0.9, base * 1.3)   
        local sideSpeed  = math.Rand(base * 0.15, base * 0.45)  
        local velocity   = horiz * sideSpeed + Vector(0, 0, upSpeed)

        local spawnPos = pos + VectorRand():GetNormalized() * 4 + Vector(0,0,2)

        local p = emitter:Add(FACE_TEX, spawnPos)
        if not p then continue end

        p:SetVelocity(velocity)
        p._velShadow = velocity 

        p:SetDieTime(math.Rand(5.0, 7.0))
        p:SetStartAlpha(255)
        p:SetEndAlpha(0)

        p:SetStartSize(math.Rand(16, 28) * FACE_SIZE_MUL)
        p:SetEndSize(math.Rand(10, 20) * FACE_SIZE_MUL)
        p:SetRoll(math.Rand(0, 360))
        p:SetRollDelta(math.Rand(-240, 240))

        p:SetGravity(Vector(0, 0, -850))
        p:SetAirResistance(8)

        p:SetCollide(true)
        p:SetBounce(0.9)        
        p:SetLighting(false)

        p:SetCollideCallback(function(part, hitpos, hitnormal)
            local gv = (part.GetVelocity and part:GetVelocity()) or part._velShadow or vector_origin

            local newv = Reflect(gv, hitnormal, 0.88)

            newv = newv + VectorRand() * 20

            local speed = newv:Length()
            if speed < 200 then
                newv = newv:GetNormalized() * 220
            end

            part:SetVelocity(newv)
            part._velShadow = newv
        end)
    end

    emitter:Finish()
end)

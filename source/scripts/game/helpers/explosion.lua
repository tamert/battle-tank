local pd <const> = playdate
local gfx <const> = pd.graphics

class('Explosion').extends(gfx.sprite)

function Explosion:init(x, y)
    Explosion.super.init(self)
    self:setCenter(0.5, 0.5)
    self:moveTo(x, y)
    self:setSize(80, 80)
    self.particles = {}
    self.numParticles = 14
    self.lifetime = 15
    self.currentFrame = 0
    
    for i = 1, self.numParticles do
        local angle = math.random() * math.pi * 2
        local speed = math.random(3, 8)
        table.insert(self.particles, {
            x = 40,
            y = 40,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            size = math.random(4, 9),
            friction = 0.9,
            gravity = 0.2
        })
    end
    
    self:setZIndex(1000)
    self:add()
end

function Explosion:draw()
    gfx.setColor(gfx.kColorBlack)
    for _, p in ipairs(self.particles) do
        local progress = self.currentFrame / self.lifetime
        local currentSize = math.max(0, p.size * (1 - progress))
        gfx.fillCircleAtPoint(p.x, p.y, currentSize)
    end
end

function Explosion:update()
    self.currentFrame += 1
    if self.currentFrame >= self.lifetime then
        self:remove()
    else
        -- Update physics
        for _, p in ipairs(self.particles) do
            p.x += p.vx
            p.y += p.vy
            p.vx *= p.friction
            p.vy = p.vy * p.friction + p.gravity
        end
        self:markDirty()
    end
end

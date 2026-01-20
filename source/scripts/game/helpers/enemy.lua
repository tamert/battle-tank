import "scripts/game/helpers/projectile"

local pd <const> = playdate
local gfx <const> = pd.graphics

class('Enemy').extends(gfx.sprite)

function Enemy:init(x, y, obstacles, scene)
    Enemy.super.init(self)
    self.scene = scene
    self.px = x
    self.py = y
    -- Even slower base speed
    self.baseSpeed = 0.4
    self.speed = self.baseSpeed + (self.scene.totalKills / 60) * 0.3
    self.obstacles = obstacles
    self.angle = 2 -- Down
    self.turretAngle = 180
    self.isDead = false
    
    self:generateImages()
    self:setImage(self.images[self.angle])
    self:setZIndex(10)
    self:moveTo(self.px, self.py)
    self:add()
    
    -- Spawn flicker effect
    self.isSpawning = true
    self.aiStarted = false
    self.flickerCount = 0
    self.flickerTimer = pd.timer.new(100, function()
        self:setVisible(not self:isVisible())
        self.flickerCount += 1
        if self.flickerCount >= 10 then
            if not self.isDead and not self.aiStarted then
                self:setVisible(true)
                self.isSpawning = false
                self:startAI()
                self.flickerTimer:remove() -- CLEANUP: Stop the spawning loop
            end
        end
    end)
    self.flickerTimer.repeats = true
end

function Enemy:startAI()
    if self.scene.isGameOver or self.isDead or self.aiStarted then return end
    self.aiStarted = true
    
    -- AI Timers - Much slower movement changes (4-10 seconds)
    self.moveTimer = pd.timer.new(math.random(4000, 10000), function() self:changeDirection() end)
    self.moveTimer.repeats = true
    
    -- SUBTLE PROGRESSION: Each new tank is slightly faster, but always with a gap
    -- Start at 2.2 seconds, get 50ms faster for every kill recorded at spawn
    local baseInterval = 2200
    local speedUp = self.scene.totalKills * 50
    local interval = math.max(1200, baseInterval - speedUp)
    
    -- Add a random delay for the FIRST shot after spawn to give the player a chance
    local firstShotDelay = math.random(1500, 3000)
    self.fireTimer = pd.timer.performAfterDelay(firstShotDelay, function()
        self:fire()
        self.fireTimer = pd.timer.new(interval, function() self:fire() end)
        self.fireTimer.repeats = true
    end)
end

function Enemy:destroy()
    self.isDead = true
    if self.flickerTimer then self.flickerTimer:remove() end
    if self.moveTimer then self.moveTimer:remove() end
    if self.fireTimer then self.fireTimer:remove() end
end

function Enemy:generateImages()
    self.images = {}
    local size = 38
    local bodySize = 22
    local treadWidth = 5
    
    for i = 1, 4 do
        local img = gfx.image.new(size, size)
        gfx.pushContext(img)
            local cx, cy = size/2, size/2
            
            -- Treads (Black)
            gfx.setColor(gfx.kColorBlack)
            if i == 1 or i == 2 then -- Up/Down
                gfx.fillRect(cx - bodySize/2 - treadWidth, cy - size/2 + 4, treadWidth, size - 8)
                gfx.fillRect(cx + bodySize/2, cy - size/2 + 4, treadWidth, size - 8)
            else -- Left/Right
                gfx.fillRect(cx - size/2 + 4, cy - bodySize/2 - treadWidth, size - 8, treadWidth)
                gfx.fillRect(cx - size/2 + 4, cy + bodySize/2, size - 8, treadWidth)
            end
            
            -- Barrel (Thick black with white outline)
            gfx.setColor(gfx.kColorBlack)
            if i == 1 then gfx.fillRect(cx - 3, cy - 18, 6, 18)
            elseif i == 2 then gfx.fillRect(cx - 3, cy, 6, 18)
            elseif i == 3 then gfx.fillRect(cx - 18, cy - 3, 18, 6)
            elseif i == 4 then gfx.fillRect(cx, cy - 3, 18, 6) end
            
            gfx.setColor(gfx.kColorWhite)
            gfx.setLineWidth(1)
            if i == 1 then gfx.drawRect(cx - 3, cy - 18, 6, 18)
            elseif i == 2 then gfx.drawRect(cx - 3, cy, 6, 18)
            elseif i == 3 then gfx.drawRect(cx - 18, cy - 3, 18, 6)
            elseif i == 4 then gfx.drawRect(cx, cy - 3, 18, 6) end
            
            -- Body (Dark Dither)
            gfx.setDitherPattern(0.4, gfx.image.kDitherTypeBayer8x8)
            gfx.fillRoundRect(cx - bodySize/2, cy - bodySize/2, bodySize, bodySize, 4)
            gfx.setColor(gfx.kColorBlack)
            gfx.drawRoundRect(cx - bodySize/2, cy - bodySize/2, bodySize, bodySize, 4)
            
            -- Turret
            gfx.setColor(gfx.kColorBlack)
            gfx.fillCircleAtPoint(cx, cy, 7)
            gfx.setColor(gfx.kColorWhite)
            gfx.drawCircleAtPoint(cx, cy, 7)
            gfx.setDitherPattern(0.2, gfx.image.kDitherTypeBayer8x8)
            gfx.fillCircleAtPoint(cx, cy, 4)
        gfx.popContext()
        self.images[i] = img
    end
end

function Enemy:changeDirection()
    if self.scene.isGameOver or self.isDead then return end
    self.angle = math.random(1, 4)
    self:setImage(self.images[self.angle])
    local angles = {0, 180, 270, 90}
    self.turretAngle = angles[self.angle]
end

function Enemy:fire()
    if self.scene.isGameOver or self.isDead then return end
    local rad = math.rad(self.turretAngle - 90)
    local diff = 20
    local ppx = self.px + math.cos(rad) * diff
    local ppy = self.py + math.sin(rad) * diff
    
    local projectile = Projectile(ppx, ppy, self.turretAngle)
    projectile.owner = self
    table.insert(self.scene.projectiles, projectile)
end

function Enemy:update()
    if self.isSpawning or self.scene.isGameOver or self.isDead then return end
    
    local dx, dy = 0, 0
    if self.angle == 1 then dy = -self.speed
    elseif self.angle == 2 then dy = self.speed
    elseif self.angle == 3 then dx = -self.speed
    elseif self.angle == 4 then dx = self.speed end
    
    local nx, ny = self.px + dx, self.py + dy
    
    -- Simple boundary and collision
    local hit = false
    -- Wider boundaries to allow movement through corridors
    if nx < 16 or nx > 384 or ny < 16 or ny > 224 then
        hit = true
    else
        for _, obs in ipairs(self.obstacles) do
            -- Slightly smaller collision box for enemies to maneuver better
            if nx + 14 > obs.x and nx - 14 < obs.x + obs.width and
               ny + 14 > obs.y and ny - 14 < obs.y + obs.height then
                hit = true
                break
            end
        end
    end
    
    if not hit then
        self.px, self.py = nx, ny
        self:moveTo(self.px, self.py)
    else
        self:changeDirection()
    end
end

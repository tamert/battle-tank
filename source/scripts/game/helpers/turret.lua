local pd <const> = playdate
local gfx <const> = pd.graphics

class('Turret').extends(gfx.sprite)

function Turret:init(tank)
    Turret.super.init(self)
    self.tank = tank
    self:setZIndex(100)
    self:setCenter(0.5, 0.5)
    
    local size = 48
    local turretImg = gfx.image.new(size, size)
    gfx.pushContext(turretImg)
        local cx, cy = size/2, size/2
        local barrelLength = 18
        local barrelWidth = 4
        
        -- Turret (Circular)
        gfx.setColor(gfx.kColorWhite)
        gfx.fillCircleAtPoint(cx, cy, 8)
        gfx.setColor(gfx.kColorBlack)
        gfx.setLineWidth(2)
        gfx.drawCircleAtPoint(cx, cy, 8)
        
        -- Barrel
        gfx.fillRect(cx - barrelWidth/2, cy - 8 - barrelLength, barrelWidth, barrelLength)
        
        -- Hatch
        gfx.setLineWidth(1)
        gfx.drawCircleAtPoint(cx, cy, 3)
    gfx.popContext()
    
    self:setImage(turretImg)
    self:add()
end

function Turret:update()
    self:moveTo(self.tank.x, self.tank.y)
    -- Only update angle if crank is docked/undocked or moved
    -- but for simplicity let's keep it sync
    self.angle = pd.getCrankPosition()
    self:setRotation(self.angle)
end

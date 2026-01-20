local pd <const> = playdate
local gfx <const> = pd.graphics

class('Crate').extends(gfx.sprite)

function Crate:init(x, y, scene)
    Crate.super.init(self)
    self.scene = scene
    self:setZIndex(500)
    self:moveTo(x, y)
    self:setSize(24, 24)
    
    local types = {"shield", "triple", "speed"}
    self.type = types[math.random(#types)]
    
    self:generateImage()
    self:add()
    
    -- Lifetime: Disappears after 10 seconds if not collected
    self.lifetime = 10000
    self.spawnTime = pd.getCurrentTimeMilliseconds()
    
    table.insert(self.scene.crates, self)
end

function Crate:generateImage()
    local img = gfx.image.new(24, 24)
    gfx.pushContext(img)
        gfx.setColor(gfx.kColorBlack)
        gfx.drawRect(0, 0, 24, 24)
        gfx.drawRect(2, 2, 20, 20)
        
        -- Icon based on type
        if self.type == "shield" then
            gfx.drawCircleInRect(6, 6, 12, 12)
            gfx.drawCircleInRect(8, 8, 8, 8)
        elseif self.type == "triple" then
            gfx.drawText("*3*", 6, 4)
        elseif self.type == "speed" then
            gfx.setLineWidth(2)
            gfx.drawLine(4, 12, 20, 12)
            gfx.drawLine(14, 6, 20, 12)
            gfx.drawLine(14, 18, 20, 12)
        end
    gfx.popContext()
    self:setImage(img)
end

function Crate:update()
    -- Pulsing effect
    local t = pd.getCurrentTimeMilliseconds() / 200
    local s = 1.0 + math.sin(t) * 0.1
    self:setScale(s)
    
    -- Auto-remove after lifetime
    if pd.getCurrentTimeMilliseconds() - self.spawnTime > self.lifetime then
        self:destroy()
    end
end

function Crate:destroy()
    for i, crate in ipairs(self.scene.crates) do
        if crate == self then
            table.remove(self.scene.crates, i)
            break
        end
    end
    self:remove()
end

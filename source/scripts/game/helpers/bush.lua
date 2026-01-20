local pd <const> = playdate
local gfx <const> = pd.graphics

class('Bush').extends(gfx.sprite)

function Bush:init(x, y, width, height)
    Bush.super.init(self)
    self:setCenter(0, 0)
    self:moveTo(x, y)
    self:setSize(width, height)
    
    local bushImage = gfx.image.new(width, height)
    gfx.pushContext(bushImage)
        -- Using a dither pattern to make it look like a bush/transparent overlay
        gfx.setDitherPattern(0.5, gfx.image.kDitherTypeBayer8x8)
        gfx.fillEllipseInRect(0, 0, width, height)
        
        -- Add some "leaf" details
        gfx.setColor(gfx.kColorBlack)
        for i=1, 10 do
            local lx = math.random(5, width-5)
            local ly = math.random(5, height-5)
            gfx.drawPixel(lx, ly)
        end
    gfx.popContext()
    
    self:setImage(bushImage)
    self:setZIndex(500) -- High Z-index to cover the tank
    self:add()
end

local pd<const> = playdate
local gfx<const> = pd.graphics

class('Wall').extends(gfx.sprite)

function Wall:init(w_x, w_y, w_width, w_height, health)
	Wall.super.init(self)
	self:setSize(w_width, w_height)
	self:moveTo(w_x, w_y)
    
    self.baseHealth = health or 3 -- Default 3 hits
    self.health = self.baseHealth
    self.isDestructible = (health ~= nil and health > 0)
    
    self:generateImage()
	self:add()
end

function Wall:generateImage()
    local w, h = self:getSize()
	local img = gfx.image.new(w, h)
	gfx.pushContext(img)
        -- Base color based on destructibility
        if self.isDestructible then
            gfx.setColor(gfx.kColorWhite)
            gfx.fillRect(0, 0, w, h)
            gfx.setDitherPattern(0.2, gfx.image.kDitherTypeBayer8x8)
            gfx.fillRect(0, 0, w, h)
        else
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(0, 0, w, h)
            gfx.setDitherPattern(0.1, gfx.image.kDitherTypeBayer4x4)
            gfx.fillRect(0, 0, w, h)
        end
        
        gfx.setColor(gfx.kColorBlack)
        gfx.drawRect(0, 0, w, h)
        
        -- Doku
        if not self.isDestructible then
            for i = 1, w, 4 do
                for j = 1, h, 4 do
                    if (i + j) % 8 < 4 then
                        gfx.fillRect(i, j, 2, 2)
                    end
                end
            end
        else
            -- Destructible brick texture
            gfx.setLineWidth(1)
            gfx.drawLine(0, h/2, w, h/2)
            gfx.drawLine(w/2, 0, w/2, h/2)
            gfx.drawLine(w/4, h/2, w/4, h)
            gfx.drawLine(3*w/4, h/2, 3*w/4, h)
        end
        
        -- Cracks based on health
        if self.isDestructible and self.health < self.baseHealth then
            gfx.setColor(gfx.kColorBlack)
            gfx.setLineWidth(2)
            local damage = self.baseHealth - self.health
            for i = 1, damage do
                local x1, y1 = math.random(w), math.random(h)
                local x2, y2 = x1 + math.random(-10, 10), y1 + math.random(-10, 10)
                gfx.drawLine(x1, y1, x2, y2)
            end
        end
	gfx.popContext()
	self:setImage(img)
end

function Wall:takeDamage(amount)
    if not self.isDestructible then return end
    self.health -= amount
    if self.health <= 0 then
        self:remove()
        return true -- destroyed
    else
        self:generateImage()
        return false -- still standing
    end
end
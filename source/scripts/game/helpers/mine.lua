local pd <const> = playdate
local gfx <const> = pd.graphics

import "scripts/game/helpers/explosion"

class('Mine').extends(gfx.sprite)

function Mine:init(x, y, scene)
    Mine.super.init(self)
    self.scene = scene
    self:moveTo(x, y)
    self:setSize(20, 20)
    self:setZIndex(100) -- Below tanks
    
    self.isActive = false
    self.timer = 0
    
    -- Activation delay (so player doesn't blow themselves up immediately if we add player damage later)
    -- Currently only damages enemies, but good for juice
    pd.timer.performAfterDelay(500, function()
        self.isActive = true
    end)
    
    self:add()
    table.insert(self.scene.mines, self)
end

function Mine:update()
    self.timer += 1
    
    local img = gfx.image.new(20, 20)
    gfx.pushContext(img)
        -- Metal casing
        gfx.setColor(gfx.kColorBlack)
        gfx.fillCircleAtPoint(10, 10, 8)
        
        -- Pulsing red light
        if self.isActive and (self.timer % 20 < 10) then
            gfx.setColor(gfx.kColorWhite)
            gfx.fillCircleAtPoint(10, 10, 3)
        end
        
        gfx.setColor(gfx.kColorWhite)
        gfx.setLineWidth(1)
        gfx.drawCircleAtPoint(10, 10, 8)
    gfx.popContext()
    
    self:setImage(img)
end

function Mine:detonate()
    Explosion(self.x, self.y)
    self.scene.boomSound:play()
    self.scene:shake(4, 300)
    
    -- Check for enemies in range
    for i = #self.scene.enemies, 1, -1 do
        local enemy = self.scene.enemies[i]
        local dist = math.sqrt((self.x - enemy.px)^2 + (self.y - enemy.py)^2)
        if dist < 40 then -- Blast radius
            enemy:destroy()
            enemy:remove()
            table.remove(self.scene.enemies, i)
            
            self.scene.score += (20 + self.scene.totalKills * 5)
            self.scene.totalKills += 1
            self.scene.killsThisLevel += 1
            self.scene.maxEnemies = math.floor(self.scene.totalKills / 5) + 1
            
            if self.scene.killsThisLevel >= 10 then
                self.scene:nextLevel()
            else
                 if math.random() > 0.7 then
                    Crate(enemy.px, enemy.py, self.scene)
                end
            end
        end
    end
    
    -- Check for player in range (optional, maybe just shake)
    local playerDist = math.sqrt((self.x - self.scene.t_x)^2 + (self.y - self.scene.t_y)^2)
    if playerDist < 40 then
         self.scene:shake(6, 400)
    end

    self:removeMineFromTable()
    self:remove()
end

function Mine:removeMineFromTable()
    for i, m in ipairs(self.scene.mines) do
        if m == self then
            table.remove(self.scene.mines, i)
            break
        end
    end
end

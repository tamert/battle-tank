local pd <const> = playdate
local gfx <const> = pd.graphics
import "scripts/game/helpers/wall"
import "scripts/game/helpers/projectile"
import "scripts/game/helpers/explosion"
import "scripts/game/helpers/bush"
import "scripts/game/helpers/turret"
import "scripts/game/helpers/enemy"
import "scripts/game/helpers/crate"
import "scripts/game/helpers/mine"

class('GameScene').extends(gfx.sprite)

function GameScene:init()
    GameScene.super.init(self)
    self.score = 0
    self.totalKills = 0
    self.killsThisLevel = 0
    self.currentLevel = 1
    self.isTransitioningLevel = false
    
    self.obstacles = {}
    self.walls = {}
    
    -- Level definitions
    self.levelMazes = {
        -- Level 1: Standard
        {
            {1,1,1,1,1,1,1,1,1,1},
            {1,0,0,0,0,0,0,0,0,1},
            {1,0,1,0,0,0,0,1,0,1},
            {1,0,0,0,1,1,0,0,0,1},
            {1,0,1,0,0,0,0,1,0,1},
            {1,1,1,1,1,1,1,1,1,1}
        },
        -- Level 2: Corridors
        {
            {1,1,1,1,1,1,1,1,1,1},
            {1,0,0,0,1,0,0,0,1,1},
            {1,1,1,0,1,0,1,0,0,1},
            {1,0,0,0,0,0,1,1,0,1},
            {1,1,1,1,0,0,0,0,0,1},
            {1,1,1,1,1,1,1,1,1,1}
        },
        -- Level 3: Arena
        {
            {1,1,1,1,1,1,1,1,1,1},
            {1,0,0,0,0,0,0,0,0,1},
            {1,0,1,0,1,1,0,1,0,1},
            {1,0,1,0,1,1,0,1,0,1},
            {1,0,0,0,0,0,0,0,0,1},
            {1,1,1,1,1,1,1,1,1,1}
        }
    }
    
    self:loadLevel(1)



    -- Start in an open path
    self.t_x = 60
    self.t_y = 60
    self.angle = 1
    
    -- Procedural Tank Generation
    self:generateTankImages()

    self.speed = 3
    self.turretAngle = 0
    self.projectiles = {}
    self.maxEnemies = 1
    self.isGameOver = false
    self.showingNewRecord = false
    
    -- Power-up States
    self.crates = {}
    self.mines = {}
    self.mineCount = 3
    self.hasShield = false
    self.tripleShotTimer = 0
    self.speedBoostTimer = 0
    self.baseSpeed = 3
    local highScores = pd.datastore.read("scores") or {}
    self.topScore = 0
    if #highScores > 0 then
        self.topScore = highScores[1].score
    end

    -- Sounds
    self.fireSound = pd.sound.sampleplayer.new("sound/Drop")
    self.hitSound = pd.sound.sampleplayer.new("sound/LineSnap")
    self.boomSound = pd.sound.sampleplayer.new("sound/boom")
    
    -- Mechanical turret click (Synth)
    self.turretClick = pd.sound.synth.new(pd.sound.kWaveTriangle)
    self.turretClick:setADSR(0, 0.05, 0, 0)
    self.lastTurretSoundAngle = 0

    self.shakeAmount = 0
    self.shakeTimer = nil

    -- Tank sprite setup
    self.tankSprite = gfx.sprite.new(self.tankSprites[1])
    self.tankSprite:moveTo(self.t_x, self.t_y)
    self.img_width = 38
    self.img_height = 38
    
    self.tankSprite.width = self.img_width
    self.tankSprite.height = self.img_height
    self.tankSprite:add()
    
    self.turret = Turret(self.tankSprite)
    self.hud = HUDSprite(self)
    
    self.shieldSprite = ShieldSprite()
    self.shieldSprite:setVisible(false)
    
    -- Sync initial turret angle with tank angle (Up=0, Right=90, Down=180, Left=270)
    local initialAngles = {0, 180, 270, 90}
    self.turret.angle = initialAngles[self.angle]
    self.turret:setRotation(self.turret.angle)
    
    -- Spawn initial enemy
    self.enemies = {}
    table.insert(self.enemies, Enemy(340, 60, self.obstacles, self))
    
    -- Game Over UI (Hidden by default)
    self.gameOverSprite = gfx.sprite.new()
    self.gameOverSprite:setZIndex(2000)
    self.gameOverSprite:setCenter(0.5, 0.5)
    self.gameOverSprite:moveTo(200, 120)
    self.gameOverSprite:setVisible(false)
    self.gameOverSprite:setIgnoresDrawOffset(true)
    self.gameOverSprite:add()
end

function GameScene:destroy()
    if self.enemies then
        for _, enemy in ipairs(self.enemies) do
            enemy:destroy()
        end
    end
    if self.projectiles then
        for _, p in ipairs(self.projectiles) do
            p:remove()
        end
    end
    self.enemies = {}
    self.projectiles = {}
end

function GameScene:generateTankImages()
    self.tankSprites = {}
    local size = 38
    local bodySize = 22
    local treadWidth = 5
    
    for i = 1, 4 do
        local img = gfx.image.new(size, size)
        gfx.pushContext(img)
            local cx, cy = size/2, size/2
            
            -- Body (Rounded for "cute" look)
            gfx.setColor(gfx.kColorWhite)
            gfx.fillRoundRect(cx - bodySize/2, cy - bodySize/2, bodySize, bodySize, 6)
            gfx.setColor(gfx.kColorBlack)
            gfx.setLineWidth(2)
            gfx.drawRoundRect(cx - bodySize/2, cy - bodySize/2, bodySize, bodySize, 6)
            
            -- Treads (Rounded)
            gfx.setLineWidth(1)
            if i == 1 or i == 2 then -- Up/Down
                gfx.fillRoundRect(cx - bodySize/2 - treadWidth, cy - size/2 + 4, treadWidth, size - 8, 2)
                gfx.drawRoundRect(cx - bodySize/2 - treadWidth, cy - size/2 + 4, treadWidth, size - 8, 2)
                gfx.fillRoundRect(cx + bodySize/2, cy - size/2 + 4, treadWidth, size - 8, 2)
                gfx.drawRoundRect(cx + bodySize/2, cy - size/2 + 4, treadWidth, size - 8, 2)
            else -- Left/Right
                gfx.fillRoundRect(cx - size/2 + 4, cy - bodySize/2 - treadWidth, size - 8, treadWidth, 2)
                gfx.drawRoundRect(cx - size/2 + 4, cy - bodySize/2 - treadWidth, size - 8, treadWidth, 2)
                gfx.fillRoundRect(cx - size/2 + 4, cy + bodySize/2, size - 8, treadWidth, 2)
                gfx.drawRoundRect(cx - size/2 + 4, cy + bodySize/2, size - 8, treadWidth, 2)
            end
        gfx.popContext()
        self.tankSprites[i] = img
    end
end

function GameScene:applyPowerUp(type)
    if type == "shield" then
        self.hasShield = true
    elseif type == "triple" then
        self.tripleShotTimer = 10000 -- 10 seconds
    elseif type == "speed" then
        self.speedBoostTimer = 10000 -- 10 seconds
    end
    self:shake(2, 200)
    -- Play a pickup sound if available
    self.turretClick:playNote(440, 0.5, 0.1)
end

function GameScene:clearLevel()
    if self.walls then
        for _, wall in ipairs(self.walls) do
            wall:remove()
        end
    end
    self.walls = {}
    self.obstacles = {}
    
    -- Clear Mines
    if self.mines then
        for _, mine in ipairs(self.mines) do
            mine:remove()
        end
    end
    self.mines = {}
    
    -- Clear Crates
    if self.crates then
        for _, crate in ipairs(self.crates) do
            crate:remove()
        end
    end
    self.crates = {}
end

function GameScene:loadLevel(levelIndex)
    self:clearLevel()
    self.currentLevel = levelIndex
    self.killsThisLevel = 0
    
    local maze = self.levelMazes[levelIndex] or self.levelMazes[1]
    local cellSize = 40
    
    for row = 1, #maze do
        for col = 1, #maze[row] do
            if maze[row][col] == 1 then
                local x = (col - 1) * cellSize + cellSize/2
                local y = (row - 1) * cellSize + cellSize/2
                
                -- Edges are always solid
                local isEdge = (row == 1 or row == #maze or col == 1 or col == #maze[row])
                local health = 0
                if not isEdge then
                    health = (math.random() > 0.5) and 0 or math.random(2, 3)
                end
                
                local wall = Wall(x, y, cellSize, cellSize, health)
                wall:add()
                table.insert(self.walls, wall)
                table.insert(self.obstacles, { 
                    x = x - cellSize/2, 
                    y = y - cellSize/2, 
                    width = cellSize, 
                    height = cellSize,
                    wallObj = wall
                })
            end
        end
    end
    
    -- Reset player position
    self.t_x, self.t_y = 60, 60
    if self.tankSprite then
        self.tankSprite:moveTo(self.t_x, self.t_y)
    end
    
    -- Clear current enemies and projectiles
    for _, e in ipairs(self.enemies or {}) do e:destroy() e:remove() end
    for _, p in ipairs(self.projectiles or {}) do p:remove() end
    self.enemies = {}
    self.projectiles = {}
    
    -- Transition notification
    self:shake(4, 300)
    
    -- Level-specific Props (Bushes)
    if levelIndex == 1 then
        Bush(160, 40, 80, 40)
        Bush(40, 160, 40, 40)
    elseif levelIndex == 2 then
        Bush(200, 100, 40, 40)
        Bush(60, 180, 80, 40)
    elseif levelIndex == 3 then
        Bush(20, 20, 40, 40)
        Bush(340, 20, 40, 40)
        Bush(20, 180, 40, 40)
        Bush(340, 180, 40, 40)
    end
end

function GameScene:nextLevel()
    local nextLvl = self.currentLevel + 1
    if nextLvl > #self.levelMazes then
        -- Loop or generate new
        self:loadLevel(nextLvl % #self.levelMazes + 1)
    else
        self:loadLevel(nextLvl)
    end
end

function GameScene:update()
    gfx.clear()
    
    if self.isGameOver then
        if pd.buttonJustPressed(pd.kButtonA) then
            SceneManager:switchScene(GameScene)
        elseif pd.buttonJustPressed(pd.kButtonB) then
            SceneManager:switchScene(ScoreboardScene)
        end
        return
    end
    
    -- Mine Placement (B Button)
    if pd.buttonJustPressed(pd.kButtonB) and self.mineCount > 0 then
        Mine(self.t_x, self.t_y, self)
        self.mineCount -= 1
        self.turretClick:playNote(220, 0.5, 0.1) -- Low pitch for mine drop
    end
    
    -- Apply Screen Shake
    if self.shakeAmount > 0 then
        local shakeX = math.random(-self.shakeAmount, self.shakeAmount)
        local shakeY = math.random(-self.shakeAmount, self.shakeAmount)
        gfx.setDrawOffset(shakeX, shakeY)
    else
        gfx.setDrawOffset(0, 0)
    end

    -- Update Power-up Timers
    if self.tripleShotTimer > 0 then self.tripleShotTimer -= 1000/30 end
    if self.speedBoostTimer > 0 then self.speedBoostTimer -= 1000/30 end
    
    -- Shield Sprite Sync
    self.shieldSprite:moveTo(self.t_x, self.t_y)
    self.shieldSprite:setVisible(self.hasShield)
    if self.hasShield then
        local t = pd.getCurrentTimeMilliseconds() / 150
        self.shieldSprite:setScale(1.0 + math.sin(t) * 0.05)
    end
    
    local dx, dy = 0, 0
    local lastAngle = self.angle
    local currentSpeed = (self.speedBoostTimer > 0) and 5 or self.baseSpeed
    
    if pd.buttonIsPressed(pd.kButtonUp) then
        dy = -currentSpeed
        self.angle = 1
    elseif pd.buttonIsPressed(pd.kButtonDown) then
        dy = currentSpeed
        self.angle = 2
    elseif pd.buttonIsPressed(pd.kButtonLeft) then
        dx = -currentSpeed
        self.angle = 3
    elseif pd.buttonIsPressed(pd.kButtonRight) then
        dx = currentSpeed
        self.angle = 4
    end

    local newX = self.t_x + dx
    local newY = self.t_y + dy

    -- SCREEN BOUNDARIES
    local halfW = 16 -- Fixed collision box
    local halfH = 16 
    
    if newX < halfW then newX = halfW end
    if newX > 400 - halfW then newX = 400 - halfW end
    if newY < halfH then newY = halfH end
    if newY > 240 - halfH then newY = 240 - halfH end

    -- Collision with SLIDING logic
    local function checkAnyCollision(x, y)
        for _, obstacle in ipairs(self.obstacles) do
            if x + halfW > obstacle.x and x - halfW < obstacle.x + obstacle.width and
               y + halfH > obstacle.y and y - halfH < obstacle.y + obstacle.height then
                return true
            end
        end
        return false
    end

    if dx ~= 0 or dy ~= 0 then
        if not checkAnyCollision(newX, newY) then
            self.t_x = newX
            self.t_y = newY
        else
            -- Try X move alone (slide vertically along wall)
            if dx ~= 0 and dy == 0 then
                if not checkAnyCollision(newX, self.t_y) then
                    self.t_x = newX
                end
            -- Try Y move alone (slide horizontally along wall)
            elseif dy ~= 0 and dx == 0 then
                if not checkAnyCollision(self.t_x, newY) then
                    self.t_y = newY
                end
            end
        end
    end

    self.tankSprite:moveTo(self.t_x, self.t_y)
    self.tankSprite:setImage(self.tankSprites[self.angle])
    
    -- Turret rotation with mechanical sound
    local currentTurretAngle = self.turret:getRotation()
    if math.abs(currentTurretAngle - self.lastTurretSoundAngle) > 10 then
        self.turretClick:playNote(400, 0.1, 0.02)
        self.lastTurretSoundAngle = currentTurretAngle
    end
    
    -- Firing with A button (using turret angle)
    if pd.buttonJustPressed(pd.kButtonA) then
        local angle = self.turret:getRotation()
        local diff = 22 -- Offset to start at barrel tip
        
        local function fireAt(a)
            local r = math.rad(a - 90)
            local px = self.t_x + math.cos(r) * diff
            local py = self.t_y + math.sin(r) * diff
            local p = Projectile(px, py, a)
            p.owner = self.tankSprite
            table.insert(self.projectiles, p)
        end
        
        fireAt(angle)
        
        if self.tripleShotTimer > 0 then
            fireAt(angle - 20)
            fireAt(angle + 20)
        end
        
        self.fireSound:play()
    end
    
    -- Update Crates
    for i = #self.crates, 1, -1 do
        local crate = self.crates[i]
        crate:update()
        
        -- Collision with player
        if math.abs(self.t_x - crate.x) < 22 and math.abs(self.t_y - crate.y) < 22 then
            self:applyPowerUp(crate.type)
            crate:destroy()
        end
    end
    
    -- Update Mines
    for i = #self.mines, 1, -1 do
        local mine = self.mines[i]
        mine:update()
        if mine.isActive then
            -- Check proximity to enemies
            for _, enemy in ipairs(self.enemies) do
                local d = math.sqrt((mine.x - enemy.px)^2 + (mine.y - enemy.py)^2)
                if d < 15 then
                    mine:detonate()
                    break
                end
            end
        end
    end
    
    -- Update enemies
    for i = #self.enemies, 1, -1 do
        self.enemies[i]:update()
    end
    
    for i = #self.projectiles, 1, -1 do
        local projectile = self.projectiles[i]
        local hit = false
        
        -- Ghost Bullet Fix: Remove projectiles if owner is dead
        if projectile.owner and projectile.owner ~= self.tankSprite and projectile.owner.isDead then
            hit = true
        else
            projectile:update()
            
            -- Screen boundary
            if projectile.p_x < 0 or projectile.p_x > 400 or projectile.p_y < 0 or projectile.p_y > 240 then
                hit = true
            else
                -- Collision with walls
                -- Collision with walls
                for j = #self.obstacles, 1, -1 do
                    local obstacle = self.obstacles[j]
                    if projectile:checkCollision(obstacle) then
                        Explosion(projectile.p_x, projectile.p_y)
                        self.boomSound:play()
                        self:shake(1, 100)
                        hit = true
                        
                        -- Wall Damage
                        if obstacle.wallObj then
                            local destroyed = obstacle.wallObj:takeDamage(1)
                            if destroyed then
                                table.remove(self.obstacles, j)
                            end
                        end
                        break
                    end
                end
            end
        end
        
        -- Collision with enemies (only for player projectiles)
        if not hit and projectile.owner == self.tankSprite then
            for j = #self.enemies, 1, -1 do
                local enemy = self.enemies[j]
                if projectile.p_x > enemy.px - 16 and projectile.p_x < enemy.px + 16 and
                   projectile.p_y > enemy.py - 16 and projectile.p_y < enemy.py + 16 then
                    Explosion(enemy.px, enemy.py)
                    self.boomSound:play()
                    self:shake(3, 250)
                    
                    enemy:destroy()
                    enemy:remove()
                    table.remove(self.enemies, j)
                    
                    self.score += (20 + self.totalKills * 5)
                    self.totalKills += 1
                    self.killsThisLevel += 1
                    
                    if self.totalKills % 5 == 0 then
                        self.mineCount = math.min(self.mineCount + 1, 5) -- Cap at 5 mines
                    end
                    
                    self.maxEnemies = math.floor(self.totalKills / 5) + 1
                    
                    if self.killsThisLevel >= 10 then
                        self:nextLevel()
                    else
                        -- Spawn Crate?
                        if math.random() > 0.7 then
                            Crate(enemy.px, enemy.py, self)
                        end
                    end
                    
                    hit = true
                    break
                end
            end
        end
        
        -- Collision with player (only for enemy projectiles)
        if not hit and projectile.owner ~= self.tankSprite then
            if projectile.p_x > self.t_x - 16 and projectile.p_x < self.t_x + 16 and
               projectile.p_y > self.t_y - 16 and projectile.p_y < self.t_y + 16 then
                
                if self.hasShield then
                    self.hasShield = false
                    self.boomSound:play()
                    self:shake(2, 200)
                    hit = true
                else
                    Explosion(self.t_x, self.t_y)
                    self.boomSound:play()
                    self:shake(6, 500)
                    self.hitSound:play()
                    self:saveScore()
                    self:showGameOver()
                    return -- Stop update loop immediately
                end
            end
        end
        
        if hit then
            projectile:remove()
            table.remove(self.projectiles, i)
        end
    end
    
    -- Maintain enemy count
    while #self.enemies < self.maxEnemies do
        local sx, sy = 60, 60
        -- Pick a spawn point far from player if possible
        if self.t_x < 200 then sx = 340 else sx = 60 end
        if self.t_y < 120 then sy = 180 else sy = 60 end
        
        table.insert(self.enemies, Enemy(sx, sy, self.obstacles, self))
    end

end

-- Dedicated HUD Sprite for Score
class('HUDSprite').extends(gfx.sprite)

function HUDSprite:init(scene)
    HUDSprite.super.init(self)
    self.scene = scene
    self:setZIndex(2000) -- High Z for visibility
    self:setIgnoresDrawOffset(true)
    self:setCenter(1, 1)
    self:moveTo(390, 230)
    self:add()
    self:updateImage()
end

function HUDSprite:updateImage()
    local scoreText = "LVL: " .. self.scene.currentLevel .. "  MINES: " .. self.scene.mineCount .. "  SCORE: " .. self.scene.score
    gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
    local textW, textH = gfx.getTextSize(scoreText)
    
    local img = gfx.image.new(textW + 8, textH + 4)
    gfx.pushContext(img)
        gfx.setColor(gfx.kColorBlack)
        gfx.fillRect(0, 0, textW + 8, textH + 4)
        gfx.setColor(gfx.kColorWhite)
        gfx.drawRect(0, 0, textW + 8, textH + 4)
        
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        gfx.drawText(scoreText, 4, 2)
    gfx.popContext()
    
    self:setImage(img)
end

function HUDSprite:update()
    if self.scene.score ~= self.lastScore or 
       self.scene.currentLevel ~= self.lastLevel or 
       self.scene.mineCount ~= self.lastMineCount then
        
        self:updateImage()
        self.lastScore = self.scene.score
        self.lastLevel = self.scene.currentLevel
        self.lastMineCount = self.scene.mineCount
    end
end



function GameScene:checkCollision(newX, newY, obstacle)
    local tankW, tankH = 32, 32
    local tankLeft = newX - tankW/2
    local tankRight = newX + tankW/2
    local tankTop = newY - tankH/2
    local tankBottom = newY + tankH/2
    
    local obstacleLeft = obstacle.x
    local obstacleRight = obstacle.x + obstacle.width
    local obstacleTop = obstacle.y
    local obstacleBottom = obstacle.y + obstacle.height

    return tankRight > obstacleLeft and
           tankLeft < obstacleRight and
           tankBottom > obstacleTop and
           tankTop < obstacleBottom
end

function GameScene:saveScore()
    if self.score <= 0 then return end
    
    local scores = pd.datastore.read("scores") or {}
    local time = pd.getTime()
    local dateStr = string.format("%04d-%02d-%02d %02d:%02d", time.year, time.month, time.day, time.hour, time.minute)
    
    table.insert(scores, {score = self.score, date = dateStr})
    -- Keep only top 10
    table.sort(scores, function(a, b) return a.score > b.score end)
    while #scores > 10 do table.remove(scores) end
    
    pd.datastore.write(scores, "scores")
end

function GameScene:showGameOver()
    self.isGameOver = true
    
    -- Thoroughly cleanup current game objects to prevent ghost logic
    if self.enemies then
        for _, enemy in ipairs(self.enemies) do
            enemy:destroy()
            enemy:remove()
        end
    end
    self.enemies = {}
    
    if self.projectiles then
        for _, p in ipairs(self.projectiles) do
            p:remove()
        end
    end
    self.projectiles = {}
    
    local img = gfx.image.new(400, 240)
    gfx.pushContext(img)
        -- Dim background
        gfx.setColor(gfx.kColorBlack)
        gfx.setDitherPattern(0.5, gfx.image.kDitherTypeBayer8x8)
        gfx.fillRect(0, 0, 400, 240)
        
        -- Game Over Image
        local goImg = gfx.image.new("images/title/gameover")
        if goImg then
            goImg:drawCentered(200, 100)
        end
        
        -- Contrast background for text
        gfx.setColor(gfx.kColorBlack)
        gfx.fillRect(40, 170, 320, 60)
        gfx.setColor(gfx.kColorWhite)
        gfx.drawRect(40, 170, 320, 60)
        
        -- Set Font and Draw Mode for white text on black background
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        
        local prompt = "Press A to Restart - B for Scoreboard"
        local pw, ph = gfx.getTextSize(prompt)
        gfx.drawText(prompt, 200 - pw/2, 180)
        
        local finalScore = "Final Score: " .. self.score
        local sw, sh = gfx.getTextSize(finalScore)
        gfx.drawText(finalScore, 200 - sw/2, 205)
        
        gfx.setImageDrawMode(gfx.kDrawModeCopy) -- Reset draw mode
    gfx.popContext()
    
    self.gameOverSprite:setImage(img)
    self.gameOverSprite:setVisible(true)
end

function GameScene:shake(amount, duration)
    self.shakeAmount = amount
    if self.shakeTimer then self.shakeTimer:remove() end
    self.shakeTimer = pd.timer.new(duration, function()
        self.shakeAmount = 0
    end)
end

-- Visual Shield Sprite
class('ShieldSprite').extends(gfx.sprite)

function ShieldSprite:init()
    ShieldSprite.super.init(self)
    self:setZIndex(400)
    self:setSize(44, 44)
    local img = gfx.image.new(44, 44)
    gfx.pushContext(img)
        gfx.setLineWidth(2)
        gfx.setColor(gfx.kColorBlack)
        gfx.setDitherPattern(0.5, gfx.image.kDitherTypeBayer8x8)
        gfx.drawCircleAtPoint(22, 22, 20)
    gfx.popContext()
    self:setImage(img)
end
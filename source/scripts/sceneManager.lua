-- Basically the same as the scene manager from Escape from Complex 32, so I won't re-explain everything, except for
-- two changes. First is that I made it a wave transition, and second is I made it not a sprite anymore. What I found was
-- I didn't like having the scene manager itself be a sprite, because if you ever called removeAll on sprites, you would lose
-- the ability to switch to new scenes and would have to reinstantiate the scene manager. So, I made it so the update method
-- gets called in main.lua. I think that's much cleaner/better

local pd <const> = playdate
local gfx <const> = playdate.graphics

class('SceneManager').extends()

function SceneManager:init()
    self.waveWidth = 416

    self.transitionTime = 800 -- Faster slam
    self.transitioningIn = false

    self.transitionSound = pd.sound.sampleplayer.new("sound/dashboard")
end

function SceneManager:switchScene(scene)
    if self.transitioningIn then
        return
    end
    -- Animate from 120 (Open) to 0 (Closed)
    self.transitionAnimator = gfx.animator.new(self.transitionTime, 120, 0, pd.easingFunctions.inOutCubic)
    self.transitioningIn = true

    self.transitionSound:play()
    self.newScene = scene
    self:createTransitionSprite(false)
end

function SceneManager:loadNewScene()
    if self.repeatingSound then
        self.repeatingSound:stop()
    end
    if self.currentScene and self.currentScene.destroy then
        self.currentScene:destroy()
    end
    gfx.sprite.removeAll()
    self:createTransitionSprite(true)
    -- Animate from 0 (Closed) to 120 (Open)
    self.transitionAnimator = gfx.animator.new(self.transitionTime, 0, 120, pd.easingFunctions.inOutCubic)
    self.transitioningIn = false
    return self.newScene()
end

function SceneManager:update()
    

    if self.currentScene and not self.transitioningIn then       
        self.currentScene:update()
    end  
    
    gfx.sprite.update()
    pd.timer.updateTimers()
    

    
    if self.transitionAnimator then
        local val = self.transitionAnimator:currentValue()
        
        if self.doorTop and self.doorBottom then
            if self.transitioningIn then
                -- Closing In (High values to Low values)
                -- Animator goes 120 -> 0
                -- Top door moves from -120 to 0
                -- Bottom door moves from 240 to 120
                -- WAIT: Animator definition in switchScene is (120, 0)
                
                -- Let's stick to a simple offset logic
                -- val goes from 120 (Open) to 0 (Closed)
                self.doorTop:moveTo(200, 120 - val - 120/2) -- 0 -> -60
                self.doorBottom:moveTo(200, 120 + val + 120/2) -- 240 -> 300
                
                -- CORRECTION: 
                -- We want them to MEET at y=60 and y=180? No, meet at y=120 center.
                -- Door height is 120.
                -- Top Door: Target y=60 (Center of sprite). Start y=-60. 
                -- Bottom Door: Target y=180. Start y=300.
                
                -- Let's redefine animator in switchScene to be 0 (Open) to 1 (Closed) for simplicity?
                -- Or match existing animator: width to 0.
                -- Existing animator: creates `transitionAnimator` with (120, 0) for close?
                
                -- Let's just use the value directly as "Open Amount"
                -- 0 = Fully Closed. 120 = Fully Open.
                self.doorTop:moveTo(200, 60 - val) 
                self.doorBottom:moveTo(200, 180 + val)
                
            else
                -- Opening (0 to 120)
                self.doorTop:moveTo(200, 60 - val)
                self.doorBottom:moveTo(200, 180 + val)
            end
        end

        if self.transitioningIn and self.transitionAnimator:ended() then
            self.currentScene = self:loadNewScene()
        elseif self.transitionAnimator:ended() then
            if self.doorTop then self.doorTop:remove() end
            if self.doorBottom then self.doorBottom:remove() end
            self.doorTop = nil
            self.doorBottom = nil
            self.transitionAnimator = nil
        end
    end
end

function SceneManager:createTransitionSprite(filled)
    -- Create TWO doors: Top and Bottom
    local w, h = 400, 120
    
    local function createDoor(isTop)
        local img = gfx.image.new(w, h)
        gfx.pushContext(img)
            -- Industrial Metal Base
            gfx.setColor(gfx.kColorBlack)
            gfx.fillRect(0, 0, w, h)
            gfx.setDitherPattern(0.2, gfx.image.kDitherTypeBayer8x8)
            gfx.fillRect(0, 0, w, h)
            
            -- Hazard Stripes
            gfx.setColor(gfx.kColorWhite)
            gfx.setLineWidth(10)
            for i = -200, 600, 40 do
                gfx.drawLine(i, 0, i + 120, 120)
            end
            
            -- Border
            gfx.setLineWidth(4)
            gfx.setColor(gfx.kColorWhite)
            if isTop then
                gfx.drawLine(0, h, w, h) -- Bottom edge of top door
            else
                gfx.drawLine(0, 0, w, 0) -- Top edge of bottom door
            end
            
            -- Rivets
            gfx.setColor(gfx.kColorWhite)
            for i=20, 380, 40 do
                if isTop then
                    gfx.fillCircleAtPoint(i, h-10, 3)
                else
                    gfx.fillCircleAtPoint(i, 10, 3)
                end
            end
            
        gfx.popContext()
        local s = gfx.sprite.new(img)
        s:setZIndex(1000)
        s:setIgnoresDrawOffset(true)
        s:add()
        return s
    end
    
    self.doorTop = createDoor(true)
    self.doorBottom = createDoor(false)
    
    if filled then
        -- Start CLOSED
        self.doorTop:moveTo(200, 60)
        self.doorBottom:moveTo(200, 180)
    else
        -- Start OPEN
        self.doorTop:moveTo(200, -60)
        self.doorBottom:moveTo(200, 300)
    end
end

-- This handles the ocean waves sound. I found it helpful to make it sort of a global soud
function SceneManager:playRepeatingSound(soundSample)
    self.repeatingSound = soundSample
    self.repeatingSound:play(0)
end
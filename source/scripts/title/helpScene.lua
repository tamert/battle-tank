local pd <const> = playdate
local gfx <const> = pd.graphics

class('HelpScene').extends(gfx.sprite)

function HelpScene:init()
    HelpScene.super.init(self)
    
    -- Background
    local bg = gfx.sprite.new()
    bg:setSize(400, 240)
    bg:setCenter(0, 0)
    bg:moveTo(0, 0)
    local bgImg = gfx.image.new(400, 240, gfx.kColorBlack)
    bg:setImage(bgImg)
    bg:setZIndex(-100)
    bg:setIgnoresDrawOffset(true)
    bg:add()
    self.bg = bg
    
    -- Content Container (Scrollable)
    self.scrollY = 0
    self.contentHeight = 620 -- Estimated height
    
    self.contentSprite = gfx.sprite.new()
    self.contentSprite:setCenter(0, 0)
    self.contentSprite:setZIndex(10)
    self.contentSprite:moveTo(0, 0)
    self:drawContent()
    self.contentSprite:add()
    
    -- Scroll Bar
    self.scrollBar = gfx.sprite.new()
    self.scrollBar:setCenter(1, 0)
    self.scrollBar:moveTo(395, 10)
    self.scrollBar:setZIndex(20)
    self.scrollBar:setIgnoresDrawOffset(true)
    self.scrollBar:add()
    
    self:add() -- Add self to update loop
end

function HelpScene:drawContent()
    local w = 400
    local h = self.contentHeight
    local img = gfx.image.new(w, h)
    
    gfx.pushContext(img)
        gfx.setColor(gfx.kColorWhite)
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        
        -- Title
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
        gfx.drawTextAligned("HOW TO PLAY", 200, 20, kTextAlignment.center)
        
        local y = 60
        local x = 40
        
        -- Controls
        gfx.drawLine(20, y, 380, y)
        y += 10
        gfx.drawText("CONTROLS:", x, y)
        y += 30
        
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantNormal))
        gfx.drawText("* D-PAD: Move Tank", x + 20, y)
        y += 25
        gfx.drawText("* CRANK: Rotate Turret", x + 20, y)
        y += 25
        gfx.drawText("* A BUTTON: Fire Cannon", x + 20, y)
        y += 25
        gfx.drawText("* B BUTTON: Drop Mine", x + 20, y)
        y += 40
        
        -- Mechanics
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
        gfx.drawLine(20, y, 380, y)
        y += 10
        gfx.drawText("ARSENAL & ITEMS:", x, y)
        y += 30
        
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantNormal))
        gfx.drawText("SHIELD: Blocks 1 Hit", x + 20, y)
        y += 25
        gfx.drawText("TRIPLE SHOT: Spread Fire (10s)", x + 20, y)
        y += 25
        gfx.drawText("SPEED BOOST: Move Faster (10s)", x + 20, y)
        y += 25
        gfx.drawText("LANDMINES: Explodes on contact", x + 20, y)
        y += 40
        
        -- Tips
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
        gfx.drawLine(20, y, 380, y)
        y += 10
        gfx.drawText("TACTICAL INTEL:", x, y)
        y += 30
        
        gfx.setFont(gfx.getSystemFont(gfx.font.kVariantNormal))
        gfx.drawText("1. Walls with CRACKS are destructible.", x + 20, y)
        y += 25
        gfx.drawText("2. Every 5 KILLS grants +1 MINE.", x + 20, y)
        y += 25
        gfx.drawText("3. Reach 10 KILLS to advance level.", x + 20, y)
        y += 25
        gfx.drawText("4. Crates vanish if not collected!", x + 20, y)
        y += 50
        
        -- Footer
        gfx.drawTextAligned("PRESS B TO RETURN", 200, y, kTextAlignment.center)
        
    gfx.popContext()
    
    self.contentSprite:setImage(img)
end

function HelpScene:update()
    -- Input Handling
    if pd.buttonJustPressed(pd.kButtonB) then
        SceneManager:switchScene(TitleScene)
        return
    end
    
    local change = pd.getCrankChange()
    if pd.buttonIsPressed(pd.kButtonUp) then change -= 10 end
    if pd.buttonIsPressed(pd.kButtonDown) then change += 10 end
    
    self.scrollY -= change
    
    -- Clamp Scroll
    local maxScroll = -(self.contentHeight - 240)
    if self.scrollY > 0 then self.scrollY = 0 end
    if self.scrollY < maxScroll then self.scrollY = maxScroll end
    
    self.contentSprite:moveTo(0, self.scrollY)
    
    -- Update Scrollbar
    self:drawScrollBar()
end

function HelpScene:drawScrollBar()
    local barH = 220
    local contentRatio = 240 / self.contentHeight
    local knobH = barH * contentRatio
    local knobY = 10 + (-self.scrollY / (self.contentHeight - 240)) * (barH - knobH)
    
    local img = gfx.image.new(6, barH)
    gfx.pushContext(img)
        gfx.setColor(gfx.kColorWhite)
        gfx.drawRect(0, 0, 6, barH) -- Track
        gfx.fillRect(1, knobY - 10, 4, knobH) -- Knob (Local coords needs adjustment)
        -- Actually, easier to just draw rect relative to top
    gfx.popContext()
    
    -- Re-do simplified scrollbar
    local sbImg = gfx.image.new(8, 240)
    gfx.pushContext(sbImg)
         -- Track
         gfx.setColor(gfx.kColorWhite)
         gfx.drawLine(4, 10, 4, 230)
         
         -- Knob
         local percent = -self.scrollY / (self.contentHeight - 240)
         local trackLen = 220
         local ky = 10 + percent * trackLen
         gfx.fillRect(2, ky, 5, 20)
    gfx.popContext()
    self.scrollBar:setImage(sbImg)
end

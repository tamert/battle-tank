
local pd <const> = playdate
local gfx <const> = pd.graphics

class('TitleScene').extends(gfx.sprite)

function TitleScene:init()
    SHOW_CRANK_INDICATOR = false
    local titleImage = gfx.image.new("images/title/title")
    self:setImage(titleImage)
    self:setZIndex(-200)
    self:moveTo(200, 120)
    self:add()

    local titleTextSprite = gfx.sprite.new()
    titleTextSprite:moveTo(200, 70)
    titleTextSprite:add()
    self.titleTextSprite = titleTextSprite

    local fadeAnimationTime = 2000
    self.titleTextAnimator = gfx.animator.new(fadeAnimationTime, 0, 1, pd.easingFunctions.inOutCubic)

    local promptStartY = 260
    local promptSprite = gfx.sprite.new()
    promptSprite:moveTo(200, promptStartY)
    local promptText = "PRESS A TO START"
    gfx.setFont(gfx.getSystemFont(gfx.font.kVariantBold))
    local w, h = gfx.getTextSize(promptText)
    local promptTextImage = gfx.image.new(w + 10, h + 4)
    gfx.pushContext(promptTextImage)
        -- High contrast background
        gfx.setColor(gfx.kColorBlack)
        gfx.fillRect(0, 0, w + 10, h + 4)
        
        -- High contrast text
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        gfx.drawText(promptText, 5, 2)
    gfx.popContext()
    promptSprite:setImage(promptTextImage)
    promptSprite:add()
    self.promptSprite = promptSprite
    
    -- Help Prompt
    local helpSprite = gfx.sprite.new()
    helpSprite:moveTo(200, promptStartY + 30)
    local helpText = "PRESS B FOR HELP"
    local hw, hh = gfx.getTextSize(helpText)
    local helpImg = gfx.image.new(hw + 4, hh + 4)
    gfx.pushContext(helpImg)
        gfx.setColor(gfx.kColorBlack)
        gfx.fillRect(0, 0, hw + 4, hh + 4)
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        gfx.drawText(helpText, 2, 2)
    gfx.popContext()
    helpSprite:setImage(helpImg)
    helpSprite:add()
    self.helpSprite = helpSprite

    local promptAnimationTime = 1500
    local promptTimeOffset = 500
    self.promptAnimator = gfx.animator.new(promptAnimationTime, promptStartY, 210, pd.easingFunctions.inOutCubic, promptTimeOffset)
end

function TitleScene:update()
    if not self.titleTextAnimator:ended() then
        local titleTextImage = gfx.image.new("images/title/titleText")
        if titleTextImage then
            local fadedTitle = gfx.image.new(titleTextImage:getSize())
            gfx.pushContext(fadedTitle)
                titleTextImage:drawFaded(0, 0, self.titleTextAnimator:currentValue(), gfx.image.kDitherTypeBayer8x8)
            gfx.popContext()
            self.titleTextSprite:setImage(fadedTitle)
        end
    end
    if not self.promptAnimator:ended() then
        local v = self.promptAnimator:currentValue()
        self.promptSprite:moveTo(self.promptSprite.x, v)
        self.helpSprite:moveTo(self.helpSprite.x, v + 25)
    end

    if pd.buttonJustPressed(pd.kButtonA) then
        SceneManager:switchScene(GameScene)
    elseif pd.buttonJustPressed(pd.kButtonB) then
        SceneManager:switchScene(HelpScene)
    end
end
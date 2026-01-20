local pd <const> = playdate
local gfx <const> = pd.graphics

class('ScoreboardScene').extends(gfx.sprite)

function ScoreboardScene:init()
    ScoreboardScene.super.init(self)
    self:setZIndex(1000)
    self:setCenter(0.5, 0.5)
    self:moveTo(200, 120)
    
    self:updateImage()
    self:add()
end

function ScoreboardScene:updateImage()
    local scores = pd.datastore.read("scores") or {}
    -- Sort by score descending
    table.sort(scores, function(a, b) return a.score > b.score end)
    
    local img = gfx.image.new(300, 200)
    gfx.pushContext(img)
        gfx.setColor(gfx.kColorWhite)
        gfx.fillRoundRect(0, 0, 300, 200, 8)
        gfx.setColor(gfx.kColorBlack)
        gfx.setLineWidth(2)
        gfx.drawRoundRect(0, 0, 300, 200, 8)
        
        gfx.drawTextAligned("*HIGH SCORES*", 150, 10, kTextAlignment.center)
        gfx.setLineWidth(1)
        gfx.drawLine(20, 30, 280, 30)
        
        local y = 45
        for i=1, math.min(6, #scores) do
            local s = scores[i]
            local text = i .. ". " .. s.score .. " - " .. s.date
            gfx.drawText(text, 30, y)
            y += 22
        end
        
        if #scores == 0 then
            gfx.drawTextAligned("No scores yet!", 150, 90, kTextAlignment.center)
        end
        
        gfx.drawTextAligned("Press *B* to Close", 150, 180, kTextAlignment.center)
    gfx.popContext()
    
    self:setImage(img)
end

function ScoreboardScene:update()
    if pd.buttonJustPressed(pd.kButtonB) then
        SceneManager:switchScene(TitleScene)
    end
end

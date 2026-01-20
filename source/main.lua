import "CoreLibs/object"
import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"
import "CoreLibs/crank"
import "CoreLibs/ui"
import "CoreLibs/nineslice"

import "scripts/sceneManager"
import "scripts/game/gameScene"
import "scripts/title/titleScene"
import "scripts/title/helpScene"
import "scripts/game/scoreboardScene"

local pd <const> = playdate
local gfx <const> = pd.graphics

math.randomseed(pd.getSecondsSinceEpoch())

SceneManager = SceneManager()
SceneManager:switchScene(TitleScene)

SHOW_CRANK_INDICATOR = false
pd.ui.crankIndicator:start()

local menu = pd.getSystemMenu()
menu:addMenuItem("Play", function()
    SceneManager:switchScene(GameScene)
end)

menu:addMenuItem("Scoreboard", function()
    SceneManager:switchScene(ScoreboardScene)
end)

function pd.update()
    SceneManager:update()

    if pd.isCrankDocked() and SHOW_CRANK_INDICATOR then
        pd.ui.crankIndicator:update()
    end
end

local pd <const> = playdate
local gfx <const> = pd.graphics

Particle = {}
Particle.__index = Particle

function Particle:new(x, y)
	local p = {
		x = x,
		y = y,
		alpha = 1,           -- Opaklık başlangıç değeri (tam opak)
		size = 30,           -- Parçacık boyutunu büyütüyoruz
		decay = 0.005        -- Parçacık kaybolma hızı daha yavaş
	}
	setmetatable(p, Particle)
	return p
end

function Particle:update()
	
	-- Alpha değerini azaltarak şeffaflaştır ve parçacığın ömrünü sonlandır
	self.alpha = self.alpha - self.decay
	if self.alpha <= 0 then
		return false  -- Parçacık kaybolduğunda false döndür
	end
	return true
end

function Particle:draw()
	local numSquares = 4  -- Dither efektini yaratmak için kare sayısı
	local squareSize = self.size / numSquares

	for i = 0, numSquares - 1 do
		for j = 0, numSquares - 1 do
			gfx.setColor(gfx.kColorBlack)
			-- Duman efektini parçacık pozisyonu etrafına dağıtarak çiz
			gfx.fillRect(
				self.x + (i - numSquares / 2) * squareSize,
				self.y + (j - numSquares / 2) * squareSize,
				squareSize,
				squareSize
			)
		end
	end
end
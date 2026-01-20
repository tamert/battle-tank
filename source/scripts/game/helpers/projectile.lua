local pd<const> = playdate
local gfx<const> = pd.graphics
class('Projectile').extends(gfx.sprite)

function Projectile:init(p_x, p_y, p_angle)
	self.p_x = p_x 
	self.p_y = p_y
	self.p_angle = p_angle -- degrees
	self.speed = 5
	self.p_width = 12
	self.p_height = 12
	
	-- Pre-calculate movement vectors
	-- Playdate angle 0 is up, but math.cos/sin usually start at right (0).
	-- We'll adjust so 0 is up (matching Turret/Crank)
	local rad = math.rad(p_angle - 90)
	self.dx = math.cos(rad) * self.speed
	self.dy = math.sin(rad) * self.speed
	
	local img = gfx.image.new(self.p_width, self.p_height)
	gfx.pushContext(img)
		local w, h = self.p_width, self.p_height
		gfx.setColor(gfx.kColorBlack)
		-- Draw a triangle pointing up
		gfx.fillPolygon(w/2, 0, 0, h, w, h)
	gfx.popContext()
	
	-- Rotate the image to match travel direction
	local rotatedImg = img:rotatedImage(p_angle)
	self:setImage(rotatedImg)
	self:moveTo(self.p_x, self.p_y)
	self:add()
end

function Projectile:update()
	self.p_x += self.dx
	self.p_y += self.dy
	self:moveTo(self.p_x, self.p_y)
end

function Projectile:checkCollision(obstacle)
	local left = self.p_x - self.p_width/2
	local right = self.p_x + self.p_width/2
	local top = self.p_y - self.p_height/2
	local bottom = self.p_y + self.p_height/2
	
	return right > obstacle.x and
		   left < obstacle.x + obstacle.width and
		   bottom > obstacle.y and
		   top < obstacle.y + obstacle.height
end

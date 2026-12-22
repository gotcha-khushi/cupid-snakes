function love.load()
  -- Runs once when the game starts.
  x, y = 400, 300
end

function love.update(dt)
  -- Runs every frame. dt is the time since the last frame, in seconds.
  local speed = 200
  if love.keyboard.isDown("left") then x = x - speed * dt end
  if love.keyboard.isDown("right") then x = x + speed * dt end
  if love.keyboard.isDown("up") then y = y - speed * dt end
  if love.keyboard.isDown("down") then y = y + speed * dt end
end

function love.draw()
  -- Runs every frame after update. Draw everything here.
  love.graphics.setColor(0.91, 0.29, 0.6)
  love.graphics.circle("fill", x, y, 24)
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Use the arrow keys to move", 10, 10)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end

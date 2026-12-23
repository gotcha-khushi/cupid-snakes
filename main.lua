local COLS, ROWS = 22, 14
local CELL = 32
local BX,BY = 48, 92
local STEP_TIME = 0.12


function love.load()
  -- Runs once when the game starts.
  snake = {
    {x=8, y=7},
    {x = 7, y= 7},
    {x = 6, y= 7},
    {x = 5, y= 7},
  }
  direction = { x = 1, y = 0}
  nextDirection = { x= 1, y = 0}
  timer = 0
end

function love.update(dt)
  timer = timer + dt
  if timer >= STEP_TIME then
    timer = timer - STEP_TIME
    direction = nextDirection

    local head = snake[1]
    local nx = (head.x + direction.x)% COLS
    local ny = (head.y + direction.y) % ROWS

    table.insert(snake, 1, {x = nx, y = ny})
    table.remove(snake)
  end
end

function love.draw()
  love.graphics.clear(0.07, 0.05, 0.12)
  love.graphics.setColor(0.14,0.11,0.22)
  love.graphics.rectangle("fill", BX, BY, COLS * CELL, ROWS * CELL)

  for i , seg in ipairs(snake) do
    if i == 1 then
      love.graphics.setColor(0.75, 1.0, 0.35)
    else
      love.graphics.setColor(0.35, 0.75, 0.28)
    end
    love.graphics.rectangle("fill", BX + seg.x * CELL + 2, BY + seg.y * CELL + 2, CELL - 4, CELL - 4)
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Arrow keys to move", BX, 40)
end

function love.keypressed(key)
  local dx, dy = 0, 0

  if key == "up" then
    dy = -1
  elseif key == "down" then
    dy = 1
  elseif key == "left" then
    dx = -1
  elseif key == "right" then
    dx = 1
  end
  if dx == 0 and dy == 0 then
    return
  end
  if dx == -direction.x and dy == -direction.y then
    return
  end
  nextDirection = {x = dx, y = dy}
end

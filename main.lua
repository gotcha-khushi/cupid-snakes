local COLS, ROWS = 22, 14
local CELL = 32
local BX,BY = 48, 92
local STEP_TIME = 0.12
local SPRITE_SCALE = CELL / 1024
local VW, VH = 800, 600

local SPEEDS = {.25, .5, 1, 2, 4, 6, 8}
local BASE_POINTS = 20
local STAR_STEP = 500

local SPEED_X, SPEED_Y, SPEED_W, SPEED_H = 280, 330, 240, 58

local function changeSpeed(step)
  speedIndex = (speedIndex - 1 + step) % #SPEEDS + 1
end

-- helper functions
function resetGame()
 snake = {
    { x = 8, y = 7 },
    { x = 7, y = 7 },
    { x = 6, y = 7 },
    { x = 5, y = 7 },
 }
  direction = { x = 1, y = 0 }
  nextDirection = { x = 1, y = 0 }
  timer = 0
  stepCount = 0
  score = 0
  bait = nil
  spawnBait()
  state = "playing"
end

function spawnBait()
  local free = {}
  for y = 0, ROWS - 1 do
    for x = 0, COLS - 1 do
      local used = false
      for i = 1, #snake do
        if snake[i].x == x and snake[i].y == y then
          used = true
          break
        end

      end
      if not used then
        free[#free + 1] = {x = x , y = y}
      end
    end
  end

  if #free == 0 then
    bait = nil
    return
  end

  local spot = free[love.math.random(#free)]
  bait = { x = spot.x, y = spot.y}
end

function endGame()
  state = "over"

  if score > best then
    best = score
    if cupid then
      pcall (cupid.save, "best_semi", best)
    end
  end
end


function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")

  IMG = {

    head = love.graphics.newImage("assets/snake head.png"),
    body = love.graphics.newImage("assets/snake body full.png"),
    tailUp = love.graphics.newImage("assets/snake tail up.png"),
    tailDown = love.graphics.newImage("assets/snake tail down.png"),
    bait = love.graphics.newImage("assets/bait.png")
  }

  fontTitle = love.graphics.newFont(36)
  fontBig = love.graphics.newFont(24)
  fontSmall = love.graphics.newFont(14)

  cupid = nil
  local ok, c = pcall(require, "cupid")
  if ok and type(c) == "table" and c.load and c.save then
    cupid = c
  end

  best = 0
  totalScore = 0

  if cupid then
    local ok2, saved = pcall(cupid.load, "best_semi", 0)
    if ok2 and type(saved) == "number" and saved > 0 then
      best = math.floor(saved)
    end
    local ok3, savedTotal = pcall(cupid.load, "total_semi", 0)
    if ok3 and type(savedTotal) == "number" and savedTotal > 0 then
      totalScore = math.floor(savedTotal)
    end

  end
  speedIndex = 3
  love.math.setRandomSeed(os.time())

  state = "start"
  score = 0
  time = 0
  snake = {}
  bait = nil
end

function love.update(dt)
  time = time + dt


  if state ~= "playing" then
    return
  end

  timer = timer + dt
  local stepTime = STEP_TIME / SPEEDS[speedIndex]
  if timer >= stepTime then
    timer = timer - stepTime
    direction = nextDirection

    local head = snake[1]
    local nx = (head.x + direction.x)
    local ny = (head.y + direction.y)

    -- boundary check
    if nx < 0 or nx >= COLS or ny < 0 or ny >= ROWS then
      endGame()
      return
    end


    -- self collision checking
    local eating = bait and nx == bait.x and ny == bait.y
    local lastToCheck = #snake - (eating and 0 or 1)
    for i = 1, lastToCheck do
      if snake[i].x == nx and snake[i].y == ny then
        endGame()
        return
      end
    end
    table.insert(snake, 1, {x = nx, y = ny})

    if eating then
        local points = math.floor(BASE_POINTS * SPEEDS[speedIndex])
        score = score + points
        totalScore = totalScore + points
      if cupid then
        pcall (cupid.save, "total_semi", totalScore)
      end
        spawnBait()
    else
        table.remove(snake)
      end

      stepCount = stepCount + 1
    end
  end

function drawSnake()
  love.graphics.setColor(1, 1, 1)

  local tail = snake[#snake]
  local beforeTail = snake[#snake - 1]
  local tailAngle = math.atan2(beforeTail.y - tail.y, beforeTail.x - tail.x)
  local tailImage = (stepCount % 2 == 0) and IMG.tailUp or IMG.tailDown
  love.graphics.draw(
    tailImage,
    BX + (tail.x + 0.5) * CELL,
    BY + (tail.y + 0.5) * CELL,
    tailAngle, SPRITE_SCALE, SPRITE_SCALE, 512, 512
  )
  for i = 2 , #snake - 1 do
    local seg = snake[i]
    local ahead = snake[i - 1]
    local angle = math.atan2(ahead.y - seg.y, ahead.x - seg.x)
    love.graphics.draw(
      IMG.body,
      BX + (seg.x + 0.5) * CELL,
      BY + (seg.y + 0.5) * CELL,
      angle, SPRITE_SCALE, SPRITE_SCALE, 512, 512
    )
  end

  local head = snake[1]
  local neck = snake[2]
  local headAngle = math.atan2(head.y - neck.y, head.x - neck.x)
  love.graphics.draw(
    IMG.head,
    BX + (head.x + 0.5) * CELL,
    BY + (head.y + 0.5) * CELL,
    headAngle, SPRITE_SCALE, SPRITE_SCALE, 512, 512
  )
end

function drawStartScreen()
  love.graphics.clear(0.07, 0.05, 0.03)

  love.graphics.setFont(fontTitle)
  love.graphics.setColor(1.0, 0.82, 0.30)
  love.graphics.printf("Snake", 0, 108, VW, "center")

  love.graphics.setFont(fontBig)
  love.graphics.setColor(0.96, 0.92, 0.72)
  love.graphics.printf("Eat bait to grow", 0, 176, VW, "center")

  love.graphics.setFont(fontSmall)
  love.graphics.setColor(0.72, 0.86, 0.45)
  love.graphics.printf("Higher speeds give more reward", 0, 212, VW, "center")

  love.graphics.setFont(fontBig)
  love.graphics.setColor(1.0, 0.82, 0.30)
  love.graphics.printf("Best score: " .. best, 0, 250, VW, "center")

  love.graphics.setFont(fontSmall)
  love.graphics.setColor(0.72, 0.62, 0.42)
  love.graphics.printf("STARS " .. math.floor(totalScore/STAR_STEP) .. "    TOTAL SCORE  " .. totalScore, 0, 286, VW, "center")
  -- speed button
  local speed = SPEEDS[speedIndex]
  love.graphics.setColor(1.0, 0.82, 0.30)
  love.graphics.rectangle("fill", SPEED_X - 2, SPEED_Y - 2, SPEED_W + 4, SPEED_H + 4)
  love.graphics.setColor(0.22,0.15,0.08)
  love.graphics.rectangle("fill", SPEED_X, SPEED_Y, SPEED_W, SPEED_H)

  love.graphics.setFont(fontBig)
  love.graphics.setColor(1.0, 0.82, 0.30)
  love.graphics.printf("SPEED  " .. speed .. "X", SPEED_X, SPEED_Y + 4, SPEED_W, "center")

  love.graphics.setFont(fontSmall)
  love.graphics.setColor(0.96, 0.92, 0.72)
  love.graphics.printf("+  " .. math.floor(BASE_POINTS*speed) .. "    POINTS PER BAIT", SPEED_X, SPEED_Y + 32, SPEED_W, "center")

  love.graphics.setColor(0.72, 0.62, 0.42)
  love.graphics.printf("Click or press left right to change speed", 0, 400, VW, "center")

  local blink = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(time * 4))
  love.graphics.setFont(fontBig)
  love.graphics.setColor(0.72, 0.86, 0.45, blink)
  love.graphics.printf("Press Enter to start", 0, 466, VW, "center")
end

function drawGame()
  love.graphics.clear(0.07, 0.05, 0.03)
  local boardW, boardH = COLS * CELL, ROWS * CELL

  love.graphics.setColor(0.17, 0.13, 0.07)
  love.graphics.rectangle("fill", BX, BY, boardW, boardH)

  if bait then
    local bob = math.sin(time * 5) * 1.5
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(
      IMG.bait,
      BX + (bait.x + 0.5) * CELL,
      BY + (bait.y + 0.5) * CELL + bob,
      0, SPRITE_SCALE, SPRITE_SCALE, 512, 512
    )
  end

  drawSnake()
  love.graphics.setLineWidth(3)
  love.graphics.setColor(1.0, 0.82, 0.30)
  love.graphics.rectangle("line", BX, BY, boardW, boardH)
  love.graphics.setLineWidth(1)

  -- Score and best score display
  love.graphics.setFont(fontBig)
  love.graphics.setColor(0.96, 0.92, 0.72)
  love.graphics.printf("SCORE  " .. score, BX, 34, boardW, "left")
  love.graphics.setColor(1.0, 0.82, 0.30)
  love.graphics.printf("BEST  " .. best, BX, 34, boardW, "right")

  -- Current speed
  love.graphics.setFont(fontSmall)
  love.graphics.setColor(0.72, 0.86, 0.45)
  love.graphics.printf("SPEED  " .. SPEEDS[speedIndex] .. "X", BX, 66, boardW, "left")

  if state == "over" then
    love.graphics.setColor(0.05, 0.03, 0.02, 0.80)
    love.graphics.rectangle("fill", BX, BY, boardW, boardH)
    love.graphics.setFont(fontTitle)
    love.graphics.setColor(1.0, 0.82, 0.30)
    love.graphics.printf("GAME OVER", BX, BY + 110, boardW, "center")

    love.graphics.setFont(fontBig)
    love.graphics.setColor(0.96, 0.92, 0.72)
    love.graphics.printf("Score: " .. score, BX, BY + 185, boardW, "center")
    love.graphics.setColor(1.0, 0.82, 0.3)
    love.graphics.printf("Best score: " .. best, BX, BY + 217, boardW, "center")

    love.graphics.setFont(fontSmall)
    love.graphics.setColor(0.72,0.86,0.45)
    love.graphics.printf("SPEED " .. SPEEDS[speedIndex] .. "X    STARS   " .. math.floor(totalScore / STAR_STEP) .. "   TOTAL    " .. totalScore, BX, BY + 251, boardW, "center")


    local blink = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(time * 4))
    love.graphics.setColor(0.72, 0.86, 0.45, blink)
    love.graphics.printf("Press ENTER or SPACE to play again", BX, BY + 290, boardW, "center")

    love.graphics.setFont(fontSmall)
    love.graphics.setColor(0.72, 0.62, 0.42)

    love.graphics.printf("Press ESC to return to the start screen", BX, BY + 332, boardW, "center")
  end
end

function love.draw()
  if state == "start" then
    drawStartScreen()
  else
    drawGame()
  end
end

function love.keypressed(key)

  if state == "start" then
    if key == "return" or key == "kpenter" or key == "space" then
      resetGame()
    end
    return
  end

 if state == "over" then
    if key == "return" or key == "kpenter" or key == "space" or key == "r" then
      resetGame()
    elseif key == "escape" then
      state = "start"
    end
    return
  end

  if key == "r" then
    resetGame()
    return
  end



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

function love.mousepressed(x, y, button)
  if state == "start" and button == 1 then
    if x >= SPEED_X and x <= SPEED_X + SPEED_W and y >= SPEED_Y and y <= SPEED_Y + SPEED_H then
      changeSpeed(1)
    end
  end
end

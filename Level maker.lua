LevelMaker = {}

LevelMaker.TILE = 24 -- size of the tile
local TILE = LevelMaker.TILE

local function colorIs(r, g, b, R, G, B)
  -- small tolerance in case your editor shifts colors slightly
  return math.abs(r - R) < 0.05 and math.abs(g - G) < 0.05 and math.abs(b - B) < 0.05
end

function LevelMaker.loadLevelFromImage(path)
  local data = love.image.newImageData(path)
  local level = { tiles = {}, coins = {}, spawn = {x = 0, y = 0}, goal = {x = 1, y = 0} }

  for py = 0, data:getHeight() - 1 do
    for px = 0, data:getWidth() - 1 do
      local r, g, b, a = data:getPixel(px, py)
      local x, y = px * TILE, py * TILE
      if a > 0.5 then
        if colorIs(r, g, b, 1, 1, 1) then          -- white
            table.insert(level.tiles, {color = 3, x = x, y = y, w = TILE, h = TILE})
        elseif colorIs(r, g, b, 1, 0, 0) then      -- red
            table.insert(level.tiles, {color = 0, x = x, y = y, w = TILE, h = TILE})
        elseif colorIs(r, g, b, 0, 1, 0) then      -- green
            table.insert(level.tiles, {color = 1, x = x, y = y, w = TILE, h = TILE})
        elseif colorIs(r, g, b, 0, 0, 1) then      -- blue
            table.insert(level.tiles, {color = 2, x = x, y = y, w = TILE, h = TILE})
        elseif colorIs(r, g, b, 1, 1, 0) then      -- yellow = coin
          table.insert(level.coins, {x = x, y = y})
        elseif colorIs(r, g, b, 0, 1, 1) then      -- cyan = player spawn
            level.spawn = {x = x - TILE/2 + 2, y = y - TILE/2}
        elseif colorIs(r, g, b, 0, 0.5, 0.5) then  -- dark cyan = goal
            level.goal = {x = x - TILE/2, y = y - TILE/2}
        end
      end
    end
  end
  return level
end


function LevelMaker.SpawnBlock(world,color,x,y,w,h)
    static = {}
    static.b = love.physics.newBody(world, x, y, "static") -- "static" makes it not move
    static.s = love.physics.newRectangleShape(w,h)         -- set size to 200,50 (x,y)
    static.f = love.physics.newFixture(static.b, static.s)
    static.f:setUserData("Block")
    static.f:setCategory(color+2)
    static.c = color
    return static
end


return LevelMaker

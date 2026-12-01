Camera = require "camera"
local LevelMaker = require "Level maker"

-- Attach Zed's Love2D debugger when the game is started from a debug session.
if os.getenv("LOCAL_LUA_DEBUGGER_VSCODE") == "1" then
    require("lldebugger").start()

    -- Pause on runtime errors (with the stack intact) instead of showing LÖVE's error screen.
    function love.errorhandler(msg)
        error(msg, 2)
    end
end

local debugText = {
    x = -10000,
    y = -10000,
    text = ""
}
local hasWon = false
local world
local camera
local currentColor = 0 --red,green,blue,white
local player = {
    size = 16,
    body = nil,
    speed = 100,
    dir = {0,0}
}


function love.load() -- https://love2d.org/wiki/Tutorial:PhysicsCollisionCallbacks
    world = love.physics.newWorld(0, 300, true)
    player.body = love.physics.newBody(world, 0, 0, "dynamic")

    --player.s = love.physics.newRectangleShape(player.size / 2, player.size / 2, player.size, player.size)
    player.s = love.physics.newPolygonShape(0,1,1,0,  player.size-1,0,player.size,1,  player.size,player.size-1,player.size-.06,player.size  ,1,player.size,0,player.size-.06)
    -- wierd shape to fix getting stuck on tiles
    player.f = love.physics.newFixture(player.body,player.s)
    player.f:setUserData("Player")
    player.f:setFriction(0) -- to remove wall grabs

    player.body:setFixedRotation(true)
    player.body:setPosition(100,100)

    camera = Camera(player.body:getPosition())

    mapObjects = LevelMaker.SpawnBlock(world,0,200,400,200,50)

    --levelObjects = LevelMaker.loadLevelFromImage("levels/level1.png")
    levelObjects = LevelMaker.loadLevelFromImage("levels/level1.png")


    for index, value in pairs(levelObjects["tiles"]) do


        --love.graphics.rectangle("line", value["x"] - value["w"] / 2, value["y"] - value["h"] / 2, value["w"], value["h"])

    end

    for index, value in pairs(levelObjects) do -- place tiles
        if index == "tiles" then
            for index, value in pairs(value) do
                print(index, value["color"], "(", value["x"], value["y"], ")")
                LevelMaker.SpawnBlock(world, value["color"], value["x"], value["y"], value["w"], value["h"])
            end
        end
        if index == "spawn" then
            player.body:setPosition(value.x,value.y)
        end
    end

    for index, value in ipairs(levelObjects["tiles"]) do
        levelObjects["tiles"][index].static = LevelMaker.SpawnBlock(world,value["color"],value["x"],value["y"],value["w"],value["h"])
    end
    --LevelMaker.SpawnBlock(world,value["color"],value["x"],value["y"],value["w"],value["h"])
    upDateColor()
end

function love.update(dt)
    getInput(dt)
    world:update(dt)

    if player.body:getY() > 500 then
        player.body:setPosition(levelObjects.spawn.x,levelObjects.spawn.y)
        print("Dead")
    end
    if playerCollisionCheck(levelObjects.goal["x"],levelObjects.goal["y"]) then
        print("WIN",player.body:getPosition())
        hasWon = true
    end

    local px, py = player.body:getPosition()
    local cx, cy = camera.x, camera.y
    local dx, dy = px - cx, py - cy

    camera:move(dx/4, dy/4) -- remove the / for less delay
end

function love.draw()
    camera:attach()
    drawWorld()
    drawPlayer()
    camera:detach()

    drawUI()
end

function drawPlayer()
    if currentColor == 0 then --red
        love.graphics.setColor(1, 0, 0)
    elseif currentColor == 1 then --blue
        love.graphics.setColor(0, 1, 0)
    elseif currentColor == 2 then --green
        love.graphics.setColor(0, 0, 1)
    end

    love.graphics.rectangle("fill", player.body:getX(), player.body:getY(), player.size, player.size)
    love.graphics.setColor(1, 1, 1)
end

function drawWorld()
    love.graphics.setLineWidth(2)
    for index, value in pairs(levelObjects["tiles"]) do
        if value["color"] == 0 then
            love.graphics.setColor(1, 0, 0) -- red
        elseif value["color"] == 1 then
            love.graphics.setColor(0, 1, 0) -- green
        elseif value["color"] == 2 then
            love.graphics.setColor(0, 0, 1) -- blue
        elseif value["color"] == 3 then
            love.graphics.setColor(1, 1, 1) -- white
        end
        love.graphics.rectangle("line", value["x"] - value["w"] / 2, value["y"] - value["h"] / 2, value["w"], value["h"])
    end

    love.graphics.setColor(0, 1, 1) -- cyan goal
    love.graphics.rectangle("fill", levelObjects["goal"]["x"], levelObjects["goal"]["y"], LevelMaker.TILE, LevelMaker.TILE )

    love.graphics.setColor(1, 1, 1)
    love.graphics.setLineWidth(1)

    love.graphics.print("A and D to move\nSpace or W to jump", 0, 220)
    love.graphics.print("Shift or K to shift colors",300, 150)
    love.graphics.print("You pass through colors that are different from you", 560, 70)
    love.graphics.print(debugText.text, debugText.x, debugText.y)

    if hasWon then
        love.graphics.print("You won", 2940, 200)
    end

end

function drawUI()


    --love.graphics.print("Hello", 400, 500)



    love.graphics.setColor(1, 0, 0) -- red
    love.graphics.rectangle("fill", 25, 25, 25, 25)
    love.graphics.setColor(0, 1, 0) -- green
    love.graphics.rectangle("fill",75,25,25,25)
    love.graphics.setColor(0, 0, 1) -- blue
    love.graphics.rectangle("fill",125,25,25,25)
    love.graphics.setColor(1, 1, 1) -- outline around selected color
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line",24 + (currentColor * 50),24,27,27)
    love.graphics.setLineWidth(1)
end

function getInput(dt)
    player.dir = {0,0}
    if love.keyboard.isDown("a") then player.dir[1] = player.dir[1] - 1 end
    if love.keyboard.isDown("d") then player.dir[1] = player.dir[1] + 1 end
    --if love.keyboard.isDown("w") then player.dir[2] = player.dir[2] - 1 end
    --if love.keyboard.isDown("s") then player.dir[2] = player.dir[2] + 1 end

    if not (player.body:getContacts()[1] == nil) and math.abs(select(2, player.body:getLinearVelocity())) < 5.5 then
        player.canJump = true
    else
        player.canJump = false
    end

    player.body:setLinearVelocity(player.dir[1] * player.speed, math.min(400,select(2,player.body:getLinearVelocity())))
end

function love.keypressed(key, scancode, isrepeat)
    if key == "k" or key == "lshift" then
        currentColor = (currentColor + 1) % 3
        upDateColor()
    end
    if key == "escape" then
        --love.event.quit()
    end
    if key == "e" then
        --debugText.x = player.body:getX()
        --debugText.y = player.body:getY()
        --debugText.text = string.format("(X: %.2f, Y: %.2f)",player.body:getX(),player.body:getY())
    end
    --print(select(2, player.body:getLinearVelocity()))
    if (key == "space" or key == "w") and player.canJump then -- jump
        player.body:setLinearVelocity(player.body:getLinearVelocity(),0)
        player.body:applyLinearImpulse(0,-56)
    end
end

function upDateColor()

    print(player.f:getMask())
    player.f:setMask(((currentColor + 1) % 3)+2,((currentColor + 2) % 3)+2)

end

function playerCollisionCheck(bx,by)
    return player.body:getX() < bx + LevelMaker.TILE
        and bx < player.body:getX() + player.size
        and player.body:getY() < by + LevelMaker.TILE
        and by < player.body:getY() + player.size
end

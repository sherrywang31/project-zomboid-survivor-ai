-- Disposable solo save only. Press F7 once in a clear area.
require "TimedActions/ISTimedActionQueue"
require "TimedActions/WalkToTimedAction"

local tiles = 10
local run = nil
local function log(message)
    print("[DayOneWalk " .. tostring(tiles) .. "] " .. message)
end

local function start(key)
    if key ~= Keyboard.KEY_F7 then return end
    if run or isClient() or isServer() then
        log("IGNORED busy=" .. tostring(run ~= nil) .. " client=" .. tostring(isClient()) .. " server=" .. tostring(isServer()))
        return
    end
    local p = getPlayer()
    if not p or p:isDead() or p:getVehicle() or p:isMoving() then
        log("IGNORED player=" .. tostring(p) .. " moving=" .. tostring(p and p:isMoving()))
        return
    end
    local sq = p:getCurrentSquare()
    if not sq then return end
    local x, y, z = sq:getX(), sq:getY(), sq:getZ()
    local target
    for i=1,tiles do
        target = getCell():getGridSquare(x+i,y,z)
        if not target or not target:isFree(false) then
            log("BLOCKED at offset " .. tostring(i))
            return
        end
    end
    log("START position=" .. p:getX() .. "," .. p:getY() .. "," .. p:getZ())
    local action = ISWalkToTimedAction:new(p,target)
    log("REQUEST from=" .. x .. "," .. y .. "," .. z .. " to=" .. (x+tiles) .. "," .. y .. "," .. z)
    ISTimedActionQueue.add(action)
    run = {player=p, x=x+tiles, y=y, z=z, ticks=0, stopped=0, moved=false,
        lastX=p:getX(), lastY=p:getY(), lastZ=p:getZ()}
end

local function observe()
    if not run then return end
    local p = run.player
    if p:isDead() or p:getVehicle() then
        log("ABORT")
        run=nil
        return
    end
    run.ticks=run.ticks+1
    local px,py,pz=p:getX(),p:getY(),p:getZ()
    local moving=math.abs(px-run.lastX)>0.0001 or math.abs(py-run.lastY)>0.0001 or math.abs(pz-run.lastZ)>0.0001
    if moving and not run.moved then
        run.moved=true
        log("MOVING position=" .. px .. "," .. py .. "," .. pz)
    end
    run.lastX,run.lastY,run.lastZ=px,py,pz
    local sq=p:getCurrentSquare()
    if run.moved and not moving and sq and sq:getX()==run.x and sq:getY()==run.y and sq:getZ()==run.z then
        run.stopped=run.stopped+1
    else
        run.stopped=0
    end
    if run.stopped>=15 or run.ticks>=1800 then
        local result="TIMEOUT"
        if run.stopped>=15 then result="ARRIVED" end
        log(result .. " position=" .. p:getX() .. "," .. p:getY() .. "," .. p:getZ())
        run=nil
    end
end
Events.OnKeyPressed.Add(start)
Events.OnTick.Add(observe)
log("LOADED")

-- Project Zomboid Survivor AI. Disposable single-player worlds only.
require "TimedActions/ISTimedActionQueue"
require "TimedActions/WalkToTimedAction"

local VERSION = "0.3.0-r1"
local DISTANCE, SETTLE, LIMIT = 5, 15, 1800
local directions = {
    {0, -1, "-Y"}, {1, 0, "+X"}, {0, 1, "+Y"}, {-1, 0, "-X"}
}
local run, idleCheck
local serial = 0
DayOneWalkStatus = {phase="Ready", reason="Press F7 to choose two walks"}
local status = DayOneWalkStatus
local stops = {
    ["two-arrivals"]="Both destinations reached", takeover="Manual control",
    death="Survivor died", unavailable="Player unavailable",
    ["no-clear-route"]="No clear visible path", ["not-idle"]="Player is moving or busy",
    timeout="Walk timed out", interrupted="Action interrupted",
    ["other-action"]="Another action started", ["off-target"]="Stopped off target",
    ["retry-exhausted"]="Alternative route failed"
}

local function log(message)
    print("[DayOneWalk " .. VERSION .. "] " .. message)
end

local function coords(obj)
    return obj:getX() .. "," .. obj:getY() .. "," .. obj:getZ()
end

local function busy(p)
    return ISTimedActionQueue.isPlayerDoingAction(p)
        or #ISTimedActionQueue.getTimedActionQueue(p).queue > 0
end

local function finish(reason)
    local r = run
    run = nil -- invalidate callbacks before asking the game to stop
    status.phase = r.done == 2 and "Complete" or "Stopped"
    status.reason = stops[reason] or reason
    status.target = nil
    local a = r.action
    if a and ISTimedActionQueue.hasAction(a) and a.action then
        a:forceStop()
    end
    log("STOP reason=" .. reason .. " completed=" .. r.done .. " position=" .. coords(r.p))
    idleCheck = {p=r.p, action=a, ticks=0, position=coords(r.p)}
end

-- Prefer a straight corridor. Free squares alone do not rule out a wall.
local function corridor(p, from, dir)
    local last = from
    for step=1,DISTANCE do
        local sq = getCell():getGridSquare(from:getX()+dir[1]*step,
            from:getY()+dir[2]*step, from:getZ())
        if not sq or not sq:TreatAsSolidFloor() then return nil, "no-floor" end
        if last:isBlockedTo(sq) or last:isWindowTo(sq) then return nil, "barrier" end
        if not sq:isFree(false) or sq:isVehicleIntersecting() then return nil, "occupied" end
        if not sq:isCanSee(p:getPlayerNum()) then return nil, "out-of-view" end
        last = sq
    end
    return last
end

local function completed(id)
    if run and run.id == id then
        run.complete = true
        status.phase = "Checking arrival"
        status.reason = "Waiting for a stable position"
        log("COMPLETE id=" .. id)
    end
end

local function choose(r)
    local p = r.p
    local from = p:getCurrentSquare()
    if not from or busy(p) then return finish("unavailable") end
    local target, direction, rejected
    for _,dir in ipairs(directions) do
        local candidate, reason = corridor(p, from, dir)
        if candidate and r.visited[coords(candidate)] then
            reason = "already-tried"
        elseif candidate then
            target, direction = candidate, dir[3]
            break
        end
        rejected = rejected or (dir[3] .. " " .. reason)
        log("SKIP leg=" .. (r.done+1) .. " direction=" .. dir[3] .. " reason=" .. reason)
    end
    if not target then return finish("no-clear-route") end

    serial = serial + 1
    r.id, r.target = serial, coords(target)
    status.phase = "Walk " .. (r.done+1) .. " of 2   " .. direction
    status.target = r.target
    status.reason = rejected and (rejected .. " / " .. direction .. " clear") or "First clear visible path"
    r.visited[r.target] = true
    r.ticks, r.still = 0, 0
    r.moved, r.complete = false, false
    r.last = coords(p)
    r.action = ISWalkToTimedAction:new(p, target)
    r.action:setOnComplete(completed, r.id)
    log("REQUEST id=" .. r.id .. " leg=" .. (r.done+1) .. " from=" .. coords(from)
        .. " to=" .. r.target .. " direction=" .. direction .. " reason=first-clear-visible-corridor")
    ISTimedActionQueue.add(r.action)
end

local function start(key)
    if key ~= Keyboard.KEY_F7 or isClient() or isServer() then return end
    if run then return log("IGNORED already-running") end
    local p = getPlayer()
    if not p or p:isDead() or p:getVehicle() or p:isAsleep()
        or p:pressedMovement(false) or busy(p) or not p:getCurrentSquare() then
        return log("IGNORED player-unavailable")
    end
    status.phase, status.reason = "Starting", "Checking for movement"
    status.started = getGameTime():getWorldAgeHours()
    idleCheck = nil
    run = {p=p, done=0, retried=false, visited={}}
    run.visited[coords(p:getCurrentSquare())] = true
    log("START position=" .. coords(p))
    -- Build 42 can leave isMoving() true long after an automated walk.
    -- Require stable coordinates and no manual input before taking control.
    run.startPosition, run.wait = coords(p), 6
end

local function observe()
    local r = run
    if not r then
        -- Passive evidence only. No more commands after finish().
        local c = idleCheck
        if c then
            c.ticks = c.ticks + 1
            if coords(c.p) ~= c.position then c.changed = true end
            if c.ticks >= 60 then
                log("CHECK position=" .. coords(c.p) .. " unchanged=" .. tostring(not c.changed)
                    .. " queued=" .. tostring(c.action ~= nil and ISTimedActionQueue.hasAction(c.action))
                    .. " busy=" .. tostring(busy(c.p)) .. " engineMoving=" .. tostring(c.p:isMoving()))
                idleCheck = nil
            end
        end
        return
    end
    local p, a = r.p, r.action
    if p:isDead() then return finish("death") end
    if p:getVehicle() or p:isAsleep() then return finish("unavailable") end
    if p:pressedMovement(false) or p:pressedCancelAction() then return finish("takeover") end

    if r.wait then
        if coords(p) ~= r.startPosition or busy(p) then return finish("not-idle") end
        r.wait = r.wait - 1
        if r.wait > 0 then return end
        r.wait = nil
        return choose(r)
    end
    r.ticks = r.ticks + 1
    local position = coords(p)
    local changed = position ~= r.last
    if changed and not r.moved then
        r.moved = true
        log("MOVING id=" .. r.id .. " position=" .. position)
    end
    r.last = position
    if r.ticks >= LIMIT then return finish("timeout") end
    if ISTimedActionQueue.hasAction(a) then return end
    if busy(p) then return finish("other-action") end

    if not r.complete then
        -- Only a confirmed path failure permits a retry. User cancellation
        -- or an unknown disappearance from the queue must release control.
        if a.result ~= BehaviorResult.Failed then return finish("interrupted") end
        if r.retried then return finish("retry-exhausted") end
        r.retried = true
        log("RETRY after=" .. r.id .. " reason=path-failed")
        return choose(r)
    end

    local sq = p:getCurrentSquare()
    if not sq or coords(sq) ~= r.target then return finish("off-target") end
    if changed then r.still = 0 else r.still = r.still + 1 end
    if r.moved and r.still >= SETTLE then
        r.done = r.done + 1
        log("ARRIVED id=" .. r.id .. " leg=" .. r.done .. " tile=" .. coords(sq)
            .. " position=" .. position)
        if r.done == 2 then return finish("two-arrivals") end
        choose(r)
    end
end

Events.OnKeyPressed.Add(start)
Events.OnTick.Add(observe)
log("LOADED")

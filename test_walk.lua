-- Lua 5.2+. Exercise the controller with synthetic positions and queue events.
for _,dir in ipairs({"DayOneWalk/", "DayOneWalk/42/"}) do
    local press, tick, player, queue, actions, blocked, hidden, logs, client
    local function square(x,y,z)
        return {
            getX=function() return x end, getY=function() return y end, getZ=function() return z end,
            TreatAsSolidFloor=function() return true end,
            isFree=function() return true end, isVehicleIntersecting=function() return false end,
            isCanSee=function(_,n) assert(n==0) return not hidden end,
            isWindowTo=function() return false end,
            isBlockedTo=function(_,nextSq) return blocked or nextSq:getY() == 19 end
        }
    end
    local function reset()
        queue, actions, logs = {}, {}, {}
        blocked, hidden, client = false, false, false
        player={x=10,y=20}
        function player:getX() return self.x+0.5 end
        function player:getY() return self.y+0.5 end
        function player:getZ() return 0 end
        function player:getCurrentSquare() return square(self.x,self.y,0) end
        function player:getPlayerNum() return 0 end
        function player:isDead() return self.dead end
        function player:getVehicle() return nil end
        function player:isAsleep() return false end
        function player:isMoving() return true end -- stale even when stationary
        function player:pressedMovement() return self.manual end
        function player:pressedCancelAction() return false end
    end
    local function walk(_,p,sq)
        assert(p==player)
        local a={sq=sq,action={}}
        function a:setOnComplete(fn,id) self.complete=function() fn(id) end end
        function a:forceStop() self.stopped=true end -- still queued until engine removes it
        return a
    end
    local function ticks(n) for i=1,n do tick() end end
    local function has(text)
        for _,line in ipairs(logs) do if line:find(text,1,true) then return true end end
    end
    local function arrive()
        local a=queue[1]
        player.x,player.y=a.sq:getX(),a.sq:getY()
        tick()
        a.complete()
        ticks(20)
        assert(queue[1]==a)
        queue={}
        ticks(14)
        assert(not has("ARRIVED id="..#actions.." leg="..#actions))
        tick()
    end
    reset()
    local env=setmetatable({
        print=function(s) logs[#logs+1]=s end,
        require=function(name) assert(name=="TimedActions/ISTimedActionQueue" or name=="TimedActions/WalkToTimedAction") end,
        Events={OnKeyPressed={Add=function(fn) press=fn end},OnTick={Add=function(fn) tick=fn end}},
        getGameTime=function() return {getWorldAgeHours=function() return 23.95 end} end,
        Keyboard={KEY_F7=65},getPlayer=function() return player end,
        isClient=function() return client end,isServer=function() return false end,
        getCell=function() return {getGridSquare=function(_,x,y,z) return square(x,y,z) end} end,
        ISWalkToTimedAction={new=walk},BehaviorResult={Failed="failed"},
        ISTimedActionQueue={
            add=function(a) assert(#queue==0) queue[1]=a actions[#actions+1]=a end,
            hasAction=function(a) return queue[1]==a end,
            getTimedActionQueue=function() return {queue=queue} end,
            isPlayerDoingAction=function() return #queue>0 end
        }
    },{__index=_G})
    assert(loadfile(dir.."media/lua/client/DayOneWalk.lua","t",env))()
    assert(has("0.3.0-r1] LOADED"))
    local function start() press(65) ticks(6) end
    client=true press(65) client=false press(64)
    assert(#actions==0)
    start() press(65)
    assert(#actions==1 and has("reason=barrier") and queue[1].sq:getX()==15)
    arrive()
    assert(#actions==2 and queue[1].sq:getX()==20 and has("from=15,20,0"))
    assert(env.DayOneWalkStatus.target=="20,20,0" and env.DayOneWalkStatus.phase:find("Walk 2"))
    actions[1].complete()
    arrive()
    assert(env.DayOneWalkStatus.phase=="Complete" and not env.DayOneWalkStatus.target)
    ticks(100)
    assert(#actions==2 and has("two-arrivals") and has("unchanged=true queued=false"))
    start() -- a new run must work after a stale engine movement flag
    assert(#actions==3)
    actions[1].complete()
    player.x=25 queue={} ticks(20)
    assert(has("interrupted") and #actions==3)
    reset() press(65) player.x=11 ticks(6)
    assert(has("not-idle") and #actions==0)
    reset() blocked=true start()
    assert(#actions==0 and has("no-clear-route"))
    reset() hidden=true start()
    assert(#actions==0 and has("out-of-view"))
    reset() start()
    for i=1,2 do
        assert(#actions==i)
        queue[1].result="failed" queue={} tick()
    end
    assert(has("retry-exhausted") and actions[2].sq:getY()==25)
    reset() start() player.manual=true tick()
    assert(actions[1].stopped and has("takeover") and env.DayOneWalkStatus.reason=="Manual control")
    queue={} actions[1].complete() ticks(100)
    assert(#actions==1)
    reset() start() player.dead=true tick()
    assert(actions[1].stopped and has("reason=death"))
    reset() start() ticks(1800) press(65)
    assert(actions[1].stopped and has("timeout") and #actions==1)
    reset() start() queue={} tick()
    assert(#actions==1 and has("interrupted"))
    reset() start() player.x=11 actions[1].complete() queue={} tick()
    assert(has("off-target") and #actions==1)
    print(dir.." PASS two walks, visibility, barriers, retry limit, takeover, death, timeout and interruption")
end

-- Plain Lua 5.2+ mocks. No pathfinding or game engine is simulated.
for _,dir in ipairs({"DayOneWalk/", "DayOneWalk/42/"}) do
  local f=assert(io.open(dir.."media/lua/client/DayOneWalk.lua"))
  local source=f:read("*a")
  f:close()
  for _,n in ipairs({5,10}) do
    local logs, press, update, action = {},nil,nil,nil
    local client, blocked = true,false
    local function square(x,y,z)
      return {getX=function() return x end, getY=function() return y end,
        getZ=function() return z end,isFree=function() return not blocked end}
    end
    local p={x=10,moving=false}
    function p:getCurrentSquare() return square(self.x,20,0) end
    function p:getX() return self.x+0.5 end
    function p:getY() return 20.5 end
    function p:getZ() return 0 end
    function p:isMoving() return self.moving end
    function p:isDead() return false end
    function p:getVehicle() return nil end
    local env=setmetatable({
      print=function(s) logs[#logs+1]=s end, require=function(name) assert(name=="TimedActions/ISTimedActionQueue" or name=="TimedActions/WalkToTimedAction") end,
      Events={OnKeyPressed={Add=function(fn) press=fn end},OnTick={Add=function(fn) update=fn end}},
      Keyboard={KEY_F7=65},getPlayer=function() return p end,
      isClient=function() return client end,isServer=function() return false end,
      getCell=function() return {getGridSquare=function(_,x,y,z) return square(x,y,z) end} end,
      ISWalkToTimedAction={new=function(_,who,sq) assert(who==p) return sq end},
      ISTimedActionQueue={add=function(a) assert(not action) action=a end}
    },{__index=_G})
    local src=source:gsub("local tiles = %d+","local tiles = "..n)
    assert(load(src,"walk","t",env))()
    assert(logs[1]=="[DayOneWalk "..n.."] LOADED")
    press(65)
    assert(not action)
    client=false
    blocked=true
    press(65)
    assert(not action and logs[#logs]:find("BLOCKED"))
    blocked=false
    press(64)
    assert(not action)
    press(65)
    press(65)
    assert(action:getX()==10+n and action:getY()==20 and action:getZ()==0)
    p.moving=false -- pathfinding movement must be detected from coordinates
    p.x=11
    update(p)
    p.moving=false
    p.x=10+n-1
    for i=1,20 do update(p) end
    assert(not logs[#logs]:find("ARRIVED") and not logs[#logs]:find("TIMEOUT"))
    p.x=10+n
    update(p) -- arrival tick changes position; settling begins on the next tick
    for i=1,14 do update(p) end
    assert(not logs[#logs]:find("ARRIVED") and not logs[#logs]:find("TIMEOUT"))
    update(p)
    assert(logs[#logs]:find("ARRIVED"))
    action=nil
    press(65)
    for i=1,1800 do update(p) end
    assert(logs[#logs]:find("TIMEOUT"))
    print(dir,n,"PASS mocked events")
  end
end

require "ISUI/ISPanel"

local Panel = ISPanel:derive("SurvivorAIPanel")
local panel
local function read(fn)
    local ok, value = pcall(fn)
    if ok and value ~= nil then return value end
    return "unknown"
end

local function percent(value)
    return math.floor(value*100+0.5) .. "%"
end

local function visible(p)
    local list, count = getCell():getZombieList(), 0
    local n = p:getPlayerNum()
    for i=0,list:size()-1 do
        local z = list:get(i)
        local dx, dy = z:getX()-p:getX(), z:getY()-p:getY()
        if dx*dx+dy*dy <= 144 and math.floor(z:getZ())==math.floor(p:getZ())
            and not z:isDead() and not z:isInvisible() then
            local sq = z:getCurrentSquare()
            if sq and sq:isCanSee(n) and z:getAlpha(n)>0 then count=count+1 end
        end
    end
    return tostring(count)
end

local function sample(p, status)
    local function need(key)
        return read(function() return percent(p:getStats():get(CharacterStat[key])) end)
    end
    local clock = read(function()
        local t = getGameTime()
        return string.format("%02d:%02d", t:getHour(), t:getMinutes())
    end)
    local elapsed = read(function()
        if not status.started then return "--" end
        local minutes = math.max(0,math.floor((getGameTime():getWorldAgeHours()-status.started)*60+0.00001))
        return string.format("%dh %02dm", math.floor(minutes/60), minutes%60)
    end)
    local place = read(function()
        local sq = p:getCurrentSquare()
        return (sq:isOutside() and "Outside" or "Inside") .. "   " .. sq:getX() .. ", " .. sq:getY() .. ", " .. sq:getZ()
    end)
    return {clock,elapsed,place,read(function() return percent(p:getBodyDamage():getHealth()/100) end),
        need("HUNGER"),need("THIRST"),need("FATIGUE"),read(function() return visible(p) end)}
end

local function refresh()
    if not panel then return end
    local p, s = getPlayer(), DayOneWalkStatus
    if not p or not s then return end
    panel.wait = panel.wait - 1
    if panel.wait > 0 and panel.phase == s.phase then return end
    panel.wait, panel.phase = 15, s.phase
    panel.values = sample(p,s)
    if panel.logged ~= s.phase then
        panel.logged = s.phase
        print("[SurvivorPanel] " .. s.phase .. " | " .. s.reason .. " | " .. table.concat(panel.values," | "))
    end
end

function Panel:render()
    local v, s = self.values, DayOneWalkStatus
    if not v or not s then return end
    local h, w = self.line, self.width
    local function row(i,left,right,accent)
        local y = 10+(i-1)*h
        self:drawText(left,16,y,accent and 0.43 or 0.91,0.94,0.88,1,UIFont.Small)
        if right then self:drawTextRight(right,w-16,y,0.82,0.89,0.92,1,UIFont.Small) end
    end
    self:drawRect(0,0,4,self.height,1,0.27,0.79,0.61)
    row(1,"SURVIVOR AI",v[1],true)
    row(2,s.phase,s.target)
    row(3,s.reason,nil,true)
    row(4,v[3])
    row(5,"Since start",v[2])
    self:drawRect(16,5*h+7,w-32,1,0.5,0.5,0.62,0.65)
    row(6,"Health",v[4])
    row(7,"Hunger",v[5])
    row(8,"Thirst",v[6])
    row(9,"Fatigue",v[7])
    row(10,"Visible zombies / 12 tiles",v[8],true)
end

local function show()
    if isClient() or isServer() or panel then return end
    local tm = getTextManager()
    local h = tm:getFontHeight(UIFont.Small)+5
    local width = math.max(320,tm:MeasureStringX(UIFont.Small,"Checking arrival    12345,12345,0")+48)
    local height = h*10+18
    panel = Panel:new(20,getCore():getScreenHeight()-height-30,width,height)
    panel.line, panel.wait = h,0
    panel.backgroundColor = {r=0.035,g=0.07,b=0.085,a=0.93}
    panel.borderColor = {r=0.3,g=0.48,b=0.47,a=0.8}
    panel:initialise()
    panel:addToUIManager()
    panel.javaObject:setConsumeMouseEvents(false)
    refresh()
end
Events.OnGameStart.Add(show)
Events.OnTick.Add(refresh)

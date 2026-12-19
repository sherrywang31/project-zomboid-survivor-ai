-- Test the panel with controlled readings, including midnight and unavailable data.
local function zombie(x,z,seen,alpha,dead)
    return {getX=function() return x end,getY=function() return 0 end,getZ=function() return z end,
        isDead=function() return dead end,isInvisible=function() return false end,
        getCurrentSquare=function() return {isCanSee=function() return seen end} end,
        getAlpha=function() return alpha end}
end
local zombies={zombie(12,0,true,1),zombie(13,0,true,1),zombie(5,1,true,1),
    zombie(2,0,false,1),zombie(1,0,true,0),zombie(1,0,true,1,true)}
local list={size=function() return #zombies end,get=function(_,i) return zombies[i+1] end}
local p=zombie(0,0,true,1)
function p:getPlayerNum() return 0 end
function p:getStats() return {get=function(_,k) return k end} end
function p:getBodyDamage() return {getHealth=function() return 91 end} end
local t={getHour=function() return 0 end,getMinutes=function() return 6 end,
    getWorldAgeHours=function() return 24.1 end}
for _,dir in ipairs({"DayOneWalk/","DayOneWalk/42/"}) do
    local show,tick,panel
    local env=setmetatable({
        require=function() end,ISPanel={derive=function() return {new=function(self)
            panel=setmetatable({initialise=function() end,addToUIManager=function() end,
                javaObject={setConsumeMouseEvents=function(_,flag) assert(not flag) end}},{__index=self})
            return panel end} end},
        getPlayer=function() return p end, getGameTime=function() return t end,
        isClient=function() return false end,isServer=function() return false end,
        getCell=function() return {getZombieList=function() return list end} end,
        DayOneWalkStatus={phase="Ready",reason="test",started=23.9},
        CharacterStat={HUNGER=0.22,THIRST=0.54,FATIGUE=0.73},UIFont={Small=1},
        getTextManager=function() return {getFontHeight=function() return 16 end,MeasureStringX=function() return 300 end} end,
        getCore=function() return {getScreenHeight=function() return 1080 end} end,
        Events={OnGameStart={Add=function(f) show=f end},OnTick={Add=function(f) tick=f end}}
    },{__index=_G})
    assert(loadfile(dir.."media/lua/client/SurvivorPanel.lua","t",env))()
    show()
    assert(table.concat(panel.values,"/")=="00:06/0h 12m/unknown/91%/22%/54%/73%/1")
    env.getCell=function() return nil end
    env.DayOneWalkStatus.phase="Stopped"
    tick()
    assert(panel.values[8]=="unknown")
    print(dir.." PASS time, needs, visibility, missing data")
end

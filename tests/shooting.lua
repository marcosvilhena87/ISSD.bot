local shoot=dofile("src/shooting.lua")
local c=dofile("src/config.lua")
local function test(dir,gap,offset,keeper,block)
  local s={me={id=0x600,x=-dir*gap,y=offset},dir=dir,goal=0,cy=0,width=500,length=800,
    cpu={{x=-dir*5,y=keeper}}}
  for i=2,11 do s.cpu[i]={x=-dir*300,y=180} end
  if block then s.cpu[2]={x=-dir*(gap-15),y=0} end
  local a=shoot(s,c)
  return s.chance.grade,a,s.chance.blocks
end
local near,a=test(1,60,0,0)
local far,b=test(1,180,0,0)
local angle,d=test(1,60,120,0)
local blocked,e,n=test(1,60,0,0,true)
local open,f=test(1,60,0,80)
local mirror,g=test(-1,60,0,0)
assert(a and f and g and a.x==-g.x and near==mirror)
assert(not b and not d and not e and n==1)
assert(open>near and near>far and near>angle and near>blocked)
print("central, distante, lateral, bloqueado, goleiro deslocado",near,far,angle,blocked,open)
local attack=dofile("src/attack.lua")
local P=dofile("src/players.lua")
for _,dir in ipairs({1,-1}) do
  local s={me={id=0x600,x=-115*dir,y=0},dir=dir,goal=0,cx=-400*dir,cy=0,width=500,length=800,
    cpu={{x=-5*dir,y=0}}}
  for i=2,11 do s.cpu[i]={x=-300*dir,y=180} end
  local function noPass() error("Passe antes de chute livre") end
  local a=attack(s,c,P,noPass,shoot,true)
  print("zona",s.chance.grade,a.key)
  assert(s.chance.grade<48 and a.key=="X" and a.x*dir>0)
  s.me.x,s.cpu[1].x=-130*dir,-65*dir
  a=attack(s,c,P,noPass,shoot,true)
  print("duelo",s.chance.grade,a.key)
  assert(s.chance.duel and s.chance.grade<35 and a.key=="X")
  s.cpu[2]={x=-115*dir,y=0}
  a=attack(s,c,P,function() return nil end,shoot,true)
  assert(s.chance.blocks>0 and not a.key and a.y~=0)
  s.cpu[2]={x=-300*dir,y=180}
  s.me.x,s.me.y=-145*dir,95
  a=attack(s,c,P,function() return nil end,shoot,true)
  assert(not a.key and a.x*dir>0 and a.y<0)
end
-- Janela livre fora da zona final, depois bloqueio.
for _,dir in ipairs({-1,1}) do
  local grade,shot=test(dir,140,0,0)
  assert(grade<48 and shot and shot.key=="X" and shot.x*dir>0)
  local _,denied=test(dir,140,0,0,true)
  assert(not denied)
end
for _,dir in ipairs({1,-1}) do
  local _,up=test(dir,40,0,12)
  local _,down=test(dir,40,0,-12)
  assert(up.y<0 and down.y>0 and up.frames==c.chuteCurto)
end

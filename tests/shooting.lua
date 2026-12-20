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

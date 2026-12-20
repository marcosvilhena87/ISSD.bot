local c=dofile("src/config.lua")
local P=dofile("src/players.lua")
local pass=dofile("src/passing.lua")
local attack=dofile("src/attack.lua")
local shoot=dofile("src/shooting.lua")
for _,dir in ipairs({-1,1}) do
  local s={cx=500,cy=300,length=800,width=500,dir=dir,goal=500+400*dir,ours={},cpu={}}
  for i=1,11 do
    s.ours[i]={id=(i+4)*256,x=500-250*dir,y=300}
    s.cpu[i]={x=500+240*dir,y=430}
  end
  s.me=s.ours[2]
  s.me.x=500-100*dir
  s.ball=s.me
  s.ours[3].x=500+160*dir
  s.ours[4].x=500
  s.ours[4].y=370
  local a=attack(s,c,P,pass,shoot,true)
  assert(a.receiver==0x800 and a.key=="B" and a.x*dir>0)
  -- Nenhum lancamento automatico mesmo com um unico alvo livre a 260.
  s.ours[4].x=500-230*dir
  assert(not pass(s,c,P))
  s.ours[4].x=500
  s.ours[3].x=500+35*dir
  assert(pass(s,c,P).receiver==0x700)
  s.cpu[2]={x=500,y=300}
  assert(pass(s,c,P).receiver==0x800)
  s.cpu[2]={x=500+35*dir,y=310}
  assert(pass(s,c,P).receiver==0x800)
  for i=1,11 do s.cpu[i]={x=500+25*dir,y=460} end
  assert(pass(s,c,P).receiver==0x800)
  s.ours[4].x=500-230*dir
  s.cpu[2]={x=s.me.x+dir*20,y=300}
  assert(attack(s,c,P,pass,shoot,true).key==nil)
end
print("Passes OK")

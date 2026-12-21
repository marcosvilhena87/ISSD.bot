local track=dofile("src/shotlog.lua")
local rows,ram={},{}
local function write(_,...) rows[#rows+1]={...} end
local log=track({},write,function(addr) return ram[addr] or 0 end)
local s={controlled=0x600,owner=0x600,chance={grade=70,distance=60,angle=50,
  blocks=0,cover=5,pressure=30}}
log(1,s,true)
for i=2,10 do log(i,s,false) end
ram[0xDA2]=1
log(11,nil,false)
assert(#rows==2 and rows[2][16]=="possivel_gol" and rows[2][17]=="")
log(12,s,true)
ram[0xDAC]=1
log(13,s,false)
assert(rows[3][16]=="possivel_escanteio")
log(14,s,true)
log(15,nil,false,true)
assert(rows[4][16]=="inconclusivo")
local c=dofile("src/config.lua")
c.estimar=dofile("src/xg.lua")
c.modelo={[7]={n=100,gols=14,cantos=20}}
assert(c.estimar(70,c).xg==0.14 and c.estimar(70,c).xc==0.2)
local shoot=dofile("src/shooting.lua")
s.me={id=0x600,x=840,y=300}
s.goal,s.cy,s.dir,s.width,s.length=900,300,1,500,800
s.cpu={{x=895,y=300}}
for i=2,11 do s.cpu[i]={x=500,y=500} end
assert(shoot(s,c))
c.usarVE=true
assert(not shoot(s,c))
c.valorCanto=0.1
assert(shoot(s,c))
c.modelo[7].n=49
assert(not c.estimar(70,c) and shoot(s,c))
print("xG OK")
-- A mesma chance de gol, com mais defesas seguras, pode perder prioridade.
c.modelo[7]={n=100,gols=14,cantos=20,defesas=40}
local m=c.estimar(70,c)
assert(m.xg==0.14 and m.held==0.4 and math.abs(m.ve-0.14)<1e-9)
assert(not shoot(s,c))
c.custoDefesa=0
assert(shoot(s,c))
s.state,s.owner=0,0x600
log(20,s,true)
s.owner=0x1000
for i=21,26 do log(i,s,false) end
assert(rows[5][16]=="possivel_defesa_sem_rebote" and rows[5][17]=="")
s.owner=0x600
log(30,s,true)
s.owner=0x1000
log(31,s,false)
s.owner=0
log(32,s,false)
assert(rows[6][16]=="posse_gk_inconclusiva")
print("Defesa sem rebote OK")
-- Segunda bola: separar as tentativas e atribuir o gol apenas a segunda.
s.owner=s.controlled
log(40,s,true)
s.owner=0
ram[0xDAA]=1
log(54,s,false)
s.owner=s.controlled
log(124,s,true)
assert(rows[7][16]=="possivel_segunda_bola")
ram[0xDA2]=2
log(139,nil,false)
assert(rows[8][16]=="possivel_gol" and rows[8][26]==40)
c.modelo={n=60,pesos={{0,-1,1,-1,1},{0,0,0,0,0},{0,0,0,0,0},{0,0,0,0,0}}}
local q={distance=250,angle=45,cover=50,pressure=40}
local base=c.estimar(70,c,q)
assert(base.xg==0.25 and base.xc==0.25 and base.held==0.25)
q.distance=100
assert(c.estimar(70,c,q).xg>base.xg)
print("Segunda bola e modelo contextual OK")
assert(rows[5][32]=="defesa_sem_incremento")
for i,w in ipairs(c.modelo.pesos) do w[6]=i==1 and 1 or 0 end
local before=c.estimar(70,c,q)
q.rebound=true
assert(c.estimar(70,c,q).xg>before.xg)

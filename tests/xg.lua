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

-- Execute da raiz com lua tests/run.lua
local ram={[6]=1,[0x106E]=1,[0x1ACC]=0x600,[0xA6]=0x1100,
  [0x12F2]=500,[0x12D8]=300,[0x12A2]=800,[0x12A4]=500,
  [0x42A]=550,[0x42C]=190}
for i=5,26 do
  ram[i*256+42]=i<16 and 350 or 750
  ram[i*256+44]=300
end
local function read(a,d) assert(d=="WRAM") return ram[a] or 0 end
memory={read_u8=read,read_u16_le=read,read_s16_le=read}
local out,k
joypad={get=function() return {["P1 Right"]=false} end,
  set=function(t) assert(not out) out=t end}
input={get=function() return k end}
local hud={}
gui={text=function(_,y,line) hud[y]=line end}
emu={frameadvance=coroutine.yield}
local bot=coroutine.create(assert(loadfile("main.lua")))
local n=0
local function frame(button,keys)
  k,out=keys or {},nil
  local ok,err=coroutine.resume(bot)
  assert(ok,err)
  n=n+1
  if button=="neutral" then assert(out) elseif button then
    assert(out and out["P1 "..button],"frame "..n.." esperado "..button)
    assert(not (out["P1 Right"] and out["P1 Left"]))
  else assert(not out,"entrada inesperada "..n) end
end
frame()
frame("Right",{K=true})
assert(out["P1 Up"] and out["P1 Y"])
ram[0xA6]=0x600
frame("Right")
ram[0x62A]=810
for i=1,10 do frame("X") end
frame("Right")
assert(not out["P1 X"])
ram[6]=0
frame()
ram[6]=1
ram[0x106E]=0
ram[0x62A]=160
ram[0x102A]=110
frame("X")
assert(out["P1 Left"])
ram[0xBA]=3
frame()
ram[0xBA]=2
frame("A")
ram[0xBA]=0
ram[0x62A]=500
for i=8,15 do ram[i*256+42]=500 end
ram[0x72A]=420
frame("B")
ram[0xA6]=0
ram[0x104C]=1
frame("Right")
ram[0x1ACC]=0x1234
frame()
ram[0x1ACC]=0x600
ram[0x106E]=2
frame()
ram[0x106E]=1
ram[0xA6]=0x1100
ram[0x72A]=550
ram[0x72C]=190
ram[0x62A]=200
frame("R")
frame(nil,{U=true})
frame()
ram[0xA6]=0x600
ram[0x62A]=800
for i=1,3200 do
  local shooting=i<=10
  frame(shooting and "X" or "neutral",{K=i==1})
  assert(out["P1 X"]==shooting)
end
ram[0x62A]=825
frame("X")
for state=3,5 do ram[0xBA]=state frame() end
ram[0xBA]=0
ram[0x62A]=500
ram[0x72A]=630
ram[0x72C]=300
frame("B")
ram[0xA6]=0x700
frame()
ram[0xA6]=0x600
ram[0x102A]=580
ram[0x82A]=500
ram[0x82C]=370
frame("B")
assert(out["P1 Down"])
ram[0x12A2]=0
frame()
-- Lateral observado em partida: P1 e possuidor distintos.
ram[0x12A2],ram[0xBA]=800,2
ram[0x1ACC],ram[0xA6]=0xC00,0x900
ram[0xC2A],ram[0xC2C]=810,458
ram[0x42A],ram[0x42C]=843,644
for i=1,3 do
  frame("B")
  assert(out["P1 Up"] and not out["P1 A"])
end
for i=4,85 do
  frame("neutral")
  assert(not out["P1 B"] and not out["P1 A"])
end
frame("B")
ram[0xA6]=0x1000
frame()
ram[0xA6]=0
frame()
ram[0xBA]=0
frame()
ram[0x42C]=636
frame("Down")
assert(not out["P1 B"])
-- Disputa frontal, intervalo, recuperacao e troca de lado.
ram[0x1ACC],ram[0xA6]=0x600,0x1100
ram[0x62A],ram[0x62C]=490,300
ram[0x42A],ram[0x42C]=500,300
ram[0x112A],ram[0x112C]=502,300
frame("B")
assert(out["P1 Right"] and not out["P1 R"])
for i=1,19 do
  frame("Right")
  assert(not out["P1 B"] and not out["P1 A"])
end
frame("B")
ram[0xA6]=0x600
ram[0x112A]=700
frame("Right")
assert(not out["P1 B"])
ram[0xA6],ram[0x106E]=0x1100,0
ram[0x112A]=502
frame("Right")
assert(not out["P1 B"])
ram[0x62A]=510
frame("B")
assert(out["P1 Left"])
-- Bola solta: trocar uma vez, sem repetir R nem usar B.
ram[0xA6],ram[0x104C]=0,1
ram[0x62A],ram[0x72A],ram[0x72C]=200,505,300
frame("R")
for i=1,29 do
  frame("Right")
  assert(not out["P1 R"] and not out["P1 B"])
end
ram[0x104C]=0
frame("Right")
assert(not out["P1 R"])
-- So o goleiro esta mais perto.
ram[0x104C],ram[0x52A]=1,500
for i=6,15 do ram[i*256+42]=200 end
frame("Right")
assert(not out["P1 R"])
-- Passe rapido: prever deslocamento vertical, sem extrapolar saltos.
ram[0x62A],ram[0x42C]=460,310
frame("Down")
ram[0x42C]=250
frame("Up")
frame(nil,{U=true})
-- Posse propria com byte de orientacao fora do dominio.
ram[0x106E],ram[0xA6]=0x88,0x600
ram[0x62A],ram[0x62C]=450,300
ram[0x52A],ram[0x102A]=140,860
for i=17,26 do ram[i*256+42]=750 end
frame("Right",{K=true})
assert(hud[41]:find("Posse 0600") and hud[59]:find("0x88") and hud[59]:find("GK"))
ram[0x52A],ram[0x102A]=860,140
frame("Left")
ram[0x102A]=850
frame()
assert(hud[41]:find("atacar") and hud[5]:find("incerta"))
ram[0x106E]=1
frame("Right")
frame(nil,{U=true})
-- Goleiro perto ou longe, sem B, R nem movimento.
ram[0xA6]=0x1000
ram[0x42A],ram[0x42C]=452,300
frame(nil,{K=true})
assert(hud[5]:find("Goleiro CPU"))
ram[0x42A]=800
frame()
for state=1,2 do
  ram[0xBA],ram[0xA6]=state,0x1100
  frame()
  ram[0xBA]=0
  frame()
  ram[0x42A]=ram[0x42A]-2
  frame()
  ram[0x42A]=ram[0x42A]-8
  frame("Right")
end
frame(nil,{U=true})
-- Sequencia sem quadro livre: recepcao direta libera o segundo passe e o chute.
ram[0x106E],ram[0xBA]=1,0
for i=5,15 do ram[i*256+42],ram[i*256+44]=210,300 end
for i=16,26 do ram[i*256+42],ram[i*256+44]=875,450 end
ram[0x62A],ram[0x72A],ram[0x82A]=590,710,840
ram[0x1ACC],ram[0xA6],ram[0x42A],ram[0x42C]=0x600,0x600,590,300
frame("B",{K=true})
for i=1,2 do frame("B") end
for i=3,31 do
  frame("Right")
  assert(not out["P1 B"] and not out["P1 A"])
end
frame("B")
ram[0x1ACC],ram[0xA6],ram[0x42A]=0x700,0x700,710
frame("B")
ram[0x1ACC],ram[0xA6],ram[0x42A]=0x800,0x800,840
frame("X")
frame(nil,{U=true})
-- Estado 3: bola parada, disparo, protecao contra repeticao e posse da CPU.
ram[0xBA],ram[0x104C]=3,0
for i=1,44 do frame(nil,{K=true}) end
for i=1,10 do frame("X") end
frame()
ram[0xA6]=0x1100
for i=1,55 do frame(nil,{J=i==1}) end
ram[0xA6],ram[0x42A],ram[0x42C]=0,590,300
ram[0x104C]=2
frame()
frame("B",{J=true})
frame(nil,{U=true})
ram[0x104C],ram[0xA6],ram[0x42A],ram[0x82A]=0,0x800,150,150
ram[0x106E]=0
for i=1,44 do frame(nil,{K=true}) end
frame("X")
assert(out["P1 Left"])
frame(nil,{U=true})
-- O antigo passador corre para frente durante o voo. Mesmo livre, nao
-- recebe a devolucao imediata. Um terceiro jogador continua elegivel.
ram[0xBA],ram[0x106E],ram[0x104C]=0,1,0
for i=5,15 do ram[i*256+42],ram[i*256+44]=200,300 end
ram[0xE2A],ram[0xF2A]=530,615
ram[0x1ACC],ram[0xA6],ram[0x42A],ram[0x42C]=0xE00,0xE00,530,300
frame("B",{K=true})
ram[0x1ACC],ram[0xA6],ram[0x42A]=0xF00,0,575
frame("Left")
ram[0xE2A],ram[0xA6],ram[0x42A]=700,0xF00,615
for i=1,90 do frame("Right") assert(not out["P1 B"]) end
frame("B")
ram[0xA6],ram[0x1ACC],ram[0x42A]=0xE00,0xE00,700
ram[0xF2A],ram[0xD2A],ram[0xD2C]=800,755,360
frame("B")
assert(out["P1 Down"])
ram[0xA6],ram[0x1ACC],ram[0x42A],ram[0x42C]=0xD00,0xD00,805,300
ram[0xD2A],ram[0xD2C]=805,300
frame("X")
frame(nil,{U=true})
-- Chute, pausa de um quadro, voo, retorno e segunda finalizacao.
frame("X",{K=true})
ram[6]=0
frame()
ram[6],ram[0xA6],ram[0x42A],ram[0xDAA]=1,0,870,1
frame("Right")
assert(hud[5]:find("Atacar sobra"))
ram[0x42A]=865
frame("Right")
ram[0xA6],ram[0xD2A],ram[0x42A]=0xD00,850,850
frame("X")
ram[0xA6]=0x1000
frame()
ram[0xA6]=0
ram[0x42A]=865
frame("Right")
assert(not hud[5]:find("Atacar sobra"))
frame(nil,{U=true})
-- Escanteio com receptor livre, pausa e mesmo ponto de cobranca.
ram[0xBA],ram[0xA6],ram[0x42A],ram[0x42C]=1,0xD00,895,545
ram[0xF2A],ram[0xF2C]=840,300
frame("A",{K=true})
assert(out["P1 Up"] and hud[5]:find("Escanteio"))
ram[6]=0
frame()
ram[6]=1
frame("neutral")
assert(not out["P1 A"])
ram[0xA6]=0x1100
frame()
frame(nil,{U=true})
-- Cobrador 0F00 fora do campo, estado 0, imagem do usuario e espelho.
ram[0x12F2],ram[0x12D8],ram[0x12A2],ram[0x12A4]=928,320,1856,640
ram[0x1ACC],ram[0xA6]=0xF00,0xF00
for _,dir in ipairs({1,-1}) do
  ram[0x106E],ram[0xBA]=(dir+1)/2,0
  ram[0xF2A],ram[0xF2C]=928+dir*976,dir==1 and 0 or 640
  ram[0x42A],ram[0x42C]=928+dir*920,dir==1 and 4 or 636
  frame("A",{K=true})
  assert(not out["P1 Y"] and hud[5]:find("Escanteio"))
  for i=1,8 do
    ram[0xBA]=i%2
    frame("neutral")
    assert(not out["P1 Y"])
  end
  ram[0xF2A],ram[0x42A]=928+dir*919,928+dir*920
  frame("neutral")
  assert(not out["P1 Y"])
  ram[0xF2A],ram[0x42A],ram[0xF2C],ram[0x42C]=928+dir*80,928+dir*80,320,320
  frame("Y")
  frame(nil,{U=true})
end
print(n.." quadros OK")

-- Carregue somente este arquivo no Lua Console.
local source=debug and debug.getinfo and debug.getinfo(1,"S").source or ""
local root=source:match("^@(.+[/\\])") or ""
local function loadModule(name) return dofile(root.."src/"..name..".lua") end
local c,M,P=loadModule("config"),loadModule("memory"),loadModule("players")
c.modelo,c.estimar=loadModule("modelo"),loadModule("xg")
c.shotlog=loadModule("shotlog")
c.readStat=function(addr) return memory.read_u16_le(addr,"WRAM") end
local project,classify=loadModule("ball"),loadModule("possession")
local defend,attack=loadModule("defense"),loadModule("attack")
local pass,shoot=loadModule("passing"),loadModule("shooting")
local send,display=loadModule("controller"),loadModule("debug")
assert(joypad.get()["P1 Right"]~=nil,"Abra a ROM SNES com controle P1")
local freeKick=loadModule("freekick")
local log=loadModule("telemetry")(root,c)
local rebound=loadModule("rebound")(c)
local corner=loadModule("corner")(c,P)
local tick=0
local on,hud,keys=false,true,{}
local holder,previousHolder,heldFrames
local lastShot,passer,waitPass
local prev,pulse,left,cool,switch,contact
local function reset()
  holder,previousHolder,heldFrames=nil,nil,0
  lastShot,passer,waitPass=nil,nil,0
  prev,pulse,left,cool,switch,contact=nil,nil,0,0,0,0
end
reset()
local function plan(s)
  if not prev or prev.state~=s.state or prev.dir~=s.dir then reset() end
  if prev and (prev.controlled~=s.controlled or prev.mode~=s.mode) then
    left=0
    if s.state==0 and s.mode=="atacar" and (prev.mode~="atacar" or prev.owner~=s.owner) then cool=0 end
  end
  if lastShot and (s.owner~=lastShot.id or P.distance(lastShot,s.me)>16) then lastShot=nil end
  waitPass=math.max(0,waitPass-1)
  if s.owner~=0 and s.owner~=passer then passer=nil end
  s.waitPass=passer==s.owner and waitPass>0
  -- Seguir o possuidor real, inclusive quando o cursor muda antes da recepcao.
  if s.state~=0 or s.owner>=0x1000 then
    holder,previousHolder,heldFrames=nil,nil,0
  elseif s.owner~=0 then
    if s.owner~=holder then
      previousHolder,holder,heldFrames=holder,s.owner,0
    end
    heldFrames=heldFrames+1
    if heldFrames<=c.bloqueioRetorno then s.noReturn=previousHolder end
  end
  s.target=project(s,prev,c)
  prev=s
  cool,switch=math.max(0,cool-1),math.max(0,switch-1)
  contact=math.max(0,contact-1)
  if left>0 then left=left-1 return pulse end
  local a
  if s.state==2 then
    -- No lateral, P1 pode apontar para o receptor e nao para o cobrador.
    if s.mode=="apoio" or s.mode=="atacar" then
      if cool>0 then return {label="Lateral | aguardando"} end
      local dx,dy=s.me.x-s.ball.x,s.me.y-s.ball.y
      if s.mode=="atacar" or math.abs(dy)<c.margem then
        dx,dy=0,s.cy-s.ball.y
      end
      a={x=dx,y=dy,key=s.mode=="apoio" and "B" or "A",frames=3,label="Lateral P1"}
    end
  elseif s.state==1 then
    local cross=corner(s,tick)
    if cross then a=cross
    elseif s.mode=="atacar" and cool==0 then
      a={x=40*s.dir,y=s.cy-s.me.y,key="A",frames=3,label="Reposicao"}
    end
  elseif s.chase then
    a=s.chase
  elseif s.mode=="atacar" then
    if lastShot and cool==0 and not s.waitPass then
      a=pass(s,c,P) or {x=0,y=s.me.y>s.cy and -40 or 40,label="Reposicionar"}
    else
      a=attack(s,c,P,pass,shoot,cool==0)
      if a.key=="X" then lastShot=s.me end
    end
  elseif s.mode~="apoio" and s.me.id~=0x500 then
    a=defend(s,c,P,switch==0,contact==0)
  end
  if a and a.key then
    pulse,left=a,a.frames-1
    if a.key=="R" then switch=c.troca
    elseif s.mode=="defender" then contact=c.pausaContato
    elseif s.state==0 and a.key=="B" then
      passer,waitPass=s.owner,c.intervaloPasse
    else cool=s.state==0 and c.intervalo or c.reposicao end
  end
  return a
end
-- O estado pode voltar a zero antes de a bola entrar em movimento.
local restart
-- O estado pode indicar jogo corrido com o cobrador ainda fora do campo.
local function checkFlag(s)
  if not s or not s.dir or s.state>1 then return end
  local b=s.ball
  local dx=math.abs(s.goal-b.x)
  local dy=math.abs(math.abs(b.y-s.cy)-s.width/2)
  local near=dx<=s.length*0.075 and dy<=s.width*0.16
  if not near then return end
  local outside=(s.me.x-s.goal)*s.dir>0 or math.abs(s.me.y-s.cy)>s.width/2
  local parked=dx<=12 and dy<=12
  local waiting=restart and P.distance(restart,b)<6
  s.noSprint=parked or waiting or (outside and s.owner==s.controlled)
  if s.state==0 and s.owner>0 and s.owner<0x1000 and
      (waiting or (outside and s.owner==s.controlled and P.distance(s.me,b)<=90)) then
    s.rawState=0
    s.state=1
  end
end
local function checkRestart(s)
  if not s then restart=nil return end
  if s.state~=0 then
    if not s.rawState or not restart then restart=s.ball end
  elseif restart then
    if (s.owner>0 and s.owner<0x1000) or P.distance(s.ball,restart)>=6 then
      restart=nil
    elseif s.mode~="goleiro_cpu" then
      s.mode="aguardar_reposicao"
    end
  end
end
while true do
  local k=input.get()
  if k.U then on=false elseif k.K then on=true end
  if k.H and not keys.H then hud=not hud end
  local confirm=k.J and not keys.J
  keys=k
  local s,label=M.read()
  if s then
    s.mode=classify(s)
    if not s.mode or not P.load(s,M.point) then
      s,label=nil,"Dados invalidos"
    end
  end
  checkFlag(s)
  checkRestart(s)
  if on then
    tick=tick+1
    local chase=rebound(tick,s,label)
    if s then s.chase=chase end
  elseif tick>0 then
    tick=0
    rebound=loadModule("rebound")(c)
    corner=loadModule("corner")(c,P)
  end
  local a
  local kick,info=freeKick(on and s or nil,c,P,confirm)
  if on and s and s.state==3 and s.dir then
    reset()
    a,label=kick,info
    if a then send(a,c) end
  elseif on and s and (s.mode=="goleiro_cpu" or s.mode=="aguardar_reposicao") then
    reset()
    label=s.mode=="goleiro_cpu" and "Goleiro CPU | Aguardar" or "Aguardar reposicao"
  elseif on and s and not s.dir then
    reset()
    label="Direcao incerta | Manual"
  elseif on and s then
    a=plan(s)
    if a then send(a,c,s.noSprint) label=a.label else label="Controle manual" end
  else
    reset()
    label=label or "K iniciar"
  end
  if a and a.key=="X" and s.chance then rebound(tick,s,label,true) end
  log(on,s,a,label)
  if hud then display(on,s,label) end
  emu.frameadvance()
end

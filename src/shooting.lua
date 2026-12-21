-- Nota de oportunidade, sem calibracao probabilistica.
local function clamp(x) return math.max(0,math.min(1,x)) end
return function(s,c)
  local p=s.me
  local dx=(s.goal-p.x)*s.dir
  local dy=s.cy-p.y
  if p.id==0x500 or dx<=0 or dx>s.length*c.zonaChute then return end
  local half=s.width*c.meiaTrave
  local opening=math.atan((dy+half)/dx)-math.atan((dy-half)/dx)
  local distance=math.sqrt(dx*dx+dy*dy)
  local nearest=math.huge
  for i=2,11 do
    local q=s.cpu[i]
    nearest=math.min(nearest,math.sqrt((q.x-p.x)^2+(q.y-p.y)^2))
  end
  local quality=50*clamp(1-distance/(s.length*c.zonaChute))
      +40*clamp(opening/1.1)-12*clamp(1-nearest/c.pressao)
  local best,aim,blocks,cover,sideChosen
  -- Comparar centro e dois cantos. O direcional so permite mira aproximada.
  for _,side in ipairs({0,-1,1,-0.5,0.5}) do
    local y=dy+side*half*0.70
    local len=math.sqrt(dx*dx+y*y)
    local blocked,gk=0,0
    for i,q in ipairs(s.cpu) do
      local u,v=(q.x-p.x)*s.dir,q.y-p.y
      if u>0 and u<=dx then
        local lateral=math.abs(u*y-v*dx)/len
        if i==1 then
          gk=clamp(1-lateral/(half*0.85))
        elseif lateral<c.raioBloqueio then
          blocked=blocked+1
        end
      end
    end
    local score=quality+10-18*gk-32*blocked
    -- Em empate, escolher o alvo mais afastado do goleiro.
    local function separation(offset) return math.abs(p.y+offset-s.cpu[1].y) end
    if not best or score>best or (score==best and separation(y)>separation(aim)) then
      best,aim,blocks,cover,sideChosen=score,y,blocked,gk,side
    end
  end
  local grade=math.floor(100*clamp(best/100)+0.5)
  s.chance={grade=grade,distance=math.floor(distance+0.5),
    angle=math.floor(math.deg(opening)+0.5),blocks=blocks,
    cover=math.floor(cover*100+0.5),pressure=math.floor(nearest+0.5)}
  s.chance.rebound=s.rebound~=nil
  s.chance.origin=s.rebound
  local model=c.estimar and c.estimar(grade,c,s.chance)
  s.chance.model=model
  -- Reduzir o corte apenas na zona de finalizacao ou diante do goleiro.
  local keeper=s.cpu[1]
  local kgap=(keeper.x-p.x)*s.dir
  local kd=math.sqrt(kgap^2+(keeper.y-p.y)^2)
  local duel=kgap>=0 and kgap<=dx and kd<=s.length*c.raioGoleiro
      and distance<=s.length*0.20
  local close=distance<=s.length*c.zonaFinal or duel
  local threshold=c.notaChute
  if close then
    threshold=(duel or nearest<c.pressao) and c.notaDuelo or c.notaFinal
  end
  -- Ampliar a janela apenas com angulo util, sem bloqueio e pouca cobertura.
  local window=distance<=s.length*c.zonaRemate and opening>=math.rad(13)
      and blocks==0 and cover<=0.65
  if window then threshold=math.min(threshold,c.notaRemate) end
  if s.rebound and close and cover<0.5 then threshold=math.min(threshold,26) end
  if cover>=0.5 and not duel and not s.rebound and nearest>c.pressao and distance>s.length*0.10 then
    threshold=math.max(threshold,40)
  end
  s.chance.close,s.chance.duel=close,duel
  s.chance.threshold=threshold
  local allowed=grade>=threshold
  if c.usarVE and model then allowed=model.ve>=c.minimoVE end
  if allowed and opening>=(close and math.rad(10) or 0.20) and blocks==0 then
    -- Preservar o componente para frente mesmo em angulos fechados.
    local forward=math.max(dx,math.abs(aim)*0.5,c.margem+1)
    local frames=c.chuteNormal
    if distance<s.length*0.09 or (s.rebound and close) then frames=c.chuteCurto
    elseif distance>s.length*0.16 then frames=c.chuteLongo end
    s.chance.side=sideChosen
    s.chance.frames=frames
    return {x=s.dir*forward,y=aim,key="X",frames=frames,label=model and string.format("Chutar xG %.2f",model.xg) or "Chutar "..grade}
  end
end

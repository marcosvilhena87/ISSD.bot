return function(s,c,P,pass,shoot,ready)
  local pressure=P.nearest(s.cpu,s.me)<c.pressao
  local center=math.abs(s.me.x-s.cx)<8 and math.abs(s.me.y-s.cy)<12
  if ready then
    local shot=shoot(s,c)
    if shot then return shot end
    local closed=s.chance and ((c.usarVE and s.chance.model) or s.chance.blocks>0
      or s.chance.angle<12 or math.abs(s.cy-s.me.y)>s.width*0.16)
    local q=s.chance
    if q and q.close and not (c.usarVE and q.model) then
      -- Buscar uma janela de chute, evitando o passe de retorno sob pressao.
      local gap=(s.goal-s.me.x)*s.dir
      local dy=s.cy-s.me.y
      if q.blocks>0 and not s.waitPass then
        local layoff=pass(s,c,P,false)
        if layoff then return layoff end
      end
      local y=0
      if math.abs(dy)>s.width*0.04 then
        y=dy>0 and 40 or -40
      elseif q.blocks>0 or q.duel then
        y=s.cpu[1].y>=s.me.y and -40 or 40
      end
      return {x=gap>20 and 40*s.dir or 0,y=y,label="Buscar chute"}
    end
    local release=center or s.me.id==0x500
    local option=not s.waitPass and pass(s,c,P,pressure or release or closed)
    if option then return option end
    if release and s.waitPass then return {label="Aguardar saida"} end
    if release and s.noReturn then return {x=48*s.dir,run=true,label="Avancar"} end
    if release then return {x=50*s.dir,key="B",frames=3,label="Saida"} end
    if closed then
      local dy=s.cy-s.me.y
      local offset=dy>=0 and 40 or -40
      if math.abs(dy)<s.width*0.04 and q.blocks==0 then offset=0 end
      return {x=math.abs(s.goal-s.me.x)>20 and 40*s.dir or 0,
        y=offset,run=not pressure,label="Abrir angulo"}
    end
    if pressure then
      local y=s.cy>=s.me.y and 1 or -1
      local closest=P.nearest(s.cpu,s.me)
      for _,q in ipairs(s.cpu) do
        if P.distance(q,s.me)==closest and q.y~=s.me.y then
          y=q.y>s.me.y and -1 or 1
          break
        end
      end
      if math.abs(s.me.y-s.cy)>0.4*s.width then y=s.cy>s.me.y and 1 or -1 end
      return {x=40*s.dir,y=35*y,label="Escapar"}
    end
  end
  return {x=48*s.dir,y=s.cy-s.me.y,run=not pressure,label="Conduzir"}
end

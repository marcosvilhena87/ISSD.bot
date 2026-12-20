return function(s,c,P,pass,shoot,ready)
  local pressure=P.nearest(s.cpu,s.me)<c.pressao
  local center=math.abs(s.me.x-s.cx)<8 and math.abs(s.me.y-s.cy)<12
  if ready then
    local shot=shoot(s,c)
    if shot then return shot end
    if s.chance and ((c.usarVE and s.chance.model) or s.chance.blocks>0 or s.chance.angle<12 or math.abs(s.cy-s.me.y)>s.width*0.16) then
      local alternative=pass(s,c,P)
      if alternative then return alternative end
      return {x=0,y=s.cy-s.me.y>=0 and 40 or -40,label="Abrir angulo"}
    end
    if pressure or center or s.me.id==0x500 then
      return pass(s,c,P) or {x=50*s.dir,key="B",frames=3,label="Soltar bola"}
    end
  end
  return {x=48*s.dir,y=s.cy-s.me.y,run=not pressure,label="Conduzir"}
end

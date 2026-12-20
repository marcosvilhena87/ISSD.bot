return function(s,c,P,pass,shoot,ready)
  local pressure=P.nearest(s.cpu,s.me)<c.pressao
  local center=math.abs(s.me.x-s.cx)<8 and math.abs(s.me.y-s.cy)<12
  if ready then
    local shot=shoot(s,c)
    if shot then return shot end
    if pressure or center or s.me.id==0x500 then
      return pass(s,c,P) or {x=50*s.dir,key="B",frames=3,label="Soltar bola"}
    end
  end
  return {x=48*s.dir,y=s.cy-s.me.y,run=not pressure,label="Conduzir"}
end

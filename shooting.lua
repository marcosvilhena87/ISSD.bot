return function(s,c)
  local gap=(s.goal-s.me.x)*s.dir
  if gap>=0 and gap<=s.length*c.zonaChute and math.abs(s.cy-s.me.y)<=s.width*c.aberturaChute then
    return {x=s.dir*60,y=s.cy-s.me.y,key="X",frames=10,label="Chutar"}
  end
end

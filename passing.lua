-- Penaliza adversarios no segmento entre passador e receptor.
return function(s,c,P)
  local best,score=nil,0
  local a=s.me
  for i=2,11 do
    local b=s.ours[i]
    local dx,dy=b.x-a.x,b.y-a.y
    local d=P.distance(a,b)
    if d>18 and d<c.alcancePasse and dx*s.dir > -35 then
      local space=math.min(65,P.nearest(s.cpu,b))
      local value=dx*s.dir+space-0.38*d
      for _,q in ipairs(s.cpu) do
        local t=((q.x-a.x)*dx+(q.y-a.y)*dy)/(d*d)
        if t>0.08 and t<1 and P.distance(q,{x=a.x+t*dx,y=a.y+t*dy})<14 then
          value=-math.huge
        end
      end
      if value>score and space>15 then
        score=value
        best={x=dx,y=dy,key=d>140 and "A" or "B",frames=3,label="Passe "..i}
      end
    end
  end
  return best
end

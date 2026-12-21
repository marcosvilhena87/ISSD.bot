-- Coordenadas de mundo. A bola deve estar junto a uma bandeirinha adversaria.
return function(c,P)
  local last,spot
  return function(s,n)
    if not s or s.state~=1 or not s.dir then return end
    local b=s.ball
    if math.abs(s.goal-b.x)>s.length*0.075 or math.abs(b.y-s.cy)<s.width*0.34 then return end
    if s.owner==0 or s.owner>=0x1000 then return nil end
    if last and n-last<c.intervaloCanto and P.distance(spot,b)<20 then
      return {label="Escanteio | Aguardar"}
    end
    local target,best
    for i=2,11 do
      local p=s.ours[i]
      local depth=(s.goal-p.x)*s.dir/s.length
      local central=math.abs(p.y-s.cy)/s.width
      if p.id~=s.owner and depth>=0.035 and depth<=0.17 and central<0.20 then
        local space=P.nearest(s.cpu,p)
        local score=math.min(space,65)-180*central-200*math.abs(depth-0.075)
        if space>=16 and (not best or score>best) then target,best=p,score end
      end
    end
    last,spot=n,b
    local x=target and target.x or s.goal-s.dir*s.length*0.085
    local y=target and target.y or s.cy
    return {key="A",frames=3,x=x-b.x,y=y-b.y,
      label=target and string.format("Escanteio %04X",target.id) or "Escanteio | Area"}
  end
end

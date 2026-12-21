-- Seguir a trajetoria antes da recepcao, sem depender do contador de chutes.
return function(c)
  local pending
  return function(n,s,label,shot)
    if shot then
      pending={n=n,dir=s.dir,miss=0}
      return
    end
    local p=pending
    if not p then return end
    if n-p.n>c.janelaSobra then pending=nil return end
    if not s then
      p.miss=p.miss+1
      if label~="Pausa ou replay" or p.miss>2 then pending=nil end
      return
    end
    p.miss=0
    if s.state~=0 or s.dir~=p.dir or s.owner>=0x1000 or s.me.id==0x500 then
      pending=nil
      return
    end
    local b=s.ball
    local gap=(s.goal-b.x)*s.dir
    if gap<0 or gap>s.length*0.29 then pending=nil return end
    if s.owner==0 then
      if p.received then pending=nil return end
      p.free=true
      local vx,vy=0,0
      if p.last then
        vx,vy=b.x-p.last.x,b.y-p.last.y
        if math.abs(vx)+math.abs(vy)>32 then vx,vy=0,0 end
      end
      p.last=b
      if vx*s.dir<0 then p.returning=true end
      local x,y
      if p.returning or (vx==0 and gap>s.length*0.09) then
        x,y=b.x+3*vx,b.y+3*vy
      else
        -- Acompanhar a finalizacao na frente da meta, sem correr para dentro dela.
        x,y=s.goal-s.dir*s.length*0.065,s.cy+(b.y-s.cy)*0.45
      end
      local dx,dy=x-s.me.x,y-s.me.y
      return {x=dx,y=dy,margin=2,run=dx*dx+dy*dy>c.corrida^2,label="Atacar sobra"}
    elseif p.free then
      p.received=p.received or n
      p.id=p.id or s.owner
      if p.id~=s.owner or n-p.received>12 then pending=nil return end
      s.rebound=p.n
    end
  end
end

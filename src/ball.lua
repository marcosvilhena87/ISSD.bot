-- Projecao curta, descartando saltos e mudancas de fase.
return function(s,prev,c)
  local b=s.ball
  local dx,dy=0,0
  if prev and prev.state==s.state and prev.dir==s.dir and prev.owner==s.owner then
    dx,dy=b.x-prev.ball.x,b.y-prev.ball.y
    if math.abs(dx)+math.abs(dy)>32 then dx,dy=0,0 end
  end
  local d=math.sqrt((b.x-s.me.x)^2+(b.y-s.me.y)^2)
  local speed=math.sqrt(dx*dx+dy*dy)
  -- Encurta a previsao de perto para nao ultrapassar a bola.
  local n=math.min(s.owner==0 and c.previsao or 3, d/(speed+3), 42/math.max(speed,1))
  return {x=b.x+n*dx,y=b.y+n*dy}
end

-- Projecao curta, descartando saltos e mudancas de fase.
return function(s,prev,c)
  local b=s.ball
  local dx,dy=0,0
  if prev and prev.state==s.state and prev.dir==s.dir and prev.owner==s.owner then
    dx,dy=b.x-prev.ball.x,b.y-prev.ball.y
    if math.abs(dx)+math.abs(dy)>32 then dx,dy=0,0 end
  end
  local n=s.owner==0 and c.previsao or 2
  return {x=b.x+n*dx,y=b.y+n*dy}
end

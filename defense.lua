return function(s,c,P,canSwitch)
  local d=P.distance(s.me,s.ball)
  if s.mode=="defender" and canSwitch and d>80 and P.nearest(s.ours,s.ball)+42<d then
    return {key="B",frames=2,label="Trocar marcador"}
  end
  local target=s.target
  if s.mode=="defender" and d>45 then
    -- Fechar o caminho para o nosso gol.
    target.x=target.x-12*s.dir
  end
  return {x=target.x-s.me.x,y=target.y-s.me.y,
    run=d>c.corrida,label=s.mode=="receber" and "Receber" or "Interceptar"}
end

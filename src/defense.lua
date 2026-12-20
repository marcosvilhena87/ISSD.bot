-- Controles padrao do SNES: R muda o cursor, B disputa a bola.
return function(s,c,P,canSwitch,canChallenge)
  local me,b=s.me,s.ball
  local d=P.distance(me,b)
  local defending=s.mode=="defender"
  if defending and d<=c.contato then
    local a={x=b.x-me.x,y=b.y-me.y,margin=1,label="Pressionar"}
    -- Evitar contato por tras quando o atacante ja passou pelo marcador.
    local carrier=s.cpu[s.owner/256-15]
    if canChallenge and carrier and P.distance(me,carrier)<=2*c.contato
        and (me.x-carrier.x)*s.dir<=c.margem then
      a.key,a.frames,a.label="B",1,"Jogo de corpo"
    end
    return a
  end

  local target=s.target
  if canSwitch and d>c.distanciaTroca and
      (defending or (s.mode=="livre" and s.team==1)) then
    -- R nao seleciona um jogador especifico. Exigir vantagem tanto na
    -- bola atual quanto na trajetoria e ignorar o goleiro como candidato.
    local cost=P.distance(me,target)
    for i=2,11 do
      local p=s.ours[i]
      if p.id~=me.id and P.distance(p,b)+c.vantagemTroca<d
          and P.distance(p,target)+c.vantagemTroca<cost then
        return {key="R",frames=1,label="Trocar marcador"}
      end
    end
  end

  local x,y=target.x,target.y
  if defending and d>c.corrida then
    -- Deslocar o alvo em direcao ao centro do nosso gol.
    local gx,gy=s.cx-s.dir*s.length/2-x,s.cy-y
    local amount=math.min(15,(d-c.corrida)*0.3)/math.max(1,math.sqrt(gx*gx+gy*gy))
    x,y=x+gx*amount,y+gy*amount
  end
  return {x=x-me.x,y=y-me.y,margin=1,run=d>c.corrida,
    label=s.mode=="receber" and "Receber" or "Interceptar"}
end

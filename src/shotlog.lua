-- Leitura independente de M.read: o placar pode mudar durante a interrupcao.
return function(file,row,read)
  row(file,"quadro","fim","jogador","nota","distancia","angulo","bloqueios","cobertura",
    "marcador","gols_inicio","gols_fim","cantos_inicio","cantos_fim","alvo_inicio","alvo_fim",
    "indicio","confirmado","xG","xC","VE","amostras","prob_defesa_sem_rebote","desconto_VE","bola_livre","incremento_alvo","segunda_bola_de")
  local p
  local function counters()
    return read(0x0DA2),read(0x0DAC),read(0x0DAA)
  end
  local function close(n,status,g,k,h)
    local q,m=p.q,p.q.model or {}
    row(file,p.n,n,string.format("0x%04X",p.id),q.grade,q.distance,q.angle,q.blocks,q.cover,
      q.pressure,p.g,g,p.k,k,p.h,h,status,"",m.xg or "",m.xc or "",m.ve or "",m.n or "",m.held or "",m.discount or "",
      p.free and 1 or 0,h-p.h,p.origin or "")
    p=nil
  end
  return function(n,s,newShot,ending)
    if not p and not newShot then return end
    local g,k,h=counters()
    local origin
    if p then
      local dg,dk,dh=g-p.g,k-p.k,h-p.h
      local status
      if dg<0 or dk<0 or dh<0 or dg+dk>1 or dh>1 then status="inconsistente"
      elseif dg==1 then status="possivel_gol"
      elseif dk==1 then status="possivel_escanteio"
      elseif newShot and p.free and dh==1 and n-p.n<=120 then
        status="possivel_segunda_bola"
        origin=p.n
      elseif ending or newShot then status="inconclusivo"
      elseif n-p.n>=180 then status="tempo_limite"
      elseif s and s.owner==0x1000 and s.state==0 then
        p.held=(p.held or 0)+1
        if p.held>=6 then status="possivel_defesa_sem_rebote" end
      elseif p.held then status="posse_gk_inconclusiva"
      elseif s and s.owner~=0 and (s.owner~=p.id or p.free) then status="nova_posse" end
      if status then close(n,status,g,k,h)
      elseif s and s.owner==0 then p.free=true end
    end
    if newShot then p={n=n,origin=origin,id=s.controlled,q=s.chance,g=g,k=k,h=h} end
  end
end

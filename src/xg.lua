-- Mesmas variaveis anteriores ao chute e mesma ordem de tools/calibrar.py.
local function predict(model,q)
  local x={1,math.min(q.distance,500)/250-1,math.min(q.angle,90)/45-1,
    q.cover/50-1,math.min(q.pressure,80)/40-1,q.rebound and 1 or 0}
  local z,top={},-math.huge
  for i,w in ipairs(model.pesos) do
    local score=0
    for j,v in ipairs(w) do score=score+v*x[j] end
    z[i]=score
    top=math.max(top,score)
  end
  local sum=0
  for i=1,4 do z[i]=math.exp(z[i]-top) sum=sum+z[i] end
  return z[1]/sum,z[2]/sum,z[3]/sum
end

return function(grade,c,q)
  local model=c.modelo
  if not model then return end
  local xg,xc,held,n
  if model.pesos then
    if not q or model.n<c.minAmostras then return end
    xg,xc,held=predict(model,q)
    n=model.n
  else
    -- Compatibilidade com tabelas de frequencia ja instaladas.
    local b=model[math.min(9,math.floor(grade/10))]
    if not b or b.n<c.minAmostras then return end
    xg,xc,n=b.gols/b.n,b.cantos/b.n,b.n
    held=b.defesas and b.defesas/b.n
  end
  local discount=(held or 0)*c.custoDefesa
  return {xg=xg,xc=xc,held=held,discount=discount,
    ve=xg+xc*c.valorCanto-discount,n=n}
end

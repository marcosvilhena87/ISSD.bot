-- Uma faixa por dez pontos. Somente chutes revisados alimentam o modelo.
return function(grade,c)
  local bin=math.min(9,math.floor(grade/10))
  local b=c.modelo and c.modelo[bin]
  if not b or b.n<c.minAmostras then return nil end
  local xg,xc=b.gols/b.n,b.cantos/b.n
  local held=b.defesas and b.defesas/b.n
  local discount=(held or 0)*c.custoDefesa
  return {xg=xg,xc=xc,held=held,discount=discount,
    ve=xg+xc*c.valorCanto-discount,n=b.n}
end

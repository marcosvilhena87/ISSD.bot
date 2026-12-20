-- Uma faixa por dez pontos. Somente chutes revisados alimentam o modelo.
return function(grade,c)
  local bin=math.min(9,math.floor(grade/10))
  local b=c.modelo and c.modelo[bin]
  if not b or b.n<c.minAmostras then return nil end
  local xg,xc=b.gols/b.n,b.cantos/b.n
  return {xg=xg,xc=xc,ve=xg+xc*c.valorCanto,n=b.n}
end

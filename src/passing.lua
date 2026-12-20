-- A linha e a zona de recepcao precisam estar livres.
local function clear(s,a,dx,dy,d)
  for _,q in ipairs(s.cpu) do
    local x,y=q.x-a.x,q.y-a.y
    local along=(x*dx+y*dy)/d
    local cross=math.abs(x*dy-y*dx)/d
    if along>4 and along<d and cross<12+along*0.035 then return false end
  end
  return true
end

return function(s,c,P,escape)
  local a=s.me
  local goal={x=s.goal,y=s.cy}
  local start=P.distance(a,goal)
  -- Estimar impedimento pelo segundo adversario mais avancado.
  local first,second=-math.huge,-math.huge
  for _,q in ipairs(s.cpu) do
    local x=q.x*s.dir
    if x>first then first,second=x,first elseif x>second then second=x end
  end
  local line=math.max(second,s.cx*s.dir,s.ball.x*s.dir)
  local best,score=nil,-math.huge
  for i=2,11 do
    local b=s.ours[i]
    local dx,dy=b.x-a.x,b.y-a.y
    local forward=dx*s.dir
    local d=P.distance(a,b)
    local gain=start-P.distance(b,goal)
    local progressive=gain>=c.ganhoPasse and forward>=0
    local attacking=(a.x-s.cx)*s.dir>0
    local outlet=escape and forward>=-20 and gain>=-30
    if attacking and a.id~=0x500 then
      outlet=outlet and gain>=15 and forward>=0
    end
    if b.id~=a.id and b.id~=s.noReturn and d>18 and d<=math.min(140,c.alcancePasse) and (progressive or outlet)
        and b.x*s.dir<=line and math.abs(b.y-s.cy)<=s.width/2
        and math.abs(b.x-s.cx)<=s.length/2 then
      local space=math.min(70,P.nearest(s.cpu,b))
      if space>=20 and clear(s,a,dx,dy,d) then
        -- Premiar reducao da distancia ao gol e descontar tempo de voo.
        local value=gain+0.20*forward+0.80*space-0.35*d
        if progressive then value=value+40 end
        if value>score then
          score=value
          best={x=dx,y=dy,key="B",frames=3,label="Passe "..i,
            receiver=b.id,gain=math.floor(gain+0.5)}
        end
      end
    end
  end
  return best
end

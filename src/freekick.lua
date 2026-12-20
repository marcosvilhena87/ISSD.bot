-- O estado 3 tambem ocorre em cartoes e penaltis. A prontidao e estimada.
local anchor,count,wait,pulse,left
local function clear()
  anchor,count,wait,pulse,left=nil,0,0,nil,0
end
clear()
return function(s,c,P,confirm)
  if not s or s.state~=3 or not s.dir then clear() return end
  if s.owner>=0x1000 or (s.owner==0 and s.team==1) then
    clear()
    return nil,"Falta CPU | Aguardar"
  end
  local b=s.ball
  local gap=(s.goal-b.x)*s.dir
  local y=s.cy-b.y
  if gap<0 or gap>s.length or math.abs(y)>s.width/2 then
    clear()
    return nil,"Falta | Aguardar"
  end
  local taker=s.owner>0 and s.ours[s.owner/256-4] or s.me
  if not anchor or P.distance(anchor,b)>2 or anchor.id~=taker.id or anchor.dir~=s.dir then
    anchor={x=b.x,y=b.y,id=taker.id,dir=s.dir}
    count,left=0,0
  end
  wait=math.max(0,wait-1)
  local likely=s.team==0 and P.distance(taker,b)<=40
  if likely then count=count+1 else count=0 end
  if left>0 then left=left-1 return pulse,pulse.label end
  if wait>0 and not confirm then return nil,"Falta | Aguardar" end
  if not confirm and count<c.esperaFalta then
    return nil,likely and "Falta P1? | J cobrar" or "Falta | J se for sua"
  end
  if gap<=s.length*0.23 and math.abs(y)<=s.width*0.21 then
    pulse={x=s.dir*math.max(10,gap,math.abs(y)*0.5),y=y,key="X",frames=10,label="Falta | Chute"}
  else
    local best,score=nil,-math.huge
    for i=2,11 do
      local p=s.ours[i]
      local d=P.distance(p,b)
      local gain=(p.x-b.x)*s.dir
      local space=P.nearest(s.cpu,p)
      if p.id~=taker.id and d>18 and d<=c.alcancePasse and space>=20
        and gain>=-15 and gain+math.min(space,60)>score then
        best,score=p,gain+math.min(space,60)
      end
    end
    if best then
      pulse={x=best.x-b.x,y=best.y-b.y,key="B",frames=3,label="Falta | Passe"}
    else
      pulse={x=s.dir*80,y=y,key="A",frames=3,label="Falta | Levantar"}
    end
  end
  left,wait=pulse.frames-1,c.reposicao
  return pulse,pulse.label
end

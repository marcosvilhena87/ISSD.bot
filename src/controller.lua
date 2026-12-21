-- Envia apenas P1. Sem chamada a joypad.set, vale a entrada humana.
return function(a,c,noSprint)
  local x,y=a.x or 0,a.y or 0
  local threshold=math.max(a.margin or c.margem,0.42*math.max(math.abs(x),math.abs(y)))
  local pad={["P1 Left"]=x < -threshold,["P1 Right"]=x > threshold,
    ["P1 Up"]=y < -threshold,["P1 Down"]=y > threshold,
    ["P1 Y"]=a.run==true and not noSprint,["P1 A"]=a.key=="A",["P1 B"]=a.key=="B",
    ["P1 X"]=a.key=="X",["P1 L"]=false,["P1 R"]=a.key=="R"}
  if a.key=="X" then
    a.direction=(pad["P1 Left"] and "E" or pad["P1 Right"] and "D" or "")..
      (pad["P1 Up"] and "_cima" or pad["P1 Down"] and "_baixo" or "")
  end
  joypad.set(pad)
end

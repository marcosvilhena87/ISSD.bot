return function(s)
  if s.owner==0 then
    if s.team==0 then return "receber" end
    return "livre"
  end
  if s.owner%256~=0 or s.owner<0x500 or s.owner>0x1A00 then return nil end
  if s.owner==0x1000 then return "goleiro_cpu" end
  if s.owner>0x1000 then return "defender" end
  if s.owner==s.controlled then return "atacar" end
  return "apoio"
end

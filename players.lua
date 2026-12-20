local M={}
function M.load(s,point)
  s.ours,s.cpu={},{}
  for i=5,26 do
    local p=point(i*256)
    local list=i<16 and s.ours or s.cpu
    list[#list+1]=p
    if p.id==s.controlled and i<16 then s.me=p end
  end
  return s.me~=nil
end
function M.distance(p,q)
  return math.sqrt((p.x-q.x)^2+(p.y-q.y)^2)
end
function M.nearest(list,p)
  local d=math.huge
  for _,q in ipairs(list) do d=math.min(d,M.distance(p,q)) end
  return d
end
return M

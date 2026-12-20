-- Apenas leitura. Offsets de WRAM, nao enderecos do System Bus.
local function u8(a) return memory.read_u8(a,"WRAM") end
local function u16(a) return memory.read_u16_le(a,"WRAM") end
local function signed(a) return memory.read_s16_le(a,"WRAM") end
local M={}
function M.point(base)
  return {id=base,x=signed(base+0x2A),y=signed(base+0x2C)}
end
function M.read()
  if u8(6)~=1 then return nil,"Pausa ou replay" end
  local state,side=u16(0xBA),u8(0x106E)
  if state>3 then return nil,"Interrupcao "..state end
  local s={state=state,rawSide=side,controlled=u16(0x1ACC),
    owner=u16(0xA6),team=u8(0x104C),ball=M.point(0x400),
    cx=u16(0x12F2),cy=u16(0x12D8),length=u16(0x12A2),width=u16(0x12A4)}
  if s.length<200 or s.length>4096 or s.width<100 or s.width>3072
    or s.cx>4096 or s.cy>4096 then return nil,"Verifique o campo" end
  if side<=1 then
    s.dir=2*side-1
    s.source="WRAM"
  else
    -- Exigir dois goleiros em quartos opostos e dentro do campo.
    local function quarter(p)
      local x=(p.x-s.cx)/s.length
      if math.abs(p.y-s.cy)>s.width/2 or math.abs(x)>0.50 then return 0 end
      if x<=-0.25 then return -1 end
      if x>=0.25 then return 1 end
      return 0
    end
    local ours,cpu=quarter(M.point(0x500)),quarter(M.point(0x1000))
    if cpu~=0 and ours==-cpu then
      s.dir,s.source=cpu,"GK"
    else
      s.source="?"
    end
  end
  if s.dir then s.goal=s.cx+s.dir*s.length/2 end
  return s
end
return M

-- Teste isolado sem tocar nos CSV do usuario.
local files,exit,warning={}
local env=setmetatable({
  console={log=function(s) warning=s end},
  event={onexit=function(f) exit=f end},
  os={date=function() return "teste" end},
  io={open=function(path,mode)
    if mode=="rb" then return files[path] end
    assert(not files[path])
    local file={rows={}}
    function file:write(line) self.rows[#self.rows+1]=line return true end
    function file:flush() return true end
    function file:close() self.closed=true return true end
    files[path]=file
    return file
  end}
},{__index=_G})
local factory=assert(loadfile("src/telemetry.lua","t",env))()
local settings={telemetria=true,intervaloCSV=4}
local log=factory("",settings)
local s={state=0,dir=1,controlled=0x600,ball={x=0,y=0},me={x=2,y=1}}
local function step(owner,a)
  s.owner=owner
  s.mode=owner==0 and "livre" or (owner>=0x1000 and "defender" or "atacar")
  log(true,s,a,"teste")
end
step(0x1100)
step(0)
step(0x1200)
step(0)
local pass={key="B"}
step(0x600,pass)
step(0x600,pass)
step(0)
step(0x700)
step(0x1200)
log(true,nil,nil,"Pausa")
step(0x600)
exit()
local summary=files["relatorios/teste_1_resumo.csv"]
assert(summary.closed and #summary.rows==5)
assert(summary.rows[5]=="11;fim;4;3;3;1;1;4;4;0;0;1;0;0;0;0;0")
local events=files["relatorios/teste_1_eventos.csv"]
assert(events.closed and table.concat(events.rows):find("5;recuperacao;"))
step(0)
log(false)
assert(files["relatorios/teste_2_resumo.csv"].closed)
step(0x1100)
step(0x1000)
step(0x1000)
step(0x600)
s.state=1
step(0x1100)
s.state=0
s.mode="aguardar_reposicao"
log(true,s,nil,"espera")
step(0x1100)
step(0)
step(0x600)
log(false)
assert(files["relatorios/teste_3_resumo.csv"].rows[5]=="9;fim;2;2;1;1;0;2;2;0;0;0;0;0;0;2;1")
env.io.open=function() return nil,"sem acesso" end
step(0)
assert(warning:find("sem acesso"))
print("Telemetria OK")

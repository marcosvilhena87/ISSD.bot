-- Tres CSV por periodo em AUTO. Nenhuma escrita na WRAM.
return function(root,c)
  if not c.telemetria then return function() end end
  local track
  local files,stats,base={},nil,nil
  local disabled=false
  local function notify(msg)
    if console and console.log then console.log(msg) else print(msg) end
  end
  local function row(file,...)
    local fields={...}
    for i,v in ipairs(fields) do
      local str=tostring(v)
      if str:find('[;"\r\n]') then str='"'..str:gsub('"','""')..'"' end
      fields[i]=str
    end
    assert(file:write(table.concat(fields,";"),"\r\n"))
  end
  local function exists(path)
    local f=io.open(path,"rb")
    if f then f:close() return true end
    return false
  end
  local function start()
    local stamp=root.."relatorios/"..os.date("%Y%m%d_%H%M%S")
    local i=0
    repeat
      i=i+1
      base=stamp.."_"..i
    until not exists(base.."_eventos.csv") and not exists(base.."_resumo.csv") and not exists(base.."_chutes.csv")
    for _,kind in ipairs({"eventos","resumo"}) do
      files[kind]=assert(io.open(base.."_"..kind..".csv","wb"))
    end
    if c.shotlog then
      files.chutes=assert(io.open(base.."_chutes.csv","wb"))
      track=c.shotlog(files.chutes,row,c.readStat)
    end
    row(files.eventos,"quadro","evento","estado","modo","p1","possuidor","bola_x","bola_y",
      "p1_x","p1_y","acao","botao","quadros_recuperacao","lado_106E","fonte","direcao",
      "nota_chute","distancia_gol","abertura_graus","bloqueios","cobertura_gk","distancia_marcador",
      "receptor_previsto","ganho_previsto","ganho_observado","quadros_passe","zona_final","duelo_gk","corte_nota",
      "gols_0DA2","cantos_0DAC","alvo_0DAA","direcional_X","duracao_prevista_X","estado_wram")
    row(files.resumo,"quadro","registro","quadros_p1","quadros_cpu","quadros_livres",
      "recuperacoes","perdas","quadros_ate_recuperar_total","media_quadros_recuperacao",
      "trocas_R","disputas_B","passes","chutes","laterais","reposicoes","quadros_goleiro_cpu","quadros_espera_reposicao")
    stats={n=0,p1=0,cpu=0,free=0,wins=0,loss=0,time=0,swap=0,body=0,pass=0,
      shot=0,throw=0,restart=0,keeper=0,waiting=0}
    notify("CSV: "..base.."_{eventos,resumo,chutes}.csv")
  end
  local function snapshot(t,kind)
    local mean=t.wins>0 and math.floor(t.time/t.wins+0.5) or ""
    row(files.resumo,t.n,kind,t.p1,t.cpu,t.free,t.wins,t.loss,t.time,mean,
      t.swap,t.body,t.pass,t.shot,t.throw,t.restart,t.keeper,t.waiting)
    for _,f in pairs(files) do assert(f:flush()) end
  end
  local function finish()
    if stats and track then track(stats.n,nil,false,true) end
    if stats then snapshot(stats,"fim") end
    for _,f in pairs(files) do assert(f:close()) end
    files,stats={},nil
  end
  local function tick(on,s,a,label)
    if not on then
      if stats then finish() end
      return
    end
    if not stats then start() end
    local t=stats
    t.n=t.n+1
    local key=a and a.key or ""
    local q=s and s.chance or {}
    if track then track(t.n,s,key=="X" and a~=t.action and s and s.chance~=nil,false,a) end
    local counters
    if c.readStat then
      counters={c.readStat(0x0DA2),c.readStat(0x0DAC),c.readStat(0x0DAA)}
    end
    local function emit(name,elapsed,link,gain)
      local target=link or (name=="comando" and a and a.receiver and a)
      row(files.eventos,t.n,name,s and s.state or "",s and s.mode or "",
        s and string.format("0x%04X",s.controlled) or "",
        s and string.format("0x%04X",s.owner) or "",
        s and s.ball.x or "",s and s.ball.y or "",s and s.me.x or "",s and s.me.y or "",
        label,key,elapsed or "",s and s.rawSide and string.format("0x%02X",s.rawSide) or "",
        s and s.source or "",s and s.dir or "",q.grade or "",q.distance or "",
        q.angle or "",q.blocks or "",q.cover or "",q.pressure or "",
        target and string.format("0x%04X",target.receiver) or "",target and target.gain or "",
        gain or "",link and t.n-link.n or "",
        q.grade and (q.close and 1 or 0) or "",q.grade and (q.duel and 1 or 0) or "",
        q.threshold or "",counters and counters[1] or "",counters and counters[2] or "",
        counters and counters[3] or "",a and a.direction or "",q.frames or "",s and (s.rawState or s.state) or "")
    end
    if counters then
      local old=t.counters
      if not old or old[1]~=counters[1] or old[2]~=counters[2] or old[3]~=counters[3] then
        emit("contadores")
      end
      t.counters=counters
    end
    local link=t.link
    if link then
      if not s or s.state~=0 or s.dir~=link.dir or t.n-link.n>150 then
        emit("passe_incerto",nil,link)
        t.link=nil
      elseif s.owner~=0 and s.owner~=link.id then
        local dist=math.sqrt((s.ball.x-s.goal)^2+(s.ball.y-s.cy)^2)
        emit(s.owner<0x1000 and "recepcao" or "passe_cpu",nil,link,math.floor(link.start-dist+0.5))
        t.link=nil
      elseif key~="" and a~=t.action then
        emit("passe_incerto",nil,link)
        t.link=nil
      end
    end
    if a and a.receiver and a~=t.action then
      t.link={receiver=a.receiver,gain=a.gain,n=t.n,id=s.owner,dir=s.dir,
        start=math.sqrt((s.ball.x-s.goal)^2+(s.ball.y-s.cy)^2)}
    end
    local state=s and s.state or label
    if state~=t.state then emit("estado") end
    t.state=state
    if s and (s.rawSide~=t.rawSide or s.source~=t.source or s.dir~=t.dir) then
      emit("orientacao")
    end
    t.rawSide,t.source=s and s.rawSide,s and s.source
    local excluded=s and s.state==0 and (s.owner==0x1000 or s.mode=="aguardar_reposicao")
    if excluded then
      local kind=s.owner==0x1000 and "keeper" or "waiting"
      t[kind]=t[kind]+1
      if t.excluded~=kind then emit(kind=="keeper" and "goleiro_cpu" or "espera_reposicao") end
      t.excluded=kind
    else
      t.excluded=nil
    end
    if excluded or not s or s.state~=0 or (t.dir and s.dir and t.dir~=s.dir) then
      t.last,t.since,t.owner=nil,nil,nil
    end
    if not s then t.dir=nil elseif s.dir then t.dir=s.dir end
    if s and s.state==0 and not excluded then
      local team=s.owner==0 and "free" or (s.owner<0x1000 and "p1" or "cpu")
      t[team]=t[team]+1
      if s.owner~=t.owner then emit("posse") end
      t.owner=s.owner
      -- Preserva a ultima equipe durante o voo da bola.
      if team~="free" and team~=t.last then
        if team=="cpu" then
          if t.last=="p1" then t.loss=t.loss+1 emit("perda") end
          t.since=t.n
        elseif t.last=="cpu" then
          local elapsed=t.n-t.since
          t.wins,t.time=t.wins+1,t.time+elapsed
          emit("recuperacao",elapsed)
        end
        t.last=team
      end
    end
    if q.grade and key=="" and (not t.eval or t.n-t.eval>=15) then
      emit("avaliacao")
      t.eval=t.n
    end
    -- plan reutiliza a mesma tabela durante um pulso de varios quadros.
    if key~="" and a~=t.action then
      local kind
      if s.state==2 then kind="throw"
      elseif s.state==1 or s.state==3 then kind="restart"
      elseif key=="R" then kind="swap"
      elseif s.mode=="defender" then kind="body"
      elseif key=="X" then kind="shot"
      else kind="pass" end
      t[kind]=t[kind]+1
      emit("comando")
    end
    t.action=a
    if t.n==1 or t.n%c.intervaloCSV==0 then snapshot(t,"parcial") end
  end
  local function safe(...)
    if disabled then return end
    local ok,err=pcall(tick,...)
    if not ok then
      disabled=true
      for _,f in pairs(files) do pcall(function() f:close() end) end
      notify("Telemetria desativada. Confira relatorios/ e permissoes: "..tostring(err))
    end
  end
  if event and event.onexit then
    event.onexit(function() safe(false) end,"Finalizar CSV ISSD")
  end
  return safe
end

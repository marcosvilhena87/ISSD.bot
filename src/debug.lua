return function(on,s,label)
  gui.text(5,5,(on and "AUTO" or "MANUAL").." | "..label.." | U parar")
  if s and s.me then
    gui.text(5,23,string.format("P1 %04X (%d,%d) Bola (%d,%d) %s",
      s.me.id,s.me.x,s.me.y,s.ball.x,s.ball.y,not s.dir and "?" or (s.dir==1 and "DIR" or "ESQ")))
    gui.text(5,41,string.format("Posse %04X | Estado %d | %s",s.owner,s.state,s.mode or "?"))
    if s.source~="WRAM" then
      gui.text(5,59,string.format("106E=0x%02X | Fonte: %s",s.rawSide,s.source))
    end
  end
end

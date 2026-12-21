-- ISS Deluxe USA, P1 contra CPU, controle padrao.
return {
  telemetria = true, intervaloCSV = 300,
  janelaSobra=120, intervaloCanto=150, chuteCurto=7, chuteNormal=10, chuteLongo=12,
  esperaFalta = 45,
  minAmostras=50, valorCanto=0, custoDefesa=0.05, usarVE=false, minimoVE=0.15,
  margem = 4, corrida = 26, previsao = 5,
  pressao = 35, alcancePasse = 140, ganhoPasse = 32, intervaloPasse = 32,
  bloqueioRetorno = 90, zonaRemate = 0.18, notaRemate = 29,
  zonaFinal = 0.15, raioGoleiro = 0.10, notaFinal = 35, notaDuelo = 30,
  zonaChute = 0.25, meiaTrave = 0.06, raioBloqueio = 12, notaChute = 48,
  intervalo = 32, troca = 30, reposicao = 85,
  contato = 14, pausaContato = 20, vantagemTroca = 34, distanciaTroca = 72,
}

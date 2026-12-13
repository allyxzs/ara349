// testes.odin — harness próprio do ARA 349 (sem framework externo).
// Rode com `make test`. Sai com 0 se tudo passar, 1 se algo falhar.
// Tolerância numérica: 1e-9 (valores conferíveis à mão).
package main

import "core:fmt"
import "core:math"
import "core:os"
import ara349 "lib:ara349"

Harness :: struct {
	total:  int,
	falhas: int,
}

verifica :: proc(h: ^Harness, descricao: string, condicao: bool) {
	h.total += 1
	if !condicao {
		h.falhas += 1
		fmt.printf("FALHOU: %s\n", descricao)
	}
}

perto :: proc(a, b: f64) -> bool {
	return abs(a - b) < 1e-9
}

mesmo_ponto :: proc(p, q: ara349.Ponto) -> bool {
	return perto(p.x, q.x) && perto(p.y, q.y)
}

main :: proc() {
	t: Harness
	o := ara349.origem()
	meio := ara349.ponto(0.5, 0)

	// distância no disco
	verifica(&t, "d(0,0) = 0", perto(ara349.distancia(o, o), 0))
	verifica(&t, "d(0,1/2) = ln 3", perto(ara349.distancia(o, meio), math.ln(3.0)))
	verifica(&t, "d(1/2,-1/2) = 2 ln 3", perto(ara349.distancia(meio, ara349.ponto(-0.5, 0)), 2 * math.ln(3.0)))
	verifica(&t, "distância simétrica", perto(ara349.distancia(meio, ara349.ponto(0.1, 0.3)), ara349.distancia(ara349.ponto(0.1, 0.3), meio)))
	verifica(&t, "fórmulas artanh e arcosh concordam", perto(ara349.distancia(meio, ara349.ponto(-0.2, 0.4)), ara349.distancia_acosh(meio, ara349.ponto(-0.2, 0.4))))
	verifica(&t, "polar(1,0) está a distância 1", perto(ara349.distancia(o, ara349.polar(1, 0)), 1))
	verifica(&t, "|polar(1,0)| = tanh(1/2)", perto(ara349.norma(ara349.polar(1, 0)), math.tanh(0.5)))
	verifica(&t, "polar(2,θ) a distância 2 em qualquer direção", perto(ara349.distancia(o, ara349.polar(2, 1.1)), 2))
	verifica(&t, "fronteira está longe: d(0,0.99) > 5", ara349.distancia(o, ara349.ponto(0.99, 0)) > 5)
	verifica(&t, "dentro/fora do disco", ara349.dentro(meio) && !ara349.dentro(ara349.ponto(1, 0)))

	// ponto médio e geodésicas
	verifica(&t, "ponto médio de ±1/2 é a origem", mesmo_ponto(ara349.ponto_medio(meio, ara349.ponto(-0.5, 0)), o))
	m := ara349.ponto_medio(o, meio)
	verifica(&t, "ponto médio equidista dos extremos", perto(ara349.distancia(o, m), ara349.distancia(m, meio)))
	verifica(&t, "ponto médio de 0 e 1/2 é 2-√3", perto(m.x, 2 - math.sqrt(3.0)))
	g := ara349.geodesica_por(ara349.ponto(0.5, 0), ara349.ponto(0, 0.5))
	verifica(&t, "geodésica não é diâmetro fora do centro", !g.eh_diametro)
	verifica(&t, "círculo da geodésica é ortogonal à fronteira", perto(ara349.norma2(g.centro), g.raio * g.raio + 1))
	verifica(&t, "extremos estão sobre o círculo da geodésica", perto(ara349.norma(ara349.Ponto{0.5 - g.centro.x, -g.centro.y}), g.raio))
	verifica(&t, "geodésica pela origem é diâmetro", ara349.geodesica_por(meio, ara349.ponto(0, 0.5)).eh_diametro == false && ara349.geodesica_por(meio, ara349.ponto(-0.3, 0)).eh_diametro)

	// Möbius: isometrias
	mo := ara349.mobius(ara349.ponto(0.3, -0.2), 0.7)
	verifica(&t, "Möbius leva a à origem (com rotação)", mesmo_ponto(ara349.aplicar(ara349.mobius(ara349.ponto(0.3, -0.2), 0), ara349.ponto(0.3, -0.2)), o))
	verifica(&t, "Möbius preserva distância", perto(ara349.distancia(ara349.aplicar(mo, meio), ara349.aplicar(mo, ara349.ponto(0.1, 0.4))), ara349.distancia(meio, ara349.ponto(0.1, 0.4))))
	verifica(&t, "Möbius preserva o disco", ara349.dentro(ara349.aplicar(mo, ara349.ponto(0.9, 0.1))))
	verifica(&t, "inversa desfaz Möbius", mesmo_ponto(ara349.aplicar(ara349.inversa(mo), ara349.aplicar(mo, meio)), meio))
	outra := ara349.mobius(ara349.ponto(-0.1, 0.4), -1.2)
	comp := ara349.compor(outra, mo)
	verifica(&t, "composição coincide com aplicar em sequência", mesmo_ponto(ara349.aplicar(comp, meio), ara349.aplicar(outra, ara349.aplicar(mo, meio))))
	verifica(&t, "identidade não move pontos", mesmo_ponto(ara349.aplicar(ara349.identidade(), meio), meio))
	verifica(&t, "rotação pura preserva norma", perto(ara349.norma(ara349.aplicar(ara349.mobius(o, 1.0), meio)), 0.5))

	// ângulos e triângulos
	tri := ara349.triangulo(o, ara349.polar(1, 0), ara349.polar(1, math.PI / 2))
	verifica(&t, "ângulo reto na origem", perto(tri.angulos[0], math.PI / 2))
	verifica(&t, "soma dos ângulos < π", tri.angulos[0] + tri.angulos[1] + tri.angulos[2] < math.PI)
	verifica(&t, "defeito = área ≈ 0.420784", perto(tri.area, 0.42078396163807286))
	verifica(&t, "lados opostos: hipotenusa ≈ 1.513374", perto(tri.lados[0], 1.5133740065965042))
	verifica(&t, "equilátero lado 1: ângulo ≈ 52.643°", perto(ara349.angulo_equilatero(1) * 180 / math.PI, 52.64324030140145))
	verifica(&t, "equilátero lado 1: área ≈ 0.385199", perto(ara349.area_equilatero(1), 0.385199037055711))
	verifica(&t, "equilátero pequeno tende ao euclidiano (60°)", abs(ara349.angulo_equilatero(0.001) * 180 / math.PI - 60) < 0.01)
	verifica(&t, "equilátero grande: ângulo tende a 0", ara349.angulo_equilatero(12) < 0.01)
	verifica(&t, "área ideal = π", perto(ara349.AREA_IDEAL, math.PI))

	// círculos e paralelismo
	verifica(&t, "C(1) = 2π sinh 1", perto(ara349.circunferencia(1), 2 * math.PI * math.sinh(1.0)))
	verifica(&t, "A(1) = 2π(cosh 1 - 1)", perto(ara349.area_circulo(1), 3.412276265284902))
	verifica(&t, "C(0) = A(0) = 0", perto(ara349.circunferencia(0), 0) && perto(ara349.area_circulo(0), 0))
	verifica(&t, "círculo pequeno ~ euclidiano", abs(ara349.circunferencia(0.001) - 2 * math.PI * 0.001) < 1e-8)
	verifica(&t, "A(r) ~ C(r) para r grande", abs(ara349.area_circulo(10) / ara349.circunferencia(10) - 1) < 0.001)
	verifica(&t, "Π(0) = 90°", perto(ara349.angulo_paralelismo(0), math.PI / 2))
	verifica(&t, "Π(1) ≈ 40.395°", perto(ara349.angulo_paralelismo(1) * 180 / math.PI, 40.3950625791453))
	verifica(&t, "Π(d) decresce para 0", ara349.angulo_paralelismo(5) < ara349.angulo_paralelismo(1))

	// tesselações
	verifica(&t, "{7,3} hiperbólica", ara349.tipo_tesselacao(7, 3) == .Hiperbolica)
	verifica(&t, "{5,4} hiperbólica", ara349.tipo_tesselacao(5, 4) == .Hiperbolica)
	verifica(&t, "{4,4} euclidiana", ara349.tipo_tesselacao(4, 4) == .Euclidiana)
	verifica(&t, "{3,6} euclidiana", ara349.tipo_tesselacao(3, 6) == .Euclidiana)
	verifica(&t, "{5,3} esférica", ara349.tipo_tesselacao(5, 3) == .Esferica)
	verifica(&t, "ângulo interno {7,3} = 120°", perto(ara349.angulo_interno(3), 2 * math.PI / 3))
	verifica(&t, "área {7,3} = π/3", perto(ara349.area_poligono(7, 3), math.PI / 3))
	verifica(&t, "área {5,4} = π/2", perto(ara349.area_poligono(5, 4), math.PI / 2))
	verifica(&t, "raio {7,3} ≈ 0.620672", perto(ara349.raio_poligono(7, 3), 0.6206717375563866))
	verts := ara349.vertices_poligono(7, 3)
	verifica(&t, "heptágono tem 7 vértices no disco", len(verts) == 7 && ara349.dentro(verts[0]))
	verifica(&t, "vértices equidistam do centro (raio do polígono)", perto(ara349.distancia(o, verts[0]), ara349.raio_poligono(7, 3)))

	// semiplano superior (Cayley)
	verifica(&t, "Cayley: 0 ↦ i", mesmo_ponto(ara349.para_semiplano(o), ara349.ponto(0, 1)))
	verifica(&t, "Cayley: 1/2 ↦ 3i", mesmo_ponto(ara349.para_semiplano(meio), ara349.ponto(0, 3)))
	verifica(&t, "Cayley ida e volta", mesmo_ponto(ara349.para_disco(ara349.para_semiplano(ara349.ponto(0.2, -0.3))), ara349.ponto(0.2, -0.3)))
	verifica(&t, "distância i↔3i no semiplano = ln 3", perto(ara349.distancia_semiplano(ara349.ponto(0, 1), ara349.ponto(0, 3)), math.ln(3.0)))
	verifica(&t, "Cayley preserva distância", perto(ara349.distancia_semiplano(ara349.para_semiplano(meio), ara349.para_semiplano(ara349.ponto(0.1, 0.2))), ara349.distancia(meio, ara349.ponto(0.1, 0.2))))

	// json / svg / demo
	verifica(&t, "JSON objeto", ara349.json_objeto({{"n", ara349.json_numero(349)}}) == "\"{\"n\": 349.000000}\"")
	verifica(&t, "JSON escapa aspas", ara349.json_texto("a\"b") == "\"a\\\"b\"")
	grafico := ara349.gerar_grafico_svg()
	verifica(&t, "grafico começa com <svg", grafico[:4] == "<svg")
	verifica(&t, "grafico termina com </svg> e quebra de linha", grafico[len(grafico) - 7:] == "</svg>\n")
	verifica(&t, "grafico determinístico", grafico == ara349.gerar_grafico_svg())
	commitado_bytes, erro := os.read_entire_file("assets/grafico.svg", context.allocator)
	commitado := erro == nil ? string(commitado_bytes) : ""
	verifica(&t, "assets/grafico.svg é byte a byte o gerador", commitado == grafico)
	demo := ara349.demo_texto()
	verifica(&t, "demo menciona ARA 349", len(demo) > 0 && demo[:7] == "ARA 349")
	verifica(&t, "demo determinístico", demo == ara349.demo_texto())

	fmt.printf("%d/%d testes passaram\n", t.total - t.falhas, t.total)
	if t.falhas > 0 {
		fmt.printf("%d falha(s)!\n", t.falhas)
		os.exit(1)
	}
}

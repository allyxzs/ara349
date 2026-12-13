// demo.odin — demonstração determinística do ARA 349.
package ara349

import "core:math"
import "core:strings"

demo_texto :: proc() -> string {
	z := ponto(0.5, 0)
	w := ponto(-0.5, 0)
	tri := triangulo(origem(), polar(1, 0), polar(1, math.PI / 2))
	linhas := make([dynamic]string)
	append(&linhas, "ARA 349 — Geometria Hiperbólica em Odin")
	append(&linhas, "\"Paralelas que se afastam.\"")
	append(&linhas, "")
	append(&linhas, "== Disco de Poincaré ==")
	append(&linhas, strings.concatenate({"  d(0, 1/2) = ", fmt_num(distancia(origem(), z)), " = ln 3"}))
	append(&linhas, strings.concatenate({"  d(1/2, -1/2) = ", fmt_num(distancia(z, w)), " = 2 ln 3"}))
	append(&linhas, strings.concatenate({"  ponto a distância 1 da origem: |z| = tanh(1/2) = ", fmt_num(math.tanh(0.5))}))
	append(&linhas, strings.concatenate({"  ponto médio de 1/2 e -1/2: (", fmt_num(ponto_medio(z, w).x), ", ", fmt_num(ponto_medio(z, w).y), ")"}))
	append(&linhas, "")
	append(&linhas, "== Triângulos: defeito é área ==")
	append(&linhas, strings.concatenate({"  triângulo (0, leste 1, norte 1): ângulos ", fmt_graus(tri.angulos[0]), "°, ", fmt_graus(tri.angulos[1]), "°, ", fmt_graus(tri.angulos[2]), "°"}))
	append(&linhas, strings.concatenate({"  soma = ", fmt_graus(tri.angulos[0] + tri.angulos[1] + tri.angulos[2]), "° < 180°; defeito = área = ", fmt_num(tri.area)}))
	append(&linhas, strings.concatenate({"  equilátero de lado 1: ângulo ", fmt_graus(angulo_equilatero(1)), "°, área ", fmt_num(area_equilatero(1))}))
	append(&linhas, strings.concatenate({"  triângulo ideal (vértices no infinito): área = π = ", fmt_num(AREA_IDEAL)}))
	append(&linhas, "")
	append(&linhas, "== Círculos e paralelismo ==")
	append(&linhas, strings.concatenate({"  círculo r=1: C = 2π sinh 1 = ", fmt_num(circunferencia(1)), ", A = ", fmt_num(area_circulo(1))}))
	append(&linhas, strings.concatenate({"  círculo r=3: C = ", fmt_num(circunferencia(3)), ", A = ", fmt_num(area_circulo(3)), " (crescimento exponencial)"}))
	append(&linhas, strings.concatenate({"  ângulo de paralelismo Π(1) = ", fmt_graus(angulo_paralelismo(1)), "° (infinitas paralelas)"}))
	append(&linhas, "")
	append(&linhas, "== Tesselações {p,q} ==")
	append(&linhas, strings.concatenate({"  {7,3}: hiperbólica, ângulo interno ", fmt_graus(angulo_interno(3)), "°, área do heptágono = ", fmt_num(area_poligono(7, 3))}))
	append(&linhas, strings.concatenate({"  {5,4}: hiperbólica, área do pentágono = ", fmt_num(area_poligono(5, 4))}))
	append(&linhas, "  {4,4} e {3,6}: euclidianas; {5,3}: esférica (dodecaedro)")
	return strings.concatenate({strings.join(linhas[:], "\n"), "\n"})
}

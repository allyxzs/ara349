// triangulo.odin — triângulos, círculos, paralelismo e tesselações.
//
// Curvatura -1 muda tudo: a soma dos ângulos de um triângulo é
// menor que π, e o defeito δ = π-(α+β+γ) é exatamente a área
// (Gauss-Bonnet). Círculos crescem exponencialmente e por um ponto
// fora de uma geodésica passam infinitas paralelas.
package ara349

import "core:math"

Triangulo :: struct {
	a, b, c:   Ponto,
	angulos:   [3]f64,
	lados:     [3]f64, // opostos a a, b, c
	defeito:   f64,
	area:      f64,
}

triangulo :: proc(a, b, c: Ponto) -> Triangulo {
	alfa := angulo(a, b, c)
	beta := angulo(b, a, c)
	gama := angulo(c, a, b)
	defeito := math.PI - (alfa + beta + gama)
	return {a, b, c, {alfa, beta, gama}, {distancia(b, c), distancia(a, c), distancia(a, b)}, defeito, defeito}
}

// Triângulo equilátero de lado s centrado na origem:
// cos(ângulo) = cosh(s)/(cosh(s)+1).
angulo_equilatero :: proc(s: f64) -> f64 {
	return math.acos(math.cosh(s) / (math.cosh(s) + 1))
}

area_equilatero :: proc(s: f64) -> f64 {
	return math.PI - 3 * angulo_equilatero(s)
}

// Área do triângulo ideal (vértices na fronteira): π, o máximo.
AREA_IDEAL :: math.PI

// Circunferência e área do círculo hiperbólico de raio r.
circunferencia :: proc(r: f64) -> f64 {
	return 2 * math.PI * math.sinh(r)
}

area_circulo :: proc(r: f64) -> f64 {
	return 2 * math.PI * (math.cosh(r) - 1)
}

// Ângulo de paralelismo: Π(d) = 2·atan(e^{-d}). É o ângulo limite
// entre a perpendicular e a paralela assintótica a distância d.
angulo_paralelismo :: proc(d: f64) -> f64 {
	return 2 * math.atan(math.exp(-d))
}

// Tesselações regulares {p,q}: p-gonos, q em cada vértice.
// (p-2)(q-2) > 4: hiperbólica; = 4: euclidiana; < 4: esférica.
Tipo_Tesselacao :: enum {
	Esferica,
	Euclidiana,
	Hiperbolica,
}

tipo_tesselacao :: proc(p, q: int) -> Tipo_Tesselacao {
	v := (p - 2) * (q - 2)
	if v > 4 {
		return .Hiperbolica
	}
	if v == 4 {
		return .Euclidiana
	}
	return .Esferica
}

// Ângulo interno do p-gono regular da tesselação {p,q}: 2π/q.
angulo_interno :: proc(q: int) -> f64 {
	return 2 * math.PI / f64(q)
}

// Área do p-gono hiperbólico {p,q}: (p-2)π - p·(2π/q).
area_poligono :: proc(p, q: int) -> f64 {
	return f64(p - 2) * math.PI - f64(p) * angulo_interno(q)
}

// Raio circunscrito (centro→vértice) do polígono {p,q} hiperbólico:
// cosh(R) = cot(π/p)·cot(π/q).
raio_poligono :: proc(p, q: int) -> f64 {
	return math.acosh(1 / (math.tan(math.PI / f64(p)) * math.tan(math.PI / f64(q))))
}

// Vértices do p-gono regular {p,q} centrado na origem, no disco.
vertices_poligono :: proc(p, q: int, alocador := context.allocator) -> []Ponto {
	r := raio_poligono(p, q)
	verts := make([]Ponto, p, alocador)
	for i in 0 ..< p {
		verts[i] = polar(r, 2 * math.PI * f64(i) / f64(p) + math.PI / 2)
	}
	return verts
}

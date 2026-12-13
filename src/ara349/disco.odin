// disco.odin — o disco de Poincaré: pontos, distância e geodésicas.
//
// O plano hiperbólico (curvatura -1) é o disco unitário aberto
// {z : |z| < 1} com a métrica conforme 2|dz|/(1-|z|²). A fronteira
// |z| = 1 é o "infinito": está a distância infinita de qualquer
// ponto interior. Geodésicas são diâmetros e arcos de círculos
// ortogonais à fronteira.
package ara349

import "core:math"

Ponto :: struct {
	x: f64,
	y: f64,
}

ponto :: proc(x, y: f64) -> Ponto {
	return {x, y}
}

origem :: proc() -> Ponto {
	return {0, 0}
}

norma2 :: proc(p: Ponto) -> f64 {
	return p.x * p.x + p.y * p.y
}

norma :: proc(p: Ponto) -> f64 {
	return math.sqrt(norma2(p))
}

// Dentro do disco aberto (com margem numérica).
dentro :: proc(p: Ponto) -> bool {
	return norma2(p) < 1.0
}

// Distância hiperbólica: d(z,w) = 2·artanh(|(z-w)/(1-z̄w)|).
distancia :: proc(z, w: Ponto) -> f64 {
	// (z-w)/(1-conj(z)w)
	num := Ponto{z.x - w.x, z.y - w.y}
	// conj(z)*w = (zx - i zy)(wx + i wy)
	den := Ponto{1 - (z.x * w.x + z.y * w.y), -(z.x * w.y - z.y * w.x)}
	q := dividir(num, den)
	return 2 * math.atanh(min(norma(q), 1 - 1e-15))
}

// Forma alternativa: d = arcosh(1 + 2|z-w|²/((1-|z|²)(1-|w|²))).
distancia_acosh :: proc(z, w: Ponto) -> f64 {
	d2 := norma2(Ponto{z.x - w.x, z.y - w.y})
	return math.acosh(1 + 2 * d2 / ((1 - norma2(z)) * (1 - norma2(w))))
}

// Ponto a distância hiperbólica r da origem na direção θ:
// |z| = tanh(r/2).
polar :: proc(r, theta: f64) -> Ponto {
	t := math.tanh(r / 2)
	return {t * math.cos(theta), t * math.sin(theta)}
}

// Divisão complexa a/b.
dividir :: proc(a, b: Ponto) -> Ponto {
	d := norma2(b)
	return {(a.x * b.x + a.y * b.y) / d, (a.y * b.x - a.x * b.y) / d}
}

multiplicar :: proc(a, b: Ponto) -> Ponto {
	return {a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x}
}

conjugado :: proc(p: Ponto) -> Ponto {
	return {p.x, -p.y}
}

// Círculo euclidiano da geodésica por z e w (ortogonal à fronteira).
// Se z, w e a origem são colineares, a geodésica é um diâmetro
// (eh_diametro = true, centro/raio sem sentido).
Geodesica :: struct {
	centro:      Ponto,
	raio:        f64,
	eh_diametro: bool,
}

geodesica_por :: proc(z, w: Ponto) -> Geodesica {
	// Colinear com a origem: produto vetorial ~0.
	if abs(z.x * w.y - z.y * w.x) < 1e-12 {
		return {origem(), 0, true}
	}
	// Centro c satisfaz |c|² = R² + 1 (ortogonalidade) e |c-z| = R,
	// logo 2c·z = 1 + |z|²; idem para w. Sistema linear 2×2.
	b1 := (1 + norma2(z)) / 2
	b2 := (1 + norma2(w)) / 2
	det := z.x * w.y - z.y * w.x
	cx := (b1 * w.y - b2 * z.y) / det
	cy := (z.x * b2 - w.x * b1) / det
	c := Ponto{cx, cy}
	return {c, math.sqrt(norma2(c) - 1), false}
}

// Ponto médio hiperbólico: leva z à origem por Möbius, toma a
// média ao longo do raio e volta. Fórmula fechada via normalização
// no modelo do hiperboloide seria equivalente; esta é direta.
ponto_medio :: proc(z, w: Ponto) -> Ponto {
	// Leva z à origem; w vira w' a distância D. O ponto médio sobre
	// o raio tem |u| = tanh(D/4); depois volta com a Möbius inversa.
	wp := mobius_para_origem(w, z)
	n := norma(wp)
	if n < 1e-15 {
		return z
	}
	t := math.tanh(distancia(z, w) / 4) / n
	u := Ponto{wp.x * t, wp.y * t}
	return aplicar(inversa(mobius(z, 0)), u)
}

// Ângulo hiperbólico em v entre as geodésicas v→p e v→q.
// O modelo é conforme: basta levar v à origem (Möbius é conforme)
// e medir o ângulo euclidiano entre as imagens.
angulo :: proc(v, p, q: Ponto) -> f64 {
	pv := mobius_para_origem(p, v)
	qv := mobius_para_origem(q, v)
	d := math.atan2(qv.y, qv.x) - math.atan2(pv.y, pv.x)
	for d > math.PI {
		d -= 2 * math.PI
	}
	for d < -math.PI {
		d += 2 * math.PI
	}
	return abs(d)
}

// Cayley: disco → semiplano superior, w = i(1+z)/(1-z).
para_semiplano :: proc(z: Ponto) -> Ponto {
	q := dividir(Ponto{1 + z.x, z.y}, Ponto{1 - z.x, -z.y})
	return {-q.y, q.x} // multiplicar por i
}

// Inversa de Cayley: z = (w-i)/(w+i).
para_disco :: proc(w: Ponto) -> Ponto {
	return dividir(Ponto{w.x, w.y - 1}, Ponto{w.x, w.y + 1})
}

// Distância no semiplano superior: arcosh(1 + |z-w|²/(2 Im z Im w)).
distancia_semiplano :: proc(z, w: Ponto) -> f64 {
	d2 := norma2(Ponto{z.x - w.x, z.y - w.y})
	return math.acosh(1 + d2 / (2 * z.y * w.y))
}

// Formatação estável com 6 casas (sem "-0.000000").
fmt_num :: proc(v: f64) -> string {
	x := v
	if abs(x) < 0.0000005 {
		x = 0
	}
	return fmt6(x)
}

fmt_graus :: proc(rad: f64) -> string {
	return fmt_num(rad * 180 / math.PI)
}

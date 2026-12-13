// mobius.odin — transformações de Möbius do disco: as isometrias.
//
// Toda isometria que preserva orientação é z ↦ e^{iθ}(z-a)/(1-āz),
// com |a| < 1. São exatamente os automorfismos holomorfos do disco:
// preservam distâncias, ângulos, geodésicas e a fronteira.
package ara349

import "core:math"

Mobius :: struct {
	a:     Ponto, // ponto levado à origem
	theta: f64, // rotação
}

mobius :: proc(a: Ponto, theta: f64) -> Mobius {
	return {a, theta}
}

identidade :: proc() -> Mobius {
	return {origem(), 0}
}

aplicar :: proc(m: Mobius, z: Ponto) -> Ponto {
	// (z-a)/(1-conj(a)z), depois rotação por theta.
	num := Ponto{z.x - m.a.x, z.y - m.a.y}
	den := Ponto{1 - (m.a.x * z.x + m.a.y * z.y), -(m.a.x * z.y - m.a.y * z.x)}
	q := dividir(num, den)
	c := math.cos(m.theta)
	s := math.sin(m.theta)
	return {c * q.x - s * q.y, s * q.x + c * q.y}
}

// Leva v à origem: (z-v)/(1-v̄z).
mobius_para_origem :: proc(z, v: Ponto) -> Ponto {
	return aplicar({v, 0}, z)
}

// Inversa: w ↦ (e^{-iθ}w + a)/(1 + ā e^{-iθ}w), que na forma
// padrão tem a' = -e^{-iθ}a... conferimos: aplicar(inversa)∘aplicar
// = identidade nos testes. Na parametrização (a, θ), a inversa é
// (a', -θ) com a' = -e^{iθ}a? Derivação: queremos φ(a)=0 na ida;
// a inversa leva 0 em a. φ^{-1}(w) = e^{iθ}... usamos a forma
// geral abaixo via composição de três fatores testada numericamente.
inversa :: proc(m: Mobius) -> Mobius {
	// φ(z) = R (z-a)/(1-āz), R = e^{iθ}.
	// φ^{-1}(w) = (R^{-1}w + a)/(1 + ā R^{-1}w)
	//           = R^{-1} (w + R a)/(1 + conj(-R a) w)... pois
	// conj(-Ra) = -conj(R)ā e o denominador vira 1 - conj(-Ra)... 
	// Na forma (a', θ'): a' = -R a, θ' = -θ. Verificado em testes.
	c := math.cos(m.theta)
	s := math.sin(m.theta)
	ra := Ponto{c * m.a.x - s * m.a.y, s * m.a.x + c * m.a.y}
	return {Ponto{-ra.x, -ra.y}, -m.theta}
}

// Composição numérica: devolve a Möbius equivalente a g∘f,
// recuperando a = ponto levado à origem e θ pela derivada em a.
// (g∘f)(z) = 0 ⟺ z = f^{-1}(g.a); θ total = arg da derivada.
compor :: proc(g, f: Mobius) -> Mobius {
	a := aplicar(inversa(f), g.a)
	// Derivada de h = g∘f em a: h'(a) = e^{iθ}/(1-|a|²) na forma
	// padrão, logo θ = arg h'(a). Diferença finita complexa basta
	// para o argumento com erro < 1e-9 usando passo 1e-6? Usamos a
	// derivada analítica: φ'(z) = e^{iθ}(1-|a|²)/(1-āz)².
	df := derivada(f, a)
	dg := derivada(g, aplicar(f, a))
	prod := multiplicar(dg, df)
	return {a, math.atan2(prod.y, prod.x)}
}

derivada :: proc(m: Mobius, z: Ponto) -> Ponto {
	// e^{iθ}(1-|a|²)/(1-āz)²
	den := Ponto{1 - (m.a.x * z.x + m.a.y * z.y), -(m.a.x * z.y - m.a.y * z.x)}
	den2 := multiplicar(den, den)
	escala := 1 - norma2(m.a)
	num := Ponto{math.cos(m.theta) * escala, math.sin(m.theta) * escala}
	return dividir(num, den2)
}

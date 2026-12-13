// cli.odin — interface de linha de comando do ARA 349.
package ara349

import "core:fmt"
import "core:math"
import "core:strconv"

executar :: proc(args: []string) -> int {
	if len(args) < 2 {
		return ajuda()
	}
	switch args[1] {
	case "--version":
		fmt.println("ARA 349 1.0.0")
		return 0
	case "demo":
		fmt.print(demo_texto())
		return 0
	case "distancia":
		return comando_distancia(args[2:])
	case "triangulo":
		return comando_triangulo()
	case "tesselacao":
		return comando_tesselacao(args[2:])
	case "circulo":
		return comando_circulo(args[2:])
	case "paralelismo":
		return comando_paralelismo(args[2:])
	case "serve":
		return comando_serve(args[2:])
	case:
		return ajuda()
	}
}

ler_f64 :: proc(s: string) -> (f64, bool) {
	return strconv.parse_f64(s)
}

// distancia <x1> <y1> <x2> <y2>: distância hiperbólica no disco.
comando_distancia :: proc(resto: []string) -> int {
	if len(resto) != 4 {
		return ajuda()
	}
	v: [4]f64
	for s, i in resto {
		n, ok := ler_f64(s)
		if !ok {
			return ajuda()
		}
		v[i] = n
	}
	z := ponto(v[0], v[1])
	w := ponto(v[2], v[3])
	if !dentro(z) || !dentro(w) {
		fmt.eprintln("Erro: pontos devem estar dentro do disco unitário (|z| < 1).")
		return 1
	}
	fmt.printf("d((%s, %s), (%s, %s)) = %s\n", fmt_num(z.x), fmt_num(z.y), fmt_num(w.x), fmt_num(w.y), fmt_num(distancia(z, w)))
	m := ponto_medio(z, w)
	fmt.printf("ponto médio hiperbólico: (%s, %s)\n", fmt_num(m.x), fmt_num(m.y))
	return 0
}

comando_triangulo :: proc() -> int {
	tri := triangulo(origem(), polar(1, 0), polar(1, math.PI / 2))
	fmt.println("Triângulo hiperbólico: origem, leste 1, norte 1")
	fmt.printf("  lados: %s, %s, %s\n", fmt_num(tri.lados[0]), fmt_num(tri.lados[1]), fmt_num(tri.lados[2]))
	fmt.printf("  ângulos: %s°, %s°, %s°\n", fmt_graus(tri.angulos[0]), fmt_graus(tri.angulos[1]), fmt_graus(tri.angulos[2]))
	fmt.printf("  soma = %s° < 180°; defeito = área = %s\n", fmt_graus(tri.angulos[0] + tri.angulos[1] + tri.angulos[2]), fmt_num(tri.area))
	fmt.printf("  equilátero de lado 2: ângulo %s°, área %s\n", fmt_graus(angulo_equilatero(2)), fmt_num(area_equilatero(2)))
	fmt.printf("  triângulo ideal: área máxima = π = %s\n", fmt_num(AREA_IDEAL))
	return 0
}

// tesselacao <p> <q>
comando_tesselacao :: proc(resto: []string) -> int {
	if len(resto) != 2 {
		return ajuda()
	}
	p, ok1 := strconv.parse_int(resto[0])
	q, ok2 := strconv.parse_int(resto[1])
	if !ok1 || !ok2 || p < 3 || q < 3 {
		return ajuda()
	}
	tipo := tipo_tesselacao(p, q)
	nome := "esférica"
	if tipo == .Euclidiana {
		nome = "euclidiana"
	} else if tipo == .Hiperbolica {
		nome = "hiperbólica"
	}
	fmt.printf("Tesselação {%d,%d}: %s ((p-2)(q-2) = %d)\n", p, q, nome, (p - 2) * (q - 2))
	fmt.printf("  ângulo interno do %d-gono: %s°\n", p, fmt_graus(angulo_interno(q)))
	if tipo == .Hiperbolica {
		fmt.printf("  área do polígono: %s\n", fmt_num(area_poligono(p, q)))
		fmt.printf("  raio circunscrito: %s\n", fmt_num(raio_poligono(p, q)))
	}
	return 0
}

// circulo <r>
comando_circulo :: proc(resto: []string) -> int {
	if len(resto) != 1 {
		return ajuda()
	}
	r, ok := ler_f64(resto[0])
	if !ok || r < 0 {
		return ajuda()
	}
	fmt.printf("Círculo hiperbólico de raio %s\n", fmt_num(r))
	fmt.printf("  circunferência C = 2π sinh r = %s (euclidiana: %s)\n", fmt_num(circunferencia(r)), fmt_num(2 * math.PI * r))
	fmt.printf("  área A = 2π(cosh r - 1) = %s (euclidiana: %s)\n", fmt_num(area_circulo(r)), fmt_num(math.PI * r * r))
	return 0
}

// paralelismo <d>
comando_paralelismo :: proc(resto: []string) -> int {
	if len(resto) != 1 {
		return ajuda()
	}
	d, ok := ler_f64(resto[0])
	if !ok || d < 0 {
		return ajuda()
	}
	fmt.printf("Ângulo de paralelismo Π(%s) = 2 atan(e^-%s) = %s°\n", fmt_num(d), fmt_num(d), fmt_graus(angulo_paralelismo(d)))
	fmt.println("  por um ponto fora de uma geodésica passam infinitas paralelas:")
	fmt.println("  as duas assintóticas fazem ângulo Π(d) com a perpendicular.")
	return 0
}

comando_serve :: proc(resto: []string) -> int {
	porta := 3490
	if len(resto) == 2 && resto[0] == "--port" {
		v, ok := strconv.parse_int(resto[1])
		if !ok || v < 1 || v > 65535 {
			return ajuda()
		}
		porta = v
	} else if len(resto) != 0 {
		return ajuda()
	}
	servir(porta)
	return 0
}

ajuda :: proc() -> int {
	fmt.eprintln("ARA 349 — Geometria Hiperbólica em Odin")
	fmt.eprintln("Uso: ./bin/ara349 <comando> [argumentos]")
	fmt.eprintln("Comandos:")
	fmt.eprintln("  --version                    mostra a versão")
	fmt.eprintln("  demo                         demonstração determinística")
	fmt.eprintln("  distancia <x1> <y1> <x2> <y2>  distância no disco de Poincaré")
	fmt.eprintln("  triangulo                    defeito angular é área")
	fmt.eprintln("  tesselacao <p> <q>           tesselação regular {p,q}")
	fmt.eprintln("  circulo <r>                  circunferência e área hiperbólicas")
	fmt.eprintln("  paralelismo <d>              ângulo de paralelismo Π(d)")
	fmt.eprintln("  serve [--port 3490]          interface web em 127.0.0.1")
	return 1
}

// svg.odin — grafico.svg gerado à mão, determinístico byte a byte.
//
// O disco de Poincaré com o heptágono central da tesselação {7,3}:
// as arestas são arcos de círculos ortogonais à fronteira (as
// geodésicas), e os raios são diâmetros. Disco centrado em
// (380,200) com raio 170 no viewBox 760×400.
package ara349

import "core:fmt"
import "core:math"
import "core:strings"

CENTRO_X :: 380.0
CENTRO_Y :: 200.0
RAIO_PX :: 170.0

px :: proc(p: Ponto) -> f64 {
	return CENTRO_X + p.x * RAIO_PX
}

py :: proc(p: Ponto) -> f64 {
	return CENTRO_Y - p.y * RAIO_PX
}

num :: proc(v: f64) -> string {
	return fmt.tprintf("%.1f", v)
}

// Amostra a geodésica z→w como polilinha (arco ortogonal à fronteira).
geodesica_svg :: proc(z, w: Ponto, cor: string, largura: int) -> string {
	g := geodesica_por(z, w)
	b := strings.builder_make()
	strings.write_string(&b, "  <polyline points=\"")
	if g.eh_diametro {
		strings.write_string(&b, fmt.tprintf("%s,%s %s,%s", num(px(z)), num(py(z)), num(px(w)), num(py(w))))
	} else {
		a1 := math.atan2(z.y - g.centro.y, z.x - g.centro.x)
		a2 := math.atan2(w.y - g.centro.y, w.x - g.centro.x)
		d := a2 - a1
		for d > math.PI {
			d -= 2 * math.PI
		}
		for d < -math.PI {
			d += 2 * math.PI
		}
		for i in 0 ..= 24 {
			a := a1 + d * f64(i) / 24
			p := Ponto{g.centro.x + g.raio * math.cos(a), g.centro.y + g.raio * math.sin(a)}
			if i > 0 {
				strings.write_string(&b, " ")
			}
			strings.write_string(&b, fmt.tprintf("%s,%s", num(px(p)), num(py(p))))
		}
	}
	strings.write_string(
		&b,
		fmt.tprintf("\" fill=\"none\" stroke=\"%s\" stroke-width=\"%d\"/>", cor, largura),
	)
	return strings.to_string(b)
}

gerar_grafico_svg :: proc() -> string {
	verts := vertices_poligono(7, 3)
	linhas := make([dynamic]string)
	append(&linhas, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"760\" height=\"400\" viewBox=\"0 0 760 400\">")
	append(&linhas, "  <rect width=\"760\" height=\"400\" fill=\"#0d1117\"/>")
	append(&linhas, "  <text x=\"380\" y=\"36\" fill=\"#e6edf3\" font-family=\"monospace\" font-size=\"22\" font-weight=\"bold\" text-anchor=\"middle\">Paralelas que se afastam</text>")
	append(&linhas, "  <text x=\"380\" y=\"58\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"14\" text-anchor=\"middle\">disco de Poincaré: heptágono da tesselação {7,3}</text>")
	// fronteira (o infinito)
	append(&linhas, fmt.tprintf("  <circle cx=\"%s\" cy=\"%s\" r=\"%s\" fill=\"none\" stroke=\"#d29922\" stroke-width=\"2\" stroke-dasharray=\"6 5\"/>", num(CENTRO_X), num(CENTRO_Y), num(RAIO_PX)))
	// diâmetros (geodésicas pela origem) nas direções dos vértices,
	// estendidos até a fronteira
	for v in verts {
		n := norma(v)
		borda := Ponto{v.x / n, v.y / n}
		append(&linhas, geodesica_svg(Ponto{-borda.x, -borda.y}, borda, "#30363d", 1))
	}
	// arestas do heptágono {7,3}
	for i in 0 ..< 7 {
		append(&linhas, geodesica_svg(verts[i], verts[(i + 1) % 7], "#3fb950", 2))
	}
	// vértices e origem
	for v in verts {
		append(&linhas, fmt.tprintf("  <circle cx=\"%s\" cy=\"%s\" r=\"5\" fill=\"#58a6ff\"/>", num(px(v)), num(py(v))))
	}
	append(&linhas, fmt.tprintf("  <circle cx=\"%s\" cy=\"%s\" r=\"5\" fill=\"#3fb950\"/>", num(CENTRO_X), num(CENTRO_Y)))
	append(&linhas, "  <text x=\"380\" y=\"392\" fill=\"#8b949e\" font-family=\"monospace\" font-size=\"13\" text-anchor=\"middle\">ARA 349 — Geometria Hiperbólica em Odin</text>")
	append(&linhas, "</svg>")
	return strings.concatenate({strings.join(linhas[:], "\n"), "\n"})
}

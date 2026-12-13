// web.odin — servidor HTTP próprio via core:net, só 127.0.0.1.
package ara349

import "core:fmt"
import "core:net"
import "core:strconv"
import "core:strings"

servir :: proc(porta: int) {
	endpoint := net.Endpoint {
		address = net.IP4_Loopback,
		port    = porta,
	}
	listener, err := net.listen_tcp(endpoint)
	if err != nil {
		fmt.eprintf("Erro ao ouvir em 127.0.0.1:%d: %v\n", porta, err)
		return
	}
	defer net.close(listener)
	fmt.printf("ARA 349 ouvindo em http://127.0.0.1:%d/ (Ctrl+C para parar)\n", porta)
	for {
		cliente, _, aerr := net.accept_tcp(listener)
		if aerr != nil {
			continue
		}
		buf: [8192]u8
		n, _ := net.recv_tcp(cliente, buf[:])
		if n > 0 {
			resposta := responder(string(buf[:n]))
			net.send_tcp(cliente, transmute([]u8)resposta)
		}
		net.close(cliente)
	}
}

responder :: proc(requisicao: string) -> string {
	linhas := strings.split(requisicao, "\n")
	if len(linhas) == 0 {
		return erro(400, "Bad Request", "requisição vazia")
	}
	partes := strings.split(strings.trim_space(linhas[0]), " ")
	if len(partes) < 2 {
		return erro(400, "Bad Request", "requisição malformada")
	}
	if partes[0] != "GET" {
		return erro(405, "Method Not Allowed", "método não permitido")
	}
	return rotear(partes[1])
}

rotear :: proc(caminho: string) -> string {
	rota := caminho
	params := make(map[string]string)
	if idx := strings.index(caminho, "?"); idx >= 0 {
		rota = caminho[:idx]
		for par in strings.split(caminho[idx + 1:], "&") {
			if eq := strings.index(par, "="); eq >= 0 {
				params[par[:eq]] = par[eq + 1:]
			} else if len(par) > 0 {
				params[par] = ""
			}
		}
	}
	switch rota {
	case "/":
		return resposta(200, "OK", "text/html; charset=utf-8", pagina_inicial())
	case "/api/distancia":
		return api_distancia(params)
	case "/api/tesselacao":
		return api_tesselacao(params)
	case "/api/circulo":
		return api_circulo(params)
	case "/api/grafico.svg":
		return resposta(200, "OK", "image/svg+xml; charset=utf-8", gerar_grafico_svg())
	case:
		return erro(404, "Not Found", strings.concatenate({"rota não encontrada: ", rota}))
	}
}

// /api/distancia?x1=0&y1=0&x2=0.5&y2=0
api_distancia :: proc(params: map[string]string) -> string {
	v: [4]f64
	for chave, i in ([4]string{"x1", "y1", "x2", "y2"}) {
		texto, existe := params[chave]
		if !existe {
			return erro(400, "Bad Request", strings.concatenate({"parâmetro ", chave, " ausente (use x1, y1, x2, y2)"}))
		}
		n, ok := strconv.parse_f64(texto)
		if !ok {
			return erro(400, "Bad Request", strings.concatenate({"parâmetro ", chave, " inválido: ", texto}))
		}
		v[i] = n
	}
	z := ponto(v[0], v[1])
	w := ponto(v[2], v[3])
	if !dentro(z) || !dentro(w) {
		return erro(400, "Bad Request", "pontos devem estar dentro do disco unitário (|z| < 1)")
	}
	return json_resposta(json_objeto(
		{
			{"z", json_ponto(z)},
			{"w", json_ponto(w)},
			{"distancia", json_numero(distancia(z, w))},
			{"ponto_medio", json_ponto(ponto_medio(z, w))},
		},
	))
}

// /api/tesselacao?p=7&q=3
api_tesselacao :: proc(params: map[string]string) -> string {
	p_texto, tem_p := params["p"]
	q_texto, tem_q := params["q"]
	if !tem_p || !tem_q {
		return erro(400, "Bad Request", "parâmetros p e q ausentes (use p e q)")
	}
	p, ok1 := strconv.parse_int(p_texto)
	q, ok2 := strconv.parse_int(q_texto)
	if !ok1 || !ok2 || p < 3 || q < 3 {
		return erro(400, "Bad Request", "p e q devem ser inteiros >= 3")
	}
	tipo := tipo_tesselacao(p, q)
	nome := "esferica"
	area := 0.0
	if tipo == .Euclidiana {
		nome = "euclidiana"
	} else if tipo == .Hiperbolica {
		nome = "hiperbolica"
		area = area_poligono(p, q)
	}
	return json_resposta(json_objeto(
		{
			{"p", json_inteiro(p)},
			{"q", json_inteiro(q)},
			{"tipo", json_texto(nome)},
			{"angulo_interno_graus", json_numero(angulo_interno(q) * 180 / 3.141592653589793)},
			{"area_poligono", json_numero(area)},
		},
	))
}

// /api/circulo?r=1
api_circulo :: proc(params: map[string]string) -> string {
	texto, existe := params["r"]
	if !existe {
		return erro(400, "Bad Request", "parâmetro r ausente (use r)")
	}
	r, ok := strconv.parse_f64(texto)
	if !ok || r < 0 {
		return erro(400, "Bad Request", strings.concatenate({"parâmetro r inválido: ", texto}))
	}
	return json_resposta(json_objeto(
		{
			{"r", json_numero(r)},
			{"circunferencia", json_numero(circunferencia(r))},
			{"area", json_numero(area_circulo(r))},
		},
	))
}

pagina_inicial :: proc() -> string {
	linhas := [?]string {
		"<!DOCTYPE html>",
		"<html lang=\"pt-BR\">",
		"<head><meta charset=\"utf-8\"><title>ARA 349 — Geometria Hiperbólica</title></head>",
		"<body style=\"background:#0d1117;color:#e6edf3;font-family:monospace;text-align:center\">",
		"<h1>ARA 349 — Geometria Hiperbólica em Odin</h1>",
		"<p><em>\"Paralelas que se afastam.\"</em></p>",
		"<img src=\"/api/grafico.svg\" alt=\"Disco de Poincaré com tesselação {7,3}\" width=\"760\">",
		"<p>API: /api/distancia?x1=0&amp;y1=0&amp;x2=0.5&amp;y2=0 · /api/tesselacao?p=7&amp;q=3 · /api/circulo?r=1</p>",
		"</body></html>",
	}
	return strings.concatenate({strings.join(linhas[:], "\n"), "\n"})
}

json_resposta :: proc(corpo: string) -> string {
	return resposta(200, "OK", "application/json; charset=utf-8", strings.concatenate({corpo, "\n"}))
}

erro :: proc(codigo: int, motivo, mensagem: string) -> string {
	return resposta(
		codigo,
		motivo,
		"application/json; charset=utf-8",
		strings.concatenate({json_objeto({{"erro", json_texto(mensagem)}}), "\n"}),
	)
}

resposta :: proc(codigo: int, motivo, tipo, corpo: string) -> string {
	return fmt.tprintf(
		"HTTP/1.1 %d %s\r\nContent-Type: %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s",
		codigo,
		motivo,
		tipo,
		len(corpo),
		corpo,
	)
}

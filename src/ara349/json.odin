// json.odin — JSON montado à mão (sem dependências).
package ara349

import "core:fmt"
import "core:strings"

fmt6 :: proc(v: f64) -> string {
	return fmt.tprintf("%.6f", v)
}

json_escapar :: proc(s: string) -> string {
	b := strings.builder_make()
	for c in transmute([]u8)s {
		switch c {
		case '"':
			strings.write_string(&b, "\\\"")
		case '\\':
			strings.write_string(&b, "\\\\")
		case '\n':
			strings.write_string(&b, "\\n")
		case:
			strings.write_byte(&b, c)
		}
	}
	return strings.to_string(b)
}

json_texto :: proc(s: string) -> string {
	return fmt.tprintf("\"%s\"", json_escapar(s))
}

json_numero :: proc(v: f64) -> string {
	return fmt_num(v)
}

json_inteiro :: proc(v: int) -> string {
	return fmt.tprintf("%d", v)
}

json_logico :: proc(v: bool) -> string {
	return v ? "true" : "false"
}

json_lista :: proc(itens: []string) -> string {
	return fmt.tprintf("[%s]", strings.join(itens, ", "))
}

json_objeto :: proc(pares: [][2]string) -> string {
	partes := make([]string, len(pares))
	for par, i in pares {
		partes[i] = fmt.tprintf("%s: %s", json_texto(par[0]), par[1])
	}
	return fmt.tprintf("{{%s}}", strings.join(partes, ", "))
}

json_ponto :: proc(p: Ponto) -> string {
	return json_objeto(
		{{"x", json_numero(p.x)}, {"y", json_numero(p.y)}},
	)
}

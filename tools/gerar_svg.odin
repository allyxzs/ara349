// gerar_svg.odin — regenera assets/grafico.svg a partir do código.
// Rode com `make grafico`; o CI regenera e confere com git diff.
package main

import "core:fmt"
import "core:os"
import ara349 "lib:ara349"

main :: proc() {
	if os.write_entire_file("assets/grafico.svg", transmute([]u8)ara349.gerar_grafico_svg()) != nil {
		fmt.eprintln("Erro ao escrever assets/grafico.svg")
		os.exit(1)
	}
	fmt.println("assets/grafico.svg regenerado.")
}

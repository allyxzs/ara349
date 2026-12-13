// ARA 349 — Geometria Hiperbólica em Odin.
// Linguagem principal: Odin.
// "Paralelas que se afastam." — de allyxzs.
package main

import "core:os"
import ara349 "lib:ara349"

main :: proc() {
	os.exit(ara349.executar(os.args))
}

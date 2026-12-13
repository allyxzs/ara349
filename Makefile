ODIN ?= odin
COLECAO := -collection:lib=src
FONTES := $(wildcard src/*.odin src/ara349/*.odin)

.PHONY: build test demo grafico clean

build: build/ara349

build/ara349: $(FONTES)
	mkdir -p build
	$(ODIN) build src $(COLECAO) -out:build/ara349

test: build
	$(ODIN) build tests $(COLECAO) -out:build/testes
	./build/testes

demo: build
	./bin/ara349 demo

grafico:
	mkdir -p build
	$(ODIN) build tools $(COLECAO) -out:build/gerar_svg
	./build/gerar_svg

clean:
	rm -rf build

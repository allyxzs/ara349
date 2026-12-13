<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 349" width="180">
</p>

<h1 align="center">ARA 349 — Geometria Hiperbólica em Odin</h1>

<p align="center"><em>"Paralelas que se afastam."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Terminal executando o demo do ARA 349" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 349" width="820">
</p>

Agente de **geometria hiperbólica** da família ARA, de **allyxzs**,
escrito em **Odin** (dev-2026-12) com **zero dependências externas** —
só a linguagem e sua core library, com harness de testes próprio.

No plano hiperbólico (curvatura −1), por um ponto fora de uma reta
passam **infinitas paralelas**, a soma dos ângulos de um triângulo é
**menor que 180°** e círculos crescem **exponencialmente**. O modelo
é o **disco de Poincaré**: o plano inteiro cabe num disco unitário, e
a fronteira é o infinito — está a distância infinita de qualquer
ponto interior.

## O que ele calcula

- **Disco de Poincaré**: distância `d(z,w) = 2·artanh(|(z−w)/(1−z̄w)|)`
  (conferida contra a forma em `arcosh`), pontos em coordenadas
  polares hiperbólicas `|z| = tanh(r/2)`, ponto médio hiperbólico.
- **Geodésicas**: diâmetros e arcos de círculos **ortogonais à
  fronteira**; a geodésica por dois pontos, com centro e raio do
  círculo euclidiano correspondente.
- **Transformações de Möbius** `z ↦ e^{iθ}(z−a)/(1−āz)`: as
  isometrias do disco — composição, inversa, levar qualquer ponto à
  origem preservando distâncias e ângulos.
- **Triângulos**: o modelo é conforme, e o **defeito angular**
  `δ = π − (α+β+γ)` é exatamente a **área** (Gauss-Bonnet). O
  triângulo ideal, com vértices no infinito, tem área máxima `π`.
- **Círculos**: `C = 2π sinh r` e `A = 2π(cosh r − 1)` — para `r`
  grande, área e circunferência praticamente coincidem.
- **Paralelismo**: o ângulo de paralelismo `Π(d) = 2·atan(e^{−d})`,
  de 90° em `d = 0` tendendo a 0 no infinito.
- **Tesselações regulares {p,q}**: o critério `(p−2)(q−2) > 4`
  (hiperbólica), `= 4` (euclidiana), `< 4` (esférica); ângulo interno
  `2π/q`, área e raio circunscrito do polígono — o famoso `{7,3}`
  de Escher incluído.
- **Semiplano superior**: conversão disco ↔ semiplano pela
  transformada de Cayley `w = i(1+z)/(1−z)`, com distância própria.

Tudo é **determinístico**: os valores do demo são conferidos nos
testes contra valores conhecidos, com tolerância de `1e-9`.

<p align="center">
  <img src="assets/grafico.svg" alt="Disco de Poincaré com o heptágono {7,3}" width="760">
</p>

## Demonstração

```
$ ./bin/ara349 demo
ARA 349 — Geometria Hiperbólica em Odin
"Paralelas que se afastam."

== Disco de Poincaré ==
  d(0, 1/2) = 1.098612 = ln 3
  d(1/2, -1/2) = 2.197225 = 2 ln 3
  ponto a distância 1 da origem: |z| = tanh(1/2) = 0.462117
  ponto médio de 1/2 e -1/2: (0.000000, 0.000000)

== Triângulos: defeito é área ==
  triângulo (0, leste 1, norte 1): ângulos 90.000000°, 32.945427°, 32.945427°
  soma = 155.890855° < 180°; defeito = área = 0.420784
  equilátero de lado 1: ângulo 52.643240°, área 0.385199
  triângulo ideal (vértices no infinito): área = π = 3.141593

== Círculos e paralelismo ==
  círculo r=1: C = 2π sinh 1 = 7.384007, A = 3.412276
  círculo r=3: C = 62.944165, A = 56.973801 (crescimento exponencial)
  ângulo de paralelismo Π(1) = 40.395063° (infinitas paralelas)

== Tesselações {p,q} ==
  {7,3}: hiperbólica, ângulo interno 120.000000°, área do heptágono = 1.047198
  {5,4}: hiperbólica, área do pentágono = 1.570796
  {4,4} e {3,6}: euclidianas; {5,3}: esférica (dodecaedro)
```

## Comandos

| Comando | O que faz |
| --- | --- |
| `./bin/ara349 --version` | mostra a versão (`ARA 349 1.0.0`) |
| `./bin/ara349 demo` | demonstração determinística |
| `./bin/ara349 distancia <x1> <y1> <x2> <y2>` | distância hiperbólica no disco |
| `./bin/ara349 triangulo` | defeito angular é área |
| `./bin/ara349 tesselacao <p> <q>` | tesselação regular `{p,q}` |
| `./bin/ara349 circulo <r>` | circunferência e área hiperbólicas |
| `./bin/ara349 paralelismo <d>` | ângulo de paralelismo `Π(d)` |
| `./bin/ara349 serve [--port 3490]` | interface web em `127.0.0.1:3490` |

Comando inválido mostra a ajuda em português no stderr e sai com 1.

## Interface web

`./bin/ara349 serve` sobe um servidor HTTP próprio (só `127.0.0.1`,
via `core:net`):

- `/` — página inicial com o disco de Poincaré;
- `/api/distancia?x1=0&y1=0&x2=0.5&y2=0` — distância e ponto médio em JSON;
- `/api/tesselacao?p=7&q=3` — tipo, ângulo interno e área do polígono;
- `/api/circulo?r=1` — circunferência e área;
- `/api/grafico.svg` — o gráfico gerado pelo código.

JSON montado à mão; parâmetros inválidos → 400, rota desconhecida →
404, método diferente de GET → 405.

## Como rodar

Requer o compilador **Odin dev-2026-12**
(https://github.com/odin-lang/Odin/releases, asset
`odin-linux-amd64-dev-2026-12.tar.gz`). O lançador usa a variável
`ODIN`, o `odin` do PATH ou `~/odin/odin`, e compila na primeira
execução:

```sh
./bin/ara349 demo
make test        # harness próprio: 65/65 testes
make build       # compila build/ara349
make grafico     # regenera assets/grafico.svg
make clean
```

Se o `odin` não estiver no PATH, aponte a variável:
`make test ODIN=~/odin/odin`.

## Estrutura

```
ara349/
├── bin/ara349              lançador (sh): compila na 1ª execução
├── src/
│   ├── main.odin           ponto de entrada
│   └── ara349/
│       ├── disco.odin      disco de Poincaré, distância, geodésicas
│       ├── mobius.odin     isometrias de Möbius
│       ├── triangulo.odin  triângulos, círculos, tesselações
│       ├── json.odin       JSON montado à mão
│       ├── svg.odin        grafico.svg determinístico
│       ├── demo.odin       demonstração
│       ├── cli.odin        comandos
│       └── web.odin        servidor HTTP (só 127.0.0.1)
├── tests/testes.odin       harness próprio (65 verificações)
├── tools/
│   ├── gerar_svg.odin      regenera assets/grafico.svg
│   └── make_gifs.py        gera demo.gif/print.png (PIL, 820×460)
├── assets/                 logo.svg, grafico.svg, demo.gif, print.png
├── Makefile
└── .github/workflows/ci.yml
```

## Licença

MIT — veja [LICENSE](LICENSE). De **allyxzs**, família ARA.

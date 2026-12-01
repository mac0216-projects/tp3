# TP3 — Conversão de caracteres UTF-8 para hexadecimal

Programa em Assembly NASM para Linux x86-64. Lê um arquivo de texto, decodifica
seus caracteres UTF-8 e grava os code points em hexadecimal, um por linha, com
prefixo `0x` e dígitos maiúsculos.

## Requisitos

- GNU Make
- NASM
- GNU Binutils (`ld`)
- `bash`, `script` e `diff` para executar os testes

## Compilar e executar

Na raiz do projeto:

```bash
make
```

O executável e os arquivos objeto são criados em `build/bin/`. Para executar o
programa:

```bash
make run
```

Quando solicitado, informe primeiro o caminho do arquivo de entrada e depois
o caminho do arquivo de saída. Os caminhos são relativos à pasta atual, a menos
que seja informado um caminho absoluto.

Também é possível compilar e executar em comandos separados:

```bash
make all
./build/bin/tarefa3-Grupo15.bin
```

## Testes

Execute a suíte com:

```bash
make test
```

Os testes ficam em subpastas de `src/test/`. Para cada arquivo terminado em
`_saida.txt`, o script espera encontrar o arquivo de entrada correspondente
com o mesmo nome sem esse sufixo. Por exemplo:

```text
src/test/ascii/teste1_ascii.txt
src/test/ascii/teste1_ascii_saida.txt
```

O script executa o programa com cada arquivo de entrada, grava o resultado
temporário em `build/test/` e compara a saída com o arquivo esperado usando
`diff`. Uma diferença faz o alvo `make test` falhar e é exibida no terminal.

## Limpar arquivos gerados

Para remover os objetos, o executável e os resultados de teste:

```bash
make clean
```

## Organização

- `tarefa3-Grupo15.asm`: ponto de entrada e fluxo principal do programa.
- `src/functions/`: funções de conversão e gravação de strings.
- `src/test/`: arquivos de entrada, saídas esperadas e script de testes.

#!/usr/bin/env bash

TEST_DIR="src/test"
TEST_RESULTS_DIR="build/test"
PROGRAM="build/bin/tarefa3-Grupo15.bin"

mapfile -d '' -t esperados < <(
    find "$TEST_DIR" -type f -name '*_saida.txt' -print0
)

if ((${#esperados[@]} == 0)); then
    echo "Nenhum arquivo *_saida.txt encontrado em $TEST_DIR"
    exit 1
fi

for esperado in "${esperados[@]}"; do
    entrada="${esperado%_saida.txt}.txt"

    if [[ ! -f "$entrada" ]]; then
        echo "Falta o arquivo de entrada: $entrada"
        exit 1
    fi

    rel="${esperado#"$TEST_DIR"/}"
    gerado="$TEST_RESULTS_DIR/${rel%_saida.txt}_gerado.txt"

    mkdir -p "$(dirname "$gerado")"
    rm -f "$gerado"

    printf '%s\n%s\n' "$entrada" "$gerado" |
        script -qec "$PROGRAM" /dev/null >/dev/null

    if diff -u "$esperado" "$gerado"; then
        echo "OK: $entrada"
    else
        echo "DIFERENÇA: $entrada"
        exit 1
    fi
done
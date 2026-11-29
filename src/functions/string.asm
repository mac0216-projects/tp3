global grava_string_arquivo, gera_string_hexadecimal
extern nome_entrada, nome_saida, escreve_arquivo

section .text

;Grava no arquivo a string que contém LF e termina em NUL. Grave o LF, mas não o NUL.
grava_string_arquivo: ;(int descritor_arquivo, char* buffer)
    push rbp
    mov rbp, rsp

    pop rbp
    ret


;Converte o valor para hexadecimal maiúsculo com prefixo 0x, acrescenta LF e termina a string com NUL
gera_string_hexadecimal: ; (int valor, char* buffer)
    push rbp
    mov rbp, rsp

    mov eax, [rbp + 16]      ; 1º argumento: valor a converter
    mov rdi, [rbp + 24]      ; 2º argumento: endereço do buffer

    mov byte [rdi], '0'      ; prefixo "0x"
    mov byte [rdi + 1], 'x'
    add rdi, 2               ; avança após o prefixo

    test eax, eax
    jz .um_digito            ; zero precisa gerar pelo menos um dígito

    bsr edx, eax             ; posição do bit mais significativo ligado
    shr edx, 2               ; converte posição do bit em posição hexadecimal
    inc edx                  ; quantidade de dígitos hexadecimais
    mov r8d, edx 
    jmp .converter

    .um_digito:
        mov r8d, 1

    .converter:
        dec r8d                  ; posição do próximo dígito, da esquerda para a direita
        mov ecx, r8d
        shl ecx, 2               ; cada dígito hexadecimal ocupa 4 bits

        mov edx, eax
        shr edx, cl              ; coloca o dígito atual nos 4 bits inferiores
        and edx, 0xF

        cmp edx, 9
        ja .letra
        add dl, '0'              ; dígito 0–9
        jmp .gravar_digito

    .letra:
        add dl, 'A' - 10         ; dígito A–F

    .gravar_digito:
        mov [rdi], dl
        inc rdi
        test r8d, r8d
        jnz .converter

        mov byte [rdi], 10       ; LF
        inc rdi
        mov byte [rdi], 0        ; terminador NUL

        mov rax, rdi
        sub rax, [rbp + 24]      ; retorna o tamanho, incluindo LF e sem contar NUL

        mov rsp, rbp
        pop rbp
        ret
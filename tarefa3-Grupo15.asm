
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    TAM_MAX_LEITURA equ 256

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    push msg_entrada                     ; empilha o endereço de msg_entrada
    call escreve_string                  ; chama a subrotina
    add rsp, 8                           ; ao voltar, descarta msg_entrada da pilha

    push TAM_MAX_LEITURA                 ; 2° paramentro - empilha o valor de TAM_MAX_LEITURA
    push nome_entrada                    ; 1° paramentro - empilha o endereço de nome_entrada
    call le_string                       ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta TAM_MAX_LEITURA e nome_entrada da pilha
    
    push msg_saida                       ; empilha o endereço de msg_saida
    call escreve_string                  ; chama a subrotina
    add rsp, 8                           ; ao voltar, descarta msg_saida da pilha

    push TAM_MAX_LEITURA                 ; 2° paramentro - empilha o valor de TAM_MAX_LEITURA
    push nome_saida                      ; 1° paramentro - empilha o endereço de nome_saida
    call le_string                       ; chama a subrotna
    add rsp, 16                          ; ao voltar, descarta TAM_MAX_LEITURA e nome_saida da pilha

    ; TEST --------------
    push nome_entrada
    call escreve_string
    add rsp, 8
    push nome_saida
    call escreve_string
    add rsp, 8

    jmp fim_programa                     ; encerra o programa

;--------------------------------------------------------------------------
; função: escreve_string(char* buffer)
; objetivo: escreve na saida padrão (stdout) uma string terminada em null
; paramentro (pilha): [rbp + 16] -> char* buffer (endereço da string)
; retorno: nenhum
;--------------------------------------------------------------------------
escreve_string: 
    push rbp                             ; salva o RBP antigo na pilha
    mov rbp, rsp                         ; fixa RBP como referencia desta função
    mov rsi, [rbp + 16]                  ; le da pilha o entendeço da string (1° paramentro)
    xor rdx, rdx                         ; zera o contador de tamanho (rdx = 0)

.loop_tamanho:
    cmp byte [rsi + rdx], 0              ; o byre atual é NUL (0)?
    je .fim_loop                         ; se for 0, terminou o loop
    inc rdx                              ; se não for, rdx = rdx + 1
    jmp .loop_tamanho                    ; faça o loop novamente, testa o proximo byte

.fim_loop:
    cmp rdx, 0                           ; rdx > 0? a string tem pelo menos 1 caractere?
    jle .fim                             ; se rdx <= 0 (string vazia), não chama write
    mov rax, 1                           ; syscall write
    mov rdi, 1                           ; descritor de arquivo 1 para stdout (saida padrão/terminal) 
    ; rsi já contem o endereço do buffer
    ; rdx já contem o tamanho calculado (sem NUL)
    syscall                              ; imprime mensagem

.fim:
    mov rsp, rbp                         ; restaura o topo da pilha
    pop rbp                              ; restaura o RBP antigo
    ret                                  ; retorna para a proxima instrução depois do call

;--------------------------------------------------------------------------
; função: le_string(char* buffer, int tam_max)
; objetivo: lê a entrada padrão (stdin) digitaa pelo usuario
; paramentro: (pilha): [rbp + 16] -> char* buffer
;             (inteiro): [rbp + 24] -> int tam_max
; retorno: string digitada pelo usuario gravada no buffer
;           rax -> quantidade de caracteres lidos
;--------------------------------------------------------------------------
le_string:
    push rbp                            ; salva o RBP antigo na pilha
    mov rbp, rsp                        ; fixa RBP como referencia desta função
    mov rsi, [rbp + 16]                 ; le da pilha o endereço do buffer (1° paramentro)
    mov rdx, [rbp + 24]                 ; le da pilha o tamanho maximo (2° paramentro)
    dec rdx                             ; se o usuario digitar nos 256 bytes, libera o ultimo byte para colocar o nulo '\0'

    mov rax, 0                          ; syscall read
    mov rdi, 0                          ; descritor de arquivo 0 para stdin (entrada padrão/terminal)
    ; rsi já contem o endereço do buffer
    ; rdx já contem o valor do tamanho maximo
    syscall                             ; ler entrada - programa para aqui e aguarda a entrada do usuario

    cmp rax, 0                          ; verifica o resultado da leitura, se chgou ao fim(0) ou eu erro (<0)
    jl .fim_leitura                     ; se rax < 0 (erro)
    je .colocar_nulo                    ; se rax == 0, coloca o '\0' no inicio do buffe em caso de entrada vazia

    cmp byte [rsi + rax - 1], 10        ; o ultimo caractere lido é '\n' (ASCII 10)?
    jne .colocar_nulo                   ; jump not equal (jne) se não for, coloca '\0' depois do ultimo byte
    dec rax                             ; se for, recua 1 posição para sobreescrever o '\n'  
  
.colocar_nulo:
    mov byte [rsi + rax], 0             ; substitui '\n' por '\0' ou encerra

.fim_leitura:
    mov rsp, rbp                        ; restaura o topo da pilha
    pop rbp                             ; restaura o RBP antigo
    ret                                 ; retorna para a proxima instrução depois do call

    ; [x] TODO: solicitar e ler nome do arquivo de entrada
    ; [x] TODO: solicitar e ler nome do arquivo de saída
    ; [ ] TODO: abrir arquivos usando abre_arquivo
    ; [ ] TODO: loop de leitura byte a byte
    ; [ ] TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; [ ] TODO: combinar bits para reconstruir o code point
    ; [ ] TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; [ ] TODO: fechar os arquivos e encerrar com sys_exit

fim_programa:
    ; exit(0) - Encerra o programa
    mov rax, 60                          ; syscall exit
    xor rdi, rdi                         ; codigo de saida 0
    syscall                              ; encerra o programa


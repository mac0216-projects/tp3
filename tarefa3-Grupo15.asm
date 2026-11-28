
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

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

; --- Abre arquivo de entrada (modo 0 = somente leitura) ---
    push 0                               ; 2° parametro - empilha o modo de abertura (0 = O_RDONLY)
    push nome_entrada                    ; 1° parametro - empilha o endereço de nome_entrada
    call abre_arquivo                    ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta modo e nome_entrada da pilha
    mov [descr_entrada], rax             ; salva o descritor do arquivo de entrada

    ; --- Abre arquivo de saída (modo 577 = escrita, cria e trunca) ---
    push 577                             ; 2° parametro - empilha o modo de abertura (577)
    push nome_saida                      ; 1° parametro - empilha o endereço de nome_saida
    call abre_arquivo                    ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta modo e nome_saida da pilha
    mov [descr_saida], rax               ; salva o descritor do arquivo de saída

;--------------------------------------------------------------------------
; função: abre_arquivo(char* nome_arquivo, int modo_abertura)
; objetivo: abre ou cria um arquivo usando a syscall open
; parametro: [rbp + 16] -> char* nome_arquivo
;            [rbp + 24] -> int modo_abertura
; retorno: rax -> descritor do arquivo aberto (ou < 0 em caso de erro)
;--------------------------------------------------------------------------
abre_arquivo:

    push rbp                             ; salva o RBP antigo na pilha
    mov rbp, rsp                         ; fixa RBP como referencia desta função
    mov rax, 2                           ; syscall: sys_open
    mov rdi, [rbp + 16]                  ; nome do arquivo
    mov rsi, [rbp + 24]                  ; modo de abertura (0 = leitura, 577 = escrita)
    mov rdx, 438                         ; permissões (rw-r--r--)
    syscall

    mov rsp, rbp                         ; restaura o topo da pilha
    pop rbp                              ; restaura o RBP antigo
    ret                                  ; retorna para a proxima instrução depois do call

    ; TODO: solicitar e ler nome do arquivo de entrada
    ; TODO: solicitar e ler nome do arquivo de saída
    ; TODO: abrir arquivos usando abre_arquivo
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit
    jmp fim_programa


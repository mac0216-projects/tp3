global _start, nome_saida, code_point
extern gera_string_hexadecimal, grava_string_arquivo

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    TAM_MAX_LEITURA equ 256

section .bss
    nome_entrada  resb 256
    nome_saida    resb 256
    byte_arq      resb 1
    buffer_hex    resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    ; --- 1. Solicita e lê o nome do arquivo de entrada ---
    push msg_entrada                     ; empilha o endereço de msg_entrada
    call escreve_string                  ; chama a subrotina
    add rsp, 8                           ; ao voltar, descarta msg_entrada da pilha

    push TAM_MAX_LEITURA                 ; 2° parametro - empilha o valor de TAM_MAX_LEITURA
    push nome_entrada                    ; 1° parametro - empilha o endereço de nome_entrada
    call le_string                       ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta TAM_MAX_LEITURA e nome_entrada da pilha
    
    ; --- 2. Solicita e lê o nome do arquivo de saída ---
    push msg_saida                       ; empilha o endereço de msg_saida
    call escreve_string                  ; chama a subrotina
    add rsp, 8                           ; ao voltar, descarta msg_saida da pilha

    push TAM_MAX_LEITURA                 ; 2° parametro - empilha o valor de TAM_MAX_LEITURA
    push nome_saida                      ; 1° parametro - empilha o endereço de nome_saida
    call le_string                       ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta TAM_MAX_LEITURA e nome_saida da pilha

    ; TEST --------------
    push nome_entrada
    call escreve_string
    add rsp, 8
    push nome_saida
    call escreve_string
    add rsp, 8

    ; --- 3. Abre arquivo de entrada (modo 0 = somente leitura) ---
    push 0                               ; 2° parametro - empilha o modo de abertura (0 = O_RDONLY)
    push nome_entrada                    ; 1° parametro - empilha o endereço de nome_entrada
    call abre_arquivo                    ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta modo e nome_entrada da pilha
    mov [descr_entrada], rax             ; salva o descritor do arquivo de entrada

    ; --- 4. Abre arquivo de saída (modo 577 = escrita, cria e trunca) ---
    push 577                             ; 2° parametro - empilha o modo de abertura (577)
    push nome_saida                      ; 1° parametro - empilha o endereço de nome_saida
    call abre_arquivo                    ; chama a subrotina
    add rsp, 16                          ; ao voltar, descarta modo e nome_saida da pilha
    mov [descr_saida], rax               ; salva o descritor do arquivo de saída

    ; --- 5. Loop principal de leitura e decodificação UTF-8 ---
loop_leitura:
    ; Lê o 1° byte do próximo caractere
    push byte_arq                        ; 2° parametro - endereço de byte_arq
    push qword [descr_entrada]           ; 1° parametro - descritor de entrada
    call le_byte_arquivo                 ; retorna 1 em rax se leu, ou 0 se chegou ao EOF
    add rsp, 16                          ; descarta os 2 parametros da pilha

    cmp rax, 0                           ; chegou ao fim do arquivo?
    je .fim_leitura_arquivo              ; se rax == 0, sai do loop para fechar arquivos

    ; Identifica o tamanho do caractere UTF-8 pelo prefixo do 1° byte
    movzx rax, byte [byte_arq]           ; copia o 1° byte para rax
    and rax, 10000000b                   ; testa o 1° bit
    cmp rax, 0                           ; começa com 0?
    je .caso_1_byte

    movzx rax, byte [byte_arq]           ; recarrega o 1° byte original
    and rax, 11100000b                   ; testa os 3 primeiros bits
    cmp rax, 11000000b                   ; começa com 110?
    je .caso_2_bytes

    movzx rax, byte [byte_arq]           ; recarrega o 1° byte original
    and rax, 11110000b                   ; testa os 4 primeiros bits
    cmp rax, 11100000b                   ; começa com 1110?
    je .caso_3_bytes

    movzx rax, byte [byte_arq]           ; recarrega o 1° byte original
    and rax, 11111000b                   ; testa os 5 primeiros bits
    cmp rax, 11110000b                   ; começa com 11110?
    je .caso_4_bytes

.caso_1_byte:
    movzx rbx, byte [byte_arq]           ; o próprio byte já é o code point
    mov [code_point], rbx                ; salva na variável compartilhada
    jmp .proximo_caractere

.caso_2_bytes:
    movzx rbx, byte [byte_arq]           ; pega o 1° byte (110xxxxx)
    and rbx, 00011111b                   ; mantém apenas os 5 bits de dados
    shl rbx, 6                           ; abre 6 bits à direita para o 2° byte

    push byte_arq                        ; lê o 2° byte (10xxxxxx)
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]           ; pega o 2° byte
    and rax, 00111111b                   ; mantém apenas os 6 bits de dados
    or rbx, rax                          ; junta com os bits do 1° byte

    mov [code_point], rbx                ; salva o code point completo
    jmp .proximo_caractere

.caso_3_bytes:
    movzx rbx, byte [byte_arq]           ; pega o 1° byte (1110xxxx)
    and rbx, 00001111b                   ; mantém apenas os 4 bits de dados
    shl rbx, 6                           ; abre 6 bits à direita para o 2° byte

    push byte_arq                        ; lê o 2° byte (10xxxxxx)
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]           ; pega o 2° byte
    and rax, 00111111b                   ; mantém apenas os 6 bits de dados
    or rbx, rax                          ; junta com os bits do 1° byte
    shl rbx, 6                           ; abre 6 bits à direita para o 3° byte

    push byte_arq                        ; lê o 3° byte (10xxxxxx)
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]           ; pega o 3° byte
    and rax, 00111111b                   ; mantém apenas os 6 bits de dados
    or rbx, rax                          ; junta com os bits do 1° byte

    mov [code_point], rbx                ; salva o code point completo
    jmp .proximo_caractere

.caso_4_bytes:
    movzx rbx, byte [byte_arq]           ; pega o 1° byte (11110xxx)
    and rbx, 00000111b                   ; mantém apenas os 3 bits de dados
    shl rbx, 6                           ; abre 6 bits à direita para o 2° byte

    push byte_arq                        ; lê o 2° byte (10xxxxxx)
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]           ; pega o 2° byte
    and rax, 00111111b                   ; mantém apenas os 6 bits de dados
    or rbx, rax                          ; junta com os bits do 1° byte
    shl rbx, 6                           ; abre 6 bits à direita para o 3° byte

    push byte_arq                        ; lê o 3° byte (10xxxxxx)
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]           ; pega o 3° byte
    and rax, 00111111b                   ; mantém apenas os 6 bits de dados
    or rbx, rax                          ; junta com os bits do 1° byte
    shl rbx, 6                           ; abre 6 bits à direita para o 2° byte

    push byte_arq                        ; lê o 4° byte (10xxxxxx)
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]           ; pega o 4° byte
    and rax, 00111111b                   ; mantém apenas os 6 bits de dados
    or rbx, rax                          ; junta com os bits do 1° byte

    mov [code_point], rbx                ; salva o code point completo
    jmp .proximo_caractere
    
.proximo_caractere:
    ; Converte o code_point e grava o resultado em buffer_hex.
    ; A função recebe (valor, buffer), então empilhamos os argumentos ao contrário.
    lea rax, [rel buffer_hex]
    push rax
    push qword [rel code_point]
    call gera_string_hexadecimal
    add rsp, 16

    lea rax, [rel buffer_hex]
    push rax
    push qword [rel descr_saida]
    call grava_string_arquivo
    add rsp, 16

    jmp loop_leitura

    jmp loop_leitura                     ; volta para ler o próximo caractere

.fim_leitura_arquivo:
    push qword [descr_entrada]           ; fecha arquivo de entrada
    call fecha_arquivo
    add rsp, 8

    push qword [descr_saida]             ; fecha arquivo de saída
    call fecha_arquivo
    add rsp, 8

    jmp fim_programa                     ; encerra o programa

;--------------------------------------------------------------------------
; função: escreve_string(char* buffer)
; objetivo: escreve na saida padrão (stdout) uma string terminada em null
; parametro (pilha): [rbp + 16] -> char* buffer (endereço da string)
; retorno: nenhum
;--------------------------------------------------------------------------
escreve_string: 
    push rbp                             ; salva o RBP antigo na pilha
    mov rbp, rsp                         ; fixa RBP como referencia desta função
    mov rsi, [rbp + 16]                  ; le da pilha o endereço da string (1° parametro)
    xor rdx, rdx                         ; zera o contador de tamanho (rdx = 0)

.loop_tamanho:
    cmp byte [rsi + rdx], 0              ; o byte atual é NUL (0)?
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
; objetivo: lê a entrada padrão (stdin) digitada pelo usuario
; parametro: [rbp + 16] -> char* buffer
;            [rbp + 24] -> int tam_max
; retorno: string digitada pelo usuario gravada no buffer
;          rax -> quantidade de caracteres lidos
;--------------------------------------------------------------------------
le_string:
    push rbp                             ; salva o RBP antigo na pilha
    mov rbp, rsp                         ; fixa RBP como referencia desta função
    mov rsi, [rbp + 16]                  ; le da pilha o endereço do buffer (1° parametro)
    mov rdx, [rbp + 24]                  ; le da pilha o tamanho maximo (2° parametro)
    dec rdx                              ; se o usuario digitar nos 256 bytes, libera o ultimo byte para colocar o nulo '\0'

    mov rax, 0                           ; syscall read
    mov rdi, 0                           ; descritor de arquivo 0 para stdin (entrada padrão/terminal)
    ; rsi já contem o endereço do buffer
    ; rdx já contem o valor do tamanho maximo
    syscall                              ; ler entrada - programa para aqui e aguarda a entrada do usuario

    cmp rax, 0                           ; verifica o resultado da leitura, se chegou ao fim(0) ou deu erro (<0)
    jl .fim_leitura                      ; se rax < 0 (erro)
    je .colocar_nulo                     ; se rax == 0, coloca o '\0' no inicio do buffer em caso de entrada vazia

    cmp byte [rsi + rax - 1], 10         ; o ultimo caractere lido é '\n' (ASCII 10)?
    jne .colocar_nulo                    ; se não for, coloca '\0' depois do ultimo byte
    dec rax                              ; se for, recua 1 posição para sobreescrever o '\n'  
  
.colocar_nulo:
    mov byte [rsi + rax], 0              ; substitui '\n' por '\0' ou encerra

.fim_leitura:
    mov rsp, rbp                         ; restaura o topo da pilha
    pop rbp                              ; restaura o RBP antigo
    ret                                  ; retorna para a proxima instrução depois do call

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
    mov rdi, [rbp + 16]                  ; nome do arquivo (1° parametro)
    mov rsi, [rbp + 24]                  ; modo de abertura (0 = leitura, 577 = escrita) (2° parametro)
    mov rdx, 438                         ; permissões (0666 em octal: rw-rw-rw-)
    syscall                              ; abre o arquivo e retorna o descritor em rax

    mov rsp, rbp                         ; restaura o topo da pilha
    pop rbp                              ; restaura o RBP antigo
    ret                                  ; retorna para a proxima instrução depois do call

;--------------------------------------------------------------------------
; função: le_byte_arquivo(int descritor_arquivo, char* byte_arq)
; objetivo: lê 1 byte de um arquivo aberto usando a syscall read
; parametro: [rbp + 16] -> int descritor_arquivo
;            [rbp + 24] -> char* byte_arq
; retorno: rax -> quantidade de bytes lidos (1 se leu, 0 se chegou ao fim/EOF)
;--------------------------------------------------------------------------
le_byte_arquivo:
    push rbp                             ; salva o RBP antigo na pilha
    mov rbp, rsp                         ; fixa RBP como referencia desta função
    mov rax, 0                           ; syscall: sys_read
    mov rdi, [rbp + 16]                  ; descritor do arquivo (1° parametro)
    mov rsi, [rbp + 24]                  ; endereço da variável byte_arq (2° parametro)
    mov rdx, 1                           ; quantidade de bytes que queremos ler (1)
    syscall                              ; lê 1 byte do arquivo e retorna a quantidade de bytes lidos em rax

    mov rsp, rbp                         ; restaura o topo da pilha
    pop rbp                              ; restaura o RBP antigo
    ret                                  ; retorna para a proxima instrução depois do call

;--------------------------------------------------------------------------
; função: fecha_arquivo(int descritor_arquivo)
; objetivo: fecha um arquivo aberto usando a syscall close
; parametro: [rbp + 16] -> int descritor_arquivo
; retorno: rax -> 0 em caso de sucesso
;--------------------------------------------------------------------------
fecha_arquivo:
    push rbp                             ; salva o RBP antigo na pilha
    mov rbp, rsp                         ; fixa RBP como referencia desta função

    mov rax, 3                           ; syscall: sys_close
    mov rdi, [rbp + 16]                  ; descritor do arquivo (1° parametro)
    syscall                              ; fecha o arquivo

    mov rsp, rbp                         ; restaura o topo da pilha
    pop rbp                              ; restaura o RBP antigo
    ret                                  ; retorna para a proxima instrução depois do call


    ; [x] TODO: solicitar e ler nome do arquivo de entrada
    ; [x] TODO: solicitar e ler nome do arquivo de saída
    ; [x] TODO: abrir arquivos usando abre_arquivo
    ; [x] TODO: loop de leitura byte a byte
    ; [x] TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; [x] TODO: combinar bits para reconstruir o code point
    ; [ ] TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; [x] TODO: fechar os arquivos e encerrar com sys_exit

fim_programa:
    ; exit(0) - Encerra o programa
    mov rax, 60                          ; syscall exit
    xor rdi, rdi                         ; codigo de saida 0
    syscall                              ; encerra o programa
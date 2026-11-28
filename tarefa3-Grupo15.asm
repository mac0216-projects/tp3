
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
  push msg_entrada                  ; empilha o endereço de msg_entrada
  call escreve_string               ; chama a subrotina
  add rsp, 8                        ; ao voltar, descarta msg_entrada da pilha

  push msg_saida                    ; empilha o endereço de msg_saida
  call escreve_string               ; chama a subrotina
  add rsp, 8                        ; ao voltar, descarta msg_saida da pilha


  jmp fim_programa                  ; encerra o programa

;--------------------------------------------------------------------------
; função: escreve_string(char* buffer)
; objetivo: escreve na saida padrão (stdout) uma string terminada em null
; paramentro (pilha): [rbp + 16] -> char* buffer (endereço da string)
; retorno: nenhum
;--------------------------------------------------------------------------
escreve_string: 
  push rbp                          ; salva o RBP antigo na pilha
  mov rbp, rsp                      ; fixa RBP como referencia desta função
  mov rsi, [rbp + 16]               ; le da pilha o entendeço da string (1° paramentro)
  xor rdx, rdx                      ; zera o contador de tamanho (rdx = 0)

.loop_tamanho:
  cmp byte [rsi + rdx], 0           ; o byre atual é NUL (0)?
  je .fim_loop                      ; se for 0, terminou o loop
  inc rdx                           ; se não for, rdx = rdx + 1
  jmp .loop_tamanho                 ; faça o loop novamente, testa o proximo byte

.fim_loop:
  cmp rdx, 0                        ; rdx > 0? a string tem pelo menos 1 caractere?
  jle .fim                          ; se rdx <= 0 (string vazia), não chama write
  mov rax, 1                        ; syscall write
  mov rdi, 1                        ; descritor de arquivo 1 para stdout (saida padrão/terminal) 
  ; rsi já contem o endereço do buffer
  ; rdx já contem o tamanho calculado (sem NUL)
  syscall                           ; imprime mensagem

.fim:
  mov rsp, rbp                      ; restaura o topo da pilha
  pop rbp                           ; restaura o RBP antigo
  ret                               ; retorna para a proxima instrução depois do call



    ; [ ] TODO: solicitar e ler nome do arquivo de entrada
    ; [ ] TODO: solicitar e ler nome do arquivo de saída
    ; [ ] TODO: abrir arquivos usando abre_arquivo
    ; [ ] TODO: loop de leitura byte a byte
    ; [ ] TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; [ ] TODO: combinar bits para reconstruir o code point
    ; [ ] TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; [ ] TODO: fechar os arquivos e encerrar com sys_exit

fim_programa:
  ; exit(0) - Encerra o programa
  mov rax, 60                       ; syscall exit
  xor rdi, rdi                      ; codigo de saida 0
  syscall                           ; encerra o programa


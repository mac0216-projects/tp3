global grava_string_arquivo, gera_string_hexadecimal

section .text

;Grava no arquivo a string que contém LF e termina em NUL. Grave o LF, mas não o NUL.
grava_string_arquivo: ;(int descritor_arquivo, char* buffer)


;Converte o valor para hexadecimal maiúsculo com prefixo 0x, acrescenta LF e termina a string com NUL
gera_string_hexadecimal: ;(int valor, char* buffer)
%: %.asm FORCE
	nasm -f elf64 $< -o $@.o && ld $@.o -o $@ && ./$@

.PHONY: FORCE clean
FORCE:

clean:
	rm -f *.o
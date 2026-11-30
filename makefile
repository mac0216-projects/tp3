BUILD_DIR := build/bin
TARGET := $(BUILD_DIR)/tarefa3-Grupo15.bin

SOURCES := tarefa3-Grupo15.asm $(wildcard src/*/*.asm)
VPATH := $(sort $(dir $(SOURCES)))
OBJECTS := $(addprefix $(BUILD_DIR)/,$(notdir $(SOURCES:.asm=.o)))

.PHONY: all run clean

#-------------------------------------------------------------------------------

all: $(TARGET)

$(TARGET): $(OBJECTS)
	ld -o $@ $^

$(BUILD_DIR)/%.o: %.asm
	mkdir -p $(BUILD_DIR)
	nasm -f elf64 $< -o $@

#-------------------------------------------------------------------------------

run: $(TARGET)
	./$(TARGET)

#-------------------------------------------------------------------------------

clean:
	rm -rf build

#-------------------------------------------------------------------------------

test: $(TARGET)
	bash src/test/test.sh
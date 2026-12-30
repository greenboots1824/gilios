NAME := GiliOS.bin

ASM := nasm
ASMFLAGS := -f bin

SRC_DIR := src
SOURCES := $(wildcard $(SRC_DIR)/*.asm)

$(NAME): $(SOURCES)
	$(ASM) $(ASMFLAGS) $^ -o $@

clean:
	rm -f $(NAME)

main: main.asm
	fasm ./main.asm && ld ./main.o && ./a.out ./sheet.bmp

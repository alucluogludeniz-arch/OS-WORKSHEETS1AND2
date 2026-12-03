all: task1 task1_2 task2_welcome task2_array task2_range

src/asm_io.o: src/asm_io.asm
	nasm -f elf src/asm_io.asm -o src/asm_io.o

src/driver.o: src/driver.c
	gcc -m32 -c src/driver.c -o src/driver.o

# task 1
src/task1.o: src/task1.asm
	nasm -f elf -i src/ src/task1.asm -o src/task1.o

task1: src/driver.o src/task1.o src/asm_io.o
	gcc -m32 -no-pie -z noexecstack src/driver.o src/task1.o src/asm_io.o -o task1

src/task1_2.o: src/task1_2.asm
	nasm -f elf -i src/ src/task1_2.asm -o src/task1_2.o

task1_2: src/driver.o src/task1_2.o src/asm_io.o
	gcc -m32 -no-pie -z noexecstack src/driver.o src/task1_2.o src/asm_io.o -o task1_2

# task 2
src/task2_welcome.o: src/task2_welcome.asm
	nasm -f elf -i src/ src/task2_welcome.asm -o src/task2_welcome.o

task2_welcome: src/driver.o src/task2_welcome.o src/asm_io.o
	gcc -m32 -no-pie -z noexecstack src/driver.o src/task2_welcome.o src/asm_io.o -o task2_welcome

src/task2_array.o: src/task2_array.asm
	nasm -f elf -i src/ src/task2_array.asm -o src/task2_array.o

task2_array: src/driver.o src/task2_array.o src/asm_io.o
	gcc -m32 -no-pie -z noexecstack src/driver.o src/task2_array.o src/asm_io.o -o task2_array

src/task2_range.o: src/task2_range.asm
	nasm -f elf -i src/ src/task2_range.asm -o src/task2_range.o

task2_range: src/driver.o src/task2_range.o src/asm_io.o
	gcc -m32 -no-pie -z noexecstack src/driver.o src/task2_range.o src/asm_io.o -o task2_range

# practice (not in all)
src/practice.o: src/practice.asm
	nasm -f elf -i src/ src/practice.asm -o src/practice.o

practice: src/driver.o src/practice.o src/asm_io.o
	gcc -m32 -no-pie -z noexecstack src/driver.o src/practice.o src/asm_io.o -o practice

clean:
	rm -f src/*.o task1 task1_2 task2_welcome task2_array task2_range practice

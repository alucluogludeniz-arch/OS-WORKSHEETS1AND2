# OS Worksheet 1 - Assembler

This is my repo for worksheet 1. All the programs are written in 32 bit NASM assembly. Every program has an `asm_main` function which gets called from `src/driver.c`, and I used the `asm_io` files from Blackboard for printing and reading input.

## Files

- `src/driver.c` - the C main that calls asm_main
- `src/asm_io.asm`, `src/asm_io.inc` - the io library from the course
- `src/task1.asm` - task 1, adds 15 and 6
- `src/task1_2.asm` - task 1, reads 2 numbers and adds them
- `src/task2_welcome.asm` - task 2, welcome message
- `src/task2_array.asm` - task 2, array sum
- `src/task2_range.asm` - task 2, sum of a range in the array
- `src/practice.asm` - just loop practice, not part of the tasks
- `Makefile` - task 3

## How to build

```
make          # builds all the programs
make clean    # deletes the .o files and programs
```

Then run one with e.g. `./task1`.

Each program needs 3 things linked together: the task .asm file, asm_io.asm and driver.c. nasm makes .o files from the .asm files, gcc makes driver.o, and then gcc links them all into the program. We need `-m32` because the code is 32 bit and the server is 64 bit. I also added `-no-pie` because without it the linker was giving a warning about "relocation in read-only section". On csctcloud there was another warning, "asm_io.o: missing .note.GNU-stack section implies executable stack", so I added `-z noexecstack`, which tells the linker the stack doesn't need to be executable.

---

## Task 1

### task1.asm

This is the program from slide 18. It adds two numbers that are already stored in memory (15 and 6) and prints the answer.

```nasm
mov eax, [integer1]   ; eax = 15
add eax, [integer2]   ; eax = 15 + 6
mov [result], eax
call print_int        ; prints eax
```

`integer1` on its own is the address of the variable, and `[integer1]` is the value inside it. You can only add in registers, so I load the first number into eax, add the second one and then print_int prints eax.

The `pusha` at the start and `popa` at the end save and restore the registers, so main gets its registers back how they were. Then `mov eax, 0` is the return value (0 means everything was ok) and `ret` goes back to main. The `ret` was cut off on the slide, and without it the program crashes.

![task1](screenshots/task1.png)

Tests:
- normal → 21 (correct)
- changed integer2 to 100 → 115 (correct)
- changed add to sub → 9 (correct)

### task1_2.asm

The program from slide 22. It asks for 2 numbers and prints "The sum of x and y is: z".

```nasm
mov eax, msg1         ; no brackets because print_string needs the address
call print_string
call read_int
mov [integer1], eax
```

The main thing I learned here is that print_string needs the **address** of the string (so no brackets), but print_int needs the **value** (so brackets). read_int puts the number you type into eax. The strings end with 0 so print_string knows where to stop.

![task1_2](screenshots/task1_2.png)

Tests:
- 5 and 7 → 12
- -3 and 10 → 7
- 0 and 0 → 0

All correct.

---

## Task 2

### Welcome message (task2_welcome.asm)

It asks for your name and how many times to print the welcome. If the number is more than 50 and less than 100, it prints "Welcome, name" that many times, otherwise it prints an error.

asm_io doesn't have a function to read a string, so I read the name one character at a time with read_char until enter (which is 10) and put each char into a buffer:

```nasm
read_name:
    call read_char
    cmp al, 10
    je name_done
    cmp edx, 31           ; dont go past 31 chars
    jge read_name
    mov [ebx], al
    inc ebx
    inc edx
    jmp read_name
```

The buffer is 32 bytes, so I added a counter in edx so it stops saving after 31 characters (the last byte is for the 0 at the end). Without this a really long name would write past the end of the buffer.

For the range check, the jumps have to be the opposite of the condition, because you jump to the error when it's NOT ok:

```nasm
cmp eax, 50
jle error     ; 50 or less
cmp eax, 100
jge error     ; 100 or more
```

Then there's a loop with ecx as the counter that prints the message count times.

![task2_welcome](screenshots/task2_welcome.png)

And with 100 it gives the error:

![task2_welcome error](screenshots/task2_welcome_error.png)

Tests:

| input | expected | got |
|---|---|---|
| 50 | error | error |
| 51 | 51 lines | 51 lines |
| 99 | 99 lines | 99 lines |
| 100 | error | error |
| 0 | error | error |
| -5 | error | error |
| a 42 letter name with 60 | name cut to 31 letters | worked, no crash |

I tested 50, 51, 99 and 100 because they are right on the edges, so they check I used jle/jge and not jl/jg. To count the 99 lines I used `./task2_welcome | grep -c Welcome` because counting them by hand would be easy to get wrong.

One problem I noticed: the name has to be read **before** the number. read_int leaves the enter key in the input, so if I read the number first, read_char gets that enter straight away and the name ends up empty.

### Array sum (task2_array.asm)

This makes an array of 100 ints with the values 1 to 100, adds them up and prints the total.

```nasm
mov eax, ecx
inc eax
mov [array + ecx*4], eax   ; *4 because each int is 4 bytes
```

The array is 100 ints in a row in memory. Each int is 4 bytes, so element i is at `array + i*4` (for example element 7 is at array+28). I kept the total in ebx and not eax because eax gets used for print_int.

![task2_array](screenshots/task2_array.png)

Test: 1+2+...+100 should be 100*101/2 = 5050, and it printed 5050.

### Range sum (task2_range.asm)

This is the same as the array program, but it asks for a start and end position and only adds the numbers in that range. If the range isn't valid it prints an error.

```nasm
; position 1 is index 0, so start from start-1
mov ebx, 0
mov ecx, [start]
dec ecx
```

The positions start at 1 but the array index starts at 0, so I have to take 1 off the start. It checks that start >= 1, end <= 100 and start <= end before adding anything.

![task2_range](screenshots/task2_range.png)

(the screenshot shows 1 to 10 giving 55, and 10 to 5 giving the error)

Tests:

| start, end | expected | got |
|---|---|---|
| 1, 100 | 5050 | 5050 |
| 1, 10 | 55 | 55 |
| 50, 50 | 50 | 50 |
| 100, 100 | 100 | 100 |
| 10, 5 | error | error |
| 0, 5 | error | error |
| 1, 101 | error | error |

The 50,50 and 100,100 tests are for checking I didn't get the index off by one. If I had forgotten the `dec ecx`, 50,50 would give 51.

---

## Task 3 - Makefile

The Makefile has a rule for every .o file and every program. A rule looks like this:

```make
task1: src/driver.o src/task1.o src/asm_io.o
	gcc -m32 -no-pie src/driver.o src/task1.o src/asm_io.o -o task1
```

The first part is the target (what gets made), after the colon are the files it needs, and the line underneath is the command (it has to start with a tab, not spaces). make only rebuilds something if one of the files it needs has changed, so if I only change task1.asm it doesn't build asm_io.o again.

I tested it by doing `make clean` and then `make`, and all the programs built (the task1 screenshot above shows the full make output on csctcloud). Running `make` a second time just says "Nothing to be done for 'all'".

---

## References

- Carter, P.A. (2019) *PC Assembly Language*. Available from Blackboard. (sections 2.2 and 2.3 for loops and conditionals)
- UFCFWK-15-2 week 8 lecture slides, Introduction to Assembler (slides 18 and 22 for task 1).
- GNU Make manual, https://www.gnu.org/software/make/manual/ (for the Makefile rules).

## Who I worked with / AI

I didn't work with anyone else. I used Claude (AI) to help me understand the assembly stuff (registers, brackets vs no brackets, cmp and the jumps, arrays) and to help with writing and fixing the task 2 programs and the Makefile. I ran all the tests myself.

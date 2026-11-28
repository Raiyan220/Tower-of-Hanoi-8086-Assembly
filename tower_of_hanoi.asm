.MODEL SMALL
.STACK 100H

DRAW_DISK MACRO count
LOCAL PRINT_LOOP, DONE_DRAW

    mov bx, count
    cmp bx, 0
    je DONE_DRAW

    mov di, 0

PRINT_LOOP:
    mov dl, '='
    mov ah, 2
    int 21h

    inc di
    cmp di, bx
    jne PRINT_LOOP

DONE_DRAW:
ENDM

PRINT_STR MACRO msg
    lea dx, msg
    mov ah, 9
    int 21h
ENDM

PRINT_NUM MACRO val
LOCAL ONE_DIGIT, DONE_PRINT

    mov ax, val
    cmp ax, 10
    jl ONE_DIGIT

    mov bl, 10
    div bl

    mov bh, ah

    mov dl, al
    add dl, 30h
    mov ah, 2
    int 21h

    mov dl, bh
    add dl, 30h
    mov ah, 2
    int 21h

    jmp DONE_PRINT

ONE_DIGIT:
    mov dl, al
    add dl, 30h
    mov ah, 2
    int 21h

DONE_PRINT:
ENDM

DRAW_STATE MACRO
LOCAL A_EMPTY, A_LOOP, A_DONE
LOCAL B_EMPTY, B_LOOP, B_DONE
LOCAL C_EMPTY, C_LOOP, C_DONE

    PRINT_STR crlf
    PRINT_STR center_space
    PRINT_STR line_text

    PRINT_STR center_space
    PRINT_STR move_text
    PRINT_NUM move_counter
    PRINT_STR slash_text
    PRINT_NUM total_moves
    PRINT_STR crlf
    PRINT_STR crlf

    PRINT_STR center_space
    PRINT_STR peg_a_text

    mov cx, TOP_A
    cmp cx, 0
    je A_EMPTY

    mov si, cx
    dec si
    add si, si

A_LOOP:
    PRINT_STR center_space

    mov bx, PEG_A[si]
    DRAW_DISK bx

    PRINT_STR disk_label
    mov ax, bx
    PRINT_NUM ax
    PRINT_STR crlf

    sub si, 2
    loop A_LOOP

    jmp A_DONE

A_EMPTY:
    PRINT_STR center_space
    PRINT_STR empty_text
    PRINT_STR crlf

A_DONE:
    PRINT_STR crlf

    PRINT_STR center_space
    PRINT_STR peg_b_text

    mov cx, TOP_B
    cmp cx, 0
    je B_EMPTY

    mov si, cx
    dec si
    add si, si

B_LOOP:
    PRINT_STR center_space

    mov bx, PEG_B[si]
    DRAW_DISK bx

    PRINT_STR disk_label
    mov ax, bx
    PRINT_NUM ax
    PRINT_STR crlf

    sub si, 2
    loop B_LOOP

    jmp B_DONE

B_EMPTY:
    PRINT_STR center_space
    PRINT_STR empty_text
    PRINT_STR crlf

B_DONE:
    PRINT_STR crlf

    PRINT_STR center_space
    PRINT_STR peg_c_text

    mov cx, TOP_C
    cmp cx, 0
    je C_EMPTY

    mov si, cx
    dec si
    add si, si

C_LOOP:
    PRINT_STR center_space

    mov bx, PEG_C[si]
    DRAW_DISK bx

    PRINT_STR disk_label
    mov ax, bx
    PRINT_NUM ax
    PRINT_STR crlf

    sub si, 2
    loop C_LOOP

    jmp C_DONE

C_EMPTY:
    PRINT_STR center_space
    PRINT_STR empty_text
    PRINT_STR crlf

C_DONE:
    PRINT_STR crlf

ENDM

.DATA

PEG_A dw 6 dup(0)
PEG_B dw 6 dup(0)
PEG_C dw 6 dup(0)

TOP_A dw 0
TOP_B dw 0
TOP_C dw 0

disk_num dw 0
total_moves dw 0
move_counter dw 0
move_rem db 0

SRC_ID db 0
DST_ID db 0
SRC_CH db ?
DST_CH db ?

moving_disk dw 0

HIST_DISK dw 63 dup(0)
HIST_SRC  dw 63 dup(0)
HIST_DST  dw 63 dup(0)

hist_index dw 0

crlf db 13,10,'$'

center_space db '                         $'

title_text db 13,10,'Tower of Hanoi-An Array-based Visualizer',13,10

           db '--------------------------------------------------------',13,10,'$'

prompt_text db 13,10,'Enter number of disks 1-6: $'
invalid_text db 13,10,'Invalid input. Enter only 1 to 6.$'

line_text db '--------------------------------------------------------',13,10,'$'
move_text db 'Move: $'
slash_text db ' / $'

peg_a_text db 'PEG A:',13,10,'$'
peg_b_text db 'PEG B:',13,10,'$'
peg_c_text db 'PEG C:',13,10,'$'

disk_label db '  Disk $'
empty_text db 'Empty$'

move_msg db 13,10,'Moving Disk $'
reverse_msg db 13,10,'Reversing Disk $'

from_msg db ' from $'
to_msg db ' to $'

history_msg db '  [Saved in history array]$'

done_text db 13,10,'Solved successfully!$'
history_done_text db 13,10,'Move history saved. Total records: $'

reverse_prompt db 13,10,'Press R to reverse playback, or any other key to exit: $'
reverse_start_text db 13,10,'Starting reverse playback...',13,10,'$'
reverse_done_text db 13,10,'Reverse playback complete. Back to initial state.$'

.CODE

MAIN PROC

    mov ax, @DATA
    mov ds, ax

    PRINT_STR title_text

    PRINT_STR prompt_text

    mov ah, 1
    int 21h

    mov ah, 0
    sub ax, 30h
    mov disk_num, ax

    cmp ax, 1
    jl BAD_INPUT

    cmp ax, 6
    jg BAD_INPUT

    mov cx, disk_num
    mov si, 0

INIT_A:
    mov bx, cx
    mov PEG_A[si], bx
    add si, 2
    loop INIT_A

    mov ax, disk_num
    mov TOP_A, ax
    mov TOP_B, 0
    mov TOP_C, 0

    mov ax, 1
    mov cx, disk_num

CALC_TOTAL:
    add ax, ax
    loop CALC_TOTAL

    dec ax
    mov total_moves, ax

    mov move_counter, 0

    DRAW_STATE

SOLVER_LOOP:

    mov ax, move_counter
    cmp ax, total_moves
    jge SOLVED

    mov ax, move_counter
    inc ax

    mov bl, 3
    div bl
    mov move_rem, ah

    mov ax, disk_num
    mov bl, 2
    div bl
    cmp ah, 1
    je ODD_CASE

EVEN_CASE:
    cmp move_rem, 1
    je SELECT_AB

    cmp move_rem, 2
    je SELECT_AC

    jmp SELECT_BC

ODD_CASE:
    cmp move_rem, 1
    je SELECT_AC

    cmp move_rem, 2
    je SELECT_AB

    jmp SELECT_BC

SELECT_AB:

    cmp TOP_A, 0
    je B_TO_A

    cmp TOP_B, 0
    je A_TO_B

    mov ax, TOP_A
    dec ax
    add ax, ax
    mov si, ax
    mov bx, PEG_A[si]

    mov ax, TOP_B
    dec ax
    add ax, ax
    mov si, ax
    mov dx, PEG_B[si]

    cmp bx, dx
    jl A_TO_B
    jmp B_TO_A

SELECT_AC:

    cmp TOP_A, 0
    je C_TO_A

    cmp TOP_C, 0
    je A_TO_C

    mov ax, TOP_A
    dec ax
    add ax, ax
    mov si, ax
    mov bx, PEG_A[si]

    mov ax, TOP_C
    dec ax
    add ax, ax
    mov si, ax
    mov dx, PEG_C[si]

    cmp bx, dx
    jl A_TO_C
    jmp C_TO_A

SELECT_BC:

    cmp TOP_B, 0
    je C_TO_B

    cmp TOP_C, 0
    je B_TO_C

    mov ax, TOP_B
    dec ax
    add ax, ax
    mov si, ax
    mov bx, PEG_B[si]

    mov ax, TOP_C
    dec ax
    add ax, ax
    mov si, ax
    mov dx, PEG_C[si]

    cmp bx, dx
    jl B_TO_C
    jmp C_TO_B

A_TO_B:
    mov SRC_ID, 1
    mov DST_ID, 2
    mov SRC_CH, 'A'
    mov DST_CH, 'B'
    jmp DO_MOVE

B_TO_A:
    mov SRC_ID, 2
    mov DST_ID, 1
    mov SRC_CH, 'B'
    mov DST_CH, 'A'
    jmp DO_MOVE

A_TO_C:
    mov SRC_ID, 1
    mov DST_ID, 3
    mov SRC_CH, 'A'
    mov DST_CH, 'C'
    jmp DO_MOVE

C_TO_A:
    mov SRC_ID, 3
    mov DST_ID, 1
    mov SRC_CH, 'C'
    mov DST_CH, 'A'
    jmp DO_MOVE

B_TO_C:
    mov SRC_ID, 2
    mov DST_ID, 3
    mov SRC_CH, 'B'
    mov DST_CH, 'C'
    jmp DO_MOVE

C_TO_B:
    mov SRC_ID, 3
    mov DST_ID, 2
    mov SRC_CH, 'C'
    mov DST_CH, 'B'
    jmp DO_MOVE

DO_MOVE:

    cmp SRC_ID, 1
    je GET_FROM_A

    cmp SRC_ID, 2
    je GET_FROM_B

    jmp GET_FROM_C

GET_FROM_A:
    mov ax, TOP_A
    dec ax
    add ax, ax
    mov si, ax
    mov bx, PEG_A[si]
    mov moving_disk, bx
    mov word ptr PEG_A[si], 0
    dec TOP_A
    jmp SAVE_HISTORY

GET_FROM_B:
    mov ax, TOP_B
    dec ax
    add ax, ax
    mov si, ax
    mov bx, PEG_B[si]
    mov moving_disk, bx
    mov word ptr PEG_B[si], 0
    dec TOP_B
    jmp SAVE_HISTORY

GET_FROM_C:
    mov ax, TOP_C
    dec ax
    add ax, ax
    mov si, ax
    mov bx, PEG_C[si]
    mov moving_disk, bx
    mov word ptr PEG_C[si], 0
    dec TOP_C

SAVE_HISTORY:

    mov si, move_counter
    add si, si

    mov ax, moving_disk
    mov HIST_DISK[si], ax

    mov ah, 0
    mov al, SRC_ID
    mov HIST_SRC[si], ax

    mov ah, 0
    mov al, DST_ID
    mov HIST_DST[si], ax

ADD_TO_DEST:

    PRINT_STR center_space
    PRINT_STR move_msg
    PRINT_NUM moving_disk

    PRINT_STR from_msg
    mov dl, SRC_CH
    mov ah, 2
    int 21h

    PRINT_STR to_msg
    mov dl, DST_CH
    mov ah, 2
    int 21h

    PRINT_STR history_msg
    PRINT_STR crlf

    cmp DST_ID, 1
    je ADD_TO_A

    cmp DST_ID, 2
    je ADD_TO_B

    jmp ADD_TO_C

ADD_TO_A:
    mov ax, TOP_A
    add ax, ax
    mov si, ax
    mov bx, moving_disk
    mov PEG_A[si], bx
    inc TOP_A
    jmp MOVE_DONE

ADD_TO_B:
    mov ax, TOP_B
    add ax, ax
    mov si, ax
    mov bx, moving_disk
    mov PEG_B[si], bx
    inc TOP_B
    jmp MOVE_DONE

ADD_TO_C:
    mov ax, TOP_C
    add ax, ax
    mov si, ax
    mov bx, moving_disk
    mov PEG_C[si], bx
    inc TOP_C

MOVE_DONE:
    inc move_counter

    DRAW_STATE

    jmp SOLVER_LOOP

SOLVED:
    PRINT_STR done_text

    PRINT_STR history_done_text
    PRINT_NUM move_counter
    PRINT_STR crlf

    PRINT_STR reverse_prompt

    mov ah, 1
    int 21h

    cmp al, 'R'
    je START_REVERSE

    cmp al, 'r'
    je START_REVERSE

    jmp EXIT_PROGRAM

START_REVERSE:

    PRINT_STR reverse_start_text

    mov ax, move_counter
    mov hist_index, ax

REVERSE_LOOP:

    cmp hist_index, 0
    je REVERSE_DONE

    dec hist_index

    mov si, hist_index
    add si, si

    mov ax, HIST_DISK[si]
    mov moving_disk, ax

    mov ax, HIST_DST[si]
    mov SRC_ID, al

    mov ax, HIST_SRC[si]
    mov DST_ID, al

    cmp SRC_ID, 1
    je REV_SRC_A

    cmp SRC_ID, 2
    je REV_SRC_B

    jmp REV_SRC_C

REV_SRC_A:
    mov SRC_CH, 'A'
    jmp SET_REV_DST

REV_SRC_B:
    mov SRC_CH, 'B'
    jmp SET_REV_DST

REV_SRC_C:
    mov SRC_CH, 'C'

SET_REV_DST:

    cmp DST_ID, 1
    je REV_DST_A

    cmp DST_ID, 2
    je REV_DST_B

    jmp REV_DST_C

REV_DST_A:
    mov DST_CH, 'A'
    jmp DO_REVERSE_MOVE

REV_DST_B:
    mov DST_CH, 'B'
    jmp DO_REVERSE_MOVE

REV_DST_C:
    mov DST_CH, 'C'

DO_REVERSE_MOVE:

    PRINT_STR center_space
    PRINT_STR reverse_msg
    PRINT_NUM moving_disk

    PRINT_STR from_msg
    mov dl, SRC_CH
    mov ah, 2
    int 21h

    PRINT_STR to_msg
    mov dl, DST_CH
    mov ah, 2
    int 21h

    PRINT_STR crlf

    cmp SRC_ID, 1
    je REV_GET_FROM_A

    cmp SRC_ID, 2
    je REV_GET_FROM_B

    jmp REV_GET_FROM_C

REV_GET_FROM_A:
    mov ax, TOP_A
    dec ax
    add ax, ax
    mov si, ax
    mov word ptr PEG_A[si], 0
    dec TOP_A
    jmp REV_ADD_TO_DEST

REV_GET_FROM_B:
    mov ax, TOP_B
    dec ax
    add ax, ax
    mov si, ax
    mov word ptr PEG_B[si], 0
    dec TOP_B
    jmp REV_ADD_TO_DEST

REV_GET_FROM_C:
    mov ax, TOP_C
    dec ax
    add ax, ax
    mov si, ax
    mov word ptr PEG_C[si], 0
    dec TOP_C

REV_ADD_TO_DEST:

    cmp DST_ID, 1
    je REV_ADD_TO_A

    cmp DST_ID, 2
    je REV_ADD_TO_B

    jmp REV_ADD_TO_C

REV_ADD_TO_A:
    mov ax, TOP_A
    add ax, ax
    mov si, ax
    mov bx, moving_disk
    mov PEG_A[si], bx
    inc TOP_A
    jmp REV_MOVE_DONE

REV_ADD_TO_B:
    mov ax, TOP_B
    add ax, ax
    mov si, ax
    mov bx, moving_disk
    mov PEG_B[si], bx
    inc TOP_B
    jmp REV_MOVE_DONE

REV_ADD_TO_C:
    mov ax, TOP_C
    add ax, ax
    mov si, ax
    mov bx, moving_disk
    mov PEG_C[si], bx
    inc TOP_C

REV_MOVE_DONE:

    dec move_counter

    DRAW_STATE

    jmp REVERSE_LOOP

REVERSE_DONE:

    PRINT_STR reverse_done_text
    jmp EXIT_PROGRAM

BAD_INPUT:
    PRINT_STR invalid_text

EXIT_PROGRAM:
    mov ax, 4C00H
    int 21h

MAIN ENDP

END MAIN

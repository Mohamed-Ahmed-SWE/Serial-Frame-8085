; CET221 Project 4: Serial Frame Visualiser (with even parity)
; Team A2 - Simulator: GNUSim8085
;
; Set these in memory BEFORE running:
;   8200H = byte to send          (test value: 41H, the letter A)
;   8201H = bit time, 0.1 s units (0AH = about 1 s at 3 MHz)
;
; Output port 00H:  D0 = serial line,  D7 = frame is being sent
; Log of the 11 values sent:  8210H - 821AH

        LXI SP, 9000H       ; stack for CALL and PUSH
        LXI H, 8210H        ; HL points to the log
        LDA 8200H           ; A = byte to send
        MOV B, A            ; B keeps the byte while we rotate it
        MVI C, 00H          ; C = number of 1 bits (for parity)
        MVI E, 08H          ; E = 8 data bits left

; ----- start bit (0) -----
        MVI A, 80H          ; D7 = 1, D0 = 0
        CALL send

; ----- 8 data bits, least significant bit first -----
next:   MOV A, B
        ANI 01H             ; keep only D0
        JZ  show
        INR C               ; the bit is 1, so count it
show:   ORI 80H             ; keep D7 lit
        CALL send
        MOV A, B
        RRC                 ; the next bit moves into D0
        MOV B, A
        DCR E
        JNZ next

; ----- even parity bit -----
        MOV A, C
        ANI 01H             ; 1 if the count of 1 bits is odd
        ORI 80H
        CALL send

; ----- stop bit (1) -----
        MVI A, 81H          ; D7 = 1, D0 = 1
        CALL send

; ----- end of frame -----
        MVI A, 00H
        OUT 00H             ; D7 off
        HLT

; ----- send: show A on the LEDs, log it, wait one bit time -----
send:   OUT 00H
        MOV M, A
        INX H
        CALL delay
        RET

; ----- delay: [8201H] x 0.1 s -----
delay:  PUSH B
        PUSH D
        LDA 8201H
        MOV B, A            ; B = number of 0.1 s units
        ORA A
        JNZ outer
        MVI B, 01H          ; a value of 0 is treated as 1
outer:  LXI D, 30D4H        ; 12500 loops x 24 T = 300000 T = 0.1 s
inner:  DCX D
        MOV A, D
        ORA E
        JNZ inner
        DCR B
        JNZ outer
        POP D
        POP B
        RET

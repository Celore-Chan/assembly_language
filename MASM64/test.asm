CODE    SEGMENT
        ASSUME  CS:CODE

        MAIN    PROC FAR
        PUSH    DS
        SUB     AX, AX
        PUSH    AX
START:
        MOV     AL, 182
        OUT     43H, AL
        MOV     AX, 4560
        OUT     42H, AL
        MOV     AL, AH
        OUT     42H, AL 
        IN      AL, 61H
        OR      AL, 00000011B
        OUT     61H, AL
        MOV     BX, 25
.PAUSE1:
        MOV     CX, 65535
.PAUSE2:
        DEC     CX
        JNE     .PAUSE2
        DEC     BX
        JNE     .PAUSE1
        IN      AL, 61H
        AND     AL, 11111100B
        OUT     61H, AL
        RET
        MAIN    ENDP

        CODE    ENDS

        END

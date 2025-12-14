DATA SEGMENT
    CR   EQU 0DH   ; 回车
    LF   EQU 0AH   ; 换行
    BLANK EQU 00H  ; 空白分隔符
DATA ENDS
;
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA
START:
    MOV AX, DATA
    MOV DS, AX
;
    MOV DL, 10H    ; 起始 ASCII 码
    MOV CX, 0FH    ; 行数 = 15 行（因为10H到FFH共240个字符，240/16=15行）
;
ROW_LOOP:
    MOV BH, 10H    ; 每行 16 列
;
COL_LOOP:
	; 显示字符
    MOV AH, 02H
    INT 21H
;
    DEC BH
    CMP BH, 0
    JE  NEXT_CHAR ; 如果是行末最后一个字符，不显示空白
;
    PUSH DX        ; 保存字符
    MOV DL, BLANK
    MOV AH, 02H
    INT 21H
    POP DX         ; 恢复字符
;
NEXT_CHAR:
    INC DL         ; 下一个 ASCII 字符
    CMP DL, 0      ; 如果 DL 变成 0，说明已经到 100H（溢出）
    JE  FINISH
    CMP BH,0
    JNE COL_LOOP   ; 继续本行的下一列
;
    ; 一行结束，显示回车换行
    PUSH DX
    MOV DL, CR
    MOV AH, 02H
    INT 21H
    MOV DL, LF
    MOV AH, 02H
    INT 21H
    POP DX
;
    LOOP ROW_LOOP   ; 继续下一行
;
FINISH:
    MOV AH, 4CH
    INT 21H
;
CODE ENDS
    END START
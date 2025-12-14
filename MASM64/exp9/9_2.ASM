DATA SEGMENT
    BUFFER   DB 102              ; 最大长度(100字符+回车)，DOS 0AH要求预留两个额外字节
    ACT_LEN  DB ?                ; 实际输入长度（不含回车）
    STRING   DB 102 DUP(?)       ; 存储输入字符串
    CRLF     DB 0DH, 0AH, '$'    ; 回车换行符
    COUNTER  DW 4 DUP(0)         ; 存放四类字符的计数器（小写、大写、数字、其他），每个占2字节
DATA ENDS
;
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA
START:
    MOV AX, DATA
    MOV DS, AX
;
    ; 使用0AH功能输入字符串
    LEA DX, BUFFER
    MOV AH, 0AH
    INT 21H
;
    ; 输出换行
    LEA DX, CRLF
    MOV AH, 09H
    INT 21H
;
    ; 初始化COUNTER数组为0
    MOV SI, OFFSET COUNTER
    MOV CX, 4
INIT_LOOP:
    MOV WORD PTR [SI], 0
    ADD SI, 2
    LOOP INIT_LOOP
;
    ; 获取实际输入长度并遍历
    MOV CL, ACT_LEN
    MOV CH, 0
    JCXZ DONE              ; 如果长度为0，直接结束
;
    LEA SI, STRING         ; SI指向字符串开始
COUNT_LOOP:
    MOV AL, [SI]
    INC SI
;
    ; 判断小写字母 'a'..'z'
    CMP AL, 'a'
    JB  NOT_LOWER
    CMP AL, 'z'
    JA  NOT_LOWER
    ; 是小写字母
    MOV BX, 0              ; COUNTER[0] = 小写字母计数
    JMP INC_COUNTER
;
NOT_LOWER:
    ; 判断大写字母 'A'..'Z'
    CMP AL, 'A'
    JB  NOT_UPPER
    CMP AL, 'Z'
    JA  NOT_UPPER
    ; 是大写字母
    MOV BX, 2              ; COUNTER[1]（每个元素2字节，索引1 → 偏移2）
    JMP INC_COUNTER
;
NOT_UPPER:
    ; 判断数字 '0'..'9'
    CMP AL, '0'
    JB  IS_OTHER
    CMP AL, '9'
    JA  IS_OTHER
    ; 是数字
    MOV BX, 4              ; COUNTER[2]（偏移4）
    JMP INC_COUNTER
;
IS_OTHER:
    ; 其他字符
    MOV BX, 6              ; COUNTER[3]（偏移6）
;
INC_COUNTER:
    ; BX中是偏移量，增加对应计数器的值
    ADD COUNTER[BX], 1
;
NEXT_CHAR:
    LOOP COUNT_LOOP
;
DONE:
    ; 程序结束，返回DOS
    MOV AH, 4CH
    INT 21H
;
CODE ENDS
    END START
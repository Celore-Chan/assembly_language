DATA SEGMENT
    BUFFER    DB 82               ; 缓冲区最大长度（含回车）
    ACT_LEN   DB ?                ; 实际输入字符数（不含回车）
    STRING    DB 82 DUP(?)        ; 存储输入的字符串
    CRLF      DB 0DH, 0AH, '$'    ; 回车换行
    letter    DB 0                ; 字母计数
    digit     DB 0                ; 数字计数
    other     DB 0                ; 其他字符计数
DATA ENDS
;
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA
START:
    MOV AX, DATA
    MOV DS, AX
;
    ; 使用 0AH 功能输入字符串
    LEA DX, BUFFER
    MOV AH, 0AH
    INT 21H
;
    ; 输出换行
    LEA DX, CRLF
    MOV AH, 09H
    INT 21H
;
    ; 初始化计数器
    MOV letter, 0
    MOV digit, 0
    MOV other, 0
;
    ; 获取实际输入长度
    MOV CL, ACT_LEN
    MOV CH, 0
    JCXZ DONE        ; 如果没有输入字符，直接结束
;
    ; 遍历字符串进行分类计数
    LEA SI, STRING
COUNT_LOOP:
    MOV AL, [SI]
    INC SI
;
    ; 判断是否是字母 A-Z 或 a-z
    CMP AL, 'A'
    JB  NOT_ALPHA_UPPER
    CMP AL, 'Z'
    JBE IS_LETTER
NOT_ALPHA_UPPER:
    CMP AL, 'a'
    JB  NOT_ALPHA_LOWER
    CMP AL, 'z'
    JA  NOT_ALPHA_LOWER
IS_LETTER:
    INC letter
    JMP NEXT_CHAR
;
NOT_ALPHA_LOWER:
    ; 判断是否是数字 0-9
    CMP AL, '0'
    JB  IS_OTHER
    CMP AL, '9'
    JA  IS_OTHER
IS_DIGIT:
    INC digit
    JMP NEXT_CHAR
;
IS_OTHER:
    INC other
;
NEXT_CHAR:
    LOOP COUNT_LOOP
;
DONE:
    ; 程序结束，返回 DOS
    MOV AH, 4CH
    INT 21H
;
CODE ENDS
    END START
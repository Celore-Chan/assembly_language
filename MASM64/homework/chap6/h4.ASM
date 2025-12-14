DATA    SEGMENT
ARRAY   DW      -123, 456, 789, -321, 654, 987, -111, 222, -333, 444, 555, -666, 777  ; 13个16位补码数
COUNT   DW      13      ; 数组元素个数
AVG     DW      ?       ; 平均值
BELOW   DW      ?       ; 小于平均值的个数
DATA    ENDS

CODE    SEGMENT
        ASSUME  CS:CODE, DS:DATA

MAIN    PROC    FAR
START:
        ; 设置数据段
        MOV     AX, DATA
        MOV     DS, AX
        
        ; 计算数组元素总和
        CALL    CALC_SUM_AVG
        
        ; 计算小于平均值的个数
        CALL    COUNT_BELOW_AVG
        
        ; 此时AX中为平均值，BX中为小于平均值的个数
        
        ; 保存结果
        MOV     AVG, AX
        MOV     BELOW, BX
        
        ; 程序结束，返回DOS
        MOV     AH, 4CH
        INT     21H
MAIN    ENDP

; 子程序：计算数组元素总和和平均值
; 输出：AX = 平均值
CALC_SUM_AVG PROC
        PUSH    CX
        PUSH    DX
        PUSH    SI
        
        XOR     AX, AX      ; 清空AX，用于累加和
        XOR     DX, DX      ; 清空DX，用于扩展精度
        MOV     CX, COUNT   ; 循环次数
        LEA     SI, ARRAY   ; 数组首地址
        
SUM_LOOP:
        ADD     AX, [SI]    ; 加上当前元素
        ADC     DX, 0       ; 处理进位
        ADD     SI, 2       ; 指向下一个字元素
        LOOP    SUM_LOOP
        
        ; 现在DX:AX中是总和，需要除以元素个数
        MOV     CX, COUNT
        IDIV    CX          ; DX:AX / CX，商在AX，余数在DX
        
        ; 处理四舍五入
        CMP     DX, 0       ; 检查余数
        JGE     CHECK_ROUND
        NEG     DX          ; 如果余数为负，取绝对值
        
CHECK_ROUND:
        SHL     DX, 1       ; 余数 × 2
        CMP     DX, COUNT   ; 比较 2×余数 和 除数
        JL      NO_ROUND    ; 如果 2×余数 < 除数，不四舍五入
        CMP     WORD PTR [ARRAY], 0  ; 检查第一个数的符号
        JGE     ROUND_UP    ; 如果第一个数非负，向上取整
        DEC     AX          ; 如果第一个数为负，向下取整
        JMP     NO_ROUND
        
ROUND_UP:
        INC     AX          ; 向上取整
        
NO_ROUND:
        POP     SI
        POP     DX
        POP     CX
        RET
CALC_SUM_AVG ENDP

; 子程序：计算小于平均值的元素个数
; 输入：AX = 平均值
; 输出：BX = 小于平均值的个数
COUNT_BELOW_AVG PROC
        PUSH    CX
        PUSH    SI
        PUSH    AX          ; 保存平均值
        
        XOR     BX, BX      ; BX清零，用于计数
        MOV     CX, COUNT   ; 循环次数
        LEA     SI, ARRAY   ; 数组首地址
        MOV     DX, AX      ; DX保存平均值
        
COUNT_LOOP:
        MOV     AX, [SI]    ; 取当前数组元素
        CMP     AX, DX      ; 与平均值比较
        JGE     NOT_BELOW   ; 如果大于等于平均值，跳过
        
        INC     BX          ; 小于平均值，计数加1
        
NOT_BELOW:
        ADD     SI, 2       ; 指向下一个元素
        LOOP    COUNT_LOOP
        
        POP     AX          ; 恢复平均值到AX
        POP     SI
        POP     CX
        RET
COUNT_BELOW_AVG ENDP

CODE    ENDS
        END     START
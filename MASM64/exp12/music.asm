; ============================================
; 两只老虎演奏程序
; ============================================

STACK SEGMENT PARA STACK 'STACK'
    DB 256 DUP(0)      ; 256字节栈空间
STACK ENDS

DATA SEGMENT PARA 'DATA'
    ; 频率表（Hz）：中音C调音符对应值
    ; 计算公式：1193180 Hz / 频率值 = 定时器计数值
    FREQ_C    DW 9121  ; 262 Hz (Do)
    FREQ_D    DW 8126  ; 294 Hz (Re)
    FREQ_E    DW 7239  ; 330 Hz (Mi)
    FREQ_G    DW 6087  ; 392 Hz (Sol)
    FREQ_A    DW 5423  ; 440 Hz (La)
    
    ; 乐曲数据：每个音符占2字节（频率偏移，时值）
    ; 时值单位：约55ms * 时值
    MUSIC     DW OFFSET FREQ_C, 8     ; Do
              DW OFFSET FREQ_D, 8     ; Re
              DW OFFSET FREQ_E, 8     ; Mi
              DW OFFSET FREQ_C, 8     ; Do
              
              DW OFFSET FREQ_C, 8     ; Do
              DW OFFSET FREQ_D, 8     ; Re
              DW OFFSET FREQ_E, 8     ; Mi
              DW OFFSET FREQ_C, 8     ; Do
              
              DW OFFSET FREQ_E, 6     ; Mi
              DW OFFSET FREQ_G, 6     ; Sol
              DW OFFSET FREQ_E, 4     ; Mi
              DW OFFSET FREQ_G, 4     ; Sol
              DW OFFSET FREQ_A, 16    ; La（延长）
              
              DW OFFSET FREQ_E, 6     ; Mi
              DW OFFSET FREQ_G, 6     ; Sol
              DW OFFSET FREQ_E, 4     ; Mi
              DW OFFSET FREQ_G, 4     ; Sol
              DW OFFSET FREQ_A, 16    ; La
              
              DW 0, 4                ; 休止符（停顿）
              DW OFFSET FREQ_A, 4     ; La
              DW OFFSET FREQ_G, 4     ; Sol
              DW OFFSET FREQ_E, 4     ; Mi
              DW OFFSET FREQ_C, 4     ; Do
              
              DW OFFSET FREQ_A, 4     ; La
              DW OFFSET FREQ_G, 4     ; Sol
              DW OFFSET FREQ_E, 4     ; Mi
              DW OFFSET FREQ_C, 4     ; Do
              
              DW OFFSET FREQ_C, 8     ; Do（低音）
              DW OFFSET FREQ_G, 8     ; Sol
              DW OFFSET FREQ_C, 16    ; Do（结束音）
              DW 0, 0                ; 结束标志
    
    MSG_TITLE DB 'Playing "Two Tigers" (Two Little Tigers)...$'
    MSG_DONE  DB 13, 10, 'Music finished! Press any key to exit.$'
    NOTE_COUNT EQU 37                ; 总音符数
    
DATA ENDS

CODE SEGMENT PARA 'CODE'
    ASSUME CS:CODE, DS:DATA, SS:STACK

MAIN PROC FAR
    ; 初始化段寄存器
    MOV AX, DATA
    MOV DS, AX
    
    ; 显示标题
    MOV AH, 09H
    LEA DX, MSG_TITLE
    INT 21H
    
    ; 初始化扬声器
    CALL INIT_SPEAKER
    
    ; 演奏音乐
    LEA SI, MUSIC            ; SI指向乐曲数据
PLAY_LOOP:
    MOV BX, [SI]            ; 获取频率指针
    OR BX, BX               ; 检查是否为0（休止符或结束）
    JZ CHECK_END
    
    ; 播放音符
    MOV DI, [SI+2]          ; 获取时值
    MOV AX, [BX]           ; 获取频率值
    CALL PLAY_NOTE
    
    ADD SI, 4               ; 指向下一个音符
    JMP PLAY_LOOP
    
CHECK_END:
    ; 检查是否真的结束（时值也为0）
    CMP WORD PTR [SI+2], 0
    JE MUSIC_END
    
    ; 处理休止符
    MOV DI, [SI+2]          ; 获取休止时长
    CALL SILENCE
    ADD SI, 4
    JMP PLAY_LOOP

MUSIC_END:
    ; 关闭扬声器
    CALL SPEAKER_OFF
    
    ; 显示完成信息
    MOV AH, 09H
    LEA DX, MSG_DONE
    INT 21H
    
    ; 等待按键
    MOV AH, 07H
    INT 21H
    
    ; 返回DOS
    MOV AX, 4C00H
    INT 21H
MAIN ENDP

; ============================================
; 初始化扬声器
; ============================================
INIT_SPEAKER PROC NEAR
    ; 设置定时器通道2为方波发生器
    MOV AL, 0B6H            ; 控制字：通道2，方式3
    OUT 43H, AL             ; 写入定时器控制寄存器
    RET
INIT_SPEAKER ENDP

; ============================================
; 播放音符
; 输入：BX = 频率计数值，DI = 时值（单位：约55ms）
; ============================================
PLAY_NOTE PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    ; 设置频率
    OUT 42H, AL             ; 写入低字节
    MOV AL,AH
    OUT 42H, AL             ; 写入高字节
    
    ; 打开扬声器
    IN AL, 61H              ; 读取PPI端口B
    OR AL, 00000011B        ; 打开定时器通道2和扬声器
    OUT 61H, AL
    
    ; 保持音符时长
    CALL DELAY
    
    ; 关闭扬声器
    CALL SPEAKER_OFF
    
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PLAY_NOTE ENDP

; ============================================
; 静音（休止符）
; 输入：DI = 时值
; ============================================
SILENCE PROC NEAR
    PUSH DI
    CALL DELAY
    POP DI
    RET
SILENCE ENDP

; ============================================
; 延时子程序
; 输入：DI = 延时单位数（1单位 ≈ 55ms）
; ============================================
DELAY PROC NEAR
    PUSH AX
    PUSH CX
    PUSH DX
    
    ; 使用BIOS时间服务（INT 1AH）
    MOV AH, 00H
    INT 1AH                 ; 读取时钟计数
    MOV CX, DX              ; CX:DX = 当前计数
    MOV AX, 91              ; 约55ms * 91 = 5秒（最大延时）
    CMP DI, AX
    JB DELAY_SET
    MOV DI, AX
    
DELAY_SET:
    ; 计算目标计数 = 当前计数 + DI
    MOV AX, DI
    MOV DI, DX
    ADD DI, AX
    
DELAY_WAIT:
    MOV AH, 00H
    INT 1AH                 ; 再次读取时钟计数
    CMP DX, DI
    JB DELAY_WAIT
    
    POP DX
    POP CX
    POP AX
    RET
DELAY ENDP

; ============================================
; 关闭扬声器
; ============================================
SPEAKER_OFF PROC NEAR
    PUSH AX
    IN AL, 61H
    AND AL, 11111100B       ; 关闭定时器通道2和扬声器
    OUT 61H, AL
    POP AX
    RET
SPEAKER_OFF ENDP

CODE ENDS
    END MAIN
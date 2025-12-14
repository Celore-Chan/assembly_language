; ============================================================
; 电话簿管理系统 - MASM/TASM汇编程序
; ============================================================

data segment
    MAX_ENTRIES    equ 10           ; 最大条目数
    NAME_LENGTH    equ 20           ; 姓名长度
    PHONE_LENGTH   equ 8            ; 电话号码长度
    ENTRY_SIZE     equ 28           ; 每条记录大小 (20+8)
;
    ; 提示信息
    msg_input_name     db 0dh, 0ah, 'Input name: $'
    msg_input_phone    db 0dh, 0ah, 'Input a telephone number: $'
    msg_search_prompt  db 0dh, 0ah, 'Do you want a telephone number? (Y/N): $'
    msg_name_query     db 0dh, 0ah, 'name? $'
    msg_header         db 0dh, 0ah, 'name                 tel.', 0dh, 0ah, '$'
    msg_separator      db '    $'
    msg_full           db 0dh, 0ah, 'Phone book is full!', 0dh, 0ah, '$'
    msg_not_found      db 0dh, 0ah, 'Name not found!', 0dh, 0ah, '$'
    msg_sorted         db 0dh, 0ah, 'Phone book sorted.', 0dh, 0ah, '$'
    msg_newline        db 0dh, 0ah, '$'
;
    ; 数据缓冲区
    input_buffer       db 30        ; 最大长度
    input_len          db ?         ; 实际长度
    input_data         db 30 dup(?) ; 实际数据
    current_name       db NAME_LENGTH dup(' '), '$'
    current_phone      db PHONE_LENGTH dup(' '), '$'
    search_name        db NAME_LENGTH dup(' '), '$'
;
    ; 电话簿表 - 最多10个条目
    tel_tab            db MAX_ENTRIES * ENTRY_SIZE dup(?)
;
    ; 计数器
    entry_count        db 0         ; 当前条目数
    temp_buffer        db ENTRY_SIZE dup(?)   ; 临时交换缓冲区
data ends
;
stack segment para stack 'stack'
    db 100 dup(?)      ; 堆栈空间
stack ends
;
code segment
    assume cs:code, ds:data, ss:stack
;
; ============================================================
; 主程序
; ============================================================
main proc far
start:
    ; 初始化段寄存器
    mov ax, data
    mov ds, ax
    mov es, ax
;
main_loop:
    ; 显示程序标题
    mov dx, offset msg_input_name
    call display_string
;
    ; 输入姓名
    call input_name
    jc  exit_program       ; 如果输入为空，退出
;
    ; 存储姓名到当前缓冲区
    call stor_name
;
    ; 输入电话号码
    mov dx, offset msg_input_phone
    call display_string
    call inphone
;
    ; 检查电话簿是否已满
    mov al, entry_count
    cmp al, MAX_ENTRIES
    jge phonebook_full
;
    ; 将当前记录添加到电话簿
    call add_to_phonebook
;
    ; 对电话簿排序
    cmp entry_count, 1
    jle skip_sort          ; 只有一个条目不需要排序
    call name_sort
    mov dx, offset msg_sorted
    call display_string
;
skip_sort:
    jmp check_search
;
phonebook_full:
    mov dx, offset msg_full
    call display_string
    jmp check_search
;
check_search:
    ; 询问是否需要查找电话号码
search_prompt:
    mov dx, offset msg_search_prompt
    call display_string
;
    ; 获取用户输入 (Y/N)
    mov ah, 01h
    int 21h
;
    cmp al, 'Y'
    je  do_search
    cmp al, 'y'
    je  do_search
;
    cmp al, 'N'
    je  main_loop_clear
    cmp al, 'n'
    je  main_loop_clear
;
    ; 无效输入，重新询问
    jmp search_prompt
;
main_loop_clear:
    mov dx, offset msg_newline
    call display_string
    jmp main_loop
;
do_search:
    ; 查找电话号码
    call search_procedure
    jmp check_search

exit_program:
    ; 退出程序
    mov ah, 4ch
    int 21h
main endp
;
; ============================================================
; 显示字符串 (以$结尾)
; ============================================================
display_string proc near
    mov ah, 09h
    int 21h
    ret
display_string endp
;
; ============================================================
; INPUT_NAME: 输入姓名子程序
; 输入: 无
; 输出: CF=1 如果输入为空 (仅回车)
; 修正版本：正确使用英文引号
; ============================================================
input_name proc near
    ; 设置输入缓冲区
    mov dx, offset input_buffer
    mov ah, 0ah
    int 21h
;
    ; 显示换行
    mov dx, offset msg_newline
    call display_string
;
    ; 检查是否直接按了回车
    mov si, offset input_len
    mov cl, [si]
    cmp cl, 0
    je  empty_input
;
    ; 在字符串末尾添加'$'（使用英文单引号）
    mov bx, cx
    mov input_data[bx], '$'
;
    ; 清除进位标志 (有输入)
    clc
    ret
;
empty_input:
    ; 设置进位标志 (无输入)
    stc
    ret
input_name endp
;
; ============================================================
; STOR_NAME: 将输入缓冲区中的姓名存储到当前姓名缓冲区
; ============================================================
stor_name proc near
    ; 清空当前姓名缓冲区
    mov cx, NAME_LENGTH
    mov di, offset current_name
    mov al, ' '
    cld
    rep stosb
;
    ; 复制姓名
    mov si, offset input_data
    mov di, offset current_name
    mov cl, input_len      ; 实际输入的字符数
    mov ch, 0
    jcxz stor_name_end     ; 如果长度为0，直接结束
;
    cld
    rep movsb
;
stor_name_end:
    ret
stor_name endp
;
; ============================================================
; INPHONE: 输入电话号码
; ============================================================
inphone proc near
    ; 清空当前电话缓冲区
    mov cx, PHONE_LENGTH
    mov di, offset current_phone
    mov al, ' '
    cld
    rep stosb
;
    ; 获取电话号码输入
    mov dx, offset input_buffer
    mov ah, 0ah
    int 21h
;
    ; 显示换行
    mov dx, offset msg_newline
    call display_string
;
    ; 复制电话号码
    mov si, offset input_data
    mov di, offset current_phone
    mov cl, input_len      ; 实际输入的字符数
    cmp cl, PHONE_LENGTH
    jbe copy_phone
    mov cl, PHONE_LENGTH          ; 最多复制8个字符
;
copy_phone:
    mov ch, 0
    jcxz inphone_end      ; 如果长度为0，直接结束
;
    cld
    rep movsb
;
inphone_end:
    ret
inphone endp
;
; ============================================================
; ADD_TO_PHONEBOOK: 将当前记录添加到电话簿
; ============================================================
add_to_phonebook proc near
    ; 计算目标位置: tel_tab + entry_count * ENTRY_SIZE
    xor ax, ax
    mov al, entry_count
    mov bl, ENTRY_SIZE
    mul bl
    mov di, offset tel_tab
    add di, ax
;
    ; 复制姓名
    mov si, offset current_name
    mov cx, NAME_LENGTH
    cld
    rep movsb
;
    ; 复制电话号码
    mov si, offset current_phone
    mov cx, PHONE_LENGTH
    cld
    rep movsb
;
    ; 增加条目计数
    inc entry_count
;
    ret
add_to_phonebook endp
;
; ============================================================
; NAME_SORT: 按姓名对电话簿进行排序 (冒泡排序)
; ============================================================
name_sort proc near
    mov al, entry_count
    dec al
    jle sort_done                 ; 如果条目数<=1，不需要排序
    mov bl, al                    ; 外层循环计数器
;
outer_loop:
    mov bh, 0                     ; 交换标志
    mov si, offset tel_tab
    mov cl, bl                    ; 内层循环计数器
;
inner_loop:
    ; 比较当前条目和下一个条目的姓名
    push si
    mov di, si
    add di, ENTRY_SIZE            ; 下一个条目
    call compare_names
    pop si
;
    jbe no_swap                  ; 如果顺序正确，不交换
;
    ; 交换两个条目
    push si
    mov di, si
    add di, ENTRY_SIZE
    call swap_entries
    pop si
    mov bh, 1                     ; 设置交换标志
;
no_swap:
    add si, ENTRY_SIZE           ; 移动到下一个条目
    dec cl
    jnz inner_loop
;
    ; 检查是否发生交换
    cmp bh, 0
    je sort_done                 ; 没有交换，排序完成
;
    dec bl
    jnz outer_loop
;
sort_done:
    ret
name_sort endp
;
; ============================================================
; COMPARE_NAMES: 比较两个姓名
; 输入: SI=姓名1, DI=姓名2
; 输出: CF=1 如果姓名1>姓名2 (需要交换)
; ============================================================
compare_names proc near
    push cx
    mov cx, NAME_LENGTH
;
compare_loop:
    mov al, [si]
    mov ah, [di]
    cmp al, ah
    ja  need_swap               ; 大于
    jb  no_swap_cmp             ; 小于
    inc si
    inc di
    loop compare_loop
;
    ; 完全相等
    clc
    jmp compare_done
;
need_swap:
    stc
    jmp compare_done
;
no_swap_cmp:
    clc
;
compare_done:
    pop cx
    ret
compare_names endp
;
; ============================================================
; SWAP_ENTRIES: 交换两个电话簿条目
; 输入: SI=条目1, DI=条目2
; ============================================================
swap_entries proc near
    push cx
    push si
    push di
;
    ; 保存条目1到临时缓冲区
    mov cx, ENTRY_SIZE
    lea di, temp_buffer
    cld
    rep movsb
;
    ; 复制条目2到条目1
    pop di                        ; DI现在指向条目2
    pop si                        ; SI指向条目1
    push si
    push di
;
    mov cx, ENTRY_SIZE
    cld
    rep movsb
;
    ; 复制临时缓冲区到条目2
    lea si, temp_buffer
    pop di                        ; DI指向条目2
    mov cx, ENTRY_SIZE
    cld
    rep movsb
;
    pop si
    pop cx
    ret
swap_entries endp
;
; ============================================================
; 查找过程
; ============================================================
search_procedure proc near
    ; 询问要查找的姓名
    mov dx, offset msg_name_query
    call display_string
;
    ; 输入要查找的姓名
    call input_name
    jc  search_exit              ; 如果输入为空，退出查找
;
    ; 存储要查找的姓名
    call stor_search_name
;
    ; 在电话簿中查找
    call name_search
    jc  not_found_msg
;
    ; 显示结果
    call printline
    jmp search_exit
;
not_found_msg:
    mov dx, offset msg_not_found
    call display_string
;
search_exit:
    ret
search_procedure endp
;
; ============================================================
; STOR_SEARCH_NAME: 存储要查找的姓名
; ============================================================
stor_search_name proc near
    ; 清空查找姓名缓冲区
    mov cx, NAME_LENGTH
    mov di, offset search_name
    mov al, ' '
    cld
    rep stosb
;
    ; 复制姓名
    mov si, offset input_data
    mov di, offset search_name
    mov cl, input_len
    mov ch, 0
    jcxz stor_search_end      ; 如果长度为0，直接结束
;
    cld
    rep movsb
;
stor_search_end:
    ret
stor_search_name endp
;
; ============================================================
; NAME_SEARCH: 在电话簿中查找姓名
; 输入: search_name 包含要查找的姓名
; 输出: SI指向找到的条目，或CF=1如果未找到
; ============================================================
name_search proc near
    mov cl, entry_count
    mov ch, 0
    jcxz search_not_found     ; 如果电话簿为空，直接返回未找到
;
    mov si, offset tel_tab
;
search_loop:
    push cx
    push si
;
    ; 比较姓名
    mov di, offset search_name
    mov cx, NAME_LENGTH
;
compare_search_loop:
    mov al, [si]
    mov ah, [di]
    cmp al, ah
    jne not_match
;
    inc si
    inc di
    loop compare_search_loop
;
    ; 找到匹配
    pop si                       ; 恢复SI指向找到的条目
    pop cx
    clc                          ; 清除进位标志 (找到)
    ret
;
not_match:
    pop si
    add si, ENTRY_SIZE          ; 移动到下一个条目
    pop cx
    dec cl
    jnz search_loop
;
search_not_found:
    ; 未找到
    stc                          ; 设置进位标志 (未找到)
    ret
name_search endp
;
; ============================================================
; PRINTLINE: 显示姓名和电话号码
; ============================================================
printline proc near
    ; 显示表头
    mov dx, offset msg_header
    call display_string
;
    ; 显示姓名
    mov cx, NAME_LENGTH
    mov di, si
;
display_name:
    mov dl, [di]
    mov ah, 02h
    int 21h
    inc di
    loop display_name
;
    ; 显示分隔符
    mov dx, offset msg_separator
    call display_string
;
    ; 显示电话号码
    mov si, di                   ; SI现在指向电话号码
    mov cx, PHONE_LENGTH
;
display_phone:
    mov dl, [si]
    mov ah, 02h
    int 21h
    inc si
    loop display_phone
;
    ; 换行
    mov dx, offset msg_newline
    call display_string
;
    ret
printline endp
;
; ============================================================
; 程序结束
; ============================================================
code ends
end start
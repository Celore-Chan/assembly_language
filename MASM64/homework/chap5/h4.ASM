TITLE COMPARE--COMPARE 3 ELEMENTS
;*************************************************************
DATA	SEGMENT	PARA	'DATA'
ARRAY	DW		1235H,1234H,1233H	;SAMPLE
DATA	ENDS
;*************************************************************
CODE	SEGMENT	PARA	'CODE'
		ASSUME CS:CODE,DS:DATA
MAIN	PROC	FAR
PUSH	DS
SUB		AX,AX
PUSH	AX
;
MOV		AX,DATA
MOV		DS,AX
;		COMPARE PROCESS
;
START:
SUB		CX,CX			;CLEAN CX
MOV		AX,ARRAY
MOV		DX,ARRAY+2
MOV		DI,ARRAY+4		;LOAD DATA
CMP		AX,DX			;A1==A2?
JNE		COMPARE2		;NO--SKIP
INC		CX				;YES--CX++
COMPARE2:
CMP		AX,DI
JNE		COMPARE3
INC		CX
COMPARE3:
CMP		DX,DI
JNE		SKIP
CMP		CX,2
JE		SKIP
INC		CX
SKIP:
MOV		AL,30H
ADD		AL,CL			;TRANSFER CX TO ASCII
MOV		DL,AL
MOV		AH,02H
INT		21H
RET
MAIN	ENDP
;-----------------------------------------------------------
CODE	ENDS
;***********************************************************
		END		MAIN
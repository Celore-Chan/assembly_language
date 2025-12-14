TITLE TRANSFER--TRANS DIGITS TO ASCII
;*************************************************************
DATA	SEGMENT	PARA	'DATA'
MEMIN	LABEL	BYTE
MAX		DB		5
ACT		DB		?
MEM		DB		5 DUP(?)
DATA	ENDS
;*************************************************************
CODE	SEGMENT	PARA	'CODE'
		ASSUME CS:CODE,DS:DATA
MAIN	PROC	FAR
PUSH	DS
SUB		BX,BX
PUSH	BX
;
MOV		SI,DATA
MOV		DS,SI
;		TRANSFER DIGITS TO ASCII
;
START:
PUSH	AX				;SAVE ORIGIN DATA
MOV		CX,4
LOOP1:
CMP		CX,0
JE		EXIT
DEC		CX
MOV		DL,AL			;TAKE OUT LOW 4 DIGITS
SHR		AX,1
SHR		AX,1
SHR		AX,1
SHR		AX,1			;UPDATE LOW 4 DIGITS
AND		DL,0FH			;KEEP LOW 4 DIGITS
ADD		DL,30H
CMP		DL,'9'			;CHECK 0~9?
JBE		LOAD			;YES--SKIP
ADD		DL,7			;NO--TRANSFER TO A~F
LOAD:
MOV		SI,CX			;SET UP INDEX
MOV		MEM[SI],DL		;LOAD DATA
JMP		LOOP1
;
EXIT:	RET
MAIN	ENDP
;----------------------------------------------------------
CODE ENDS
;**********************************************************
		END		MAIN
;PROGRAM TITLE GOES HERE--RESULT
;***************************************************
DATA	SEGMENT
GRADE	DW		56,69,84,82,73,88,99,63,100,80
S5		DW		0
S6		DW		0
S7		DW		0
S8		DW		0
S9		DW		0
S10		DW		0
DATA	ENDS
;**************************************************
CODE	SEGMENT
;--------------------------------------------------
MAIN	PROC	FAR
		ASSUME CS:CODE,DS:DATA
START:
;SET UP STACK FOR RETURN
		PUSH	DS
		XOR		AX,AX
		PUSH	AX
;
		MOV		AX,DATA
		MOV		DS,AX
;MAIN PART OF PROGRAM
		MOV		S5,0				;INITIAL COUNTER
		MOV		S6,0
		MOV		S7,0
		MOV		S8,0
		MOV		S9,0
		MOV		S10,0
		MOV		CX,10				;INITIAL LOOP COUNT
		MOV		BX,OFFSET GRADE		;INITIAL FIRST ADDR
CMPR:
		MOV		AX,[BX]		;GET A RESULT
		CMP		AX,60		;<60?
		JL		FIVE
		CMP		AX,70		;<70?
		JL		SIX
		CMP		AX,80		;<80?
		JL		SVN
		CMP		AX,90		;<90?
		JL		EIT
		CMP		AX,100		;=100?
		JNE		NINE		
		INC		S10
		JMP		SHORT CNGADDR
NINE:
		INC		S9
		JMP		SHORT CNGADDR
EIT:
		INC		S8
		JMP		SHORT CNGADDR
SVN:
		INC		S7
		JMP		SHORT CNGADDR
SIX:
		INC		S6
		JMP		SHORT CNGADDR
FIVE:
		INC		S5
CNGADDR:
		ADD		BX,2
		LOOP	CMPR
		RET
MAIN	ENDP
;---------------------------------------------------
CODE	ENDS
;***************************************************
		END		START
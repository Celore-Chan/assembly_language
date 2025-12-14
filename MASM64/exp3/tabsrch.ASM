TITLE TABSRCH--TAB SEARCH
;*************************************************************
DATA	SEGMENT	PARA	'DATA'
MESS1	DB		'STOCK NUMBER?',13,10,'$'
;
STOKNIN	LABEL	BYTE
MAX		DB		3
ACT		DB		?
STOKN	DB		3 DUP(?)
;
STOKTAB	DB		'05','  EXCAVATORS  '
		DB		'08','  LIFTERS     '
		DB		'09','  PRESSER     '
		DB		'12','  VALVES      '
		DB		'23','  PROCESSORS  '
		DB		'27','  PUMPS       '
;
DESCRN	DB		14 DUP(20H),13,10,'$'
MESS	DB		'NOT IN TABLE!','$'
DATA	ENDS
;***********************************************************
CODE	SEGMENT	PARA	'CODE'
		ASSUME	CS:CODE,DS:DATA,ES:DATA
;-----------------------------------------------------------
MAIN	PROC	FAR
		PUSH	DS			;SAVE OLD DATA SEGMENT
		XOR		AX,AX		;PUT ZR IN AX
		PUSH	AX			;SAVE IT ON STACK
;
		MOV		AX,DATA
		MOV		DS,AX
		MOV		ES,AX
;MAIN PART OF PROGRAM GOES HERE
START:
		LEA		DX,MESS1	;PROMPT FOR STOCK NUMBER
		MOV		AH,09
		INT		21H
		LEA		DX,STOKNIN
		MOV		AH,0AH
		INT		21H
		CMP		ACT,0
		JE		EXIT
		MOV		AL,STOKN 	;GETSTOCK
		MOV		AH,STOKN+1
		MOV		CX,06		;NO,OF ENTRIES
		LEA		SI,STOKTAB
A20:
		CMP		AX,WORD PTR[SI]		;STOCK#:TABLE
		JE		A30					;EQUAL--EXIT
		ADD		SI,16				;NOT EQUEL--INCREMENT
		LOOP	A20
		LEA		DX,MESS				;NOT IN TABLE
		MOV		AH,09
		INT		21H
		JMP		EXIT
A30:
		MOV		CX,07		;LENGTH OF DESCR'N
		LEA		DI,DESCRN	;ADDR OF DESCRN
		REP		MOVSW
;
		LEA		DX,DESCRN
		MOV		AH,09
		INT		21H
		JMP		START
EXIT:
		RET
MAIN	ENDP
;----------------------------------------------------------
CODE	ENDS
;**********************************************************
		END		MAIN
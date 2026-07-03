.MODEL SMALL
.STACK 200h


REC_LEN       EQU  44
ACCNO_LEN     EQU  4
NAME_LEN      EQU  20
PIN_LEN       EQU  4
BAL_LEN       EQU  11
FIRST_ACCNO   EQU  1001

; ===========================================================================
; DATA SEGMENT
; ===========================================================================
.DATA

; --- File I/O ---
fname       DB  "accounts.txt",0
fhandle     DW  0
nextAccNo   DW  FIRST_ACCNO


accNoBuf    DB  ACCNO_LEN+1  DUP(0)
nameBuf     DB  NAME_LEN+1  DUP(0)
pinBuf      DB  PIN_LEN+1   DUP(0)
balBuf      DB  BAL_LEN+1   DUP(0)
lineBuf     DB  REC_LEN+2   DUP(0)   ; +2 for safety


inputMax    DB  30
inputLen    DB  0
inputBuf    DB  30 DUP(0), '$'

tempNum     DW  0
tempNum2    DW  0
savedOffset DW  0

; --- Admin search/report buffers ---
srchAccNo   DB  ACCNO_LEN+1 DUP(0)
maxBalBuf   DB  BAL_LEN+1  DUP(0)
maxAccBuf   DB  ACCNO_LEN+1 DUP(0)
maxNameBuf  DB  NAME_LEN+1 DUP(0)

numDispBuf  DB  12 DUP('0'), '$'

totalBalLo  DW  0
totalBalHi  DW  0
accCount    DW  0

; --- Temp file for delete/rebuild ---
tmpfname    DB  "acctmp.txt",0
tmpHandle   DW  0

; --- Admin authentication ---

adminCorrectPin DB  "1234",0      
adminPinBuf     DB  PIN_LEN+1 DUP(0)  ; buffer for PIN entered at login

; --- Update account PIN verification buffer ---
updPinBuf   DB  PIN_LEN+1 DUP(0)  ; PIN entered by admin before update

; ===========================================================================
;USER MODULE VARIABLES
; ===========================================================================

; Login input buffers
userLoginAccNo  DB  ACCNO_LEN+1 DUP(0)
userLoginPin    DB  PIN_LEN+1   DUP(0)

; Session (filled after login, cleared on logout)
sessionAccNo    DB  ACCNO_LEN+1 DUP(0)
sessionName     DB  NAME_LEN+1  DUP(0)
sessionPin      DB  PIN_LEN+1   DUP(0)
sessionBal      DB  BAL_LEN+1   DUP(0)
sessionOffset   DW  0
sessionActive   DB  0

; Transaction amount buffer
txAmtBuf        DB  BAL_LEN+1   DUP(0)

; ===========================================================================
; MESSAGES - shared
; ===========================================================================
msgBanner   DB  13,10
            DB  "  ================================================",13,10
            DB  "       BANK MANAGEMENT SYSTEM  -  ADMIN PANEL    ",13,10
            DB  "  ================================================",13,10,'$'

msgMainMenu DB  13,10
            DB  "  MAIN MENU",13,10
            DB  "  --------",13,10
            DB  "  1. Admin Module",13,10
            DB  "  2. User Module",13,10
            DB  "  3. Exit",13,10,13,10
            DB  "  Enter choice: $"

msgAdminMenu DB 13,10
            DB  "  ADMIN MENU",13,10
            DB  "  ----------",13,10
            DB  "  1. Create Account",13,10
            DB  "  2. Delete Account",13,10
            DB  "  3. Update Account",13,10
            DB  "  4. View All Accounts",13,10
            DB  "  5. Search Account",13,10
            DB  "  6. Reports",13,10
            DB  "  7. Back to Main Menu",13,10,13,10
            DB  "  Enter choice: $"

msgRptMenu  DB  13,10
            DB  "  REPORTS MENU",13,10
            DB  "  -----------",13,10
            DB  "  1. Total Number of Accounts",13,10
            DB  "  2. Total Bank Balance",13,10
            DB  "  3. Highest Balance Account",13,10
            DB  "  4. Back to Admin Menu",13,10,13,10
            DB  "  Enter choice: $"

msgEnterName    DB  13,10,"  Enter Name          : $"
msgEnterPin     DB  13,10,"  Enter PIN (4 digits): $"
msgEnterBal     DB  13,10,"  Enter Balance       : $"
msgEnterAccNo   DB  13,10,"  Enter Account No    : $"

msgNewAccNo     DB  13,10,"  Account Created! Account Number: $"
msgDeleted      DB  13,10,"  Account deleted successfully.",13,10,'$'
msgUpdated      DB  13,10,"  Account updated successfully.",13,10,'$'
msgNotFound     DB  13,10,"  *** Account NOT found ***",13,10,'$'
msgInvalidChoice DB 13,10,"  Invalid choice. Try again.",13,10,'$'
msgBye          DB  13,10,"  Goodbye! System Exiting...",13,10,'$'
msgFileErr      DB  13,10,"  *** File error! ***",13,10,'$'
msgNoAccounts   DB  13,10,"  No accounts found in file.",13,10,'$'
msgPressKey     DB  13,10,"  Press any key to continue...$"

; Admin login messages
msgAdminLoginHdr  DB  13,10,"  --- ADMIN LOGIN ---",13,10,'$'
msgEnterAdminPin  DB  13,10,"  Enter Admin PIN : $"
msgAdminLoginOK   DB  13,10,"  Admin login successful!",13,10,'$'
msgAdminLoginFail DB  13,10,"  *** Wrong PIN. Admin access denied. ***",13,10,'$'

; Update account PIN verification messages
msgEnterAccPinForUpd DB 13,10,"  Enter Account PIN to verify : $"
msgUpdPinFail        DB 13,10,"  *** Wrong PIN. Update access denied. ***",13,10,'$'

; View table  - PIN column removed (CHANGE 1)
; Old header had 6 columns: AccNo | Name | PIN | Balance
; New header has 5 columns: AccNo | Name | Balance
; Column widths adjusted so total visual width stays the same:
;   AccNo=6, Name=22, Balance=13  (same outer border width)
msgViewHdr  DB  13,10
            DB  "  +--------+----------------------+-------------+",13,10
            DB  "  | Acc.No | Name                 | Balance     |",13,10
            DB  "  +--------+----------------------+-------------+",13,10,'$'
msgViewRow  DB  "  | $"
msgViewSep1 DB  " | $"
msgViewEnd  DB  " |",13,10,'$'
msgViewFtr  DB  "  +--------+----------------------+-------------+",13,10,'$'

; Report messages
msgTotalAcc DB  13,10,"  Total Accounts  : $"
msgTotalBal DB  13,10,"  Total Balance   : $"
msgHiAcc    DB  13,10,"  Highest Balance Account",13,10,"  Account No : $"
msgHiName   DB  13,10,"  Name       : $"
msgHiBal    DB  13,10,"  Balance    : $"

; Update sub-menu
msgUpdateMenu   DB  13,10
                DB  "  UPDATE OPTIONS",13,10
                DB  "  1. Update Name",13,10
                DB  "  2. Update PIN",13,10
                DB  "  3. Update Balance",13,10
                DB  "  4. Update Both Name and Balance",13,10
                DB  "  Enter choice: $"

msgNewName      DB  13,10,"  Enter new Name   : $"
msgNewPin       DB  13,10,"  Enter new PIN    : $"
msgNewBal       DB  13,10,"  Enter new Balance: $"

crlf        DB  13,10,'$'

; ===========================================================================
; NEW MESSAGES - Added for PIN validation and overflow protection
; ===========================================================================
msgInvalidPin   DB  13,10,"  *** Invalid PIN - must be 4 digits ***",13,10,'$'
msgBalOverflow  DB  13,10,"  *** Amount too large - balance limit exceeded ***",13,10,'$'

; ===========================================================================
; MESSAGES - Phase 2 User Module
; ===========================================================================
msgUserBanner   DB  13,10
                DB  "  ================================================",13,10
                DB  "       BANK MANAGEMENT SYSTEM  -  USER PORTAL    ",13,10
                DB  "  ================================================",13,10,'$'

msgLoginHdr     DB  13,10,"  --- USER LOGIN ---",13,10,'$'
msgEnterUserAcc DB  13,10,"  Enter Account Number : $"
msgEnterUserPin DB  13,10,"  Enter PIN            : $"
msgLoginOK      DB  13,10,"  Login successful! Welcome, $"
msgLoginFail    DB  13,10,"  *** Invalid Account Number or PIN. ***",13,10,'$'

msgUserMenu     DB  13,10
                DB  "  USER MENU",13,10
                DB  "  ---------",13,10
                DB  "  1. Check Balance",13,10
                DB  "  2. Deposit",13,10
                DB  "  3. Withdraw",13,10
                DB  "  4. Logout",13,10,13,10
                DB  "  Enter choice: $"

msgBalHdr       DB  13,10,"  --- Account Balance ---",13,10,'$'
msgBalAccNo     DB  13,10,"  Account No : $"
msgBalName      DB  13,10,"  Name       : $"
msgBalAmt       DB  13,10,"  Balance    : $"

msgDepositAsk   DB  13,10,"  Enter Deposit Amount  : $"
msgWithdrawAsk  DB  13,10,"  Enter Withdraw Amount : $"
msgDepositOK    DB  13,10,"  Deposit successful!",13,10,'$'
msgWithdrawOK   DB  13,10,"  Withdrawal successful!",13,10,'$'
msgInsuffBal    DB  13,10,"  *** Insufficient Balance! ***",13,10,'$'
msgInvalidAmt   DB  13,10,"  *** Invalid amount. Enter a positive number. ***",13,10,'$'
msgLoggedOut    DB  13,10,"  You have been logged out.",13,10,'$'
msgNewBal2      DB  13,10,"  New Balance : $"

; ===========================================================================
; CODE SEGMENT
; ===========================================================================
.CODE

; MAIN

MAIN PROC
    MOV  AX, @DATA
    MOV  DS, AX
    MOV  ES, AX         

    CALL InitAccNo

MainLoop:
    CALL ClearScreen
    LEA  DX, msgBanner
    CALL PrintStr
    LEA  DX, msgMainMenu
    CALL PrintStr

    CALL FlushKB           ; clear any leftover keys before reading menu choice
    CALL GetChar
    CALL PrintCRLF

    CMP  AL, '1'
    JE   ML_Admin
    CMP  AL, '2'
    JE   ML_User
    CMP  AL, '3'
    JE   ML_Exit

    LEA  DX, msgInvalidChoice
    CALL PrintStr
    CALL PressAnyKey
    JMP  MainLoop

ML_Admin:
    CALL AdminLogin      
    JMP  MainLoop

ML_User:
    CALL UserModule
    JMP  MainLoop

ML_Exit:
    LEA  DX, msgBye
    CALL PrintStr
    MOV  AH, 4Ch
    INT  21h
MAIN ENDP

; AdminLogin
AdminLogin PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH SI

    CALL ClearScreen
    LEA  DX, msgBanner
    CALL PrintStr
    LEA  DX, msgAdminLoginHdr
    CALL PrintStr

    ; Clear adminPinBuf
    LEA  DI, adminPinBuf
    MOV  CX, PIN_LEN+1
    MOV  AL, 0
    REP  STOSB

    ; Read PIN from keyboard (max 4 chars)
    LEA  DX, msgEnterAdminPin
    CALL PrintStr
    LEA  DX, adminPinBuf
    MOV  CX, PIN_LEN
    CALL ReadInput

    LEA  SI, adminPinBuf
    LEA  DI, adminCorrectPin
    CALL CompareNullTerm   ; ZF=1 if match
    JNE  AL_Fail

    ; Correct PIN
    LEA  DX, msgAdminLoginOK
    CALL PrintStr
    CALL PressAnyKey
    CALL AdminMenu         ; enter the admin module
    JMP  AL_Done

AL_Fail:
    LEA  DX, msgAdminLoginFail
    CALL PrintStr
    CALL PressAnyKey

AL_Done:
    POP  SI
    POP  DI
    POP  DX
    POP  CX
    POP  AX
    RET
AdminLogin ENDP

; ===========================================================================
; ADMIN MODULE
; ===========================================================================
AdminMenu PROC
    PUSH AX
    PUSH DX

ADM_Loop:
    CALL ClearScreen
    LEA  DX, msgBanner
    CALL PrintStr
    LEA  DX, msgAdminMenu
    CALL PrintStr

    CALL FlushKB           ; clear leftover keys before reading admin menu choice
    CALL GetChar
    CALL PrintCRLF

    CMP  AL, '1'
    JE   ADM_Create
    CMP  AL, '2'
    JE   ADM_Delete
    CMP  AL, '3'
    JE   ADM_Update
    CMP  AL, '4'
    JE   ADM_View
    CMP  AL, '5'
    JE   ADM_Search
    CMP  AL, '6'
    JE   ADM_Reports
    CMP  AL, '7'
    JE   ADM_Back

    LEA  DX, msgInvalidChoice
    CALL PrintStr
    CALL PressAnyKey
    JMP  ADM_Loop

ADM_Create:
    CALL CreateAccount
    JMP  ADM_Loop
ADM_Delete:
    CALL DeleteAccount
    JMP  ADM_Loop
ADM_Update:
    CALL UpdateAccount
    JMP  ADM_Loop
ADM_View:
    CALL ViewAllAccounts
    JMP  ADM_Loop
ADM_Search:
    CALL SearchAccount
    JMP  ADM_Loop
ADM_Reports:
    CALL ReportsMenu
    JMP  ADM_Loop
ADM_Back:
    POP  DX
    POP  AX
    RET
AdminMenu ENDP

; ---------------------------------------------------------------------------
; InitAccNo - scan file to find highest AccNo, set nextAccNo
; ---------------------------------------------------------------------------
InitAccNo PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV  AH, 3Dh
    MOV  AL, 0
    LEA  DX, fname
    INT  21h
    JC   IA_Done           ; file does not exist yet -> nextAccNo stays 1001

    MOV  fhandle, AX
    MOV  BX, AX
    MOV  tempNum, FIRST_ACCNO - 1

IA_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    INT  21h               ; BX still = handle from above
    JC   IA_Close
    CMP  AX, REC_LEN
    JNE  IA_Close

    LEA  SI, lineBuf
    CALL AsciiToWord       ; AX = account number of this record
    CMP  AX, tempNum
    JLE  IA_Loop
    MOV  tempNum, AX
    JMP  IA_Loop

IA_Close:
    MOV  AH, 3Eh
    MOV  BX, fhandle
    INT  21h
    MOV  AX, tempNum
    INC  AX
    MOV  nextAccNo, AX

IA_Done:
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
InitAccNo ENDP

; ---------------------------------------------------------------------------
; CreateAccount
; ---------------------------------------------------------------------------
CreateAccount PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI

    ; Clear nameBuf
    LEA  DI, nameBuf
    MOV  CX, NAME_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterName
    CALL PrintStr
    LEA  DX, nameBuf
    MOV  CX, NAME_LEN
    CALL ReadInput

    ; Clear pinBuf
    LEA  DI, pinBuf
    MOV  CX, PIN_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterPin
    CALL PrintStr
    LEA  DX, pinBuf
    MOV  CX, PIN_LEN
    CALL ReadInput

    ; --- PIN Validation: must be exactly 4 digits ('0'..'9') ---
    PUSH SI
    LEA  SI, pinBuf
    MOV  BX, 0             ; digit counter

CA_PinLoop:
    CMP  BX, PIN_LEN
    JE   CA_PinCheckNull
    MOV  AL, [SI]
    CMP  AL, '0'
    JB   CA_PinBad
    CMP  AL, '9'
    JA   CA_PinBad
    INC  SI
    INC  BX
    JMP  CA_PinLoop

CA_PinCheckNull:
    MOV  AL, [SI]
    CMP  AL, 0
    JNE  CA_PinBad
    JMP  CA_PinOK

CA_PinBad:
    POP  SI
    LEA  DX, msgInvalidPin
    CALL PrintStr
    CALL PressAnyKey
    JMP  CA_Done

CA_PinOK:
    POP  SI

    ; Clear balBuf
    LEA  DI, balBuf
    MOV  CX, BAL_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterBal
    CALL PrintStr
    LEA  DX, balBuf
    MOV  CX, BAL_LEN
    CALL ReadInput

    CALL BuildRecord       ; uses nextAccNo, fills lineBuf

    CALL OpenFileAppend
    JC   CA_FileErr

    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 40h
    MOV  BX, fhandle
    INT  21h

    CALL CloseFile

    LEA  DX, msgNewAccNo
    CALL PrintStr
    MOV  AX, nextAccNo
    CALL PrintWordDecimal
    CALL PrintCRLF
    INC  nextAccNo
    CALL PressAnyKey
    JMP  CA_Done

CA_FileErr:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey
CA_Done:
    POP  DI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
CreateAccount ENDP

; ---------------------------------------------------------------------------
; DeleteAccount
; ---------------------------------------------------------------------------
DeleteAccount PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI

    ; Clear srchAccNo
    LEA  DI, srchAccNo
    MOV  CX, ACCNO_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterAccNo
    CALL PrintStr
    LEA  DX, srchAccNo
    MOV  CX, ACCNO_LEN
    CALL ReadInput

    CALL PadAccNoTo4

    CALL RewriteFileExcluding
    JC   DA_NotFound

    LEA  DX, msgDeleted
    CALL PrintStr
    JMP  DA_Done

DA_NotFound:
    LEA  DX, msgNotFound
    CALL PrintStr

DA_Done:
    CALL PressAnyKey
    POP  DI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
DeleteAccount ENDP

; ---------------------------------------------------------------------------
; UpdateAccount
; ---------------------------------------------------------------------------
; CHANGE 2: After finding the account by AccNo, read the account's PIN from
; the file (via ReadCurrentRecord -> pinBuf) and ask the admin to enter that
; account's PIN. Only if it matches does the update proceed.
; ---------------------------------------------------------------------------
UpdateAccount PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH SI

    ; Clear srchAccNo
    LEA  DI, srchAccNo
    MOV  CX, ACCNO_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterAccNo
    CALL PrintStr
    LEA  DX, srchAccNo
    MOV  CX, ACCNO_LEN
    CALL ReadInput

    CALL PadAccNoTo4

    CALL FindRecordOffset
    JC   UA_NotFound

    MOV  savedOffset, AX

    ; --- Read the account record so we have the real PIN in pinBuf ---
    MOV  AX, savedOffset
    MOV  tempNum, AX
    CALL ReadCurrentRecord      ; fills accNoBuf, nameBuf, pinBuf, balBuf

    ; --- Ask admin to enter the account PIN for verification ---
    LEA  DI, updPinBuf
    MOV  CX, PIN_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterAccPinForUpd
    CALL PrintStr
    LEA  DX, updPinBuf
    MOV  CX, PIN_LEN
    CALL ReadInput

    ; Compare entered PIN with the account's actual PIN (pinBuf)
    LEA  SI, updPinBuf
    LEA  DI, pinBuf
    CALL CompareNullTerm        ; ZF=1 if match
    JNE  UA_PinFail

    ; --- PIN verified: show update menu ---
    LEA  DX, msgUpdateMenu
    CALL PrintStr
    CALL FlushKB           ; clear leftover keys before reading update option
    CALL GetChar
    CALL PrintCRLF

    CMP  AL, '1'
    JE   UA_Name
    CMP  AL, '2'
    JE   UA_Pin
    CMP  AL, '3'
    JE   UA_Bal
    CMP  AL, '4'
    JE   UA_Both
    JMP  UA_Done

UA_Name:
    ; Record already loaded by ReadCurrentRecord above; just clear nameBuf
    LEA  DI, nameBuf
    MOV  CX, NAME_LEN+1
    MOV  AL, 0
    REP  STOSB
    LEA  DX, msgNewName
    CALL PrintStr
    LEA  DX, nameBuf
    MOV  CX, NAME_LEN
    CALL ReadInput
    JMP  UA_Write

UA_Pin:
    ; Record already loaded; clear pinBuf for the new PIN
    LEA  DI, pinBuf
    MOV  CX, PIN_LEN+1
    MOV  AL, 0
    REP  STOSB
    LEA  DX, msgNewPin
    CALL PrintStr
    LEA  DX, pinBuf
    MOV  CX, PIN_LEN
    CALL ReadInput
    JMP  UA_Write

UA_Bal:
    ; Record already loaded; clear balBuf for the new balance
    LEA  DI, balBuf
    MOV  CX, BAL_LEN+1
    MOV  AL, 0
    REP  STOSB
    LEA  DX, msgNewBal
    CALL PrintStr
    LEA  DX, balBuf
    MOV  CX, BAL_LEN
    CALL ReadInput
    JMP  UA_Write

UA_Both:
    ; Record already loaded; pinBuf kept (not cleared), update name + balance
    LEA  DI, nameBuf
    MOV  CX, NAME_LEN+1
    MOV  AL, 0
    REP  STOSB
    LEA  DX, msgNewName
    CALL PrintStr
    LEA  DX, nameBuf
    MOV  CX, NAME_LEN
    CALL ReadInput

    LEA  DI, balBuf
    MOV  CX, BAL_LEN+1
    MOV  AL, 0
    REP  STOSB
    LEA  DX, msgNewBal
    CALL PrintStr
    LEA  DX, balBuf
    MOV  CX, BAL_LEN
    CALL ReadInput

UA_Write:
    CALL CopyAccNoBufFromSearch
    CALL BuildRecordFromBufs    ; builds lineBuf

    CALL OpenFileRW
    JC   UA_FileErr

    MOV  AX, savedOffset
    MOV  DX, 0
    CALL SeekFile

    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 40h
    MOV  BX, fhandle
    INT  21h

    CALL CloseFile
    LEA  DX, msgUpdated
    CALL PrintStr
    JMP  UA_Done

UA_PinFail:
    LEA  DX, msgUpdPinFail
    CALL PrintStr
    JMP  UA_Done

UA_NotFound:
    LEA  DX, msgNotFound
    CALL PrintStr
    JMP  UA_Done

UA_FileErr:
    LEA  DX, msgFileErr
    CALL PrintStr

UA_Done:
    CALL PressAnyKey
    POP  SI
    POP  DI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
UpdateAccount ENDP

; ---------------------------------------------------------------------------
; SearchAccount
; ---------------------------------------------------------------------------
SearchAccount PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI

    LEA  DI, srchAccNo
    MOV  CX, ACCNO_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, msgEnterAccNo
    CALL PrintStr
    LEA  DX, srchAccNo
    MOV  CX, ACCNO_LEN
    CALL ReadInput

    CALL PadAccNoTo4

    CALL FindAndPrintRecord
    JNC  SA_Done

    LEA  DX, msgNotFound
    CALL PrintStr

SA_Done:
    CALL PressAnyKey
    POP  DI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
SearchAccount ENDP

; ---------------------------------------------------------------------------
; ViewAllAccounts
; ---------------------------------------------------------------------------
; CHANGE 1: PIN column removed from the display.
; Only AccNo, Name, and Balance are printed per row.
; The table header/footer strings in .DATA are already updated to match.
; ---------------------------------------------------------------------------
ViewAllAccounts PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CALL OpenFileRead
    JC   VA_FileErr

    LEA  DX, msgViewHdr
    CALL PrintStr
    MOV  tempNum, 0

VA_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   VA_Close
    CMP  AX, REC_LEN
    JNE  VA_Close

    INC  tempNum
    CALL ExtractFields

    ; Print: AccNo | Name | Balance   (PIN omitted)
    LEA  DX, msgViewRow
    CALL PrintStr
    LEA  DX, accNoBuf
    CALL PrintStrNull
    LEA  DX, msgViewSep1
    CALL PrintStr
    LEA  DX, nameBuf
    CALL PrintStrNull
    LEA  DX, msgViewSep1
    CALL PrintStr
    LEA  DX, balBuf
    CALL PrintStrNull
    LEA  DX, msgViewEnd
    CALL PrintStr
    JMP  VA_Loop

VA_Close:
    CALL CloseFile
    LEA  DX, msgViewFtr
    CALL PrintStr

    CMP  tempNum, 0
    JNE  VA_Done
    LEA  DX, msgNoAccounts
    CALL PrintStr

VA_Done:
    CALL PressAnyKey
    JMP  VA_Exit

VA_FileErr:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey

VA_Exit:
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
ViewAllAccounts ENDP

; ---------------------------------------------------------------------------
; ReportsMenu
; ---------------------------------------------------------------------------
ReportsMenu PROC
    PUSH AX
    PUSH DX

RPT_Loop:
    LEA  DX, msgBanner
    CALL PrintStr
    LEA  DX, msgRptMenu
    CALL PrintStr

    CALL FlushKB           ; clear leftover keys before reading report menu choice
    CALL GetChar
    CALL PrintCRLF

    CMP  AL, '1'
    JE   RPT_Count
    CMP  AL, '2'
    JE   RPT_TotBal
    CMP  AL, '3'
    JE   RPT_HiBal
    CMP  AL, '4'
    JE   RPT_Back

    LEA  DX, msgInvalidChoice
    CALL PrintStr
    CALL PressAnyKey
    JMP  RPT_Loop

RPT_Count:
    CALL CalcTotalAccounts
    JMP  RPT_Loop
RPT_TotBal:
    CALL CalcTotalBalance
    JMP  RPT_Loop
RPT_HiBal:
    CALL CalcHighestBalance
    JMP  RPT_Loop
RPT_Back:
    POP  DX
    POP  AX
    RET
ReportsMenu ENDP

; ---------------------------------------------------------------------------
; CalcTotalAccounts
; ---------------------------------------------------------------------------
CalcTotalAccounts PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CALL OpenFileRead
    JC   CTA_Err
    MOV  accCount, 0

CTA_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   CTA_Close
    CMP  AX, REC_LEN
    JNE  CTA_Close
    INC  accCount
    JMP  CTA_Loop

CTA_Close:
    CALL CloseFile
    LEA  DX, msgTotalAcc
    CALL PrintStr
    MOV  AX, accCount
    CALL PrintWordDecimal
    CALL PrintCRLF
    CALL PressAnyKey
    JMP  CTA_Done

CTA_Err:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey
CTA_Done:
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
CalcTotalAccounts ENDP

; ---------------------------------------------------------------------------
; CalcTotalBalance
; ---------------------------------------------------------------------------
CalcTotalBalance PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    CALL OpenFileRead
    JC   CTB_Err
    MOV  totalBalLo, 0
    MOV  totalBalHi, 0

CTB_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   CTB_Close
    CMP  AX, REC_LEN
    JNE  CTB_Close

    CALL ExtractFields
    LEA  SI, balBuf
    CALL AsciiToWord
    ADD  totalBalLo, AX
    ADC  totalBalHi, 0
    JMP  CTB_Loop

CTB_Close:
    CALL CloseFile
    LEA  DX, msgTotalBal
    CALL PrintStr
    MOV  AX, totalBalLo
    MOV  DX, totalBalHi
    CALL Print32Decimal
    CALL PrintCRLF
    CALL PressAnyKey
    JMP  CTB_Done

CTB_Err:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey
CTB_Done:
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
CalcTotalBalance ENDP

; ---------------------------------------------------------------------------
; CalcHighestBalance
; ---------------------------------------------------------------------------
CalcHighestBalance PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL OpenFileRead
    JC   CHB_Err
    MOV  tempNum, 0
    MOV  tempNum2, 0

CHB_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   CHB_Close
    CMP  AX, REC_LEN
    JNE  CHB_Close

    CALL ExtractFields
    LEA  SI, balBuf
    CALL AsciiToWord           ; AX = balance of this record

    CMP  tempNum2, 0
    JE   CHB_First
    CMP  AX, tempNum
    JLE  CHB_Loop

CHB_First:
    MOV  tempNum, AX
    MOV  tempNum2, 1

    LEA  SI, accNoBuf
    LEA  DI, maxAccBuf
    MOV  CX, ACCNO_LEN+1
    REP  MOVSB

    LEA  SI, nameBuf
    LEA  DI, maxNameBuf
    MOV  CX, NAME_LEN+1
    REP  MOVSB

    LEA  SI, balBuf
    LEA  DI, maxBalBuf
    MOV  CX, BAL_LEN+1
    REP  MOVSB

    JMP  CHB_Loop

CHB_Close:
    CALL CloseFile
    CMP  tempNum2, 0
    JE   CHB_None

    LEA  DX, msgHiAcc
    CALL PrintStr
    LEA  DX, maxAccBuf
    CALL PrintStrNull
    LEA  DX, msgHiName
    CALL PrintStr
    LEA  DX, maxNameBuf
    CALL PrintStrNull
    LEA  DX, msgHiBal
    CALL PrintStr
    LEA  DX, maxBalBuf
    CALL PrintStrNull
    CALL PrintCRLF
    CALL PressAnyKey
    JMP  CHB_Done

CHB_None:
    LEA  DX, msgNoAccounts
    CALL PrintStr
    CALL PressAnyKey
    JMP  CHB_Done

CHB_Err:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey

CHB_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
CalcHighestBalance ENDP

; ===========================================================================
; PHASE 2 - USER MODULE
; ===========================================================================

; ---------------------------------------------------------------------------
; UserModule - entry point from main menu
; ---------------------------------------------------------------------------
UserModule PROC
    PUSH AX
    PUSH DX
    PUSH DI

    CALL ClearScreen
    LEA  DX, msgUserBanner
    CALL PrintStr
    LEA  DX, msgLoginHdr
    CALL PrintStr

    ; Read Account Number
    LEA  DX, msgEnterUserAcc
    CALL PrintStr

    LEA  DI, userLoginAccNo
    MOV  CX, ACCNO_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, userLoginAccNo
    MOV  CX, ACCNO_LEN
    CALL ReadInput

    CALL PadLoginAccNo

    ; Read PIN
    LEA  DX, msgEnterUserPin
    CALL PrintStr

    LEA  DI, userLoginPin
    MOV  CX, PIN_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, userLoginPin
    MOV  CX, PIN_LEN
    CALL ReadInput

    ; Attempt login
    CALL UserLogin
    JC   UM_Fail

    ; Success: show welcome and enter user menu
    CALL UserMenuLoop
    JMP  UM_Done

UM_Fail:
    LEA  DX, msgLoginFail
    CALL PrintStr
    CALL PressAnyKey

UM_Done:
    POP  DI
    POP  DX
    POP  AX
    RET
UserModule ENDP

; ---------------------------------------------------------------------------
; PadLoginAccNo / PadAccNoTo4  (stubs - all valid AccNos are 4 digits)
; ---------------------------------------------------------------------------
PadLoginAccNo PROC
    RET
PadLoginAccNo ENDP

PadAccNoTo4 PROC
    RET
PadAccNoTo4 ENDP

; ---------------------------------------------------------------------------
; UserLogin
; ---------------------------------------------------------------------------
UserLogin PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL OpenFileRead
    JC   UL_Fail

    MOV  tempNum, 0        ; current byte offset (for sessionOffset)

UL_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   UL_NotFound
    CMP  AX, REC_LEN
    JNE  UL_NotFound

    LEA  SI, lineBuf
    LEA  DI, userLoginAccNo
    MOV  CX, ACCNO_LEN
    CALL CompareN
    JNE  UL_Next

    CALL ExtractFields     ; -> pinBuf (trimmed, null-terminated)

    LEA  SI, pinBuf
    LEA  DI, userLoginPin
    CALL CompareNullTerm   ; ZF=1 if equal
    JNE  UL_Next

    ; LOGIN SUCCESS
    LEA  SI, accNoBuf
    LEA  DI, sessionAccNo
    MOV  CX, ACCNO_LEN+1
    REP  MOVSB

    LEA  SI, nameBuf
    LEA  DI, sessionName
    MOV  CX, NAME_LEN+1
    REP  MOVSB

    LEA  SI, pinBuf
    LEA  DI, sessionPin
    MOV  CX, PIN_LEN+1
    REP  MOVSB

    LEA  SI, balBuf
    LEA  DI, sessionBal
    MOV  CX, BAL_LEN+1
    REP  MOVSB

    MOV  AX, tempNum
    MOV  sessionOffset, AX
    MOV  sessionActive, 1

    CALL CloseFile
    CLC
    JMP  UL_Done

UL_Next:
    ADD  tempNum, REC_LEN
    JMP  UL_Loop

UL_NotFound:
    CALL CloseFile
UL_Fail:
    MOV  sessionActive, 0
    STC

UL_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
UserLogin ENDP

; ---------------------------------------------------------------------------
; CompareNullTerm
; ---------------------------------------------------------------------------
CompareNullTerm PROC
    PUSH AX
    PUSH SI
    PUSH DI

CNT_Loop:
    MOV  AL, [SI]
    MOV  AH, [DI]
    CMP  AL, AH
    JNE  CNT_NotEq
    CMP  AL, 0
    JE   CNT_Eq
    INC  SI
    INC  DI
    JMP  CNT_Loop

CNT_Eq:
    CMP  AX, AX
    JMP  CNT_Done

CNT_NotEq:
    OR   AL, 1
    CMP  AL, 0

CNT_Done:
    POP  DI
    POP  SI
    POP  AX
    RET
CompareNullTerm ENDP

; ---------------------------------------------------------------------------
; UserMenuLoop
; ---------------------------------------------------------------------------
UserMenuLoop PROC
    PUSH AX
    PUSH DX

    LEA  DX, msgLoginOK
    CALL PrintStr
    LEA  DX, sessionName
    CALL PrintStrNull
    CALL PrintCRLF
    CALL PressAnyKey

UML_Loop:
    CALL ClearScreen
    LEA  DX, msgUserBanner
    CALL PrintStr
    LEA  DX, msgUserMenu
    CALL PrintStr

    CALL FlushKB           ; clear leftover keys before reading user menu choice
    CALL GetChar
    CALL PrintCRLF

    CMP  AL, '1'
    JE   UML_Bal
    CMP  AL, '2'
    JE   UML_Dep
    CMP  AL, '3'
    JE   UML_Wit
    CMP  AL, '4'
    JE   UML_Out

    LEA  DX, msgInvalidChoice
    CALL PrintStr
    CALL PressAnyKey
    JMP  UML_Loop

UML_Bal:
    CALL UserCheckBalance
    JMP  UML_Loop
UML_Dep:
    CALL UserDeposit
    JMP  UML_Loop
UML_Wit:
    CALL UserWithdraw
    JMP  UML_Loop
UML_Out:
    CALL UserLogout

UML_Done:
    POP  DX
    POP  AX
    RET
UserMenuLoop ENDP

; ---------------------------------------------------------------------------
; UserCheckBalance
; ---------------------------------------------------------------------------
UserCheckBalance PROC
    PUSH AX
    PUSH DX

    LEA  DX, msgBalHdr
    CALL PrintStr

    LEA  DX, msgBalAccNo
    CALL PrintStr
    LEA  DX, sessionAccNo
    CALL PrintStrNull

    LEA  DX, msgBalName
    CALL PrintStr
    LEA  DX, sessionName
    CALL PrintStrNull

    LEA  DX, msgBalAmt
    CALL PrintStr
    LEA  DX, sessionBal
    CALL PrintStrNull

    CALL PrintCRLF
    CALL PressAnyKey

    POP  DX
    POP  AX
    RET
UserCheckBalance ENDP

; ---------------------------------------------------------------------------
; UserDeposit
; ---------------------------------------------------------------------------
UserDeposit PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    LEA  DX, msgDepositAsk
    CALL PrintStr

    ; Clear txAmtBuf
    LEA  DI, txAmtBuf
    MOV  CX, BAL_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, txAmtBuf
    MOV  CX, BAL_LEN
    CALL ReadInput

    ; Convert deposit amount
    LEA  SI, txAmtBuf
    CALL AsciiToWord
    CMP  AX, 0
    JE   UD_BadAmt

    MOV  BX, AX            ; BX = deposit

    ; Convert current balance
    LEA  SI, sessionBal
    CALL AsciiToWord       ; AX = old balance

    ADD  AX, BX
    JC   UD_Overflow       ; carry set -> overflow, abort

    ; Write new balance as ASCII string into sessionBal
    LEA  DI, sessionBal
    MOV  CX, BAL_LEN+1
    PUSH AX
    MOV  AL, 0
    REP  STOSB
    POP  AX
    LEA  DI, sessionBal
    CALL WordToAsciiStr

    LEA  DI, sessionBal
    MOV  CX, BAL_LEN
    CALL RightJustifyBuffer

    CALL UserUpdateRecord
    JC   UD_FileErr

    LEA  DX, msgDepositOK
    CALL PrintStr
    LEA  DX, msgNewBal2
    CALL PrintStr
    LEA  DX, sessionBal
    CALL PrintStrNull
    CALL PrintCRLF
    CALL PressAnyKey
    JMP  UD_Done

UD_Overflow:
    LEA  DX, msgBalOverflow
    CALL PrintStr
    CALL PressAnyKey
    JMP  UD_Done

UD_BadAmt:
    LEA  DX, msgInvalidAmt
    CALL PrintStr
    CALL PressAnyKey
    JMP  UD_Done

UD_FileErr:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey

UD_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
UserDeposit ENDP

; ---------------------------------------------------------------------------
; UserWithdraw
; ---------------------------------------------------------------------------
UserWithdraw PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    LEA  DX, msgWithdrawAsk
    CALL PrintStr

    ; Clear txAmtBuf
    LEA  DI, txAmtBuf
    MOV  CX, BAL_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DX, txAmtBuf
    MOV  CX, BAL_LEN
    CALL ReadInput

    ; Convert withdraw amount
    LEA  SI, txAmtBuf
    CALL AsciiToWord
    CMP  AX, 0
    JE   UW_BadAmt

    MOV  BX, AX            ; BX = withdraw amount

    ; Convert current balance
    LEA  SI, sessionBal
    CALL AsciiToWord       ; AX = current balance

    ; Check sufficiency
    CMP  BX, AX
    JA   UW_Insuff

    ; newBal = AX - BX
    SUB  AX, BX

    ; Write new balance into sessionBal
    LEA  DI, sessionBal
    MOV  CX, BAL_LEN+1
    PUSH AX
    MOV  AL, 0
    REP  STOSB
    POP  AX
    LEA  DI, sessionBal
    CALL WordToAsciiStr

    LEA  DI, sessionBal
    MOV  CX, BAL_LEN
    CALL RightJustifyBuffer

    CALL UserUpdateRecord
    JC   UW_FileErr

    LEA  DX, msgWithdrawOK
    CALL PrintStr
    LEA  DX, msgNewBal2
    CALL PrintStr
    LEA  DX, sessionBal
    CALL PrintStrNull
    CALL PrintCRLF
    CALL PressAnyKey
    JMP  UW_Done

UW_Insuff:
    LEA  DX, msgInsuffBal
    CALL PrintStr
    CALL PressAnyKey
    JMP  UW_Done

UW_BadAmt:
    LEA  DX, msgInvalidAmt
    CALL PrintStr
    CALL PressAnyKey
    JMP  UW_Done

UW_FileErr:
    LEA  DX, msgFileErr
    CALL PrintStr
    CALL PressAnyKey

UW_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
UserWithdraw ENDP

; ---------------------------------------------------------------------------
; UserUpdateRecord
; ---------------------------------------------------------------------------
UserUpdateRecord PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    LEA  SI, sessionAccNo
    LEA  DI, accNoBuf
    MOV  CX, ACCNO_LEN+1
    REP  MOVSB

    LEA  SI, sessionName
    LEA  DI, nameBuf
    MOV  CX, NAME_LEN+1
    REP  MOVSB

    LEA  SI, sessionPin
    LEA  DI, pinBuf
    MOV  CX, PIN_LEN+1
    REP  MOVSB

    LEA  SI, sessionBal
    LEA  DI, balBuf
    MOV  CX, BAL_LEN+1
    REP  MOVSB

    CALL BuildRecordFromBufs

    CALL OpenFileRW
    JC   UUR_Fail

    MOV  AX, sessionOffset
    MOV  DX, 0
    CALL SeekFile

    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 40h
    MOV  BX, fhandle
    INT  21h
    JC   UUR_CloseAndFail

    CALL CloseFile
    CLC
    JMP  UUR_Done

UUR_CloseAndFail:
    CALL CloseFile
UUR_Fail:
    STC
UUR_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
UserUpdateRecord ENDP

; ---------------------------------------------------------------------------
; UserLogout
; ---------------------------------------------------------------------------
UserLogout PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH DI

    LEA  DI, sessionAccNo
    MOV  CX, ACCNO_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DI, sessionName
    MOV  CX, NAME_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DI, sessionPin
    MOV  CX, PIN_LEN+1
    MOV  AL, 0
    REP  STOSB

    LEA  DI, sessionBal
    MOV  CX, BAL_LEN+1
    MOV  AL, 0
    REP  STOSB

    MOV  sessionOffset, 0
    MOV  sessionActive, 0

    LEA  DX, msgLoggedOut
    CALL PrintStr
    CALL PressAnyKey

    POP  DI
    POP  DX
    POP  CX
    POP  AX
    RET
UserLogout ENDP

; ---------------------------------------------------------------------------
; WordToAsciiStr
; ---------------------------------------------------------------------------
WordToAsciiStr PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI

    MOV  BX, 10
    MOV  CX, 0

    CMP  AX, 0
    JNE  WAS_Extract
    MOV  BYTE PTR [DI], '0'
    INC  DI
    MOV  BYTE PTR [DI], 0
    JMP  WAS_Done

WAS_Extract:
    XOR  DX, DX
    DIV  BX
    PUSH DX
    INC  CX
    CMP  AX, 0
    JNE  WAS_Extract

WAS_Pop:
    POP  DX
    ADD  DL, '0'
    MOV  [DI], DL
    INC  DI
    LOOP WAS_Pop

    MOV  BYTE PTR [DI], 0

WAS_Done:
    POP  DI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
WordToAsciiStr ENDP

; ===========================================================================
; RightJustifyBuffer
; ===========================================================================
RightJustifyBuffer PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV  SI, DI
    MOV  BX, 0

RJB_Measure:
    CMP  BX, CX
    JAE  RJB_NoChange
    MOV  AL, [SI]
    CMP  AL, 0
    JE   RJB_GotLen
    INC  SI
    INC  BX
    JMP  RJB_Measure

RJB_GotLen:
    CMP  BX, CX
    JAE  RJB_NoChange

    MOV  DX, CX
    SUB  DX, BX

    CMP  BX, 0
    JE   RJB_FillSpaces

    MOV  SI, DI
    ADD  SI, BX
    DEC  SI

    PUSH DI
    ADD  DI, DX
    ADD  DI, BX
    DEC  DI

    MOV  AX, BX
RJB_ShiftLoop:
    CMP  AX, 0
    JE   RJB_ShiftDone
    MOV  BL, [SI]
    MOV  [DI], BL
    DEC  SI
    DEC  DI
    DEC  AX
    JMP  RJB_ShiftLoop

RJB_ShiftDone:
    POP  DI

RJB_FillSpaces:
    MOV  SI, DI
    MOV  AX, DX
RJB_SpaceLoop:
    CMP  AX, 0
    JE   RJB_NullTerm
    MOV  BYTE PTR [SI], ' '
    INC  SI
    DEC  AX
    JMP  RJB_SpaceLoop

RJB_NullTerm:
    MOV  SI, DI
    ADD  SI, CX
    MOV  BYTE PTR [SI], 0

RJB_NoChange:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
RightJustifyBuffer ENDP

; ===========================================================================
; HELPER / UTILITY PROCEDURES
; ===========================================================================

BuildRecord PROC
    PUSH AX
    PUSH DI
    MOV  AX, nextAccNo
    LEA  DI, accNoBuf
    CALL WordToAscii4
    POP  DI
    POP  AX
    CALL BuildRecordFromBufs
    RET
BuildRecord ENDP

BuildRecordFromBufs PROC
    PUSH AX
    PUSH CX
    PUSH SI
    PUSH DI

    LEA  DI, lineBuf

    LEA  SI, accNoBuf
    MOV  CX, ACCNO_LEN
    CALL CopyFixed

    MOV  BYTE PTR [DI], ','
    INC  DI

    LEA  SI, nameBuf
    MOV  CX, NAME_LEN
    CALL CopyFixed

    MOV  BYTE PTR [DI], ','
    INC  DI

    LEA  SI, pinBuf
    MOV  CX, PIN_LEN
    CALL CopyFixed

    MOV  BYTE PTR [DI], ','
    INC  DI

    LEA  SI, balBuf
    MOV  CX, BAL_LEN
    CALL CopyFixedRight

    MOV  BYTE PTR [DI], 0Dh
    INC  DI
    MOV  BYTE PTR [DI], 0Ah
    INC  DI

    POP  DI
    POP  SI
    POP  CX
    POP  AX
    RET
BuildRecordFromBufs ENDP

CopyFixed PROC
    PUSH AX
    PUSH CX
    PUSH SI

CF_Loop:
    CMP  CX, 0
    JE   CF_Done
    MOV  AL, [SI]
    CMP  AL, 0
    JE   CF_Pad
    CMP  AL, 0Dh
    JE   CF_PadRest
    CMP  AL, 0Ah
    JE   CF_PadRest
    MOV  [DI], AL
    INC  SI
    INC  DI
    DEC  CX
    JMP  CF_Loop

CF_PadRest:
    MOV  BYTE PTR [DI], ' '
    INC  DI
    DEC  CX
CF_Pad:
    CMP  CX, 0
    JE   CF_Done
    MOV  BYTE PTR [DI], ' '
    INC  DI
    DEC  CX
    JMP  CF_Pad

CF_Done:
    POP  SI
    POP  CX
    POP  AX
    RET
CopyFixed ENDP

CopyFixedRight PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI

    MOV  BX, 0
    PUSH SI
CFR_Len:
    CMP  BX, CX
    JAE  CFR_LenDone
    MOV  AL, [SI]
    CMP  AL, 0
    JE   CFR_LenDone
    CMP  AL, 0Dh
    JE   CFR_LenDone
    CMP  AL, 0Ah
    JE   CFR_LenDone
    INC  BX
    INC  SI
    JMP  CFR_Len
CFR_LenDone:
    POP  SI

    CMP  BX, CX
    JAE  CFR_CopyPhase
    MOV  AX, CX
    SUB  AX, BX
    PUSH BX
    MOV  CX, AX
CFR_Sp:
    CMP  CX, 0
    JE   CFR_SpDone
    MOV  BYTE PTR [DI], ' '
    INC  DI
    DEC  CX
    JMP  CFR_Sp
CFR_SpDone:
    POP  CX

CFR_CopyPhase:
CFR_Copy:
    CMP  CX, 0
    JE   CFR_Done
    MOV  AL, [SI]
    CMP  AL, 0
    JE   CFR_Fill
    CMP  AL, 0Dh
    JE   CFR_Fill
    CMP  AL, 0Ah
    JE   CFR_Fill
    MOV  [DI], AL
    INC  SI
    INC  DI
    DEC  CX
    JMP  CFR_Copy
CFR_Fill:
    MOV  BYTE PTR [DI], ' '
    INC  DI
    DEC  CX
    CMP  CX, 0
    JNE  CFR_Fill

CFR_Done:
    POP  DI
    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
CopyFixedRight ENDP

ExtractFields PROC
    PUSH AX
    PUSH CX
    PUSH SI
    PUSH DI

    LEA  SI, lineBuf

    LEA  DI, accNoBuf
    MOV  CX, ACCNO_LEN
    REP  MOVSB
    MOV  BYTE PTR [DI], 0
    INC  SI

    LEA  DI, nameBuf
    MOV  CX, NAME_LEN
    REP  MOVSB
    MOV  BYTE PTR [DI], 0
    LEA  DI, nameBuf
    CALL TrimTrailing
    INC  SI

    LEA  DI, pinBuf
    MOV  CX, PIN_LEN
    REP  MOVSB
    MOV  BYTE PTR [DI], 0
    LEA  DI, pinBuf
    CALL TrimTrailing
    INC  SI

    LEA  DI, balBuf
    MOV  CX, BAL_LEN
    REP  MOVSB
    MOV  BYTE PTR [DI], 0
    LEA  DI, balBuf
    CALL TrimLeading
    LEA  DI, balBuf
    CALL StripCRLF

    POP  DI
    POP  SI
    POP  CX
    POP  AX
    RET
ExtractFields ENDP

TrimTrailing PROC
    PUSH AX
    PUSH BX
    PUSH DI
    MOV  BX, DI

TT_Find:
    MOV  AL, [DI]
    CMP  AL, 0
    JE   TT_Back
    INC  DI
    JMP  TT_Find

TT_Back:
    DEC  DI
TT_Loop:
    CMP  DI, BX
    JB   TT_Done
    MOV  AL, [DI]
    CMP  AL, ' '
    JNE  TT_Done
    MOV  BYTE PTR [DI], 0
    DEC  DI
    JMP  TT_Loop

TT_Done:
    POP  DI
    POP  BX
    POP  AX
    RET
TrimTrailing ENDP

TrimLeading PROC
    PUSH AX
    PUSH SI
    PUSH DI
    MOV  SI, DI
TL_Skip:
    MOV  AL, [SI]
    CMP  AL, ' '
    JNE  TL_Copy
    INC  SI
    JMP  TL_Skip
TL_Copy:
    MOV  AL, [SI]
    MOV  [DI], AL
    INC  SI
    INC  DI
    CMP  AL, 0
    JNE  TL_Copy
    POP  DI
    POP  SI
    POP  AX
    RET
TrimLeading ENDP

StripCRLF PROC
    PUSH AX
    PUSH SI
    PUSH DI
    MOV  SI, DI
SL_Loop:
    MOV  AL, [SI]
    CMP  AL, 0
    JE   SL_Done
    CMP  AL, 0Dh
    JE   SL_Skip
    CMP  AL, 0Ah
    JE   SL_Skip
    MOV  [DI], AL
    INC  DI
SL_Skip:
    INC  SI
    JMP  SL_Loop
SL_Done:
    MOV  BYTE PTR [DI], 0
    POP  DI
    POP  SI
    POP  AX
    RET
StripCRLF ENDP

AsciiToWord PROC
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  AX, 0
    MOV  BX, 10

ATW_Skip:
    MOV  CL, [SI]
    CMP  CL, ' '
    JNE  ATW_Loop
    INC  SI
    JMP  ATW_Skip

ATW_Loop:
    MOV  CL, [SI]
    CMP  CL, 0
    JE   ATW_Done
    CMP  CL, '0'
    JB   ATW_Done
    CMP  CL, '9'
    JA   ATW_Done
    MUL  BX
    SUB  CL, '0'
    XOR  CH, CH
    ADD  AX, CX
    INC  SI
    JMP  ATW_Loop

ATW_Done:
    POP  DX
    POP  CX
    POP  BX
    RET
AsciiToWord ENDP

WordToAscii4 PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI

    MOV  BX, 10
    ADD  DI, 3

    MOV  CX, 4
WTA_Loop:
    XOR  DX, DX
    DIV  BX
    ADD  DL, '0'
    MOV  [DI], DL
    DEC  DI
    LOOP WTA_Loop

    POP  DI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
WordToAscii4 ENDP

PrintWordDecimal PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  BX, 10
    MOV  CX, 0
PWD_Ext:
    XOR  DX, DX
    DIV  BX
    PUSH DX
    INC  CX
    CMP  AX, 0
    JNE  PWD_Ext
PWD_Print:
    POP  DX
    ADD  DL, '0'
    MOV  AH, 02h
    INT  21h
    LOOP PWD_Print

    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PrintWordDecimal ENDP

Print32Decimal PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV  BX, AX
    MOV  CX, DX

    LEA  DI, numDispBuf
    ADD  DI, 11
    MOV  BYTE PTR [DI], '$'
    DEC  DI
    MOV  SI, 10

P32_Loop:
    MOV  AX, CX
    XOR  DX, DX
    DIV  SI
    MOV  CX, AX

    MOV  AX, BX
    DIV  SI
    MOV  BX, AX

    ADD  DL, '0'
    MOV  [DI], DL
    DEC  DI

    MOV  AX, BX
    OR   AX, CX
    JNZ  P32_Loop

    INC  DI
    MOV  SI, DI
    POP  DI

P32_Print:
    MOV  AL, [SI]
    CMP  AL, '$'
    JE   P32_Done
    MOV  DL, AL
    MOV  AH, 02h
    INT  21h
    INC  SI
    JMP  P32_Print

P32_Done:
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
Print32Decimal ENDP

OpenFileRead PROC
    MOV  AH, 3Dh
    MOV  AL, 0
    LEA  DX, fname
    INT  21h
    JC   OFR_Done
    MOV  fhandle, AX
OFR_Done:
    RET
OpenFileRead ENDP

OpenFileAppend PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  AH, 3Dh
    MOV  AL, 2
    LEA  DX, fname
    INT  21h
    JNC  OFA_Seek

    MOV  AH, 3Ch
    MOV  CX, 0
    LEA  DX, fname
    INT  21h
    JC   OFA_Done
    MOV  fhandle, AX
    JMP  OFA_Done

OFA_Seek:
    MOV  fhandle, AX
    MOV  AH, 42h
    MOV  AL, 2
    MOV  BX, fhandle
    MOV  CX, 0
    MOV  DX, 0
    INT  21h

OFA_Done:
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
OpenFileAppend ENDP

OpenFileRW PROC
    MOV  AH, 3Dh
    MOV  AL, 2
    LEA  DX, fname
    INT  21h
    JC   OFRW_Done
    MOV  fhandle, AX
OFRW_Done:
    RET
OpenFileRW ENDP

CloseFile PROC
    PUSH AX
    PUSH BX
    MOV  AH, 3Eh
    MOV  BX, fhandle
    INT  21h
    POP  BX
    POP  AX
    RET
CloseFile ENDP

SeekFile PROC
    PUSH BX
    PUSH CX
    MOV  CX, DX
    MOV  DX, AX
    MOV  AH, 42h
    MOV  AL, 0
    MOV  BX, fhandle
    INT  21h
    POP  CX
    POP  BX
    RET
SeekFile ENDP

FindRecordOffset PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL OpenFileRead
    JC   FRO_NotFound

    MOV  tempNum, 0

FRO_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   FRO_NFClose
    CMP  AX, REC_LEN
    JNE  FRO_NFClose

    LEA  SI, lineBuf
    LEA  DI, srchAccNo
    MOV  CX, ACCNO_LEN
    CALL CompareN
    JNE  FRO_Next

    CALL CloseFile
    MOV  AX, tempNum
    MOV  DX, 0
    CLC
    JMP  FRO_Done

FRO_Next:
    ADD  tempNum, REC_LEN
    JMP  FRO_Loop

FRO_NFClose:
    CALL CloseFile
FRO_NotFound:
    STC
    MOV  AX, 0
    MOV  DX, 0

FRO_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    RET
FindRecordOffset ENDP

FindAndPrintRecord PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL OpenFileRead
    JC   FAP_NotFound

FAP_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   FAP_NFClose
    CMP  AX, REC_LEN
    JNE  FAP_NFClose

    LEA  SI, lineBuf
    LEA  DI, srchAccNo
    MOV  CX, ACCNO_LEN
    CALL CompareN
    JNE  FAP_Loop

    CALL CloseFile
    CALL ExtractFields

    ; Search result also shows no PIN for security consistency
    LEA  DX, msgViewHdr
    CALL PrintStr
    LEA  DX, msgViewRow
    CALL PrintStr
    LEA  DX, accNoBuf
    CALL PrintStrNull
    LEA  DX, msgViewSep1
    CALL PrintStr
    LEA  DX, nameBuf
    CALL PrintStrNull
    LEA  DX, msgViewSep1
    CALL PrintStr
    LEA  DX, balBuf
    CALL PrintStrNull
    LEA  DX, msgViewEnd
    CALL PrintStr
    LEA  DX, msgViewFtr
    CALL PrintStr

    CLC
    JMP  FAP_Done

FAP_NFClose:
    CALL CloseFile
FAP_NotFound:
    STC

FAP_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
FindAndPrintRecord ENDP

RewriteFileExcluding PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL OpenFileRead
    JC   RFE_NotFound

    MOV  tempNum, 0
    MOV  tempNum2, 0

RFE_Count:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   RFE_CountDone
    CMP  AX, REC_LEN
    JNE  RFE_CountDone
    INC  tempNum
    JMP  RFE_Count

RFE_CountDone:
    CALL CloseFile
    CMP  tempNum, 0
    JE   RFE_NotFound

    CALL OpenFileRead
    JC   RFE_NotFound

    MOV  AH, 3Ch
    MOV  CX, 0
    LEA  DX, tmpfname
    INT  21h
    JC   RFE_Close1
    MOV  tmpHandle, AX

RFE_Loop:
    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h
    JC   RFE_LoopDone
    CMP  AX, REC_LEN
    JNE  RFE_LoopDone

    LEA  SI, lineBuf
    LEA  DI, srchAccNo
    PUSH CX
    MOV  CX, ACCNO_LEN
    CALL CompareN
    POP  CX
    JE   RFE_Skip

    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 40h
    MOV  BX, tmpHandle
    INT  21h
    JMP  RFE_Loop

RFE_Skip:
    MOV  tempNum2, 1
    JMP  RFE_Loop

RFE_LoopDone:
    MOV  AH, 3Eh
    MOV  BX, fhandle
    INT  21h
    MOV  AH, 3Eh
    MOV  BX, tmpHandle
    INT  21h

    CMP  tempNum2, 0
    JE   RFE_NotFound2

    MOV  AH, 41h
    LEA  DX, fname
    INT  21h

    MOV  AH, 56h
    LEA  DX, tmpfname
    LEA  DI, fname
    INT  21h

    CLC
    JMP  RFE_Done

RFE_Close1:
    CALL CloseFile
RFE_NotFound:
RFE_NotFound2:
    STC

RFE_Done:
    POP  DI
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
RewriteFileExcluding ENDP

ReadCurrentRecord PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    CALL OpenFileRead
    JC   RCR_Done

    MOV  AX, tempNum
    MOV  DX, 0
    CALL SeekFile

    LEA  DX, lineBuf
    MOV  CX, REC_LEN
    MOV  AH, 3Fh
    MOV  BX, fhandle
    INT  21h

    CALL CloseFile
    CALL ExtractFields

RCR_Done:
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
ReadCurrentRecord ENDP

ReadBalFromRecord  PROC
    CALL ReadCurrentRecord
    RET
ReadBalFromRecord  ENDP

ReadNameFromRecord PROC
    CALL ReadCurrentRecord
    RET
ReadNameFromRecord ENDP

CopyAccNoBufFromSearch PROC
    PUSH CX
    PUSH SI
    PUSH DI
    LEA  SI, srchAccNo
    LEA  DI, accNoBuf
    MOV  CX, ACCNO_LEN+1
    REP  MOVSB
    POP  DI
    POP  SI
    POP  CX
    RET
CopyAccNoBufFromSearch ENDP

CompareN PROC
    PUSH AX
    PUSH BX

CN_Loop:
    CMP  CX, 0
    JE   CN_Equal
    MOV  AL, [SI]
    MOV  BL, [DI]
    CMP  AL, BL
    JNE  CN_Done
    INC  SI
    INC  DI
    DEC  CX
    JMP  CN_Loop

CN_Equal:
    CMP  AX, AX

CN_Done:
    POP  BX
    POP  AX
    RET
CompareN ENDP

ReadInput PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI

    MOV  DI, DX

    PUSH DI
    PUSH CX
    LEA  DI, inputBuf
    MOV  CX, 30
    MOV  AL, 0
    REP  STOSB
    POP  CX
    POP  DI

    MOV  inputLen, 0

    MOV  AX, CX
    INC  AX
    CMP  AX, 29
    JBE  RI_SetMax
    MOV  AX, 29
RI_SetMax:
    MOV  inputMax, AL

    LEA  DX, inputMax
    MOV  AH, 0Ah
    INT  21h

    LEA  SI, inputBuf
    MOV  CL, inputLen
    XOR  CH, CH

RI_Copy:
    CMP  CX, 0
    JE   RI_Done
    MOV  AL, [SI]
    CMP  AL, 0
    JE   RI_Done
    CMP  AL, 0Dh
    JE   RI_Done
    CMP  AL, 0Ah
    JE   RI_Done
    MOV  [DI], AL
    INC  SI
    INC  DI
    DEC  CX
    JMP  RI_Copy

RI_Done:
    MOV  BYTE PTR [DI], 0

    LEA  DI, inputBuf
    MOV  CX, 30
    MOV  AL, 0
    REP  STOSB

    POP  DI
    POP  SI
    POP  CX
    POP  BX
    POP  AX
    RET
ReadInput ENDP

; ---------------------------------------------------------------------------
; FlushKB
; ---------------------------------------------------------------------------
; Drains every pending keystroke from the BIOS keyboard buffer so that
; leftover Enter-key presses (or any other buffered chars) from previous
; INT 21h/0Ah ReadInput calls cannot ghost-trigger the next GetChar or
; PressAnyKey wait.
;
; Method: INT 16h AH=01h peeks at the buffer without blocking.
;   ZF=1  -> buffer is empty -> done.
;   ZF=0  -> a key is waiting -> consume it with AH=00h, repeat.
;
; Preserves AX (caller's value is irrelevant here, but saved for clean contract).
; ---------------------------------------------------------------------------
FlushKB PROC
    PUSH AX

FKB_Check:
    MOV  AH, 01h          ; BIOS peek: is a key waiting?
    INT  16h
    JZ   FKB_Done         ; ZF=1 -> buffer empty, stop
    MOV  AH, 00h          ; consume the waiting key
    INT  16h
    JMP  FKB_Check        ; repeat until buffer is truly empty

FKB_Done:
    POP  AX
    RET
FlushKB ENDP

GetChar PROC
    MOV  AH, 01h
    INT  21h
    RET
GetChar ENDP

PrintStr PROC
    MOV  AH, 09h
    INT  21h
    RET
PrintStr ENDP

PrintStrNull PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV  SI, DX
PSN_Loop:
    MOV  AL, [SI]
    CMP  AL, 0
    JE   PSN_Done
    MOV  DL, AL
    MOV  AH, 02h
    INT  21h
    INC  SI
    JMP  PSN_Loop
PSN_Done:
    POP  SI
    POP  DX
    POP  AX
    RET
PrintStrNull ENDP

PrintCRLF PROC
    PUSH AX
    PUSH DX
    LEA  DX, crlf
    MOV  AH, 09h
    INT  21h
    POP  DX
    POP  AX
    RET
PrintCRLF ENDP

ClearScreen PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  AH, 06h
    MOV  AL, 0
    MOV  BH, 07h
    MOV  CH, 0
    MOV  CL, 0
    MOV  DH, 24
    MOV  DL, 79
    INT  10h

    MOV  AH, 02h
    MOV  BH, 0
    MOV  DH, 0
    MOV  DL, 0
    INT  10h

    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
ClearScreen ENDP

PressAnyKey PROC
    PUSH AX
    PUSH DX
    CALL FlushKB           ; drain buffer before waiting for user keypress
    LEA  DX, msgPressKey
    CALL PrintStr
    CALL GetChar
    CALL PrintCRLF
    POP  DX
    POP  AX
    RET
PressAnyKey ENDP

END MAIN
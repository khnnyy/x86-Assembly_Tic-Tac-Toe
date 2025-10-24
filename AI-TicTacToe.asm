org 100h      

jmp startProgram    

;-----OTHER MESSAGES--------------------------------
presskey db 'Press any key to continue...' , '$'
cleargrid db 'Clearing Grid...Please Wait.' , '$'
printgrid db 'Printing Grid...Please Wait.' , '$'
removepresskey db '                            ' , '$'
again db 'Play Again? (y/n)' , '$'      

;----FIRST PAGE DISPLAY (LOGO AND DEV TAG)----------

devtag db 'DEVELOPED BY AL-KHADEEM ABUBAKAR AND MAYCEE JADE TORIBIO', '$'
HorizontalLineLogo db '--------------', '$'
firstLineLogo db 'T  |  I  |  C', '$'
secondLineLogo db 'T  |  A  |  C', '$'  
thirdLineLogo db 'T  |  O  |  E', '$'    

;----SECOND PAGE DISPLAY (RULES)----------------------  
rules db 'Game Rules:', '$' 
r1 db '1. Players will take turns.', '$' 
r2 db '2. Player 1 will start the game.', '$' 
r3 db '3. Player 1 will set "O" and Player 2 will set "X".', '$'   
r4 db '4. Players will click the cell they want to mark', '$'
r5 db '5. Set 3 of your marks horizontally, vertically', '$'
r6 db 'or diagonally to win.', '$' 
r7 db '6. First to win 2 rounds wins the game!.', '$'

;----THIRD PAGE DISPLAY (GAME)-------------------------

;SCORES
scoreTitle db 'SCORES', '$'    
p1scoreTitle db 'Player 1 (O): 0', '$'
p2scoreTitle db 'Player 2 (X): 0', '$'      

;BOARD
;row db '       |       |      ', '$' 
;horizontal db '-----------------------', '$'
; Horizontal and vertical solid lines
row db '         ', 0B3h, '         ', 0B3h, '         ', '$'
lastrow db 0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C5h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C5h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h, '$'

vline db 0B3h, '$'
hline db 0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h,0C4h, '$'
dline2 db 02Fh, '$'
dline1 db '\', '$'

guideline db '=$',0
colcursor db 0
rowline db '|$', 0
rowcursor db 0 

turncounter db 0
maxturns db 9

player1 db 0
player2 db 0

;GAME CONDITIONS!
tie db 'Its a Tie!', '$'
p1won db ' Player 1 takes the round!', '$'
p2won db ' Player 2 takes the round!', '$'
p1Wins db ' Player 1 Wins!', '$'
p2Wins db ' Player 2 Wins!', '$'

scoreof1 db '1', '$'
scoreof2 db '2', '$'  

;QUADRANT WIN CONDITION    1 CIRCLE, 2 CROSS
q1con db 0
q2con db 0
q3con db 0
q4con db 0
q5con db 0
q6con db 0
q7con db 0
q8con db 0
q9con db 0

resetFig db '       ', '$' 

;FIGURE       
c1 db ' * * * ', '$'
c2 db '*     *', '$'
c3 db '*  *  *', '$'
c4 db '*     *', '$'
c5 db ' * * * ', '$'

x1 db '*     *$', 0
x2 db ' *   * $', 0
x3 db '   *   $', 0     
x4 db ' *   * $', 0
x5 db '*     *$', 0  

;--AI
aiwon db 0
humanwon db 0
depth db 0


;----CALL FUNCTIONS---------------        

clearScreen:
    mov ah, 06h        ; BIOS scroll function
    mov al, 0          ; Number of lines to scroll (0 = clear entire screen)
    mov bh, 07h        ; Attribute for blank spaces (white on black background)
    mov cx, 0          ; Upper-left corner of the screen (row 0, column 0)
    mov dx, 184Fh      ; Lower-right corner of the screen (row 24, column 79)
    int 10h            ; Call BIOS interrupt to clear screen    
    
    ret
    
printStringFunction:
    mov ah, 09h
    int 21h
    
    ret
    
centerColumn:  
    mov ah, 02h            ; BIOS function to set cursor position
    mov bh, 0              ; Page number (0 for standard text mode)
    ;mov dh, 11             ; Row (center vertically)
    mov dl, 13             ; Column (center horizontally based on message length)
    
    ret
    
centerColumnForLogo:
    mov ah, 02h            ; BIOS function to set cursor position
    mov bh, 0              ; Page number (0 for standard text mode)
    ;mov dh, 11             ; Row (center vertically)
    mov dl, 35             ; Column (center horizontally based on message length)
    
    ret    
    
centerColumnForRules:
    mov ah, 02h            ; BIOS function to set cursor position
    mov bh, 0              ; Page number (0 for standard text mode)
    ;mov dh, 11             ; Row (center vertically)
    mov dl, 7             ; Column (center horizontally based on message length)
    
    ret    
    
printHorizontalLine:
    lea dx, HorizontalLineLogo
    call printStringFunction  
  
    ret  
    
scoreCursor:
    mov ah, 02h           ; BIOS function to set cursor position
    mov bh, 0             ; Page number (0 for standard text mode)
    mov dh, 10             ; Row 0 (top row)
    mov dl, 9             ; Column 0 (leftmost column)
    
    ret 
    
boardCursor:
    mov ah, 02h           ; BIOS function to set cursor position
    mov bh, 0             ; Page number (0 for standard text mode)
    mov dh, 3             ; Row 0 (top row)
    mov dl, 34             ; Column 0 (leftmost column)
    
    ret
    
    
init:
    mov [rowcursor], 0
    mov [colcursor], 0
    call cursor
    
    ret 
    
    
;----CALL FUNCTION FOR PAGES----     
    
displayFirstPage:  

    ;-----------LOGO-----------------

    call centerColumnForLogo
    mov dh, 5
    int 10h
    
    lea dx, firstLineLogo
    call printStringFunction
    
    call centerColumnForLogo
    mov dh, 6
    int 10h
    
    call printHorizontalLine
              
    call centerColumnForLogo
    mov dh, 7
    int 10h
    
    lea dx, secondLineLogo
    call printStringFunction
    
    call centerColumnForLogo
    mov dh, 8
    int 10h
    
    call printHorizontalLine  
    
    call centerColumnForLogo
    mov dh, 9
    int 10h   
    
    lea dx, thirdLineLogo
    call printStringFunction    
              
              
              
;-----------DEV TAG-----------------              
      
    call centerColumn
    mov dh, 11  
    int 10h

    ; Display the message
    lea dx, devtag          
    call printStringFunction 
    
    mov ah, 02h            ; BIOS function to set cursor position
    mov bh, 0              ; Page number (0 for standard text mode)
    mov dh, 12             ; Row (center vertically)
    mov dl, 30             ; Column (center horizontally based on message length)
    int 10h
    
    lea dx, pressKey         ; Load address of the string into DX  
    call printStringFunction    
    
    ret  
    
    
displaySecondPage: 

    call centerColumnForRules
    mov dh, 7
    int 10h
    
    lea dx, rules
    call printStringFunction   
    
    call centerColumnForRules
    mov dh, 8
    int 10h
    
    lea dx, r1
    call printStringFunction
        
    call centerColumnForRules
    mov dh, 9
    int 10h
    
    lea dx, r2
    call printStringFunction

    call centerColumnForRules
    mov dh, 10
    int 10h
    
    lea dx, r3
    call printStringFunction
    
    call centerColumnForRules
    mov dh, 11
    int 10h
    
    lea dx, r4
    call printStringFunction       
    
    call centerColumnForRules
    mov dh, 12
    int 10h
    
    lea dx, r5
    call printStringFunction 

    call centerColumnForRules
    mov dh, 13
    int 10h

    lea dx, r6
    call printStringFunction 

    call centerColumnForRules
    mov dh, 14
    int 10h

    lea dx, r7
    call printStringFunction 
     
    call centerColumnForRules
    mov dh, 15
    int 10h
    
    lea dx, pressKey
    call printStringFunction 
    
    ret
    
displayGamePage:
    xor ax, ax
    xor bx, bx
    xor cx, cx
    xor dx, dx
    xor si, si
    mov player1, 0
    mov player2, 0
    call reinitializeScores
    call resetGame
    call clearScreen   
    call textcursor
    call cursor
    lea dx, printgrid
    call printStringFunction
    
    ;DISPLAY SCORE PART
    call scoreCursor
    int 10h       
    
    lea dx, scoreTitle
    call printStringFunction
    
    call scoreCursor
    mov dh, 11
    int 10h       
    
    lea dx, p1scoreTitle
    call printStringFunction    
    
    call scoreCursor
    mov dh, 12
    int 10h 
    
    lea dx, p2scoreTitle
    call printStringFunction    
    
    ;DISPLAY BOARD  
    ;call boardCursor
    ;mov dh, 0
    ;int 10h
    
    ;lea dx, row
    ;call printStringFunction   
    
    mov cl, 3
    ;mov bl, 0
    
    call printBoardLoop
    
    call checkGame
     
        
    ret 
    

printBoardLoop:
    ; Set cursor position (based on CL)
    call boardCursor
    mov dh, cl           ; Set row based on CL
    int 10h              ; Set cursor position

    ; Print row
    lea dx, row
    call printStringFunction

    ; Check if CL matches any of the specified values
    add cl, 1            ; Increment CL
    cmp cl, 08h
    je call horizontalCheck
    cmp cl, 0Eh
    je call horizontalCheck
    cmp cl, 0x14
    je  call horizontalCheck
    call printBoardLoop    ; Continue loop if no match 
    
    ret

horizontalCheck: 
    add bl, 1            ; Increment BL       
    ; Check if BL reached 2
    cmp bl, 2
    jg  removewait      ; End function if BL equals 2
    
    call boardCursor     ; Position cursor for horizontal line
    mov dh, cl
    int 10h              ; Set cursor position

    ; Print horizontal line
    lea dx, lastrow
    call printStringFunction
    
    add cl, 1
    call printBoardLoop   ; Continue looping if BL < 2   
    
    ret

colorPrint:
    mov ah, 09         ; Function 09h: Display string
    mov cx, 7h
    mov bh, 0           ; Page number (0)
    mov bl, 0Eh         ; Color attribute: Light yellow on black
    int 10h             ; Call BIOS interrupt 10h to set colors
    
    ret 
    
defaultcolorPrint:
    mov ah, 09         ; Function 09h: Display string
    mov cx, 7h
    mov bh, 0           ; Page number (0)
    mov bl, 07h         ; Color attribute: Light yellow on black
    int 10h             ; Call BIOS interrupt 10h to set colors
    
    ret 

removewait:
    call textcursor
    call cursor
    lea dx, removepresskey
    call printStringFunction
    
    jmp waitloop

endFunction:                                                     
    ;call guidelineprint
    ;call rowlineprint
    
     
    
    
    ; Terminate or end the function here (example using DOS exit)
    mov ah, 4Ch          ; DOS function to terminate program
    int 21h  
    
    ret  
     
reinitializeScores:
    mov byte ptr [scoreof1], '1' ; Set scoreof1 to '1'
    mov byte ptr [scoreof1 + 1], '$' ; Ensure the terminator is correct
    
    mov byte ptr [scoreof2], '2' ; Set scoreof2 to '2'
    mov byte ptr [scoreof2 + 1], '$' ; Ensure the terminator is correct
    
    ret
    
        
;-----------GUIDE LINES----------------- 
textcursor:
    mov [colcursor], 4
    mov [rowcursor], 18
    ret

cursor:
    mov ah, 02         
    mov bh, 0           
    mov dh, [rowcursor] 
    mov dl, [colcursor]           
    int 10h             
    
    ret
    
guidelineprint:
    call init
    mov [colcursor], 33
    call cursor
    mov cl, 24
    call loopguide
    
    ret

loopguide:
    lea dx, guideline
    call printStringFunction
    inc [colcursor]
    call cursor
    dec cl
    jnz loopguide
    
    ret

rowlineprint:
    call init
    mov [rowcursor], 20
    call cursor
    mov cl, 79
    call rowloop
    
    ret
    
rowloop:
    lea dx, rowline
    call printStringFunction
    inc [rowcursor]
    dec cl
    jnz rowloop
    
    ret
    
;----------PLACEMENT------------------   
q1: 
    mov [colcursor], 35
    mov [rowcursor], 3
    call cursor
    
    ret
    
q2: 
    mov [colcursor], 45
    mov [rowcursor], 3
    call cursor
    
    ret
    
q3: 
    mov [colcursor], 55
    mov [rowcursor], 3
    call cursor
    
    ret
    
q4: 
    mov [colcursor], 35
    mov [rowcursor], 9
    call cursor
    
    ret
    
q5: 
    mov [colcursor], 45
    mov [rowcursor], 9
    call cursor
    
    ret
    
q6: 
    mov [colcursor], 55
    mov [rowcursor], 9
    call cursor
    
    ret
    
q7: 
    mov [colcursor], 35
    mov [rowcursor], 15
    call cursor
    
    ret
    
q8: 
    mov [colcursor], 45
    mov [rowcursor], 15
    call cursor
    
    ret
    
q9: 
    mov [colcursor], 55
    mov [rowcursor], 15
    call cursor
    
    ret


 
;----------FIGURES------------------
resetFigure:
    lea dx, resetFig
    call defaultcolorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, resetFig
    call defaultcolorPrint    
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, resetFig      
    call defaultcolorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, resetFig      
    call defaultcolorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, resetFig      
    call defaultcolorPrint
    call printStringFunction
    
    ret

circle:
    call checkTurn
    lea dx, c1    
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c2          
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c3            
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c4            
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c5            
    call printStringFunction
    
    ret   
    
setQuadrantPosition:
    cmp al, 1               ; Check if quadrant 1
    je q1
    cmp al, 2               ; Check if quadrant 2
    je q2
    cmp al, 3               ; Check if quadrant 3
    je q3
    cmp al, 4               ; Check if quadrant 4
    je q4
    cmp al, 5               ; Check if quadrant 5
    je q5
    cmp al, 6               ; Check if quadrant 6
    je q6
    cmp al, 7               ; Check if quadrant 7
    je q7
    cmp al, 8               ; Check if quadrant 8
    je q8
    cmp al, 9               ; Check if quadrant 9
    je q9
    ret                     ; Return if no valid quadrant is selected
    
colorCircle:     
    ;call setQuadrantPosition 
    call checkTurn
    lea dx, c1      
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c2
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c3     
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c4     
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, c5     
    call colorPrint
    call printStringFunction    
    
    ret
    
cross:
    call checkTurn
    lea dx, x1       
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x2            
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x3            
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x4            
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x5            
    call printStringFunction
    
    ret
    
colorCross:     
    ;call setQuadrantPosition 
    call checkTurn
    lea dx, x1      
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x2
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x3     
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x4     
    call colorPrint
    call printStringFunction
    inc rowcursor
    call cursor
    lea dx, x5     
    call colorPrint
    call printStringFunction    
    
    ret
   
    
;----------LINE WIN PRINT------------------

winH:
    lea dx, hline
    call printStringFunction
    
    ret
    

winV:
    mov cl, 17
    call winVloop
    
    ret
    
winVloop:
    lea dx, vline
    call printStringFunction
    inc rowcursor
    call cursor
    dec cl
    jnz winVloop
    
    ret
    

winD1:
    mov cl, 6            ; Number of symbols to print
    mov bl, 2             ; Loop counter to track every two iterations
    call winD1loop       ; Call the loop to start printing
    
    ret

winD1loop:
    lea dx, dline1        ; Load the address of the string to print
    call printStringFunction  ; Print the string at the current cursor position
    inc rowcursor         ; Move down one row
    inc colcursor         ; Move one column to the right (first increment)
    call cursor           ; Update the cursor position

    dec bl                ; Decrement the inner loop counter (bl)
    jnz winD1loop         ; If counter is not zero, repeat the loop
    
    dec cl
    jz back
    ; After two iterations, increment colcursor by 1 (first increment)
    inc colcursor         ; Increment colcursor once
    call cursor           ; Update cursor position
    
    lea dx, dline1        ; Load the address of the string to print
    call printStringFunction  ; Print the string at the current cursor position
    inc rowcursor         ; Move down one row
    inc colcursor         ; Move one column to the right (first increment)
    call cursor
    
    ; Go back to the loop and after another iteration, increment colcursor by 1 (second increment)
    inc colcursor         ; Increment colcursor again
    call cursor           ; Update cursor position after second increment

    ; Reset the loop counter (bl) and continue
    mov bl, 2             ; Reset bl back to 2 (to count for the next two iterations)
    cmp cl, 0                ; Decrement the main counter (cl)
    jne winD1loop         ; If cl is not zero, continue the loop

winD2:
    mov cl, 6            ; Number of symbols to print
    mov bl, 2             ; Loop counter to track every two iterations
    call winD2loop       ; Call the loop to start printing
    
    ret

winD2loop:
    lea dx, dline2        ; Load the address of the string to print
    call printStringFunction  ; Print the string at the current cursor position
    dec rowcursor         ; Move down one row
    inc colcursor         ; Move one column to the right (first increment)
    call cursor           ; Update the cursor position

    dec bl                ; Decrement the inner loop counter (bl)
    jnz winD2loop         ; If counter is not zero, repeat the loop
    
    dec cl
    jz back
    ; After two iterations, increment colcursor by 1 (first increment)
    inc colcursor         ; Increment colcursor once
    call cursor           ; Update cursor position
    
    lea dx, dline2        ; Load the address of the string to print
    call printStringFunction  ; Print the string at the current cursor position
    dec rowcursor         ; Move down one row
    inc colcursor         ; Move one column to the right (first increment)
    call cursor
    
    ; Go back to the loop and after another iteration, increment colcursor by 1 (second increment)
    inc colcursor         ; Increment colcursor again
    call cursor           ; Update cursor position after second increment

    ; Reset the loop counter (bl) and continue
    mov bl, 2             ; Reset bl back to 2 (to count for the next two iterations)
    cmp cl, 0                ; Decrement the main counter (cl)
    jne winD2loop         ; If cl is not zero, continue the loop



back:
    ret
 
        
    
;----------LINE WIN QUADRANT------------------

checkWinCircle:
    ; Check rows
    cmp [q1con], 1
    je checkWin1Circle
back1Circle:
    cmp [q4con], 1
    je checkWin2Circle
back2Circle:
    cmp [q7con], 1
    je checkWin3Circle

    ; Check columns
back3Circle:
    cmp [q1con], 1
    je checkWin4Circle
back4Circle:
    cmp [q2con], 1
    je checkWin5Circle
back5Circle:
    cmp [q3con], 1
    je checkWin6Circle

    ; Check diagonals
back6Circle:
    cmp [q1con], 1
    je checkWin7Circle
back7Circle:
    cmp [q7con], 1
    je checkWin8Circle
back8Circle:
    jmp checkWinCross ; No Circle win, check for Cross win

checkWin1Circle:
    cmp [q2con], 1
    jne back1Circle
    cmp [q3con], 1
    je win1Circle
    jne back1Circle
    
checkWin2Circle:
    cmp [q5con], 1
    jne back2Circle
    cmp [q6con], 1
    je win2Circle
    jne back2Circle
    
checkWin3Circle:
    cmp [q8con], 1
    jne back3Circle
    cmp [q9con], 1
    je win3Circle
    jne back3Circle
         
checkWin4Circle:
    cmp [q4con], 1
    jne back4Circle
    cmp [q7con], 1
    je win4Circle
    jne back4Circle
     
checkWin5Circle:
    cmp [q5con], 1
    jne back5Circle
    cmp [q8con], 1
    je win5Circle
    jne back5Circle
    
checkWin6Circle:
    cmp [q6con], 1
    jne back6Circle
    cmp [q9con], 1
    je win6Circle
    jne back6Circle
        
checkWin7Circle:
    cmp [q5con], 1
    jne back7Circle
    cmp [q9con], 1
    je win7Circle
    jne back7Circle
    
checkWin8Circle:
    cmp [q5con], 1
    jne back8Circle
    cmp [q3con], 1
    je win8Circle
    jne back8Circle
     
    
checkWinCross:
    ; Check rows
    cmp [q1con], 2
    je checkWin1Cross
    
back1Cross:
    cmp [q4con], 2
    je checkWin2Cross

back2Cross:
    cmp [q7con], 2
    je checkWin3Cross

back3Cross:    ; Check columns
    cmp [q1con], 2
    je checkWin4Cross 
    
back4Cross:
    cmp [q2con], 2
    je checkWin5Cross
    
back5Cross:    
    cmp [q3con], 2
    je checkWin6Cross

back6Cross:    ; Check diagonals
    cmp [q1con], 2
    je checkWin7Cross
back7Cross:
    cmp [q7con], 2
    je checkWin8Cross

back8Cross:
    ret ; No win for either Circle or Cross
    
checkWin1Cross:
    cmp [q2con], 2
    jne back1Cross
    cmp [q3con], 2
    je win1Cross
    jne back1Cross
    
checkWin2Cross:
    cmp [q5con], 2
    jne back2Cross
    cmp [q6con], 2
    je win2Cross
    jne back2Cross
    
checkWin3Cross:
    cmp [q8con], 2
    jne back3Cross
    cmp [q9con], 2
    je win3Cross
    jne back3Cross   
    
checkWin4Cross:
    cmp [q4con], 2
    jne back4Cross
    cmp [q7con], 2
    je win4Cross
    jne back4Cross
     
checkWin5Cross:
    cmp [q5con], 2
    jne back5Cross
    cmp [q8con], 2
    je win5Cross
    jne back5Cross

checkWin6Cross:
    cmp [q6con], 2
    jne back6Cross
    cmp [q9con], 2
    je win6Cross
    jne back6Cross   
    
checkWin7Cross:
    cmp [q5con], 2
    jne back7Cross
    cmp [q9con], 2
    je win7Cross
    jne back7Cross
    
checkWin8Cross:
    cmp [q5con], 2
    jne back8Cross
    cmp [q3con], 2
    je win8Cross
    jne back8Cross
    
    
;----------RESET GAME------------------ 

player1Win:
    call clearScreen
    mov [colcursor], 32
    mov [rowcursor], 11
    call cursor
    lea dx, p1Wins
    call printStringFunction
    call playAgain
    
    
    ret
    
player2Win:
    call clearScreen
    mov [colcursor], 32
    mov [rowcursor], 11
    call cursor
    lea dx, p2Wins
    call printStringFunction
    call playAgain
    
    
    ret
    
resetGrid:
    cmp [q1con], 0
    jne  resetq1     
    cmp [q2con], 0
    jne  resetq2
    cmp [q3con], 0
    jne  resetq3
    cmp [q4con], 0
    jne  resetq4
    cmp [q5con], 0
    jne  resetq5
    cmp [q6con], 0
    jne  resetq6
    cmp [q7con], 0
    jne  resetq7
    cmp [q8con], 0
    jne  resetq8
    cmp [q9con], 0
    jne  resetq9 
    
resetGame:    
    mov [maxturns], 9
    mov [q1con], 0
    mov [q2con], 0
    mov [q3con], 0 
    mov [q4con], 0
    mov [q5con], 0
    mov [q6con], 0
    mov [q7con], 0
    mov [q8con], 0
    mov [q9con], 0
    mov [turncounter], 0
    
    
    ret
    
resetq1:            
    mov [q1con], 0
    call q1
    call resetFigure
    jmp resetGrid

resetq2:            
    mov [q2con], 0
    call q2
    call resetFigure
    jmp resetGrid

resetq3:            
    mov [q3con], 0
    call q3
    call resetFigure
    jmp resetGrid

resetq4:            
    mov [q4con], 0
    call q4
    call resetFigure
    jmp resetGrid

resetq5:            
    mov [q5con], 0
    call q5
    call resetFigure
    jmp resetGrid

resetq6:            
    mov [q6con], 0
    call q6
    call resetFigure
    jmp resetGrid

resetq7:            
    mov [q7con], 0
    call q7
    call resetFigure
    jmp resetGrid

resetq8:            
    mov [q8con], 0
    call q8
    call resetFigure
    jmp resetGrid

resetq9:            
    mov [q9con], 0
    call q9
    call resetFigure
    jmp resetGrid
                     
                     
;----------PLACE WINNING------------------
;CIRCLE-----------------
q1circle:
    mov [q1con], 1 
    ret
    
q2circle:
    mov [q2con], 1    
    ret
    
q3circle:
    mov [q3con], 1   
    ret
    
    
q4circle:
    mov [q4con], 1
    ret

q5circle:
    mov [q5con], 1 
    ret
    
q6circle:
    mov [q6con], 1 
    ret
    
q7circle:
    mov [q7con], 1  
    ret   
    
q8circle:
    mov [q8con], 1 
    ret
    
q9circle:
    mov [q9con], 1
    ret
    
    
;CROSS---------------------------    
q1cross:
    mov [q1con], 2
    ret
    
q2cross:
    mov [q2con], 2
    ret
    
q3cross:
    mov [q3con], 2
    ret
    
    
q4cross:
    mov [q4con], 2
    ret

q5cross:
    mov [q5con], 2
    ret
    
q6cross:
    mov [q6con], 2
    ret
    
q7cross:
    mov [q7con], 2
    ret
        
q8cross:
    mov [q8con], 2
    ret
    
q9cross:
    mov [q9con], 2
    ret
    
inc1:
    inc turncounter
    dec maxturns
    ret
    
    
dec1:
    dec turncounter
    dec maxturns
    ret

;----------COMPARE WINNING------------------


    
checkQ1con:
    cmp [turncounter], 1
    jz q1circle
    cmp [turncounter], 0
    je q1cross
    ret
    
checkQ2con:
    cmp [turncounter], 1
    jz q2circle
    cmp [turncounter], 0
    je q2cross
    ret

checkQ3con:
    cmp [turncounter], 1
    jz q3circle
    cmp [turncounter], 0
    je q3cross
    ret
    
checkQ4con:
    cmp [turncounter], 1
    jz q4circle
    cmp [turncounter], 0
    je q4cross
    ret
    
checkQ5con:
    cmp [turncounter], 1
    jz q5circle
    cmp [turncounter], 0
    je q5cross
    ret
    
checkQ6con:
    cmp [turncounter], 1
    jz q6circle
    cmp [turncounter], 0
    je q6cross
    ret
    
checkQ7con:
    cmp [turncounter], 1
    jz q7circle
    cmp [turncounter], 0
    je q7cross
    ret
    
checkQ8con:
    cmp [turncounter], 1
    jz q8circle
    cmp [turncounter], 0
    je q8cross
    ret
    
checkQ9con:
    cmp [turncounter], 1
    jz q9circle
    cmp [turncounter], 0
    je q9cross
    ret 
    
;----------WINNING PRINT------------------

win1PrintCircle:
    call q1
    call colorCircle    
    call q2
    call colorCircle  
    call q3
    call colorCircle     
    ret
    
win2PrintCircle:
    call q4
    call colorCircle    
    call q5
    call colorCircle  
    call q6
    call colorCircle  
    ret
     
win3PrintCircle:
    call q7
    call colorCircle    
    call q8
    call colorCircle  
    call q9
    call colorCircle
    ret
    
win4PrintCircle:
    call q1
    call colorCircle    
    call q4
    call colorCircle  
    call q7
    call colorCircle  
    ret

win5PrintCircle:
    call q2
    call colorCircle    
    call q5
    call colorCircle  
    call q8
    call colorCircle 
    ret
    
win6PrintCircle:
    call q3
    call colorCircle    
    call q6
    call colorCircle  
    call q9
    call colorCircle  
    ret
     
win7PrintCircle:
    call q1
    call colorCircle    
    call q5
    call colorCircle  
    call q9
    call colorCircle 
    ret
    
win8PrintCircle:
    call q3
    call colorCircle    
    call q5
    call colorCircle  
    call q7
    call colorCircle 
    ret  

win1PrintCross:
    call q1
    call colorCross   
    call q2
    call colorCross 
    call q3
    call colorCross 
    ret
    
win2PrintCross:
    call q4
    call colorCross   
    call q5
    call colorCross 
    call q6
    call colorCross  
    ret
     
win3PrintCross:
    call q7
    call colorCross   
    call q8
    call colorCross 
    call q9
    call colorCross   
    ret
    
win4PrintCross:
    call q1
    call colorCross   
    call q4
    call colorCross 
    call q7
    call colorCross  
    ret

win5PrintCross:
    call q2
    call colorCross   
    call q5
    call colorCross 
    call q8
    call colorCross   
    ret
    
win6PrintCross:
    call q3
    call colorCross   
    call q6
    call colorCross 
    call q9
    call colorCross    
    ret
     
win7PrintCross:
    call q1
    call colorCross   
    call q5
    call colorCross 
    call q9
    call colorCross   
    ret
    
win8PrintCross:
    call q3
    call colorCross   
    call q4
    call colorCross 
    call q7
    call colorCross   
    ret        



    
;----------WINNING QUADRANT------------------   
win1Circle:              
    call win1PrintCircle
    inc player1
    call p1Score
    jmp gameLoop
    
win2Circle:    
    inc player1 
    call win2PrintCircle
    call p1Score
    jmp gameLoop
    
win3Circle:
    inc player1
    call win3PrintCircle
    call p1Score 
    jmp gameLoop
    
win4Circle:
    inc player1 
    call win4PrintCircle
    call p1Score
    jmp gameLoop
    
win5Circle:    
    inc player1 
    call win5PrintCircle
    call p1Score    
    jmp gameLoop
    
win6Circle:    
    inc player1 
    call win6PrintCircle
    call p1Score    
    jmp gameLoop
    
win7Circle:    
    inc player1 
    call win7PrintCircle
    call p1Score
    jmp gameLoop
    
win8Circle:    
    inc player1  
    call win8PrintCircle
    call p1Score
    jmp gameLoop      

    
win1Cross: 
    inc player2 
    call win1PrintCross
    call p2Score
    jmp gameLoop
    
win2Cross:     
    inc player2 
    call win2PrintCross
    call p2Score    
    jmp gameLoop
    
win3Cross:     
    inc player2
    call win3PrintCross
    call p2Score    
    jmp gameLoop
    
win4Cross:     
    inc player2 
    call win4PrintCross
    call p2Score    
    jmp gameLoop
    
win5Cross:     
    inc player2  
    call win5PrintCross
    call p2Score    
    jmp gameLoop
    
win6Cross:     
    inc player2 
    call win6PrintCross
    call p2Score    
    jmp gameLoop
    
win7Cross:     
    inc player2  
    call win7PrintCross
    call p2Score
    jmp gameLoop
    
win8Cross:     
    inc player2 
    call win8PrintCross
    call p2Score
    jmp gameLoop  
    

simulateAI:
    cmp [aiwon],  

checkgametie:

checkaiwon:

checkhumanwon:

checkleftmoves:
    

;------------------GAME LOOP!!!!!!!!!!-------------------

gameLoop:  
    call checkGame    
   

resetBoard:    
    call textcursor
    call cursor
    lea dx, presskey
    call printStringFunction
    
    mov ah, 07   
    int 21h
    
    call textcursor
    call cursor
    lea dx, removepresskey
    call printStringFunction
    
    call textcursor
    call cursor
    lea dx, cleargrid
    call printStringFunction
                  
    mov [colcursor], 4
    mov [rowcursor], 16
    call cursor
    lea dx, removepresskey
    call printStringFunction              
                  
    call resetGrid
    
    call textcursor
    call cursor
    lea dx, removepresskey
    call printStringFunction 
    
    jmp waitLoop
    
itsaTie:
    mov [colcursor], 11
    mov [rowcursor], 16
    call cursor
    lea dx, tie
    call printStringFunction
    
    jmp resetBoard
    
playAgain:
    call textcursor
    call cursor
    lea dx, again
    call printStringFunction
    mov ah, 08
    int 21h
    cmp al, 'y'
    je gameAgain
    cmp al, 'n'
    je endFunction
    jne playAgain


gameAgain:
    call clearScreen
    mov [maxturns], 9
    mov [q1con], 0
    mov [q2con], 0
    mov [q3con], 0 
    mov [q4con], 0
    mov [q5con], 0
    mov [q6con], 0
    mov [q7con], 0
    mov [q8con], 0
    mov [q9con], 0
    mov [turncounter], 0  
    mov [p1Wins], 0
    mov [p2Wins], 0
    mov [scoreof1], 0
    mov [scoreof2], 0
    mov [tie], 0
    mov [player1], 0
    mov [player2], 0    
    mov ax, 3
    int 10h
    call displayGamePage
    
;------------------CHECK SCORES----------------

p1Score:
    mov [colcursor], 4
    mov [rowcursor], 16
    call cursor
    lea dx, p1won
    call printStringFunction
    mov [colcursor], 23
    mov [rowcursor], 11
    call cursor
    cmp [player1], 1
    je score1
    cmp [player1], 2
    je score2
    
    ret
    
p2Score:
    mov [colcursor], 4
    mov [rowcursor], 16
    call cursor
    lea dx, p2won
    call printStringFunction
    mov [colcursor], 23
    mov [rowcursor], 12
    call cursor
    cmp [player2], 1
    je score1
    cmp [player2], 2
    je score2
    
    ret    
    
score1:
    lea dx, scoreof1
    call printStringFunction
    ret
    
score2:
    lea dx, scoreof2
    call printStringFunction
    ret

checkGame:
    cmp [player1], 2
    je player1Win
    cmp [player2], 2
    je player2Win
    
    ret       

checkTurnPrint:
    cmp [turncounter], 0
    jz circle
    cmp [turncounter], 1
    je cross
    jmp waitLoop
    
    ret
    

checkTurn:
    cmp [turncounter], 0
    jz inc1
    cmp [turncounter], 1
    je dec1
     
    
    ret

endGame:
    int 20h
    ret
                 

waitForClick:
    ; Clear registers and setup
    xor ax, ax
    xor bx, bx
    xor cx, cx
    xor dx, dx
    xor si, si

waitLoop:
    cmp [maxturns], 0
    jz itsaTie
    
    ; Get mouse status and position
    mov ax, 3           ; Function to get mouse button status and position
    int 33h             ; Call mouse interrupt

    test bx, 1          ; Check if the left button is pressed
    jz waitLoop         ; If not pressed, wait again

    ; Store Y position in SI, convert X to columns
    mov si, dx
    mov ax, cx
    shr ax, 3           ; Convert to columns
    mov cx, ax

    ; Convert Y position to rows
    mov ax, si
    shr ax, 4           ; Convert to rows
    mov bx, ax

    ; Check each quadrant based on boundaries and display circle
    
    
check_Q1:    ; Q1: x:33-43, y:1-3
    cmp cx, 33
    jl check_Q2
    cmp cx, 43
    jg check_Q2
    cmp bx, 1
    jl check_Q2
    cmp bx, 3
    jg check_Q2
    cmp [q1con], 0
    je callq1
    jmp waitLoop
    
callq1:
    call q1
    call checkTurnPrint
    call checkQ1con
    call checkWinCircle
    jmp waitLoop
    
check_Q2:
    ; Q2: x:44-52, y:1-3
    cmp cx, 44
    jl check_Q3
    cmp cx, 52
    jg check_Q3
    cmp bx, 1
    jl check_Q3
    cmp bx, 3
    jg check_Q3
    cmp [q2con], 0
    je callq2
    jmp waitLoop
    
callq2:
    call q2
    call checkTurnPrint
    call checkQ2con
    call checkWinCircle
    jmp waitLoop
    
check_Q3:
    ; Q3: x:54-62, y:1-3
    cmp cx, 54
    jl check_Q4
    cmp cx, 62
    jg check_Q4
    cmp bx, 1
    jl check_Q4
    cmp bx, 3
    jg check_Q4
    cmp [q3con], 0
    je callq3
    jmp waitLoop
    
callq3:
    call q3   
    call checkTurnPrint
    call checkQ3con
    call checkWinCircle
    jmp waitLoop
    
check_Q4:
    ; Q4: x:33-43, y:4-6
    cmp cx, 33
    jl check_Q5
    cmp cx, 43
    jg check_Q5
    cmp bx, 4
    jl check_Q5
    cmp bx, 6
    jg check_Q5
    cmp [q4con], 0
    je callq4
    jmp waitLoop
    
callq4:
    call q4    
    call checkTurnPrint
    call checkQ4con
    call checkWinCircle
    jmp waitLoop
    
check_Q5:
    ; Q5: x:44-52, y:4-6
    cmp cx, 44
    jl check_Q6
    cmp cx, 52
    jg check_Q6
    cmp bx, 4
    jl check_Q6
    cmp bx, 6
    jg check_Q6
    cmp [q5con], 0
    je callq5
    jmp waitLoop

callq5:    
    call q5    
    call checkTurnPrint
    call checkQ5con
    call checkWinCircle
    jmp waitLoop
    
check_Q6:
    ; Q6: x:54-62, y:4-6
    cmp cx, 54
    jl check_Q7
    cmp cx, 62
    jg check_Q7
    cmp bx, 4
    jl check_Q7
    cmp bx, 6
    jg check_Q7
    cmp [q6con], 0
    je callq6
    jmp waitLoop
    
callq6:
    call q6      
    call checkTurnPrint
    call checkQ6con
    call checkWinCircle
    jmp waitLoop
    
check_Q7:
    ; Q7: x:33-43, y:7-9
    cmp cx, 33
    jl check_Q8
    cmp cx, 43
    jg check_Q8
    cmp bx, 7
    jl check_Q8
    cmp bx, 9
    jg check_Q8
    cmp [q7con], 0
    je callq7
    jmp waitLoop
    
callq7:    
    call q7  
    call checkTurnPrint
    call checkQ7con
    call checkWinCircle
    jmp waitLoop
    
check_Q8:
    ; Q8: x:44-52, y:7-9
    cmp cx, 44
    jl check_Q9
    cmp cx, 52
    jg check_Q9
    cmp bx, 7
    jl check_Q9
    cmp bx, 9
    jg check_Q9
    cmp [q8con], 0
    je callq8
    jmp waitLoop

callq8:
    call q8
    call checkTurnPrint
    call checkQ8con
    call checkWinCircle
    jmp waitLoop
    
check_Q9:
    ; Q9: x:54-62, y:7-9
    cmp cx, 54
    jl waitLoop
    cmp cx, 62
    jg waitLoop
    cmp bx, 7
    jl waitLoop
    cmp bx, 9
    jg waitLoop
    cmp [q9con], 0
    je callq9
    jmp waitLoop    

callq9:
    call q9
    call checkTurnPrint
    call checkQ9con
    call checkWinCircle    
    jmp waitLoop
    
startProgram:   
    ; Set video mode and initialize game page and mouse
    
    call displayFirstPage 
     
    mov ah, 07   
    int 21h 
 
    call clearScreen
    
    ;Display Second Page     
    call displaySecondPage  
    
    mov ah, 07   
    int 21h 
    
    mov ax, 3
    int 10h
    call displayGamePage
    
    
    mov ax, 0
    int 33h
    mov ax, 1
    int 33h
    call waitForClick
    ret

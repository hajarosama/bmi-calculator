.MODEL SMALL         
.STACK 100H          

.DATA                  
MSA DB ' ==================== WELCOME TO OUR PROJECT ====================$'  
MSB DB ' ******************** BMI CALCULATOR ********************$'       

MSD DB ' Input your height in cm:$'  ;  height input
MSE DB ' Input your weight in kg:$'  ;  weight input

MSH DB ' "Your weight is: under-weight"$'  ; Message for underweight category
MSG DB ' "Your weight is: perfect"$'       ; Message for normal weight category
MSF DB ' "Your weight is: over-weight"$'   ; Message for overweight category

; Instructions for underweight
MSK1 DB ' " 1.Eat more and sleep 8 hours a day."$'                   
MSK2 DB ' " 2.Absorb high calorie food (potato, rice, chicken breast etc.)"$'  
MSK3 DB ' " 3.Drink at least 3L water per day."$'                     
MSK4 DB ' " 4.Eat vegetables and 1 glass of milk and egg daily."$'   

; Instructions for overweight
MSL1 DB ' " 1.Try to follow a low calorie healthy diet."$'          
MSL2 DB ' " 2.Eat high protein & vegetables, avoid fast food."$'    
MSL3 DB ' " 3.Do some workout (walking, running, crunching)."$'   

; for normal weight
MSN DB ' Congratulation..! Keep it up.$'  


MSM1 DB ' " Press 1 to Recalculate."$'   
MSM2 DB ' " Press 2 to EXIT."$'          
MSM3 DB '          ********THANK YOU********$'  

HEIGHT DW ?  ; Variable to store height 
WEIGHT DW ?  ; Variable to store weight 
BMI DW ?     ; Variable to store calculated BMI * 100 (for precision)




.CODE                  
MAIN PROC             
.STARTUP               ; Initialize the program (sets up DS and SS)


; Welcome message
LEA DX, MSA            
MOV AH, 9              
INT 21H               

CALL NL                
CALL NL                

LEA DX, MSB           
MOV AH, 9             
INT 21H
                
CALL NL                
CALL NL                

START:                 ; Label for the start of input/calculation loop

CALL NL                
CALL NL                


; Read height

LEA DX, MSD            
MOV AH, 9              
INT 21H  
              
CALL READNUM           ; Call procedure to read a number from input
MOV HEIGHT, AX         ; Store in HEIGHT variable
CALL NL                

; Read weight

LEA DX, MSE            ; Load prompt for weight
MOV AH, 9              
INT 21H                

CALL READNUM           
MOV WEIGHT, AX         ; Store in WEIGHT variable
CALL NL                

;----------------------
; Calculate BMI
; BMI = (weight * 10000) / (height * height)  ; This gives BMI kg/m
; To get BMI * 100 for precision, adjust with remainder
;----------------------



MOV AX, HEIGHT         
MUL AX                 
MOV CX, AX             

MOV AX, WEIGHT         
MOV BX, 10000          
MUL BX                 

DIV CX                 ; Divide DX:AX by CX (height^2), quotient in AX (integer BMI), remainder in DX


; Now, calculate BMI * 100 for precision = integer_BMI * 100 + (remainder * 100) / height^2

MOV SI, AX             ; Save integer BMI in SI
MOV AX, DX             ; remainder in AX.
MOV DX, 0               
MOV BX, 100            
MUL BX                 
DIV CX                 ; Divide DX:AX by CX (height^2), quotient in AX (fractional part)

MOV DI, AX             ; Save fractional part in DI
MOV AX, SI             
MOV BX, 100            
MUL BX                

ADD AX, DI             ; Add fractional part to AX (total BMI * 100)
MOV BMI, AX            ; Store the final BMI * 100 in BMI variable



; Check BMI

CMP BMI, 1850          
JL UNDER               

CMP BMI, 2500          
JL PERFECT       

JMP OVER               


; Underweight
UNDER:                 
CALL NL                
CALL NL                
LEA DX, MSH            
MOV AH, 9              
INT 21H                
CALL NL       
        
LEA DX, MSK1           ; Instructions for underweight
MOV AH, 9              
INT 21H                
CALL NL               
LEA DX, MSK2           
MOV AH, 9              
INT 21H                
CALL NL                
LEA DX, MSK3         
MOV AH, 9             
INT 21H                
CALL NL                
LEA DX, MSK4           
MOV AH, 9              
INT 21H                
JMP MENU              


; Perfect weight

PERFECT:               
CALL NL                
CALL NL                
LEA DX, MSG            
MOV AH, 9              
INT 21H                
CALL NL                
CALL NL                
LEA DX, MSN            ;  congratulatory message
MOV AH, 9             
INT 21H                
JMP MENU               


; Overweight

OVER:                  
CALL NL               
CALL NL                
LEA DX, MSF            
MOV AH, 9              
INT 21H                
CALL NL 
               
LEA DX, MSL1 ; Instructions for overweight       
MOV AH, 9             
INT 21H                
CALL NL                
LEA DX, MSL2           
MOV AH, 9           
INT 21H                
CALL NL               
LEA DX, MSL3          
MOV AH, 9            
INT 21H               


; Menu for Recalculate or Exit

MENU:                  
CALL NL              
CALL NL                
LEA DX, MSM1           
MOV AH, 9              
INT 21H                
CALL NL                
LEA DX, MSM2           
MOV AH, 9              
INT 21H       
         
MOV AH, 1              ; read character from input
INT 21H                ; Read character into AL

CMP AL, '1'            
JNE CHECK2             

JMP START              ;  START (recalculate BMI AGAIN)

CHECK2:                
CMP AL, '2'            
JNE MENU               ; jump back to MENU (invalid input)
JMP EXIT2              ; jump to EXIT2

EXIT2:                
CALL NL                
CALL NL                
LEA DX, MSM3           ; thank you message
MOV AH, 9             
INT 21H 
               
MOV AH, 4CH            ;  terminate program
INT 21H                


; Read number routine 

READNUM PROC           ; Define READNUM procedure to read a multi-digit number
    XOR BX, BX         ; Clear BX (initialize to 0)
READ_LOOP:             
    MOV AH, 1          
    INT 21H           
    
    CMP AL, 0DH        
    JE DONE            ; If Enter, jump to DONE
    
    CMP AL, '0'        
    JB READ_LOOP       
    
    CMP AL, '9'        ; Check if greater than '9' (invalid)
    JA READ_LOOP       ; If invalid, loop back
    
    SUB AL, '0'        ; Convert ASCII to number (subtract '0')
    MOV AH, 0          ; Clear AH
    MOV CX, AX         ; Save the digit in CX
    MOV AX, 10         ; Move 10 into AX
    MUL BX             ; Multiply BX by 10 (shift left for next digit), result in DX:AX
    ADD AX, CX         ; Add the digit to AX
    MOV BX, AX         ; Store back in BX
    JMP READ_LOOP      ; Loop back for next digit
DONE:                  ; Label when done reading
    MOV AX, BX         ; Move the final number from BX to AX
    RET                ; Return from procedure
READNUM ENDP           ; End of procedure


; New line routine

NL:                    ; Define NL procedure for new line
MOV AH, 2              ; DOS function 2: print character
MOV DL, 0DH            ; Carriage return (CR)
INT 21H                ; Print CR
MOV DL, 0AH            ; Line feed (LF)
INT 21H                ; Print LF
RET                    

MAIN ENDP              ; End of main procedure
END MAIN               ; End of program, entry point is MAIN
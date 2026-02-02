include 'emu8086.inc'

.model small
.stack 100h

.data

; DATABASE ARRAYS (MAX 5 RECORDS)

maxRecords db 5
count      db 3        

srNo    db 1,2,3,0,0
family  db 5,8,6,0,0
water   db 60,80,70,0,0
flour   db 20,30,15,0,0
pulses  db 5,8,6,0,0

menu db 13,10, "--- Remote Area Manager ---",13,10
     db "1) Add New Record",13,10
     db "2) Show Records",13,10
     db "3) Show Total Records",13,10
     db "4) Exit",13,10
     db "Enter choice: $"

msg_sr      db 13,10,"Enter Sr#: $"
msg_family  db 13,10,"Enter Family Members: $"
dup_msg     db 13,10,"Error: Duplicate Sr#! ",13,10,"$"
full_msg    db 13,10,"Error: Database Full!",13,10,"$"

totFamily dw 0  
totWater  dw 0
totFlour  dw 0
totPulse  dw 0
tempSr    db ?

.code
main proc
    mov ax,@data
    mov ds,ax

menu_loop:
    lea dx,menu
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    sub al,'0'
    
    cmp al,1
    je  do_add_record
    cmp al,2
    je  do_show_records
    cmp al,3
    je  do_show_totals
    cmp al,4
    je  do_exit
    jmp menu_loop

do_add_record:
    call add_record
    jmp menu_loop

do_show_records:
    call show_records
    jmp menu_loop

do_show_totals:
    call show_totals
    jmp menu_loop

do_exit:
    mov ah,4Ch
    int 21h
main endp


; SUB-PROCEDURES (Defined outside main)


add_record proc
    mov al,count
    cmp al,maxRecords
    jae db_is_full

    lea dx,msg_sr
    mov ah,09h
    int 21h
    mov ah,01h
    int 21h
    sub al,'0'
    mov tempSr, al

    ; Duplicate Check
    xor cx,cx
    mov cl,count
    mov si,0
check_dup:
    cmp cl, 0
    je  save_data
    mov bl, srNo[si]
    cmp bl, tempSr
    je  is_duplicate
    inc si
    loop check_dup

save_data:
    xor bx, bx
    mov bl, count
    mov al, tempSr
    mov srNo[bx], al
    ; To keep this simple for your task, we increment count here
 
    inc count
    printn
    print "Record Sr# added successfully."
    ret

is_duplicate:
    lea dx,dup_msg
    mov ah,09h
    int 21h
    ret

db_is_full:
    lea dx,full_msg
    mov ah,09h
    int 21h
    ret
add_record endp

show_records proc
    printn
    xor cx,cx
    mov cl,count
    mov si,0
show_loop:
    print "Sr#: "
    xor ax, ax
    mov al, srNo[si]
    call print_any_num
    print " | Fam: "
    xor ax, ax
    mov al, family[si]
    call print_any_num
    printn ""
    inc si
    loop show_loop
    ret
show_records endp

show_totals proc
    mov totFamily, 0
    mov totWater, 0

    xor cx, cx
    mov cl, count
    mov si, 0
total_loop:
    xor ax, ax
    mov al, family[si]
    add totFamily, ax
    mov al, water[si]
    add totWater, ax
    inc si
    loop total_loop

    printn
    print "Total Family: "
    mov ax, totFamily
    call print_any_num
    printn
    print "Total Water: "
    mov ax, totWater
    call print_any_num
    printn
    ret
show_totals endp

print_any_num proc
    push ax
    push bx
    push cx
    push dx
    mov cx, 0       
    mov bx, 10      
divide_loop:
    mov dx, 0
    div bx          
    push dx         
    inc cx
    cmp ax, 0
    jne divide_loop
display_digits:
    pop dx
    add dl, '0'     
    mov ah, 02h
    int 21h
    loop display_digits
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_any_num endp

end main
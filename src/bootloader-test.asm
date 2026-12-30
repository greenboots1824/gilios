; bootloader estagio 1 - x86 16-bit (AMD e Intel)(EU ESPERO...), BIOS/MBR
[BITS 16]
[ORG 0x7C00]

start:
    jmp 0x0000:main          ; normaliza CS:IP (alguns BIOS entram em 07C0:0000)

main:
    cli
    xor ax, ax
    mov ds, ax               ; DS = 0
    mov es, ax               ; ES = 0
    mov ss, ax               ; SS = 0
    mov sp, 0x7C00           ; pilha abaixo do bootloader(talvez)
    sti

    mov byte [boot_drive], dl ; preserva o drive de boot dado pelo BIOS(testei)

    mov si, msg_boot
    call print_string

    ; le o setor 2 (CHS 0/0/2 = LBA 1) para 0x0000:0x0500(nao testei)
    mov ax, 0x0000
    mov es, ax
    mov bx, 0x0500
    mov dl, [boot_drive]
    mov ch, 0x00             ; cilindro 0
    mov dh, 0x00             ; cabeca 0
    mov cl, 0x02             ; setor 2 (comeca em 1)
    call read_sector

    mov si, 0x0500
    call print_string

halt:
    cli
.halt_loop:
    hlt
    jmp .halt_loop

; INT 0x10: imprimir caractere / string 
print_char:
    mov ah, 0x0E             ; teletipo
    mov bh, 0x00             ; pagina 0
    mov bl, 0x07             ; branco sobre preto, e vise versa
    int 0x10
    ret

print_string:
    cld
.loop:
    lodsb                    ; AL = [DS:SI], SI++
    test al, al
    jz .done
    call print_char
    jmp .loop
.done:
    ret

;  INT 0x13: ler 1 setor, com 3 tentativas(pretendo aumentar) 
read_sector:
    mov byte [retries], 3
.retry:
    mov ah, 0x02             ; ler setores
    mov al, 0x01             ; 1 setor
    int 0x13
    jnc .check
    dec byte [retries]
    jz .fail
    xor ah, ah               ; reset do disco
    int 0x13
    jmp .retry
.check:
    cmp al, 0x01             ; AL = setores realmente lidos
    je .done
    dec byte [retries]
    jz .fail
    jmp .retry
.done:
    ret
.fail:
    mov si, msg_error
    call print_string
    jmp halt

msg_boot   db "Bootloader x86 está lendo setor 2...", 13, 10, 0
msg_error  db "erro de leitura do disco!(se der)", 13, 10, 0
boot_drive db 0
retries    db 0

times 510 - ($ - $$) db 0
dw 0xAA55                    ; assinatura do setor de boot

;  estagio 2 (o que o bootloader le e imprime) 
db "esse carai passou com sucesso em 0x0000:0x0500!!!!!!!!", 13, 10, 0

; completa ate 1.44 MiB para virar imagem de floppy direto!
times 1474560 - ($ - $$) db 0

; Deus abencoe esse codigo --
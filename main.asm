format ELF64 

section '.text' executable 
public main as '_start'

print_i64:
  sub rsp, 24

  xor rsi, rsi
 
  mov eax, edi

  mov edi, 10
  mov rcx, 22

  mov qword [rsp], 0
  mov qword [rsp+8], 0
  mov qword [rsp+16], 0

  mov byte [rsp+23], 0x0a

  test rax, rax
  jns .loop
  mov sil, byte '-'
  neg rax

.loop:
  cqo
  idiv rdi
  
  add dl, byte '0'
  mov byte [rsp+rcx], dl
  dec rcx
  test rax, rax
  jne .loop

  mov byte [rsp+rcx], sil

  mov rax, 1
  mov rdi, 1
  lea rsi, [rsp+rcx]
  mov rdx, 24
  sub rdx, rcx
  syscall
  
  add rsp, 24
ret

print_i32:
  sub rsp, 16

  xor rsi, rsi
 
  mov eax, edi

  mov edi, 10
  mov rcx, 14

  mov qword [rsp], 0
  mov qword [rsp+8], 0

  mov byte [rsp+15], 0x0a

  test eax, eax
  jns .loop
  mov sil, byte '-'
  neg eax

.loop:
  cdq
  idiv edi
  
  add dl, byte '0'
  mov byte [rsp+rcx], dl
  dec rcx
  test eax, eax
  jne .loop

  mov byte [rsp+rcx], sil

  mov rax, 1
  mov rdi, 1
  lea rsi, [rsp+rcx]
  mov rdx, 16
  sub rdx, rcx
  syscall
  
  add rsp, 16
ret

main:
  test byte [rsp], 2
  jnz .try_read_file
  mov rax, 1
  mov rdi, 1
  lea rsi, [usage]
  mov rdx, usage_len
  syscall
  jmp .exit

.try_read_file:
;open
  mov rax, 02
  mov rdi, [rsp+16]
  xor rsi, rsi
  xor rdx, rdx
  syscall

  test rax, rax
  jns .get_file_length
  mov rax, 1
  mov rdi, 1
  lea rsi, [unable_to_open_file]
  mov rdx, unable_to_open_file_len
  syscall
  jmp .exit

.get_file_length:
  mov r15, rax
;lseek
  mov rax, 8
  mov rdi, r15
  mov rsi, 0
  mov rdx, 2
  syscall

  test rax, rax
  jnz .map_file
  mov rax, 1
  mov rdi, 1
  lea rsi, [file_was_empty]
  mov rdx, file_was_empty_len
  syscall
  jmp .exit
 
.map_file:
  mov r14, rax

  mov rax, 9
  xor rdi, rdi
  mov rsi, r14
  mov rdx, 1
  mov r10, 1
  mov r8, r15 
  xor r9, r9
  syscall

  mov r13, rax
  inc rax
  jnz .read_bitmap_file_header
  mov rax, 1
  mov rdi, 1
  lea rsi, [unable_to_map_file]
  mov rdx, unable_to_map_file_len
  syscall
  jmp .exit

.read_bitmap_file_header:
;close
  mov rax, 3
  mov rdi, r15
  syscall

;check file signature
  cmp word [r13], 0x4d42 ;BM
  je .test_length
  mov rax, 1
  mov rdi, 1
  lea rsi, [invalid_file_format]
  mov rdx, invalid_file_format_len
  syscall
  jmp .exit

.test_length:
  mov edi, [r13+2]
  cmp [r13+2], r14

  je .length_valid
  mov rax, 1
  mov rdi, 1
  lea rsi, [file_lengths_did_not_match]
  mov rdx, file_lengths_did_not_match_len
  syscall
  jmp .exit

.length_valid:
  test dword [r13+6], 0xffff
  je .reserved_valid
  mov rax, 1
  mov rdi, 1
  lea rsi, [file_header_malformed] 
  mov rdx, file_header_malformed_len
  syscall
  jmp .exit

.reserved_valid:
  mov eax, [r13+14]
  cmp rax, 56

  je .bitmap_info_header_v3

  mov rax, 1
  mov rdi, 1
  lea rsi, [todo]
  mov rdx, todo_len
  syscall
  jmp .exit

.bitmap_info_header_v3:
;bisize
  mov edi, [r13+14]
  call print_i32
;biWidth
  mov edi, [r13+18]
  call print_i64
;biHeight
  mov edi, [r13+22]
  call print_i64
;biPlanes
  mov di, [r13+26]
  call print_i32
;biBitCount
  mov di, [r13+28]
  call print_i32
;biCompression
  mov edi, [r13+30]
  call print_i32
;biSizeImage
  mov edi, [r13+34]
  call print_i32
;biXPelsPerMeter
  mov edi, [r13+38]
  call print_i64
;biYPelsPerMeter
  mov edi, [r13+42]
  call print_i64
;biClrUsed
  mov edi, [r13+46]
  call print_i32
;biClrImportant
  mov edi, [r13+50]
  call print_i32
;data
  mov edi, [r13+54]
  call print_i64



  jmp .exit



.exit:
  mov rax, 60
  mov rdi, 0
  syscall

section '.data'

todo db 'TODO: not implemented', 0x0a
todo_len = $-todo

usage db 'Usage: asman <FILE>',0x0a
usage_len = $-usage

unable_to_open_file db 'Was unable to open file',0x0a
unable_to_open_file_len = $-unable_to_open_file

file_was_empty db 'There was nothing to read from file',0x0a
file_was_empty_len = $-file_was_empty

unable_to_map_file db 'Failed to map file into memory',0x0a
unable_to_map_file_len= $-unable_to_map_file

invalid_file_format db 'File is not bmp file', 0x0a
invalid_file_format_len = $-invalid_file_format

file_lengths_did_not_match db 'File lengths did not match', 0x0a
file_lengths_did_not_match_len = $-file_lengths_did_not_match

file_header_malformed db 'File header malformed', 0x0a
file_header_malformed_len = $-file_header_malformed


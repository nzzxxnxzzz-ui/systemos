.global syscall
.global write
.global read

.text

// long syscall(long sysno, long a0, long a1, long a2, long a3, long a4, long a5)
syscall:
    mov x8, x0
    mov x0, x1
    mov x1, x2
    mov x2, x3
    mov x3, x4
    mov x4, x5
    mov x5, x6
    svc #0
    ret

// ssize_t write(int fd, const void* buf, size_t count)
write:
    mov x8, #64
    svc #0
    ret

// ssize_t read(int fd, void* buf, size_t count)
read:
    mov x8, #63
    svc #0
    ret

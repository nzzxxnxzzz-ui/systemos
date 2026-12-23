
extern long sysc(long, long, long, long, long, long, long);

extern long write(int, char*, usize);
extern long read(int, char*, usize);

#STDIN  = 0;
#STDOUT = 1;
#STDERR = 2;


// =====================================================
// POINTER CONVERSION
// =====================================================

long ptr_to_long(void* ptr) {
    return ptr as long;
}

void* long_to_ptr(long address) {
    return address as void*;
}


// =====================================================
// INPUT
// =====================================================

long readln(char* buffer, usize capacity) {
    usize index = 0;

    while (index + 1 < capacity) {
        char ch;

        long result = read(
            STDIN,
            &ch,
            1 as usize
        );

        if (result <= 0 as long) {
            break;
        }

        if (ch == '\n') {
            break;
        }

        buffer[index] = ch;
        index += 1 as usize;
    }

    buffer[index] = '\0';

    return index as long;
}


// =====================================================
// INTEGER SCANNER
// =====================================================

##long scanum() {
    [64]char buffer;

    long length = readln(buffer, 64 as usize);
    long result = 0;
    long sign = 1;

    usize index = 0;

    if (length > 0 as long && buffer[0] == '-') {
        sign = (1 as long) - (2 as long);
        index = 1 as usize;
    }

    while (index < (length as usize)) {
        char ch = buffer[index];

        if (ch < '0' || ch > '9') {
            break;
        }

        result = result * (10 as long)
               + ((ch as long) - ('0' as long));

        index += 1 as usize;
    }

    return result * sign;
}
##


// =====================================================
// PROCESS SYSCALLS
// =====================================================

long clone(
    long flags,
    void* stack,
    long* parent_tid,
    long* child_tid,
    long tls
) {
    return sysc(
        220 as long,
        flags,
        stack as long,
        parent_tid as long,
        tls,
        child_tid as long,
        0 as long
    );
}


long execve(
    char* path,
    char** argv,
    char** envp
) {
    return sysc(
        221 as long,
        path as long,
        argv as long,
        envp as long,
        0 as long,
        0 as long,
        0 as long
    );
}


long wait4(
    long pid,
    int* status,
    int options,
    void* usage
) {
    return sysc(
        260 as long,
        pid,
        status as long,
        options as long,
        usage as long,
        0 as long,
        0 as long
    );
}


// =====================================================
// SYSTEM COMMAND
// =====================================================

long systemout(char* command) {
    long pid = clone(
        17 as long,
        null,
        null,
        null,
        0 as long
    );

    if (pid < 0 as long) {
        return pid;
    }

    if (pid == 0 as long) {
        char* shell = "/bin/sh";

        [4]char* args;

        args[0] = shell;
        args[1] = "-c";
        args[2] = command;
        args[3] = null;

        long exec_ret = execve(
            shell,
            args,
            null
        );

        // execve hanya kembali jika gagal.
        long exit_ret = sysc(
            93 as long,
            127 as long,
            0 as long,
            0 as long,
            0 as long,
            0 as long,
            0 as long
        );

        return -1 as long;
    }

    int status = 0;

    long wait_ret = wait4(
        pid,
        &status,
        0,
        null
    );

    if (wait_ret < 0 as long) {
        return wait_ret;
    }

    return status as long;
}

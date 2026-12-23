Extern long syscall(
    long,
    long,
    long,
    long,
    long,
    long,
    long
);
extern long write(int, char*, usize);
extern long read(int, char*, usize);

#STDIN  = 0;
#STDOUT = 1;
#STDERR = 2;

long readln(char* buffer, usize capacity) {
    usize index = 0;

    while (index + 1 < capacity) {
        char ch;
        long result = 0;

        result = read(0, &ch, 1);

        if (result <= 0) {
            break;
        }

        if (ch == '\n') {
            break;
        }

        buffer[index] = ch;
        index += 1;
    }

    buffer[index] = '\0';

    return index;
}

##long scanum() {
    [64]char buffer;
    long length = 0;
    long result = 0;
    long sign = 1;
    usize index = 0;

    length = readln(buffer, 64);

    if (length > 0 && buffer[0] == '-') {
        sign = 1 - 2;
        index = 1;
    }

    while (index < length) {
        char ch = buffer[index];

        if (ch < '0' || ch > '9') {
            break;
        }

        result = result * 10 + (ch - '0');
        index += 1;
    }

    long total = 0;
    total = result * sign;

    return total;
}##

long clone(
    long flags,
    void* stack,
    long* parent_tid,
    long* child_tid,
    long tls
) {
    long ret = 0;

    ret = syscall(
        220,
        flags,
        stack,
        parent_tid,
        tls,
        child_tid,
        0
    );

    return ret;
}

long execve(
    char* path,
    char** argv,
    char** envp
) {
    long ret = 0;

    ret = syscall(
        221,
        path,
        argv,
        envp,
        0,
        0,
        0
    );

    return ret;
}

long wait4(
    long pid,
    int* status,
    int options,
    void* usage
) {
    long ret = 0;

    ret = syscall(
        260,
        pid,
        status,
        options,
        usage,
        0,
        0
    );

    return ret;
}

long systemout(char* command) {
    long pid = 0;

    pid = clone(17, null, null, null, 0);

    if (pid < 0) {
        return pid;
    }

    if (pid == 0) {
        char* shell = "/bin/sh";
        [4]char* args;

        args[0] = shell;
        args[1] = "-c";
        args[2] = command;
        args[3] = null;

        long exec_ret = 0;
        exec_ret = execve(shell, args, null);

        long exit_ret = 0;
        exit_ret = syscall(93, 127, 0, 0, 0, 0, 0);

        return -1;
    }

    int status = 0;
    long wait_ret = 0;

    wait_ret = wait4(pid, &status, 0, null);

    return status;
}

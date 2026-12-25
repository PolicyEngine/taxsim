/* Log each floating-point operation on a value that was never set, and go on.
   tests/unset_values.py links this into a build that starts local variables
   as signalling NaN, with -ffpe-trap=invalid. The first use of such a value
   raises SIGFPE. The handler notes the address, lets that one instruction
   run without the trap, and turns the trap on again after it.
   Linux on x86-64 only. */
#define _GNU_SOURCE
#include <execinfo.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <ucontext.h>

#define INVALID_MASK 0x80u  /* MXCSR: 1 = no trap on an invalid operation */
#define TRAP_FLAG 0x100     /* EFLAGS: stop after one instruction */
#define SITES 65536

extern char __executable_start, etext;
extern double xcom_[];      /* the row being read; its first cell is taxsimid */
static struct { uintptr_t address; long count, row; } sites[SITES];

static void note(uintptr_t address)
{
    unsigned i = (address * 2654435761u) % SITES;
    while (sites[i].address && sites[i].address != address)
        i = (i + 1) % SITES;
    if (!sites[i].address) {
        sites[i].address = address;
        sites[i].row = (long)xcom_[0];
    }
    sites[i].count++;
}

static int ours(uintptr_t address)
{
    return address >= (uintptr_t)&__executable_start && address < (uintptr_t)&etext;
}

static void invalid(int sig, siginfo_t *info, void *context)
{
    ucontext_t *c = context;
    uintptr_t address = c->uc_mcontext.gregs[REG_RIP];
    if (!ours(address)) {
        /* In a library, such as the power function: note its caller. */
        void *frames[32];
        int n = backtrace(frames, 32), past = 0;
        for (int i = 0; i < n; i++) {
            if (past && ours((uintptr_t)frames[i])) {
                address = (uintptr_t)frames[i] - 1;
                break;
            }
            past |= (uintptr_t)frames[i] == address;
        }
    }
    note(address);
    c->uc_mcontext.fpregs->mxcsr |= INVALID_MASK;
    c->uc_mcontext.fpregs->mxcsr &= ~0x3fu;
    c->uc_mcontext.gregs[REG_EFL] |= TRAP_FLAG;
}

static void stepped(int sig, siginfo_t *info, void *context)
{
    ucontext_t *c = context;
    c->uc_mcontext.fpregs->mxcsr &= ~(INVALID_MASK | 0x3fu);
    c->uc_mcontext.gregs[REG_EFL] &= ~(greg_t)TRAP_FLAG;
}

__attribute__((constructor)) static void start(void)
{
    struct sigaction action = {.sa_flags = SA_SIGINFO | SA_NODEFER};
    void *frame;
    backtrace(&frame, 1);   /* loads the unwinder before any signal */
    action.sa_sigaction = invalid;
    sigaction(SIGFPE, &action, NULL);
    action.sa_sigaction = stepped;
    sigaction(SIGTRAP, &action, NULL);
}

__attribute__((destructor)) static void finish(void)
{
    const char *path = getenv("UNSET_LOG");
    FILE *f = path ? fopen(path, "w") : NULL;
    if (!f)
        return;
    for (int i = 0; i < SITES; i++)
        if (sites[i].address)
            fprintf(f, "%lx %ld %ld\n", (unsigned long)sites[i].address,
                    sites[i].count, sites[i].row);
    fclose(f);
}

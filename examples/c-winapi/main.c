#include <stdio.h>

#ifdef _WIN32
#include <windows.h>
#endif

int main(void) {
#ifdef _WIN32
  printf("C et WinAPI OK - PID : %lu\n", (unsigned long)GetCurrentProcessId());
#else
  puts("C OK sous Linux/WSL");
#endif
  return 0;
}

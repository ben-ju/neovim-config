#include <stdio.h>

#ifdef _WIN32
#include <windows.h>
#endif

typedef struct NumberStats {
  int count;
  int minimum;
  int maximum;
  int total;
  double average;
} NumberStats;

int add(int left, int right) { return left + right; }

int multiply(int left, int right) { return left * right; }

int square(int number) { return multiply(number, number); }

int factorial(int number) {
  int result = 1;

  for (int factor = 2; factor <= number; factor++) {
    result = multiply(result, factor);
  }

  return result;
}

int sum(const int numbers[], int count) {
  int result = 0;

  for (int index = 0; index < count; index++) {
    result = add(result, numbers[index]);
  }

  return result;
}

double average(const int numbers[], int count) {
  return count > 0 ? (double)sum(numbers, count) / count : 0.0;
}

NumberStats analyze_numbers(const int numbers[], int count) {
  NumberStats stats = {0};

  if (count <= 0) {
    return stats;
  }

  stats.count = count;
  stats.minimum = numbers[0];
  stats.maximum = numbers[0];
  stats.total = sum(numbers, count);
  stats.average = average(numbers, count);

  for (int index = 1; index < count; index++) {
    if (numbers[index] < stats.minimum) {
      stats.minimum = numbers[index];
    }
    if (numbers[index] > stats.maximum) {
      stats.maximum = numbers[index];
    }
  }

  return stats;
}

void print_statistics(const NumberStats *stats) {
  puts("\nNumber statistics");
  printf("Count: %d\n", stats->count);
  printf("Minimum: %d\n", stats->minimum);
  printf("Maximum: %d\n", stats->maximum);
  printf("Total: %d\n", stats->total);
  printf("Average: %.2f\n", stats->average);
}

void run_math_demo(void) {
  const int numbers[] = {12, 4, 19, 7, 3, 15};
  NumberStats stats = analyze_numbers(numbers, 6);

  puts("Math operations");
  printf("Addition: 3 + 4 = %d\n", add(3, 4));
  printf("Multiplication: 6 * 7 = %d\n", multiply(6, 7));
  printf("Square of 5: %d\n", square(5));
  printf("Factorial of 5: %d\n", factorial(5));
  print_statistics(&stats);
}

#ifdef _WIN32

void print_windows_info(void) {
  SYSTEM_INFO info = {0};
  GetSystemInfo(&info);

  puts("\nWindows system information");
  printf("Process ID: %lu\n", (unsigned long)GetCurrentProcessId());
  printf("Logical processors: %lu\n", (unsigned long)info.dwNumberOfProcessors);
  printf("Memory page size: %lu bytes\n", (unsigned long)info.dwPageSize);
}

void paint_demo_window(HWND window) {
  PAINTSTRUCT paint = {0};
  RECT area = {0};
  HDC context = BeginPaint(window, &paint);
  char text[] = "Native WinAPI window\n\n"
                "This window is created from functions.c.\n\n"
                "Try navigating to these functions in Neovim:\n"
                "  print_windows_info\n"
                "  paint_demo_window\n"
                "  demo_window_proc\n"
                "  create_demo_window\n"
                "  run_message_loop\n\n"
                "Resize the window to trigger WM_PAINT.\n"
                "Close the window to end the program.";

  GetClientRect(window, &area);
  FillRect(context, &area, (HBRUSH)(COLOR_WINDOW + 1));
  area.left += 20;
  area.top += 20;
  area.right -= 20;
  DrawTextA(context, text, -1, &area, DT_LEFT | DT_TOP | DT_WORDBREAK);
  EndPaint(window, &paint);
}

LRESULT CALLBACK demo_window_proc(HWND window, UINT message, WPARAM wparam,
                                  LPARAM lparam) {
  switch (message) {
  case WM_PAINT:
    paint_demo_window(window);
    return 0;
  case WM_DESTROY:
    PostQuitMessage(0);
    return 0;
  default:
    return DefWindowProcA(window, message, wparam, lparam);
  }
}

HWND create_demo_window(HINSTANCE instance) {
  WNDCLASSA window_class = {0};
  window_class.lpfnWndProc = demo_window_proc;
  window_class.hInstance = instance;
  window_class.lpszClassName = "FunctionOutlineDemo";

  if (!RegisterClassA(&window_class)) {
    printf("Window class registration failed: %lu\n",
           (unsigned long)GetLastError());
    return NULL;
  }

  HWND window = CreateWindowExA(
      0, window_class.lpszClassName, "WinAPI Function Outline Demo",
      WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, 640, 420, NULL, NULL,
      instance, NULL);

  if (!window) {
    printf("Window creation failed: %lu\n", (unsigned long)GetLastError());
  }

  return window;
}

int run_message_loop(void) {
  MSG message = {0};
  BOOL status;

  while ((status = GetMessageA(&message, NULL, 0, 0)) > 0) {
    TranslateMessage(&message);
    DispatchMessageA(&message);
  }

  if (status == -1) {
    printf("Message loop failed: %lu\n", (unsigned long)GetLastError());
    return 1;
  }

  return (int)message.wParam;
}

int run_windows_demo(void) {
  print_windows_info();

  HWND window = create_demo_window(GetModuleHandleA(NULL));
  if (!window) {
    return 1;
  }

  ShowWindow(window, SW_SHOW);
  return run_message_loop();
}

#endif

int main(void) {
  puts("Neovim Function Outline Demo\n");
  run_math_demo();

#ifdef _WIN32
  return run_windows_demo();
#else
  puts("\nWinAPI demo is available when compiled and run on Windows.");
  return 0;
#endif
}

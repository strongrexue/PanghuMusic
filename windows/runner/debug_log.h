#pragma once

// Lightweight diagnostic logger shared by the native Windows runner files.
// Writes to %TEMP%\panghu_lyric_debug.log so a packaged release can report what
// actually happened at runtime without a debugger attached.

#include <windows.h>

#include <cstdarg>
#include <cstdio>
#include <string>

inline void DebugLog(const char* fmt, ...) {
  char message[1024] = {0};
  va_list args;
  va_start(args, fmt);
  vsnprintf(message, sizeof(message), fmt, args);
  va_end(args);

  char temp_dir[MAX_PATH] = {0};
  ::GetTempPathA(MAX_PATH, temp_dir);
  // Native writes to its own file so it never races the Dart logger that
  // appends to panghu_lyric_debug.log.
  const std::string path = std::string(temp_dir) + "panghu_native_debug.log";

  FILE* file = nullptr;
  if (fopen_s(&file, path.c_str(), "a") != 0 || file == nullptr) return;
  SYSTEMTIME now;
  ::GetSystemTime(&now);
  std::fprintf(file, "[NATIVE %02d:%02d:%02d.%03d] %s\n", now.wHour,
               now.wMinute, now.wSecond, now.wMilliseconds, message);
  std::fclose(file);
}

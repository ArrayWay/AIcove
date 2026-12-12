// Minimal replacement for <atlstr.h> for builds without the full ATL headers.
// Only the conversion helpers CA2W / CW2A used by this plugin are provided.
#ifndef AICOVE_ATLSTR_SHIM_H
#define AICOVE_ATLSTR_SHIM_H

#include <windows.h>
#include <string>

class CA2W {
 public:
  // ATL exposes a non-const LPWSTR here; callers pass m_psz straight to Win32
  // APIs such as CredReadW / CredWriteW whose parameters are LPWSTR.
  wchar_t* m_psz = nullptr;

  CA2W(const char* str, int codePage = CP_ACP) {
    if (str == nullptr) {
      buffer_ = std::wstring();
      return;
    }
    int length = MultiByteToWideChar(codePage, 0, str, -1, nullptr, 0);
    if (length <= 0) {
      buffer_ = std::wstring();
      return;
    }
    std::wstring converted(static_cast<size_t>(length), L'\0');
    MultiByteToWideChar(codePage, 0, str, -1, &converted[0], length);
    // Drop the terminating NUL that MultiByteToWideChar wrote into the buffer.
    buffer_ = converted.substr(0, static_cast<size_t>(length - 1));
    m_psz = &buffer_[0];
  }

  operator const wchar_t*() const { return buffer_.c_str(); }

  ~CA2W() {}

 private:
  std::wstring buffer_;
};

class CW2A {
 public:
  char* m_psz = nullptr;

  CW2A(const wchar_t* str, int codePage = CP_ACP) {
    if (str == nullptr) {
      buffer_ = std::string();
      return;
    }
    int length = WideCharToMultiByte(codePage, 0, str, -1, nullptr, 0, nullptr, nullptr);
    if (length <= 0) {
      buffer_ = std::string();
      return;
    }
    std::string converted(static_cast<size_t>(length), '\0');
    WideCharToMultiByte(codePage, 0, str, -1, &converted[0], length, nullptr, nullptr);
    buffer_ = converted.substr(0, static_cast<size_t>(length - 1));
    m_psz = &buffer_[0];
  }

  operator const char*() const { return buffer_.c_str(); }
  operator std::string() const { return buffer_; }

 private:
  std::string buffer_;
};

#endif  // AICOVE_ATLSTR_SHIM_H

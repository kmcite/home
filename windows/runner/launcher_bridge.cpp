#include "launcher_bridge.h"

#include <windows.h>
#include <shlobj.h>
#include <shellapi.h>
#include <shlwapi.h>
#include <tlhelp32.h>
#include <gdiplus.h>

#include <algorithm>
#include <cwctype>
#include <filesystem>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <vector>

#include "utils.h"

#pragma comment(lib, "Shlwapi.lib")
#pragma comment(lib, "Gdiplus.lib")

namespace {

using AppMap = std::map<std::wstring, LauncherBridgeApp>;

ULONG_PTR g_gdiplus_token = 0;
std::wstring g_icons_dir;
std::wstring g_self_exe_lower;

std::wstring ToLower(std::wstring value) {
  std::transform(value.begin(), value.end(), value.begin(),
                 [](wchar_t c) { return static_cast<wchar_t>(towlower(c)); });
  return value;
}

std::string WideToUtf8(const std::wstring& wide) {
  if (wide.empty()) {
    return std::string();
  }
  return Utf8FromUtf16(wide.c_str());
}

std::wstring Utf8ToWide(const std::string& utf8) {
  if (utf8.empty()) {
    return std::wstring();
  }
  const int size =
      MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(), -1, nullptr, 0);
  if (size <= 0) {
    return std::wstring();
  }
  std::wstring wide(static_cast<size_t>(size - 1), L'\0');
  MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(), -1, wide.data(), size);
  return wide;
}

bool EndsWithExe(const std::wstring& path) {
  const std::wstring lower = ToLower(path);
  return lower.size() >= 4 && lower.compare(lower.size() - 4, 4, L".exe") == 0;
}

bool FileExists(const std::wstring& path) {
  const DWORD attrs = GetFileAttributesW(path.c_str());
  return attrs != INVALID_FILE_ATTRIBUTES &&
         (attrs & FILE_ATTRIBUTE_DIRECTORY) == 0;
}

std::wstring NormalizeExePath(const std::wstring& path) {
  wchar_t full[MAX_PATH * 4] = {};
  const DWORD len = GetFullPathNameW(path.c_str(), static_cast<DWORD>(std::size(full)),
                                   full, nullptr);
  if (len == 0 || len >= std::size(full)) {
    return path;
  }
  return ToLower(std::wstring(full));
}

std::wstring StripDisplayIconIndex(std::wstring value) {
  const size_t comma = value.find(L',');
  if (comma != std::wstring::npos) {
    value.resize(comma);
  }
  value.erase(0, value.find_first_not_of(L" \t\""));
  value.erase(value.find_last_not_of(L" \t\"") + 1);
  return value;
}

std::wstring PrettyNameFromExe(const std::wstring& exe_path) {
  const std::wstring file = std::filesystem::path(exe_path).filename().wstring();
  std::wstring stem = file;
  const size_t dot = stem.find_last_of(L'.');
  if (dot != std::wstring::npos) {
    stem.resize(dot);
  }
  if (stem.empty()) {
    return file;
  }
  return stem;
}

bool ShouldSkipDisplayName(const std::wstring& name) {
  if (name.empty()) {
    return true;
  }
  static const wchar_t* kBlocked[] = {
      L"update for", L"security update", L"hotfix", L"service pack",
  };
  const std::wstring lower = ToLower(name);
  for (const auto* blocked : kBlocked) {
    if (lower.find(blocked) != std::wstring::npos) {
      return true;
    }
  }
  return false;
}

DWORD ReadRegDword(HKEY key, const wchar_t* value_name) {
  DWORD data = 0;
  DWORD size = sizeof(data);
  DWORD type = 0;
  if (RegQueryValueExW(key, value_name, nullptr, &type,
                       reinterpret_cast<LPBYTE>(&data),
                       &size) == ERROR_SUCCESS &&
      type == REG_DWORD) {
    return data;
  }
  return 0;
}

bool ReadRegString(HKEY key, const wchar_t* value_name, std::wstring& out) {
  DWORD type = 0;
  DWORD size = 0;
  LONG query =
      RegQueryValueExW(key, value_name, nullptr, &type, nullptr, &size);
  if (query != ERROR_SUCCESS || size == 0 ||
      (type != REG_SZ && type != REG_EXPAND_SZ)) {
    return false;
  }
  std::vector<wchar_t> buffer(size / sizeof(wchar_t));
  if (RegQueryValueExW(key, value_name, nullptr, &type,
                       reinterpret_cast<LPBYTE>(buffer.data()),
                       &size) != ERROR_SUCCESS) {
    return false;
  }
  out.assign(buffer.data());
  return !out.empty();
}

int GetEncoderClsid(const WCHAR* format, CLSID* clsid) {
  UINT num = 0;
  UINT size = 0;
  Gdiplus::GetImageEncodersSize(&num, &size);
  if (size == 0) {
    return -1;
  }
  std::vector<BYTE> buffer(size);
  auto* codecs = reinterpret_cast<Gdiplus::ImageCodecInfo*>(buffer.data());
  Gdiplus::GetImageEncoders(num, size, codecs);
  for (UINT i = 0; i < num; ++i) {
    if (wcscmp(codecs[i].MimeType, format) == 0) {
      *clsid = codecs[i].Clsid;
      return static_cast<int>(i);
    }
  }
  return -1;
}

bool SaveIconToPng(HICON icon, const std::wstring& png_path) {
  std::unique_ptr<Gdiplus::Bitmap> bitmap(Gdiplus::Bitmap::FromHICON(icon));
  if (!bitmap || bitmap->GetLastStatus() != Gdiplus::Ok) {
    return false;
  }
  CLSID clsid{};
  if (GetEncoderClsid(L"image/png", &clsid) < 0) {
    return false;
  }
  return bitmap->Save(png_path.c_str(), &clsid, nullptr) == Gdiplus::Ok;
}

HICON LoadIconFromPath(const std::wstring& path) {
  const std::wstring icon_path = StripDisplayIconIndex(path);
  SHFILEINFOW info = {};
  if (!icon_path.empty() && SHGetFileInfoW(icon_path.c_str(), 0, &info,
                                           sizeof(info), SHGFI_ICON |
                                                              SHGFI_LARGEICON)) {
    return info.hIcon;
  }
  return nullptr;
}

std::wstring CacheIcon(const std::wstring& exe_key, const std::wstring& icon_source) {
  if (g_icons_dir.empty()) {
    return L"";
  }
  const std::wstring file_name =
      std::to_wstring(std::hash<std::wstring>{}(exe_key)) + L".png";
  const std::wstring out_path = g_icons_dir + L"\\" + file_name;
  if (FileExists(out_path)) {
    return out_path;
  }

  const std::wstring source = icon_source.empty() ? exe_key : icon_source;
  HICON icon = LoadIconFromPath(source);
  if (!icon && !exe_key.empty()) {
    icon = LoadIconFromPath(exe_key);
  }
  if (!icon) {
    return L"";
  }
  const bool saved = SaveIconToPng(icon, out_path);
  DestroyIcon(icon);
  return saved ? out_path : L"";
}

void UpsertApp(AppMap& apps, const std::wstring& exe_path,
               const std::wstring& display_name,
               const std::wstring& icon_source) {
  if (!FileExists(exe_path)) {
    return;
  }
  const std::wstring key = NormalizeExePath(exe_path);
  if (key == g_self_exe_lower) {
    return;
  }

  std::wstring name = display_name;
  if (name.empty() || ShouldSkipDisplayName(name)) {
    if (apps.find(key) != apps.end()) {
      return;
    }
    name = PrettyNameFromExe(exe_path);
  }

  LauncherBridgeApp entry;
  entry.name = WideToUtf8(name);
  entry.package_name = WideToUtf8(key);

  const std::wstring icon_file = CacheIcon(key, icon_source);
  entry.icon_path = WideToUtf8(icon_file);

  apps[key] = std::move(entry);
}

void ParseQuotedExeFromCommand(const std::wstring& command, std::wstring& exe) {
  exe.clear();
  if (command.empty()) {
    return;
  }
  if (command.front() == L'"') {
    const size_t end = command.find(L'"', 1);
    if (end != std::wstring::npos) {
      exe = command.substr(1, end - 1);
    }
    return;
  }
  const size_t space = command.find(L' ');
  exe = space == std::wstring::npos ? command : command.substr(0, space);
}

void EnumerateAppPaths(AppMap& apps) {
  HKEY app_paths = nullptr;
  const wchar_t* kPath =
      L"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths";
  if (RegOpenKeyExW(HKEY_LOCAL_MACHINE, kPath, 0, KEY_READ, &app_paths) !=
      ERROR_SUCCESS) {
    return;
  }

  DWORD index = 0;
  wchar_t subkey_name[256];
  DWORD subkey_len = 0;
  while (true) {
    subkey_len = static_cast<DWORD>(std::size(subkey_name));
    FILETIME written = {};
    const LONG status = RegEnumKeyExW(app_paths, index++, subkey_name,
                                    &subkey_len, nullptr, nullptr, nullptr,
                                    &written);
    if (status != ERROR_SUCCESS) {
      break;
    }

    HKEY subkey = nullptr;
    if (RegOpenKeyExW(app_paths, subkey_name, 0, KEY_READ, &subkey) !=
        ERROR_SUCCESS) {
      continue;
    }

    std::wstring exe_path;
    if (ReadRegString(subkey, nullptr, exe_path)) {
      UpsertApp(apps, exe_path, PrettyNameFromExe(exe_path), exe_path);
    }

    RegCloseKey(subkey);
  }
  RegCloseKey(app_paths);
}

void EnumerateUninstallHive(HKEY root, const wchar_t* subpath, AppMap& apps) {
  HKEY hive = nullptr;
  if (RegOpenKeyExW(root, subpath, 0, KEY_READ, &hive) != ERROR_SUCCESS) {
    return;
  }

  DWORD index = 0;
  wchar_t subkey_name[256];
  DWORD subkey_len = 0;
  while (true) {
    subkey_len = static_cast<DWORD>(std::size(subkey_name));
    FILETIME written = {};
    const LONG status = RegEnumKeyExW(hive, index++, subkey_name, &subkey_len,
                                      nullptr, nullptr, nullptr, &written);
    if (status != ERROR_SUCCESS) {
      break;
    }

    HKEY entry = nullptr;
    if (RegOpenKeyExW(hive, subkey_name, 0, KEY_READ, &entry) != ERROR_SUCCESS) {
      continue;
    }

    std::wstring parent_key;
    if (ReadRegDword(entry, L"SystemComponent") == 1 ||
        ReadRegDword(entry, L"NoDisplay") == 1 ||
        (ReadRegString(entry, L"ParentKeyName", parent_key) && !parent_key.empty())) {
      RegCloseKey(entry);
      continue;
    }

    std::wstring display_name;
    if (!ReadRegString(entry, L"DisplayName", display_name) ||
        ShouldSkipDisplayName(display_name)) {
      RegCloseKey(entry);
      continue;
    }

    std::wstring display_icon;
    ReadRegString(entry, L"DisplayIcon", display_icon);
    display_icon = StripDisplayIconIndex(display_icon);

    std::wstring exe_path;
    if (!display_icon.empty() && EndsWithExe(display_icon)) {
      exe_path = display_icon;
    }

    if (exe_path.empty()) {
      std::wstring install_location;
      ReadRegString(entry, L"InstallLocation", install_location);
      if (!install_location.empty()) {
        const std::wstring candidate = install_location + L"\\" + display_name + L".exe";
        if (FileExists(candidate)) {
          exe_path = candidate;
        }
      }
    }

    if (exe_path.empty()) {
      std::wstring uninstall;
      if (ReadRegString(entry, L"UninstallString", uninstall)) {
        ParseQuotedExeFromCommand(uninstall, exe_path);
      }
    }

    if (!exe_path.empty()) {
      UpsertApp(apps, exe_path, display_name, display_icon);
    }

    RegCloseKey(entry);
  }

  RegCloseKey(hive);
}

void EnumerateUninstallKeys(AppMap& apps) {
  static const struct {
    HKEY root;
    const wchar_t* path;
  } kHives[] = {
      {HKEY_LOCAL_MACHINE,
       L"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall"},
      {HKEY_LOCAL_MACHINE,
       L"SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Uninstall"},
      {HKEY_CURRENT_USER,
       L"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall"},
  };
  for (const auto& hive : kHives) {
    EnumerateUninstallHive(hive.root, hive.path, apps);
  }
}

}  // namespace

void LauncherBridge::Init() {
  if (g_gdiplus_token == 0) {
    Gdiplus::GdiplusStartupInput input;
    Gdiplus::GdiplusStartup(&g_gdiplus_token, &input, nullptr);
  }

  if (g_icons_dir.empty()) {
    wchar_t local_app_data[MAX_PATH] = {};
    if (SUCCEEDED(
            SHGetFolderPathW(nullptr, CSIDL_LOCAL_APPDATA, nullptr,
                             SHGFP_TYPE_CURRENT, local_app_data))) {
      g_icons_dir = std::wstring(local_app_data) + L"\\home\\launcher_icons";
      CreateDirectoryW(g_icons_dir.c_str(), nullptr);
    }
  }

  if (g_self_exe_lower.empty()) {
    wchar_t self[MAX_PATH * 4] = {};
    const DWORD len = GetModuleFileNameW(nullptr, self, static_cast<DWORD>(std::size(self)));
    if (len > 0) {
      g_self_exe_lower = NormalizeExePath(self);
    }
  }
}

std::vector<LauncherBridgeApp> LauncherBridge::GetInstalledApps() {
  Init();
  AppMap apps;
  EnumerateAppPaths(apps);
  EnumerateUninstallKeys(apps);

  std::vector<LauncherBridgeApp> result;
  result.reserve(apps.size());
  for (auto& pair : apps) {
    result.push_back(std::move(pair.second));
  }

  std::sort(result.begin(), result.end(),
            [](const LauncherBridgeApp& a, const LauncherBridgeApp& b) {
              auto lower = [](const std::string& s) {
                std::string out = s;
                std::transform(out.begin(), out.end(), out.begin(),
                               [](unsigned char c) {
                                 return static_cast<char>(std::tolower(c));
                               });
                return out;
              };
              return lower(a.name) < lower(b.name);
            });
  return result;
}

bool LauncherBridge::LaunchPackage(const std::string& package_name_utf8) {
  Init();
  const std::wstring exe = Utf8ToWide(package_name_utf8);
  if (exe.empty() || !FileExists(exe)) {
    return false;
  }
  HINSTANCE handle = ShellExecuteW(nullptr, L"open", exe.c_str(), nullptr,
                                   nullptr, SW_SHOWNORMAL);
  return reinterpret_cast<INT_PTR>(handle) > 32;
}

bool LauncherBridge::IsDefaultHome() {
  return false;
}

void LauncherBridge::OpenDefaultHomeSettings() {
  ShellExecuteW(nullptr, L"open", L"ms-settings:defaultapps", nullptr, nullptr,
                SW_SHOWNORMAL);
}

std::vector<std::string> LauncherBridge::GetRunningAppIds() {
  Init();
  std::set<std::wstring> running;

  HANDLE snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if (snapshot == INVALID_HANDLE_VALUE) {
    return {};
  }

  PROCESSENTRY32W entry = {};
  entry.dwSize = sizeof(entry);
  if (Process32FirstW(snapshot, &entry)) {
    do {
      HANDLE process =
          OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, entry.th32ProcessID);
      if (process == nullptr) {
        continue;
      }
      wchar_t image[MAX_PATH * 4] = {};
      DWORD size = static_cast<DWORD>(std::size(image));
      if (QueryFullProcessImageNameW(process, 0, image, &size)) {
        const std::wstring normalized = NormalizeExePath(image);
        if (!normalized.empty() && normalized != g_self_exe_lower) {
          running.insert(normalized);
        }
      }
      CloseHandle(process);
    } while (Process32NextW(snapshot, &entry));
  }
  CloseHandle(snapshot);

  std::vector<std::string> result;
  result.reserve(running.size());
  for (const auto& path : running) {
    result.push_back(WideToUtf8(path));
  }
  return result;
}
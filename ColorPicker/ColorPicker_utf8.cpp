#include <windows.h>
#include <string>
#include <cstdio>

// 全局键盘钩子
HHOOK g_hKeyboardHook = NULL;

// 键盘钩子回调函数 - 拦截所有键盘输入（除了ESC）
LRESULT CALLBACK LowLevelKeyboardProc(int nCode, WPARAM wParam, LPARAM lParam)
{
    if (nCode >= 0)
    {
        KBDLLHOOKSTRUCT* pKBStruct = (KBDLLHOOKSTRUCT*)lParam;

        // ESC键允许通过（用于取消取色）
        if (pKBStruct->vkCode == VK_ESCAPE)
        {
            // 让ESC键正常传递到窗口
            return CallNextHookEx(NULL, nCode, wParam, lParam);
        }

        // 拦截所有其他按键
        if (wParam == WM_KEYDOWN || wParam == WM_SYSKEYDOWN ||
            wParam == WM_KEYUP || wParam == WM_SYSKEYUP)
        {
            return 1;  // 阻止按键
        }
    }

    return CallNextHookEx(NULL, nCode, wParam, lParam);
}

// Icon resource ID
#define IDI_APP_ICON 101

// Global variables
HWND g_hMainWindow = NULL;
HWND g_hColorPreview = NULL;
HWND g_hColorText = NULL;
HWND g_hPickButton = NULL;
HWND g_hOverlayWindows[10];  // Support up to 10 monitors
int g_monitorCount = 0;
COLORREF g_pickedColor = RGB(255, 255, 255);
bool g_isPicking = false;
HICON g_hAppIcon = NULL;

// Callback function for enumerating monitors
BOOL CALLBACK MonitorEnumProc(HMONITOR hMonitor, HDC hdcMonitor, LPRECT lprcMonitor, LPARAM dwData)
{
    if (g_monitorCount >= 10) return FALSE;

    // Create overlay window for each monitor
    g_hOverlayWindows[g_monitorCount] = CreateWindowExW(
        WS_EX_TOPMOST | WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE,
        L"OverlayClass",
        L"ColorPickerOverlay",
        WS_POPUP,
        lprcMonitor->left, lprcMonitor->top,
        lprcMonitor->right - lprcMonitor->left,
        lprcMonitor->bottom - lprcMonitor->top,
        NULL, NULL, GetModuleHandle(NULL), NULL);

    if (g_hOverlayWindows[g_monitorCount])
    {
        SetLayeredWindowAttributes(g_hOverlayWindows[g_monitorCount], 0, 1, LWA_ALPHA);
        ShowWindow(g_hOverlayWindows[g_monitorCount], SW_SHOW);
    }

    g_monitorCount++;
    return TRUE;
}

// Function declarations
LRESULT CALLBACK MainWndProc(HWND, UINT, WPARAM, LPARAM);
LRESULT CALLBACK OverlayWndProc(HWND, UINT, WPARAM, LPARAM);
void CreateMainUI(HWND);
void StartColorPicking();
void StopColorPicking();
COLORREF GetColorAtCursor();
std::wstring ColorToHex(COLORREF);
void CopyToClipboard(const std::wstring& text);

// WinMain entry point
int WINAPI WinMain(HINSTANCE hInstance, HINSTANCE hPrevInstance, LPSTR lpCmdLine, int nCmdShow)
{
    // Load application icon
    g_hAppIcon = LoadIconW(hInstance, MAKEINTRESOURCEW(IDI_APP_ICON));
    if (!g_hAppIcon)
    {
        // Fallback to default icon if resource not found
        g_hAppIcon = LoadIcon(NULL, IDI_APPLICATION);
    }

    // Register main window class
    WNDCLASSEX wc = {0};
    wc.cbSize = sizeof(WNDCLASSEX);
    wc.style = CS_HREDRAW | CS_VREDRAW;
    wc.lpfnWndProc = MainWndProc;
    wc.hInstance = hInstance;
    wc.hCursor = LoadCursor(NULL, IDC_ARROW);
    wc.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
    wc.lpszClassName = L"ColorPickerClass";
    wc.hIcon = g_hAppIcon;
    wc.hIconSm = g_hAppIcon;

    if (!RegisterClassEx(&wc))
    {
        DWORD error = GetLastError();
        wchar_t msg[256];
        swprintf_s(msg, 256, L"Failed to register main window class!\nError code: %d", error);
        MessageBoxW(NULL, msg, L"Error", MB_ICONERROR | MB_OK);
        return 0;
    }

    // Register overlay window class
    WNDCLASSEX wcOverlay = {0};
    wcOverlay.cbSize = sizeof(WNDCLASSEX);
    wcOverlay.style = CS_HREDRAW | CS_VREDRAW;
    wcOverlay.lpfnWndProc = OverlayWndProc;
    wcOverlay.hInstance = hInstance;
    wcOverlay.hCursor = LoadCursor(NULL, IDC_CROSS);
    wcOverlay.hbrBackground = (HBRUSH)GetStockObject(BLACK_BRUSH);
    wcOverlay.lpszClassName = L"OverlayClass";
    wcOverlay.hIcon = g_hAppIcon;
    wcOverlay.hIconSm = g_hAppIcon;

    if (!RegisterClassEx(&wcOverlay))
    {
        DWORD error = GetLastError();
        wchar_t msg[256];
        swprintf_s(msg, 256, L"Failed to register overlay window class!\nError code: %d", error);
        MessageBoxW(NULL, msg, L"Error", MB_ICONERROR | MB_OK);
        return 0;
    }

    // Create main window
    g_hMainWindow = CreateWindowExW(
        0,
        L"ColorPickerClass",
        L"Desktop Color Picker",
        WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX,
        CW_USEDEFAULT, CW_USEDEFAULT, 400, 200,
        NULL, NULL, hInstance, NULL);

    if (!g_hMainWindow)
    {
        DWORD error = GetLastError();
        wchar_t msg[256];
        swprintf_s(msg, 256, L"Failed to create main window!\nError code: %d", error);
        MessageBoxW(NULL, msg, L"Error", MB_ICONERROR | MB_OK);
        return 0;
    }

    CreateMainUI(g_hMainWindow);

    ShowWindow(g_hMainWindow, nCmdShow);
    UpdateWindow(g_hMainWindow);

    // Message loop
    MSG msg;
    while (GetMessage(&msg, NULL, 0, 0))
    {
        TranslateMessage(&msg);
        DispatchMessage(&msg);
    }

    return (int)msg.wParam;
}

// Create main UI controls
void CreateMainUI(HWND hWnd)
{
    HINSTANCE hInstance = GetModuleHandle(NULL);

    // Color preview box
    g_hColorPreview = CreateWindowExW(
        0, L"STATIC", L"",
        WS_CHILD | WS_VISIBLE | WS_BORDER | SS_CENTER,
        20, 20, 100, 100,
        hWnd, (HMENU)1, hInstance, NULL);

    // Color code text box
    g_hColorText = CreateWindowExW(
        WS_EX_CLIENTEDGE, L"EDIT", L"#FFFFFF",
        WS_CHILD | WS_VISIBLE | ES_READONLY | ES_CENTER,
        140, 45, 240, 25,
        hWnd, (HMENU)2, hInstance, NULL);

    if (g_hColorText)
    {
        // Set font
        HFONT hFont = CreateFontW(20, 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE,
            DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
            DEFAULT_QUALITY, DEFAULT_PITCH | FF_SWISS, L"Arial");

        if (hFont)
        {
            SendMessage(g_hColorText, WM_SETFONT, (WPARAM)hFont, TRUE);
        }
    }

    // Full screen pick button
    g_hPickButton = CreateWindowExW(
        0, L"BUTTON", L"Pick Color from Screen",
        WS_CHILD | WS_VISIBLE | BS_PUSHBUTTON | BS_CENTER,
        140, 85, 240, 35,
        hWnd, (HMENU)3, hInstance, NULL);

    if (g_hPickButton)
    {
        HFONT hBtnFont = CreateFontW(18, 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE,
            DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
            DEFAULT_QUALITY, DEFAULT_PITCH | FF_SWISS, L"Arial");

        if (hBtnFont)
        {
            SendMessage(g_hPickButton, WM_SETFONT, (WPARAM)hBtnFont, TRUE);
        }
    }
}

// Main window procedure
LRESULT CALLBACK MainWndProc(HWND hWnd, UINT message, WPARAM wParam, LPARAM lParam)
{
    switch (message)
    {
    case WM_COMMAND:
    {
        WORD wmId = LOWORD(wParam);
        if (wmId == 3 && !g_isPicking) // Pick button
        {
            StartColorPicking();
        }
        break;
    }
    case WM_CTLCOLORSTATIC:
    {
        HDC hdcStatic = (HDC)wParam;
        if ((HWND)lParam == g_hColorPreview)
        {
            // Set color preview background
            SetBkColor(hdcStatic, g_pickedColor);
            return (INT_PTR)CreateSolidBrush(g_pickedColor);
        }
        break;
    }
    case WM_DESTROY:
        PostQuitMessage(0);
        break;
    default:
        return DefWindowProc(hWnd, message, wParam, lParam);
    }
    return 0;
}

// Start color picking
void StartColorPicking()
{
    g_isPicking = true;

    // Reset monitor count
    g_monitorCount = 0;
    for (int i = 0; i < 10; i++)
    {
        g_hOverlayWindows[i] = NULL;
    }

    // 安装键盘钩子 - 只锁定键盘，不锁定鼠标
    g_hKeyboardHook = SetWindowsHookEx(WH_KEYBOARD_LL, LowLevelKeyboardProc, GetModuleHandle(NULL), 0);

    // Enumerate all monitors and create overlay window for each
    EnumDisplayMonitors(NULL, NULL, MonitorEnumProc, 0);

    // Capture mouse on the first overlay window
    if (g_monitorCount > 0 && g_hOverlayWindows[0])
    {
        SetCapture(g_hOverlayWindows[0]);
        SetFocus(g_hOverlayWindows[0]);
        SetForegroundWindow(g_hOverlayWindows[0]);
    }

    SetCursor(LoadCursor(NULL, IDC_CROSS));
}

// Stop color picking
void StopColorPicking()
{
    g_isPicking = false;

    // 卸载键盘钩子
    if (g_hKeyboardHook)
    {
        UnhookWindowsHookEx(g_hKeyboardHook);
        g_hKeyboardHook = NULL;
    }

    // Release mouse capture
    ReleaseCapture();

    // Destroy all overlay windows
    for (int i = 0; i < g_monitorCount; i++)
    {
        if (g_hOverlayWindows[i])
        {
            DestroyWindow(g_hOverlayWindows[i]);
            g_hOverlayWindows[i] = NULL;
        }
    }
    g_monitorCount = 0;

    // Restore main window focus
    if (g_hMainWindow)
    {
        SetForegroundWindow(g_hMainWindow);
    }

    // Update main window
    InvalidateRect(g_hColorPreview, NULL, TRUE);
    SetWindowTextW(g_hColorText, ColorToHex(g_pickedColor).c_str());
}

// Get pixel color at cursor position
COLORREF GetColorAtCursor()
{
    POINT cursorPos;
    GetCursorPos(&cursorPos);

    HDC hdcScreen = GetDC(NULL);
    COLORREF color = GetPixel(hdcScreen, cursorPos.x, cursorPos.y);
    ReleaseDC(NULL, hdcScreen);

    return color;
}

// Convert COLORREF to HEX string (wide char version)
std::wstring ColorToHex(COLORREF color)
{
    int r = GetRValue(color);
    int g = GetGValue(color);
    int b = GetBValue(color);

    wchar_t buffer[10];
    swprintf_s(buffer, 10, L"#%02X%02X%02X", r, g, b);
    return std::wstring(buffer);
}

// Overlay window procedure
LRESULT CALLBACK OverlayWndProc(HWND hWnd, UINT message, WPARAM wParam, LPARAM lParam)
{
    static HWND hMagnifier = NULL;
    static HWND hInfoLabel = NULL;
    static HDC hdcMem = NULL;
    static HBITMAP hbmMem = NULL;
    static HBITMAP hbmOld = NULL;
    static HDC hdcScreen = NULL;
    static DWORD lastUpdateTime = 0;
    static POINT lastPos = {0, 0};

    switch (message)
    {
    case WM_CREATE:
    {
        // Create magnifier window - initially hide it and position off-screen
        hMagnifier = CreateWindowExW(
            WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_LAYERED,
            L"STATIC",
            L"",
            WS_POPUP | WS_BORDER,
            -200, -200, 151, 151,  // Position off-screen initially
            NULL, NULL, GetModuleHandle(NULL), NULL);

        if (hMagnifier)
        {
            SetLayeredWindowAttributes(hMagnifier, 0, 255, LWA_ALPHA);
            // Don't show yet - will be shown on first mouse move
        }
        break;
    }

    case WM_MOUSEMOVE:
    {
        if (!g_isPicking) break;

        // Get current cursor position
        POINT pt;
        GetCursorPos(&pt);

        // Throttle updates: only update every 15ms or when moved significantly
        DWORD currentTime = GetTickCount();
        int deltaX = abs(pt.x - lastPos.x);
        int deltaY = abs(pt.y - lastPos.y);
        bool shouldUpdate = (currentTime - lastUpdateTime > 15) || (deltaX > 5) || (deltaY > 5);

        if (!shouldUpdate)
        {
            break;  // Skip this update to improve performance
        }

        lastUpdateTime = currentTime;
        lastPos = pt;

        // Cache screen DC for better performance (get once, reuse)
        if (hdcScreen == NULL)
        {
            hdcScreen = GetDC(NULL);
        }

        COLORREF currentColor = GetPixel(hdcScreen, pt.x, pt.y);

        // Position magnifier near cursor
        int magnifierX = pt.x + 20;
        int magnifierY = pt.y + 20;

        // Keep magnifier on screen
        if (magnifierX + 151 > GetSystemMetrics(SM_CXSCREEN))
            magnifierX = pt.x - 171;
        if (magnifierY + 151 > GetSystemMetrics(SM_CYSCREEN))
            magnifierY = pt.y - 171;

        if (hMagnifier)
        {
            SetWindowPos(hMagnifier, HWND_TOPMOST, magnifierX, magnifierY, 151, 151, SWP_NOREDRAW | SWP_SHOWWINDOW);

            HDC hdcMag = GetDC(hMagnifier);

            // Create memory DC for double buffering (only once)
            if (hdcMem == NULL)
            {
                hdcMem = CreateCompatibleDC(hdcScreen);
                hbmMem = CreateCompatibleBitmap(hdcScreen, 151, 151);
                hbmOld = (HBITMAP)SelectObject(hdcMem, hbmMem);
            }

            // Set stretch mode for better performance
            SetStretchBltMode(hdcMem, HALFTONE);
            SetBrushOrgEx(hdcMem, 0, 0, NULL);

            // Draw to memory DC first
            // Fill background
            RECT rect = {0, 0, 151, 151};
            FillRect(hdcMem, &rect, (HBRUSH)GetStockObject(WHITE_BRUSH));

            // Draw magnified area (15x15 pixels stretched to 151x151)
            StretchBlt(hdcMem, 0, 0, 151, 151,
                hdcScreen, pt.x - 7, pt.y - 7, 15, 15, SRCCOPY);

            // Draw crosshair in center
            HPEN hPen = CreatePen(PS_SOLID, 2, RGB(255, 0, 0));
            HPEN hOldPen = (HPEN)SelectObject(hdcMem, hPen);

            MoveToEx(hdcMem, 0, 75, NULL);
            LineTo(hdcMem, 151, 75);
            MoveToEx(hdcMem, 75, 0, NULL);
            LineTo(hdcMem, 75, 151);

            SelectObject(hdcMem, hOldPen);
            DeleteObject(hPen);

            // Copy from memory DC to window DC (single operation)
            BitBlt(hdcMag, 0, 0, 151, 151, hdcMem, 0, 0, SRCCOPY);

            ReleaseDC(hMagnifier, hdcMag);
        }

        // Create or update color info label
        if (hInfoLabel == NULL)
        {
            hInfoLabel = CreateWindowExW(
                WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_LAYERED,
                L"STATIC",
                L"",
                WS_POPUP | SS_CENTER | SS_NOPREFIX,
                0, 0, 151, 30,
                NULL, NULL, GetModuleHandle(NULL), NULL);

            if (hInfoLabel)
            {
                SetLayeredWindowAttributes(hInfoLabel, 0, 255, LWA_ALPHA);

                HFONT hFont = CreateFontW(18, 0, 0, 0, FW_BOLD, FALSE, FALSE, FALSE,
                    DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
                    DEFAULT_QUALITY, DEFAULT_PITCH | FF_SWISS, L"Arial");

                SendMessage(hInfoLabel, WM_SETFONT, (WPARAM)hFont, TRUE);
            }
        }

        if (hInfoLabel)
        {
            SetWindowTextW(hInfoLabel, ColorToHex(currentColor).c_str());
            SetWindowPos(hInfoLabel, HWND_TOPMOST, magnifierX, magnifierY - 35, 151, 30, SWP_SHOWWINDOW);
        }

        break;
    }

    case WM_LBUTTONDOWN:
    {
        // Get color and stop picking
        g_pickedColor = GetColorAtCursor();

        // Copy color code to clipboard
        std::wstring colorHex = ColorToHex(g_pickedColor);
        CopyToClipboard(colorHex);

        StopColorPicking();

        // Cleanup magnifier and label
        if (hMagnifier)
        {
            DestroyWindow(hMagnifier);
            hMagnifier = NULL;
        }
        if (hInfoLabel)
        {
            DestroyWindow(hInfoLabel);
            hInfoLabel = NULL;
        }

        // Cleanup double buffering resources
        if (hbmMem)
        {
            SelectObject(hdcMem, hbmOld);
            DeleteObject(hbmMem);
            hbmMem = NULL;
        }
        if (hdcMem)
        {
            DeleteDC(hdcMem);
            hdcMem = NULL;
        }
        if (hdcScreen)
        {
            ReleaseDC(NULL, hdcScreen);
            hdcScreen = NULL;
        }

        // Reset throttle variables
        lastUpdateTime = 0;
        lastPos.x = 0;
        lastPos.y = 0;
        break;
    }

    case WM_RBUTTONDOWN:
    case WM_KEYDOWN:
    {
        if (message == WM_KEYDOWN && wParam != VK_ESCAPE)
            break;

        // Right click or ESC to cancel
        StopColorPicking();

        // Cleanup magnifier and label
        if (hMagnifier)
        {
            DestroyWindow(hMagnifier);
            hMagnifier = NULL;
        }
        if (hInfoLabel)
        {
            DestroyWindow(hInfoLabel);
            hInfoLabel = NULL;
        }

        // Cleanup double buffering resources
        if (hbmMem)
        {
            SelectObject(hdcMem, hbmOld);
            DeleteObject(hbmMem);
            hbmMem = NULL;
        }
        if (hdcMem)
        {
            DeleteDC(hdcMem);
            hdcMem = NULL;
        }
        if (hdcScreen)
        {
            ReleaseDC(NULL, hdcScreen);
            hdcScreen = NULL;
        }

        // Reset throttle variables
        lastUpdateTime = 0;
        lastPos.x = 0;
        lastPos.y = 0;
        break;
    }

    case WM_DESTROY:
    {
        // Cleanup double buffering resources
        if (hbmMem)
        {
            SelectObject(hdcMem, hbmOld);
            DeleteObject(hbmMem);
            hbmMem = NULL;
        }

        if (hdcMem)
        {
            DeleteDC(hdcMem);
            hdcMem = NULL;
        }

        if (hdcScreen)
        {
            ReleaseDC(NULL, hdcScreen);
            hdcScreen = NULL;
        }

        if (hMagnifier)
        {
            DestroyWindow(hMagnifier);
            hMagnifier = NULL;
        }
        if (hInfoLabel)
        {
            DestroyWindow(hInfoLabel);
            hInfoLabel = NULL;
        }

        // Reset throttle variables
        lastUpdateTime = 0;
        lastPos.x = 0;
        lastPos.y = 0;
        break;
    }

    default:
        return DefWindowProc(hWnd, message, wParam, lParam);
    }
    return 0;
}

// Copy text to clipboard
void CopyToClipboard(const std::wstring& text)
{
    if (!OpenClipboard(NULL))
        return;

    EmptyClipboard();

    // Allocate global memory for the text
    size_t size = (text.length() + 1) * sizeof(wchar_t);
    HGLOBAL hClipboardData = GlobalAlloc(GMEM_MOVEABLE, size);

    if (hClipboardData)
    {
        // Lock the memory and copy the text
        wchar_t* pchData = (wchar_t*)GlobalLock(hClipboardData);
        if (pchData)
        {
            wcscpy_s(pchData, text.length() + 1, text.c_str());
            GlobalUnlock(hClipboardData);

            // Set the clipboard data
            SetClipboardData(CF_UNICODETEXT, hClipboardData);
        }
    }

    CloseClipboard();
}

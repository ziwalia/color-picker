# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

这是一个用纯C++和WinAPI编写的Windows桌面取色工具。项目特点是：
- 无第三方依赖，仅使用Windows原生API（user32.lib, gdi32.lib）
- 支持多显示器全屏取色（最多10个显示器）
- 包含鼠标跟随放大镜和HEX颜色代码显示
- 编译后exe体积约100-200KB

## 编译命令

### 推荐方式：使用批处理脚本

```cmd
# 标准编译（自动查找VS编译器）
build.bat

# 编译并立即运行
build_and_run.bat

# 带图标编译（需要 icon.ico）
build_with_icon.bat

# 使用MinGW编译
build_mingw.bat
```

### 手动编译（Visual Studio）

```cmd
# 需先运行 vcvars64.bat 设置环境
cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib
```

### 清理临时文件

```cmd
del *.obj
del *.res
```

## 代码架构

### 核心文件

- **ColorPicker.cpp** - 单文件实现所有功能（~400行）
- **resource.rc** - 图标资源定义（可选）
- **icon.svg** - SVG矢量图标源文件
- **icon.ico** - 编译后的图标（需通过generate_icon.py或在线工具生成）

### 全局状态管理

程序使用全局变量管理状态（定义在文件顶部）：
- `g_hMainWindow` - 主窗口句柄
- `g_hOverlayWindows[10]` - 多显示器覆盖层窗口数组
- `g_monitorCount` - 检测到的显示器数量
- `g_isPicking` - 取色模式标志
- `g_pickedColor` - 当前选中的颜色

### 关键函数

**窗口管理：**
- `WinMain()` - 入口点，注册窗口类，创建主窗口
- `CreateMainUI()` - 创建主界面控件（颜色预览框、文本框、按钮）
- `MainWndProc()` - 主窗口消息处理
- `OverlayWndProc()` - 覆盖层窗口消息处理（放大镜逻辑在此）

**取色逻辑：**
- `StartColorPicking()` - 启动取色模式
  - 调用 `BlockInput(TRUE)` 锁定系统输入
  - 使用 `EnumDisplayMonitors()` 枚举所有显示器
  - 为每个显示器创建透明覆盖层窗口
- `StopColorPicking()` - 停止取色模式，清理覆盖层
- `GetColorAtCursor()` - 获取光标位置的像素颜色
- `MonitorEnumProc()` - 显示器枚举回调函数

**性能优化关键点（ColorPicker.cpp:355-399）：**
- **节流机制**：每15ms或鼠标移动>5像素才更新放大镜
- **DC缓存**：屏幕DC只获取一次，重复使用
- **双缓冲**：使用内存DC绘制，避免闪烁
- **高质量拉伸**：使用HALFTONE模式提高放大镜显示质量

## 图标系统

项目使用自定义图标，需要先生成 `icon.ico`：

### 方法1：Python脚本生成（推荐）
```cmd
create_icon.bat
```

### 方法2：在线工具转换
访问 https://cloudconvert.com/svg-to-icol，上传 icon.svg，下载为 icon.ico

生成图标后运行 `build_with_icon.bat` 编译带图标的程序。

## 多显示器支持

程序通过 `EnumDisplayMonitors()` API实现多显示器支持：
- 为每个显示器创建独立的覆盖层窗口（ColorPicker.cpp:25-43）
- 覆盖层使用 `WS_EX_LAYERED` 样式实现透明效果
- 所有覆盖层窗口统一由 `BlockInput()` 锁定输入

## 系统要求

- Windows 7+ （支持多显示器）
- Visual Studio 2019/2022 或 MinGW-w64
- 无需第三方库

## 已知限制

1. `BlockInput()` 需要管理员权限或UAC虚拟化才能完全生效
2. DirectX硬件加速的视频可能有轻微延迟（GDI API限制）
3. 最多支持10个显示器（硬编码在 `g_hOverlayWindows[10]`）

## 测试运行

编译后直接运行 `ColorPicker.exe`：
1. 点击 "Pick Color from Screen" 按钮
2. 所有显示器被锁定，移动鼠标查看放大镜
3. 左键点击锁定颜色，右键或ESC取消

# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 仓库结构

这是一个多项目的代码仓库，当前包含：

### ColorPicker
Windows 桌面取色工具 - 用纯 C++ 和 WinAPI 编写的轻量级应用。

**位置**: `ColorPicker/`

**技术栈**:
- 纯 WinAPI（无第三方依赖）
- Visual Studio 2019/2022 或 MinGW-w64
- 单文件架构（~665 行）

**详细文档**: 参见 `ColorPicker/CLAUDE.md`

## 快速开始

### 编译 ColorPicker

```powershell
# 进入项目目录
cd ColorPicker

# 编译并运行
.\build_and_run.bat

# 或使用其他编译选项
.\build.bat           # 标准编译
.\build_with_icon.bat # 带图标编译
.\build_mingw.bat     # MinGW 编译
```

### 清理构建产物

```cmd
del *.obj *.res *.exe
```

## Git 工作流

**注意**: 避免将以下文件加入版本控制：
- `ColorPicker/*.exe` - 编译后的可执行文件
- `ColorPicker/*.obj` - 编译中间文件
- `ColorPicker/*.res` - 资源编译文件
- `ColorPicker/.vs/` - Visual Studio 配置目录
- `ColorPicker/nul` - Windows 保留设备名（如存在需删除）

**推荐**：已在 `.gitignore` 中配置相关规则

## 项目架构关键点

### ColorPicker 性能优化机制（重要）

项目实现了多项性能优化，理解这些对修改代码至关重要：

1. **节流机制** (ColorPicker.cpp:389-397)
   - 每 15ms 或鼠标移动 >5 像素才更新放大镜
   - 减少 90%+ 的不必要绘制

2. **DC 缓存** (ColorPicker.cpp:403-406)
   - 屏幕 DC 只获取一次，重复使用
   - 避免频繁系统调用

3. **双缓冲** (ColorPicker.cpp:427-432)
   - 使用内存 DC 完成所有绘制
   - 一次性 BitBlt 到窗口，消除闪烁

4. **多显示器支持**
   - 使用 `EnumDisplayMonitors()` 枚举所有显示器
   - 为每个显示器创建独立的覆盖层窗口
   - 最多支持 10 个显示器（`g_hOverlayWindows[10]`）

### 关键全局状态

程序使用全局变量管理状态（定义在 ColorPicker.cpp:36-45）：
- `g_hMainWindow` - 主窗口句柄
- `g_hOverlayWindows[10]` - 多显示器覆盖层数组
- `g_monitorCount` - 显示器数量
- `g_isPicking` - 取色模式标志
- `g_pickedColor` - 当前选中颜色
- `g_hKeyboardHook` - 全局键盘钩子

## 系统要求

### ColorPicker
- Windows 7+ (支持多显示器)
- Visual Studio 2019/2022 或 MinGW-w64
- 无需第三方库

## 常见任务

### 添加新功能到 ColorPicker

1. 阅读现有代码结构（`ColorPicker.cpp`）
2. 理解全局状态管理
3. 保持性能优化机制（节流、DC 缓存、双缓冲）
4. 测试多显示器场景

### 修改 UI 布局

UI 创建在 `CreateMainUI()` 函数中（ColorPicker.cpp:171-220）：
- 使用 WinAPI 控件创建
- 所有字符串为宽字符（Unicode）

### 修改取色逻辑

核心取色流程：
1. `StartColorPicking()` - 启动取色（ColorPicker.cpp:257）
2. `OverlayWndProc()` - 处理鼠标移动和放大镜（ColorPicker.cpp:348）
3. `GetColorAtCursor()` - 获取像素颜色（ColorPicker.cpp:323）
4. `StopColorPicking()` - 停止取色并清理（ColorPicker.cpp:286）

## 图标系统

ColorPicker 使用自定义图标：

```cmd
# 生成图标（需要 Python 或在线工具）
cd ColorPicker
.\create_icon.bat

# 编译带图标的程序
.\build_with_icon.bat
```

参见 `ColorPicker/ICON_README.md` 了解详情。

## 已知限制

### ColorPicker
1. `BlockInput()` 需要管理员权限或 UAC 虚拟化才能完全生效
2. DirectX 硬件加速的视频可能有轻微延迟（GDI API 限制）
3. 最多支持 10 个显示器（硬编码在数组大小中）

## 测试指南

### ColorPicker 手动测试流程

1. 运行 `ColorPicker.exe`
2. 点击 "全屏取色" 按钮
3. 验证所有显示器被锁定
4. 移动鼠标，检查放大镜流畅性
5. 左键点击锁定颜色，验证颜色正确
6. 右键或 ESC 取消取色
7. 检查剪贴板是否包含 HEX 颜色代码

## 调试技巧

### ColorPicker 编译错误

如果遇到编译错误：
1. 确认已安装 Visual Studio 2019/2022
2. 检查 `build.bat` 中的 VS 路径是否正确
3. 尝试使用 `Developer Command Prompt for VS` 手动编译

### 性能问题

如果放大镜卡顿：
1. 检查节流参数（ColorPicker.cpp:392）
2. 确认 DC 缓存正常工作
3. 验证双缓冲资源正确释放

## 相关文档

- `ColorPicker/CLAUDE.md` - ColorPicker 项目详细文档
- `ColorPicker/README.md` - 用户使用指南
- `ColorPicker/CHANGELOG.md` - 版本更新记录
- `ColorPicker/ICON_README.md` - 图标创建指南

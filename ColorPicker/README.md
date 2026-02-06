# 桌面取色器 - Windows 桌面取色工具

一个轻量级的Windows桌面取色工具，用C++和WinAPI编写。

## 功能特点

- 🎨 实时全屏取色
- 🔍 鼠标跟随放大镜
- 📋 HEX颜色代码显示
- ⚡ 无依赖，纯WinAPI实现
- 📦 小巧，编译后exe约100-200KB

## 编译方法

### 方法1：使用Visual Studio（推荐）

1. 打开 **Developer Command Prompt for VS 2019**
   - 开始菜单 → Visual Studio 2019 → Developer Command Prompt for VS 2019

2. 进入项目目录：
   ```cmd
   cd F:\AI\NETCOL\ColorPicker
   ```

3. 运行编译命令：
   ```cmd
   cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib
   ```

4. 清理临时文件：
   ```cmd
   del *.obj
   ```

### 方法2：使用提供的批处理文件

直接双击运行 `build.bat` 或 `build_simple.bat`

### 方法3：使用MinGW

如果你安装了MinGW，可以运行：
```cmd
build_mingw.bat
```

## 使用方法

1. 运行 `ColorPicker.exe`
2. 点击 **"全屏取色"** 按钮
3. 移动鼠标到想要取色的位置
4. 点击鼠标左键锁定颜色
5. 颜色会显示在颜色框和文本框中
6. 按 **ESC** 或 **鼠标右键** 取消取色

## 技术细节

- **语言**：C++
- **框架**：纯WinAPI（无MFC、无Qt）
- **依赖**：user32.lib, gdi32.lib
- **编译器**：MSVC 2019+ 或 MinGW-w64
- **字符编码**：Unicode

## 文件说明

- `ColorPicker.cpp` - 主程序源代码
- `build.bat` - Visual Studio自动编译脚本
- `build_simple.bat` - 简化的VS编译脚本
- `build_mingw.bat` - MinGW编译脚本

## 快捷键

- **鼠标左键** - 锁定颜色
- **鼠标右键** - 取消取色
- **ESC** - 取消取色

## 许可证

MIT License

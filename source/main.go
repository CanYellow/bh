package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"unsafe"

	"github.com/yuin/gopher-lua"
  "layeh.com/gopher-json"
)

var (
	user32          = syscall.NewLazyDLL("user32.dll")
	procMessageBoxW = user32.NewProc("MessageBoxW")
	isGUI           bool // 全局标志：当前是否为 GUI 模式 (bhg.exe)
)

func main() {
	// 1. 核心逻辑：通过执行文件名判断当前是 bh 还是 bhg
	exePath, err := os.Executable()
	if err != nil {
		fatalError("Path Error", err.Error())
	}
	exeName := strings.ToLower(filepath.Base(exePath))
	isGUI = (exeName == "bhg.exe")

	// 2. 全局崩溃拦截
	defer func() {
		if err := recover(); err != nil {
			fatalError("Fatal Panic", fmt.Sprintf("程序发生严重崩溃: %v", err))
		}
	}()

	// 3. 检查参数
	if len(os.Args) < 2 {
		fatalError("Usage Error", "用法: bh/bhg <子命令> [参数...]\n例如: bh chat ask")
	}
	subCommand := os.Args[1]

	// ==========================================
	// 4. 定位 Lua 脚本 (核心修改：优先本地 .bh，其次全局 scripts)
	// ==========================================
	cwd, err := os.Getwd()
	if err != nil {
		fatalError("Path Error", "无法获取当前工作目录: "+err.Error())
	}

	localScriptPath := filepath.Join(cwd, ".bh", subCommand+".lua")
	baseDir := filepath.Dir(exePath)
	globalScriptPath := filepath.Join(baseDir, "scripts", subCommand+".lua")

	var scriptPath string
	if _, err := os.Stat(localScriptPath); err == nil {
		scriptPath = localScriptPath // 优先使用当前目录的 .bh/xxx.lua
	} else if _, err := os.Stat(globalScriptPath); err == nil {
		scriptPath = globalScriptPath // 降级使用全局的 scripts/xxx.lua
	} else {
		fatalError("Script Not Found", fmt.Sprintf("找不到对应的脚本文件:\n本地尝试: %s\n全局尝试: %s", localScriptPath, globalScriptPath))
	}

	// 5. 初始化 Lua 虚拟机
	L := lua.NewState()
	defer L.Close()
	L.OpenLibs() // 加载 Lua 基础库

	json.Preload(L) // 【新增这一行：将 json 库注入 Lua】

	// 6. 注册我们的 Windows 自动化核心包
	RegisterBHLib(L, isGUI)


	// 6. 注册我们的 Windows 自动化核心包
	RegisterBHLib(L, isGUI)

	// 7. 注入命令行参数到 Lua 的 ARGS 全局变量 (注意：这里把子命令后面的参数传给 Lua)
	argTable := L.NewTable()
	for i, arg := range os.Args[2:] {
		L.RawSet(argTable, lua.LNumber(i+1), lua.LString(arg))
	}
	L.SetGlobal("ARGS", argTable)

	// 8. 执行 Lua 脚本
	if err := L.DoFile(scriptPath); err != nil {
		fatalError("Lua Execution Error", err.Error())
	}
}

// fatalError 智能错误处理：GUI模式弹窗，CMD模式打印
func fatalError(title, msg string) {
	if isGUI {
		// GUI 模式：必须弹窗，否则用户什么都看不到
		titlePtr, _ := syscall.UTF16PtrFromString("BH 引擎错误: " + title)
		msgPtr, _ := syscall.UTF16PtrFromString(msg)
		procMessageBoxW.Call(0, uintptr(unsafe.Pointer(msgPtr)), uintptr(unsafe.Pointer(titlePtr)), 0x00000010)
	} else {
		// CMD 模式：直接打印到控制台红字
		fmt.Fprintf(os.Stderr, "\n[BH 引擎错误 - %s]\n%s\n", title, msg)
	}
	os.Exit(1)
}

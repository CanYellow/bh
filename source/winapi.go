package main

import (
	"os/exec"
	"syscall"
	"time"
	"unsafe"

	"github.com/yuin/gopher-lua"
)

// RegisterBHLib 将 bh 模块注册到 Lua 中
func RegisterBHLib(L *lua.LState, isGUI bool) {
	// 创建一个名为 'bh' 的 table
	bhTable := L.NewTable()

	// 1. 注入当前运行模式 (核心！让 Lua 知道自己怎么运行的)
	L.SetField(bhTable, "is_gui", lua.LBool(isGUI))

	// 2. 注册函数
	L.SetField(bhTable, "msgbox", L.NewFunction(apiMsgBox))
	L.SetField(bhTable, "exec", L.NewFunction(apiExec))
	L.SetField(bhTable, "sleep", L.NewFunction(apiSleep))

	// 将 bh table 设置为全局变量 'bh'
	L.SetGlobal("bh", bhTable)
}

// bh.msgbox(title, content)
func apiMsgBox(L *lua.LState) int {
	title := L.CheckString(1)
	msg := L.CheckString(2)

	titlePtr, _ := syscall.UTF16PtrFromString(title)
	msgPtr, _ := syscall.UTF16PtrFromString(msg)
	// 0x00000040 是信息图标 (i)
	procMessageBoxW.Call(0, uintptr(unsafe.Pointer(msgPtr)), uintptr(unsafe.Pointer(titlePtr)), 0x00000040)
	return 0
}

// bh.exec(command) -> bool, string (返回是否成功，以及输出结果或错误信息)
func apiExec(L *lua.LState) int {
	cmdStr := L.CheckString(1)
	
	// 在 Windows 下通过 cmd.exe 执行复杂命令
	cmd := exec.Command("cmd", "/C", cmdStr)
	
	// 隐藏黑框 (防止在 bhg 模式下执行命令时突然闪出 cmd 黑框)
	cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true}

	out, err := cmd.CombinedOutput()
	
	if err != nil {
		L.Push(lua.LBool(false))
		L.Push(lua.LString(err.Error() + "\n" + string(out)))
		return 2
	}

	L.Push(lua.LBool(true))
	L.Push(lua.LString(string(out)))
	return 2
}

// bh.sleep(milliseconds)
func apiSleep(L *lua.LState) int {
	ms := L.CheckInt(1)
	time.Sleep(time.Duration(ms) * time.Millisecond)
	return 0
}

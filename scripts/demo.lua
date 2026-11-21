-- demo.lua (整合测试版)

print("=====================================")
print("=== 欢迎使用 BH 自动化工具 (整合测试) ===")
print("=====================================")

-- 1. 基础交互测试 (顺便防止一上来就跑太快)
print("\n请输入你的名字 (直接回车跳过): ")
local name = io.read()
if name == nil or name == "" then
    name = "神秘工程师"
end
print("你好, " .. name .. "! 开始执行自动化流程...\n")
print("-------------------------------------")

-- 2. 读取命令行参数 (由 Go 注入的全局变量 ARGS)
-- 注意：如果 Go 端没传 ARGS，这里需要做个容错，防止报错
local argCount = 0
if ARGS then
    argCount = #ARGS
    print("接收到了 " .. argCount .. " 个参数:")
    for i, v in ipairs(ARGS) do
        print("  参数 " .. i .. ": " .. v)
    end
else
    print("未检测到 ARGS 参数。")
end
print("-------------------------------------")

-- 3. 使用 Go 注入的自动化模块 (bh)
if argCount > 0 and ARGS[1] == "silent" then
    -- 如果第一个参数是 silent，弹窗并静默执行
    print("检测到 silent 参数，转入静默模式...")
    bh.msgbox("提示", "正在静默执行任务，请等待 3 秒...")
    bh.sleep(3000)
    bh.msgbox("完成", "静默任务执行完毕！")
else
    -- 否则执行一个 CMD 命令
    print("正在执行系统命令测试...")
    local success, err = bh.exec("echo 清理完成 & dir")
    if not success then
        print("执行失败: " .. err)
    end
end

print("\n=====================================")
print("=== 脚本执行结束 ===")

-- 4. 核心：防止闪退，阻塞程序等待用户按回车键
print("\n[测试完成，请按回车键退出...]")
io.read()

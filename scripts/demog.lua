-- demo.lua (弹窗交互版)

-- 1. 启动弹窗 (代替 io.read，绝对能停住)
bh.msgbox("测试开始", "欢迎使用 BH 自动化工具！\n点击【确定】开始执行...")

-- 2. 读取参数
local argCount = 0
if ARGS then
    argCount = #ARGS
end

-- 3. 执行逻辑
if argCount > 0 and ARGS[1] == "silent" then
    bh.msgbox("提示", "检测到 silent 参数。\n点击确定后，将静默等待 3 秒...")
    bh.sleep(3000)
    bh.msgbox("完成", "静默任务执行完毕！")
else
    bh.msgbox("提示", "准备执行 CMD 命令 (echo & dir)...\n点击【确定】开始执行。")
    local success, err = bh.exec("echo 清理完成 & dir")
    if not success then
        bh.msgbox("执行失败", "错误信息: " .. err)
    else
        bh.msgbox("执行成功", "CMD 命令已成功触发！")
    end
end

-- 4. 结束弹窗 (代替最后的防闪退，点击确定后程序才真正退出)
bh.msgbox("测试结束", "脚本执行结束，点击【确定】退出程序。")

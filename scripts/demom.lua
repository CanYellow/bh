-- scripts/demo.lua

-- ==========================================
-- 1. 智能交互封装 (一次编写，两端兼容)
-- ==========================================
local function output(title, msg)
    if bh.is_gui then
        -- 如果是 bhg.exe 运行，就弹窗
        bh.msgbox(title, msg)
    else
        -- 如果是 bh.exe 运行，就打印到控制台
        print(string.format("\n[%s]\n%s", title, msg))
    end
end

-- ==========================================
-- 2. 业务逻辑开始
-- ==========================================
output("任务开始", "正在执行 demo 自动化任务...")

-- 检查参数
local target = "默认目标"
if ARGS and #ARGS > 0 then
    target = ARGS[1]
end
output("参数解析", "当前操作目标是: " .. target)

-- 执行 Windows 自动化命令 (比如清理 DNS 缓存，或者执行你的构建脚本)
local cmd = "ipconfig /flushdns"
local success, result = bh.exec(cmd)

if success then
    output("执行成功", "命令输出:\n" .. result)
else
    output("执行失败", "错误信息:\n" .. result)
end

-- 模拟耗时操作
bh.sleep(1000)

output("任务结束", "所有自动化流程已完成！")

-- scripts/pcp.lua

-- ==========================================
-- 1. 智能交互封装 (一次编写，两端兼容)
-- ==========================================
local function output(title, msg)
    if bh.is_gui then
        bh.msgbox(title, msg)
    else
        print(string.format("\n[%s]\n%s", title, msg))
    end
end

-- ==========================================
-- 2. 配置区域
-- ==========================================
-- 请在此处配置你的设定文件夹路径 (注意 Windows 路径使用双反斜杠)
local SOURCE_DIR = "D:\\work\\project\\专利案件\\专利管理\\template"

-- ==========================================
-- 3. 参数解析
-- ==========================================
-- 如果没有提供目标文件夹，则默认复制到当前目录 (".")
local targetDir = "."
if ARGS and #ARGS > 0 then
    targetDir = ARGS[1]
end

output("任务开始", string.format("准备将 [%s] 的内容复制到 [%s]", SOURCE_DIR, targetDir))

-- ==========================================
-- 4. 执行复制操作
-- ==========================================
-- 终极修复：
-- 1. 去掉 SOURCE_DIR 后面的 \\*，直接复制整个目录内容
-- 2. 去掉 chcp 65001，因为 Go 的 exec.Command 底层走的是 UTF-16 的 CreateProcessW，原生支持中文
-- 3. 如果 targetDir 是 "."，直接不加引号，防止 ".\" 变成转义符毁掉整个命令
local targetArg = targetDir
if targetDir ~= "." then
    targetArg = '"' .. targetDir .. '"'
end

local cmd = string.format('xcopy "%s" %s /E /I /Y /H', SOURCE_DIR, targetArg)

local success, result = bh.exec(cmd)

if success then
    output("复制成功", "操作完成！\n输出信息:\n" .. result)
else
    output("复制失败", "执行出错，请检查路径是否正确:\n执行的命令: " .. cmd .. "\n错误信息:\n" .. result)
end

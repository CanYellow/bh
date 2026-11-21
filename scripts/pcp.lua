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
-- 核心修复：加入 chcp 65001 >nul && 强制 CMD 使用 UTF-8 编码解析中文路径，防止乱码导致 Invalid path
-- /E: 复制所有子目录，包括空目录
-- /I: 如果目标不存在且复制多个文件，则假定目标必须是目录
-- /Y: 取消提示以确认要覆盖现有目标文件
-- /H: 复制隐藏文件和系统文件
local cmd = string.format('chcp 65001 >nul && xcopy "%s\\*" "%s" /E /I /Y /H', SOURCE_DIR, targetDir)

local success, result = bh.exec(cmd)

if success then
    output("复制成功", "操作完成！\n输出信息:\n" .. result)
else
    output("复制失败", "执行出错，请检查路径是否正确:\n" .. result)
end

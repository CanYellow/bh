-- acp.lua
-- =====================================================================
-- 模板目录配置 (请在此处修改为你的实际模板文件夹路径)
-- 注意：Windows 路径请使用双反斜杠 \\ 或单斜杠 /
-- =====================================================================
local TEMPLATE_DIR = "D://work//PerS//AIToolKit//AgentTemplate"

local function output(title, msg)
    if bh and bh.is_gui then 
        bh.msgbox(title, msg) 
    else 
        print(string.format("\n[%s]\n%s", title, msg)) 
    end
end

-- 检查当前目录是否为空
local function is_current_dir_empty()
    -- 使用 powershell 检查当前目录文件数量 (排除 . 和 ..)
    local cmd = 'powershell -noprofile -command "$items = Get-ChildItem -Force; if ($items.Count -eq 0) { Write-Output 1 } else { Write-Output 0 }"'
    local success, res = bh.exec(cmd)
    if success and res then
        return res:match("1") ~= nil
    end
    return false
end

-- 从路径中提取文件夹名称
local function get_dir_name(path)
    -- 移除末尾可能存在的斜杠
    local clean_path = path:gsub("[/\\]+$", "")
    local name = clean_path:match("([^/\\]+)$")
    return name or "template_project"
end

local function copy_template(target_name)
    if not TEMPLATE_DIR or TEMPLATE_DIR == "" then
        output("错误", "请先在脚本顶部定义 TEMPLATE_DIR 路径！")
        return
    end

    local is_empty = is_current_dir_empty()
    local dest_dir = "."
    
    if not is_empty then
        local template_name = get_dir_name(TEMPLATE_DIR)
        if target_name and target_name ~= "" then
            template_name = target_name
        end
        dest_dir = ".\\" .. template_name
        bh.exec('mkdir "' .. dest_dir .. '" 2>nul')
        output("提示", string.format("当前目录不为空，将复制整个模板文件夹到子目录: %s", dest_dir))
    else
        if target_name and target_name ~= "" then
            output("提示", "当前目录为空，将直接复制模板内容到当前目录 (忽略指定的文件夹名称参数)。")
        else
            output("提示", "当前目录为空，将直接复制模板内容到当前目录。")
        end
    end

    -- 使用 robocopy 进行复制，支持强大的排除功能
    -- /E: 复制子目录，包括空的子目录
    -- /XD: 排除指定的目录 (如 .git, .aider*)
    -- /XF: 排除指定的文件 (如 .aider*)
    -- /NJH /NJS /NDL /NC /NS: 减少控制台输出噪音
    local robocopy_cmd = string.format(
        'robocopy "%s" "%s" /E /XD .git .aider* /XF .aider* /NJH /NJS /NDL /NC /NS',
        TEMPLATE_DIR,
        dest_dir
    )
    
    if not bh.is_gui then
        print("[*] 正在复制文件，请稍候...")
    end
    
    -- 执行复制命令
    local success, res = bh.exec(robocopy_cmd)
    
    -- 注意：robocopy 的退出码机制比较特殊，0-7 都表示某种程度的成功
    -- 所以我们直接提示完成，并建议用户检查目录
    output("完成", string.format("模板复制操作已执行完毕！\n目标路径: %s\n(已自动排除 .git 和 .aider 相关文件)", dest_dir))
end

-- 执行主逻辑
local target_name = nil
if ARGS and ARGS[1] then
    target_name = ARGS[1]
end

copy_template(target_name)

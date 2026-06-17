#!/bin/zsh
# 增量出站连接监控 | 仅存上一轮快照 | 纯内存对比 | 无临时文件
# 优化版本：性能提升、功能增强、错误处理

# 颜色定义
readonly COLOR_RESET='\033[0m'
readonly COLOR_TIME='\033[36m'    # 青色
readonly COLOR_PROC='\033[32m'    # 绿色
readonly COLOR_PID='\033[33m'     # 黄色
readonly COLOR_ADDR='\033[35m'    # 紫色
readonly COLOR_PATH='\033[90m'    # 灰色
readonly COLOR_STAT='\033[1;34m'  # 蓝色加粗
readonly COLOR_ERROR='\033[31m'   # 红色

# 默认配置
REFRESH_INTERVAL=2
SHOW_PROCESS_PATH=false
SHOW_STATS=true
FILTER_PATTERN=""

# 统计信息
TOTAL_NEW=0
TOTAL_PROCESSES=0
declare -A PROCESS_COUNT

# 信号处理
cleanup() {
    echo -e "\n${COLOR_STAT}===== 监控统计 =====${COLOR_RESET}"
    echo -e "${COLOR_STAT}总新增连接:${COLOR_RESET} $TOTAL_NEW"
    echo -e "${COLOR_STAT}涉及进程数:${COLOR_RESET} $TOTAL_PROCESSES"
    echo -e "${COLOR_STAT}活跃进程TOP5:${COLOR_RESET}"
    for proc in ${(k)PROCESS_COUNT[@]}; do
        echo "  ${COLOR_PROC}${proc}${COLOR_RESET}: ${PROCESS_COUNT[$proc]} 次"
    done | sort -k2 -rn | head -5
    echo -e "${COLOR_STAT}===== 监控结束 =====${COLOR_RESET}"
    exit 0
}

trap cleanup SIGINT SIGTERM

# 帮助信息
show_help() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  -i <秒>    刷新间隔（默认: 2秒）"
    echo "  -p         显示进程完整路径"
    echo "  -s         显示统计信息（默认: 启用）"
    echo "  -f <模式>  过滤进程名（正则表达式）"
    echo "  -h         显示帮助信息"
    exit 0
}

# 参数解析
while getopts "i:psf:h" opt; do
    case $opt in
        i) REFRESH_INTERVAL=$OPTARG ;;
        p) SHOW_PROCESS_PATH=true ;;
        s) SHOW_STATS=true ;;
        f) FILTER_PATTERN=$OPTARG ;;
        h) show_help ;;
        *) echo "无效选项: -$OPTARG" >&2; exit 1 ;;
    esac
done

# 检查sudo权限
if ! sudo -n true 2>/dev/null; then
    echo -e "${COLOR_ERROR}错误: 需要sudo权限运行此脚本${COLOR_RESET}" >&2
    echo "请运行: sudo $0 $*" >&2
    exit 1
fi

# 打印表头
echo -e "${COLOR_STAT}===== 增量出站连接监控（仅打印新增连接）| 按 Ctrl+C 停止 =====${COLOR_RESET}"
printf "${COLOR_TIME}%-20s${COLOR_RESET} ${COLOR_PROC}%-12s${COLOR_RESET} ${COLOR_PID}%-8s${COLOR_RESET} ${COLOR_ADDR}%-25s${COLOR_RESET}" "时间" "进程" "PID" "目的地址"
if [[ "$SHOW_PROCESS_PATH" == true ]]; then
    printf " ${COLOR_PATH}%-40s${COLOR_RESET}" "进程路径"
fi
echo ""
echo "$(printf '%.0s-' {1..100})"

# 内存唯一变量：仅保存上一轮的连接快照
LAST_SNAP=""

while true
do
    # 采集当前外网已建立连接，过滤本机回环地址，生成唯一标识
    CUR_SNAP=$(sudo lsof -i -P -n 2>/dev/null | grep ESTABLISHED | awk -v filter="$FILTER_PATTERN" '
        $9 !~ /^127\.|^\[::1\]/ {
            if (filter == "" || $1 ~ filter) {
                print $1"|"$2"|"$9"|"$5
            }
        }')

    # 提取新增连接（当前有、上一轮没有的条目）
    if [[ -n "$LAST_SNAP" ]]; then
        NEW_CONNS=$(comm -13 <(echo "$LAST_SNAP" | sort) <(echo "$CUR_SNAP" | sort) 2>/dev/null || true)
    else
        # 首次运行，所有连接作为初始基线输出
        NEW_CONNS="$CUR_SNAP"
    fi

    # 格式化打印新增连接（附加时间戳）
    if [[ -n "$NEW_CONNS" ]]; then
        while IFS='|' read -r proc pid addr proto; do
            [[ -z "$proc" ]] && continue

            # 更新统计信息
            ((TOTAL_NEW++))
            if [[ -z "${PROCESS_COUNT[$proc]}" ]]; then
                ((TOTAL_PROCESSES++))
            fi
            PROCESS_COUNT[$proc]=$((${PROCESS_COUNT[$proc]:-0} + 1))

            # 获取进程路径
            local proc_path=""
            if [[ "$SHOW_PROCESS_PATH" == true ]]; then
                proc_path=$(sudo ps -p "$pid" -o command= 2>/dev/null || echo "N/A")
            fi

            # 打印连接信息
            printf "${COLOR_TIME}%-20s${COLOR_RESET} ${COLOR_PROC}%-12s${COLOR_RESET} ${COLOR_PID}%-8s${COLOR_RESET} ${COLOR_ADDR}%-25s${COLOR_RESET}" \
                "$(date +"%Y-%m-%d %H:%M:%S")" "$proc" "$pid" "$addr"
            
            if [[ "$SHOW_PROCESS_PATH" == true ]]; then
                printf " ${COLOR_PATH}%-40s${COLOR_RESET}" "$proc_path"
            fi
            echo ""
        done <<< "$NEW_CONNS"
    fi

    # 更新上一轮快照（仅保留最近一次，内存极简）
    LAST_SNAP="$CUR_SNAP"

    sleep "$REFRESH_INTERVAL"
done

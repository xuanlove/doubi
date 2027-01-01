#!/usr/bin/env bash
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH

#=================================================
#	Description: ShadowsocksR legacy compatibility entry
#	说明: 原 ssr_old.sh 依赖已删除的 shadowsocksr/shadowsocksr 仓库，
#	      且存在兼容性与安全问题，已由 ssr.sh 取代。
#	      本脚本保留为兼容入口，自动调用同目录的 ssr.sh。
#=================================================

file_1=$(cd "$(dirname "$0")" && pwd)

if [[ -f "${file_1}/ssr.sh" ]]; then
	exec bash "${file_1}/ssr.sh" "$@"
fi

tmp_script="/tmp/ssr.sh"
wget -N --no-check-certificate "https://raw.githubusercontent.com/xuanlove/doubi/master/ssr.sh" -O "${tmp_script}" 2>/dev/null
if [[ ! -s "${tmp_script}" ]]; then
	echo -e "\033[31m[错误]\033[0m 下载 ssr.sh 失败，请检查网络或手动执行同仓库的 ssr.sh !"
	exit 1
fi
chmod +x "${tmp_script}"
exec bash "${tmp_script}" "$@"

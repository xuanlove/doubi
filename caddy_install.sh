#!/usr/bin/env bash
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
#=================================================
#       System Required: CentOS/Debian/Ubuntu
#       Description: Caddy Install
#       Version: 1.0.8
#       Author: Toyo
#       Blog: https://doub.io/shell-jc1/
#=================================================
file="/usr/local/caddy/"
caddy_file="/usr/local/caddy/caddy"
caddy_conf_file="/usr/local/caddy/Caddyfile"
Info_font_prefix="\033[32m" && Error_font_prefix="\033[31m" && Info_background_prefix="\033[42;37m" && Error_background_prefix="\033[41;37m" && Font_suffix="\033[0m"

check_root(){
	[[ $EUID != 0 ]] && echo -e "${Error_font_prefix}[错误]${Font_suffix} 当前非ROOT账号(或没有ROOT权限)，无法继续操作，请使用 sudo su 命令获取临时ROOT权限。" && exit 1
}
check_sys(){
	if [[ -f /etc/redhat-release ]]; then
		release="centos"
	elif cat /etc/issue | grep -q -E -i "debian"; then
		release="debian"
	elif cat /etc/issue | grep -q -E -i "ubuntu"; then
		release="ubuntu"
	elif cat /etc/issue | grep -q -E -i "centos|red hat|redhat"; then
		release="centos"
	elif cat /proc/version | grep -q -E -i "debian"; then
		release="debian"
	elif cat /proc/version | grep -q -E -i "ubuntu"; then
		release="ubuntu"
	elif cat /proc/version | grep -q -E -i "centos|red hat|redhat"; then
		release="centos"
    fi
	bit=$(uname -m)
}
check_installed_status(){
	[[ ! -e ${caddy_file} ]] && echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy 没有安装，请检查 !" && exit 1
}
Download_caddy(){
	[[ ! -e ${file} ]] && mkdir -p "${file}"
	cd "${file}"
	PID=$(ps -ef |grep "caddy" |grep -v "grep" |grep -v "init.d" |grep -v "service" |grep -v "caddy_install" |awk '{print $2}')
	[[ ! -z ${PID} ]] && kill -9 ${PID}
	rm -f caddy_linux.tar.gz caddy_*.tar.gz
	case "${bit}" in
		x86_64) caddy_arch="amd64" ;;
		aarch64|arm64) caddy_arch="arm64" ;;
		armv7l) caddy_arch="armv7" ;;
		armv6l) caddy_arch="armv6" ;;
		i386|i686)
			echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy v2 官方不再提供 32 位 Linux 构建，请更换 64 位系统 !" && exit 1
			;;
		*)
			echo -e "${Error_font_prefix}[错误]${Font_suffix} 不支持 [${bit}] !" && exit 1
			;;
	esac
	caddy_ver=$(wget --no-check-certificate -qO- -t1 -T3 https://api.github.com/repos/caddyserver/caddy/releases/latest | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')
	if [[ -z ${caddy_ver} ]]; then
		caddy_ver=$(wget --no-check-certificate --max-redirect=0 -S -O /dev/null "https://github.com/caddyserver/caddy/releases/latest" 2>&1 | awk -F'/tag/' '/^  Location:/{print $2}' | tr -d '\r' | head -n 1)
	fi
	[[ -z ${caddy_ver} ]] && echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy 最新版本获取失败 !" && exit 1
	caddy_num_ver="${caddy_ver#v}"
	caddy_pkg="caddy_${caddy_num_ver}_linux_${caddy_arch}.tar.gz"
	wget --no-check-certificate -O "${caddy_pkg}" "https://github.com/caddyserver/caddy/releases/download/${caddy_ver}/${caddy_pkg}"
	[[ ! -s "${caddy_pkg}" ]] && echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy 下载失败 !" && rm -f "${caddy_pkg}" && exit 1
	tar -xzf "${caddy_pkg}"
	rm -f "${caddy_pkg}"
	[[ ! -s ${caddy_file} ]] && echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy 解压失败或压缩文件错误 !" && exit 1
	chmod +x caddy
	echo -e "${Info_font_prefix}[信息]${Font_suffix} Caddy 版本: ${caddy_ver}（v2，配置文件语法与 v1 不兼容）"
}
Service_caddy(){
	if [[ ${release} = "centos" ]]; then
		if ! wget --no-check-certificate https://raw.githubusercontent.com/xuanlove/doubi/master/service/caddy_centos -O /etc/init.d/caddy; then
			echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy服务 管理脚本下载失败 !" && exit 1
		fi
		chmod +x /etc/init.d/caddy
		chkconfig --add caddy
		chkconfig caddy on
	else
		if ! wget --no-check-certificate https://raw.githubusercontent.com/xuanlove/doubi/master/service/caddy_debian -O /etc/init.d/caddy; then
			echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy服务 管理脚本下载失败 !" && exit 1
		fi
		chmod +x /etc/init.d/caddy
		update-rc.d -f caddy defaults
	fi
}
install_caddy(){
	check_root
	if [[ -e ${caddy_file} ]]; then
		echo && echo -e "${Error_font_prefix}[信息]${Font_suffix} 检测到 Caddy 已安装，是否继续安装(覆盖更新)？[y/N]"
		read -e -p "(默认: n):" yn
		[[ -z ${yn} ]] && yn="n"
		if [[ ${yn} == [Nn] ]]; then
			echo && echo "已取消..." && exit 1
		fi
	fi
	Download_caddy
	Service_caddy
	echo && echo -e " Caddy 使用命令：${caddy_conf_file}
 日志文件：cat /tmp/caddy.log
 使用说明：service caddy start | stop | restart | status
 或者使用：/etc/init.d/caddy start | stop | restart | status
 ${Info_font_prefix}[信息]${Font_suffix} Caddy 安装完成！" && echo
}
uninstall_caddy(){
	check_installed_status
	echo && echo "确定要卸载 Caddy ? [y/N]"
	read -e -p "(默认: n):" unyn
	[[ -z ${unyn} ]] && unyn="n"
	if [[ ${unyn} == [Yy] ]]; then
		PID=`ps -ef |grep "caddy" |grep -v "grep" |grep -v "init.d" |grep -v "service" |grep -v "caddy_install" |awk '{print $2}'`
		[[ ! -z ${PID} ]] && kill -9 ${PID}
		if [[ ${release} = "centos" ]]; then
			chkconfig --del caddy
		else
			update-rc.d -f caddy remove
		fi
		[[ -s /tmp/caddy.log ]] && rm -rf /tmp/caddy.log
		rm -rf ${caddy_file}
		rm -rf ${caddy_conf_file}
		rm -rf /etc/init.d/caddy
		[[ ! -e ${caddy_file} ]] && echo && echo -e "${Info_font_prefix}[信息]${Font_suffix} Caddy 卸载完成 !" && echo && exit 1
		echo && echo -e "${Error_font_prefix}[错误]${Font_suffix} Caddy 卸载失败 !" && echo
	else
		echo && echo "卸载已取消..." && echo
	fi
}
check_sys
action=$1
extension=$2
[[ -z $1 ]] && action=install
case "$action" in
    install|uninstall)
    ${action}_caddy
    ;;
    *)
    echo "输入错误 !"
    echo "用法: {install | uninstall}"
    ;;
esac
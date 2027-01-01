
# 一些 Debian 系统软件包镜像源(sources)

本页面是一些Debian系统的 apt-get 软件包镜像源(sources)。  
> 注意：本页面已更新为当前稳定版 Debian (trixie) 软件源；其他版本请按实际代号替换 sources.list 中的 trixie。

----

目前很多服务器的 Debian 系统仍在使用已经停止维护的旧版本软件源（如 jessie / stretch）。
当前稳定版代号为 **trixie** (Debian 13)，建议将软件源更新为 **trixie**，以获取较新的软件包与安全更新。

### 一键更换:
假设你的服务器是美国，例如选择镜像源： `us.sources.list` 。  
如果是其他地区，请更换下面代码中的 `us.sources.list` 中的 `us` 。
```
mv /etc/apt/sources.list /etc/apt/sources.list.bak && wget -N --no-check-certificate -O "/etc/apt/sources.list" "https://raw.githubusercontent.com/xuanlove/doubi/master/sources/us.sources.list"
```
上面代码的意思是，把原源文件重命名为 `sources.list.bak` ，然后下载新的源文件。  
如果下载失败，或者新的源文件使用有问题，可以通过这个命令恢复：
```
rm -rf /etc/apt/sources.list && mv /etc/apt/sources.list.bak /etc/apt/sources.list
```

### 手动更换:
打开你的 apt-get 镜像源文件，
```
vi /etc/apt/sources.list
```
然后按 `I键` 进入编辑模式，如果你没有安装vim，也无法通过 `apt-get install vim -y` 安装，那么你就只能通过 *SFTP* 下载这个文件本地编辑了。
```
deb http://ftp.us.debian.org/debian/ trixie main
deb-src http://ftp.us.debian.org/debian/ trixie main
 
deb http://security.debian.org/debian-security trixie-security main contrib
deb-src http://security.debian.org/debian-security trixie-security main contrib
 
# trixie-updates, previously known as 'volatile'
deb http://ftp.us.debian.org/debian/ trixie-updates main contrib
deb-src http://ftp.us.debian.org/debian/ trixie-updates main contrib
```
修改完毕之后，按 `ESC键` 退出编辑模式，然后输入 `:wq` (英文小写，包括引号)保存并退出，然后再试一试 `apt-get update` 是否正常。

### 其他问题：

如果你在执行 `apt-get update` 时，提示类似以下信息：
``` 
Media change：please insert the disc labeled‘Debian GNU/Linux X.x.x Wheezy — Official amd64 CD
```
那么说明你的 apt-get 镜像源文件(sources)里面设置了需要插入CD的内容。  
解决方法很容易，用上面的一键更换，或者手动更换打开文件后，注释掉提示错误的那几行即可。

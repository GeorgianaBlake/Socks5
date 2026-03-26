# 一键搭建SOCKS5脚本

## 功能说明

该脚本基于MicroSocks，用于在Linux服务器上一键搭建带账号密码认证的SOCKS5代理。

## 安装方法

> 如果服务器启用了安全组，请先关闭安全组，或者在脚本安装完成后，手动放行对应的服务端口，否则可能导致无法正常连接。

```bash
bash <(curl -Lso- https://raw.githubusercontent.com/GeorgianaBlake/Socks5/refs/heads/main/install.sh)
```

## 注意事项

如果遇到无法使用的问题，请先检查服务器的安全组是否已关闭，或者确认已放行对应的服务端口。

## 免责声明

本脚本仅供个人学习与科研用途，请勿将其用于任何违法或违规行为。 使用本脚本所产生的一切后果，由使用者自行承担，作者不承担任何责任。

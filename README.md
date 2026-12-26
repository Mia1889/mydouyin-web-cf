# mydouyin-web-cf

基于官方 [MyDouyin](https://github.com/margbug01/MyDouyin) Web 镜像 (`ghcr.io/margbug01/mydouyin-web:latest`) 封装的套壳镜像，内置 `cloudflared`，支持在 **Altare** 等单容器、无法自定义反向代理头的托管平台上通过 **Cloudflare Tunnel** 实现原生 HTTPS 访问（绕开平台自带反代改写 `Host` 导致的登录 `403` 问题）。

## 镜像地址

```text
ghcr.io/mia1889/mydouyin-web-cf:latest
```

---

## 部署步骤（以 Altare 为例）

### 一、创建 Cloudflare Tunnel 获取 Token

1. 打开 [Cloudflare Zero Trust](https://one.dash.cloudflare.com/) → 左侧 **Networks（网络）** → **Tunnels（隧道）** → 点击 **Create a tunnel** → 选择 **Cloudflared** → 命名并保存。
2. 在安装页面中，复制命令里 `--token ` 后面的那一长串字符串（`eyJ...` 开头）。
3. 进入 **Public Hostname（公共主机名）**，添加一条路由：
   - **Subdomain + Domain**：你要绑定的域名（例如 `mydouyin.yourdomain.com`）
   - **Service Type**：`HTTP`
   - **URL**：`127.0.0.1:8080`
4. 保存隧道配置。

---

### 二、Altare 容器配置

在 Altare 新建 Docker 应用，按以下内容填写：

| 配置项 | 填写内容 | 说明 |
| --- | --- | --- |
| **镜像** | `ghcr.io/mia1889/mydouyin-web-cf:latest` | 公开镜像，已内置 `cloudflared` |
| **私有镜像仓库** | 关闭 | 无需拉取凭据 |
| **端口** | `8080` | MyDouyin Web 监听端口 |
| **数据文件夹** | `/data` | 持久化配置、Cookie 与缓存 |
| **启动命令** | **留空** | 使用镜像自带入口同时启动 `cloudflared` 和 `mydouyin-web` |

#### 环境变量

| 变量名 | 示例值 | 是否必填 | 说明 |
| --- | --- | --- | --- |
| `MYDOUYIN_WEB_PASSWORD` | `你的访问密码` | **必填** | 未设置时服务在公网/容器环境会拒绝启动 |
| `CF_TUNNEL_TOKEN` | `eyJ...` | **必填** | 第一步获取的 Cloudflare Tunnel Token |
| `TZ` | `Asia/Shanghai` | 可选 | 容器时区 |
| `MYDOUYIN_WEB_TRANSCODE_H264` | `auto` | 可选 | 浏览器不支持 HEVC 时自动转码为 H.264 |

---

### 三、启动与注意事项

1. **关联 Discord**：新 Altare 账号需先关联 Discord 账户才能启动和控制应用。
2. **使用 Cloudflare 域名访问**：请直接打开你在 Cloudflare 绑定的 HTTPS 域名（如 `https://mydouyin.yourdomain.com`），不要使用 Altare 自带的 `*.go.altare.global` 反代域名（其反代会改写 `Host` 导致登录接口返回 `403`）。
3. **关于 TikTok 网页签名提示**：纯后端无头容器不包含浏览器内核，如部分 TikTok 推荐流提示需要网页签名，可尝试在「管理账号」导入 Cookie，或在本地电脑使用 MyDouyin 桌面端 / 开启客厅伴侣服务。

---

## 自动更新机制

本仓库已配置 GitHub Actions（`.github/workflows/build.yml`）：

- **定时检测**：每 **12 小时**自动检查上游镜像 `ghcr.io/margbug01/mydouyin-web:latest` 的 Digest 是否有变化。
- **按需构建**：仅在上游确实发布新版本时才重新构建并推送 `latest`，避免无意义触发平台更新提示。
- **手动触发**：也可以随时在仓库的 **Actions → Build and Push Image → Run workflow** 手动触发一次构建。
- **平台升级**：看到 Altare 检测到镜像更新后，直接重启/更新容器即可同步到最新版本。

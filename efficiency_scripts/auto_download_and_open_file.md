# auto_download_and_open_file.py

## 功能说明

该脚本用于从 API 下载文件（如 Excel 文件）并自动在系统默认应用程序中打开。

## 主要功能

1. **下载文件**：通过 HTTP POST 请求从指定 API 端点下载文件
2. **临时存储**：将下载的文件保存到临时目录
3. **自动打开**：使用系统默认应用程序打开下载的文件

## 代码结构

### 依赖库

- `requests`：用于发送 HTTP 请求
- `tempfile`：用于创建临时文件
- `subprocess`：用于执行系统命令
- `os`：用于检测操作系统类型

### 配置项

- `API_URL`：API 端点地址（需要根据实际情况修改）
- `HEADERS`：HTTP 请求头，包含认证信息（如 Bearer Token）

### 工作流程

1. 发送 POST 请求到指定的 API 端点
2. 检查响应状态，如果失败则抛出异常
3. 将响应内容写入临时文件（`.xlsx` 格式）
4. 根据操作系统类型使用相应的命令打开文件：
   - Linux：使用 `xdg-open`
   - Windows：使用 `start`
   - macOS：使用 `open`（代码中未显式处理，但可通过修改实现）

## 使用方法

### 1. 安装依赖

```bash
pip install requests
```

### 2. 配置参数

修改脚本中的以下变量：

- `API_URL`：改为实际的 API 地址
- `HEADERS`：根据实际需求配置认证信息（Token、Cookie 等）

### 3. 运行脚本

```bash
python auto_download_and_open_file.py
```

## 注意事项

1. **认证信息**：脚本中包含硬编码的 Bearer Token，生产环境建议使用环境变量或配置文件管理敏感信息
2. **临时文件**：下载的文件保存在临时目录，脚本执行后不会自动删除。如需自动清理，可以添加延迟删除逻辑
3. **跨平台支持**：当前代码对 Windows 和 Linux 有基本支持，macOS 需要额外处理
4. **错误处理**：脚本使用 `raise_for_status()` 检查 HTTP 响应状态，如果请求失败会抛出异常

## 改进建议

1. 使用环境变量管理 API URL 和认证信息
2. 添加日志记录功能
3. 支持更多文件格式
4. 添加文件自动清理功能（延迟删除）
5. 完善 macOS 支持
6. 添加更完善的错误处理和用户提示

## 示例代码

```python
# preview_excel.py
import requests
import tempfile
import subprocess
import os

API_URL = "http://127.0.0.1:8000/api/kingdee/sm_salesreconciliation/170/export_lines/"  # 改成实际地址
# 若需要鉴权，例如 Token 或 Session
HEADERS = {"Authorization": "Bearer AvXx5XAwGuuCrgob2FzZ9ndWawwlBo"}  # 或 cookies

resp = requests.post(API_URL, headers=HEADERS)  # 或 post，看接口
resp.raise_for_status()

with tempfile.NamedTemporaryFile(suffix=".xlsx", delete=False) as f:
    f.write(resp.content)
    path = f.name

# Linux 用 xdg-open，Mac 用 open，Windows 用 start
subprocess.run(["xdg-open", path] if os.name != "nt" else ["start", "", path], check=False)
# 可选：过几秒删临时文件，或保留在 /tmp 手动删
```

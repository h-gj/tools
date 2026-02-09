# curl_to_local.sh 使用说明

将复制或传入的完整 `curl` 命令中的请求地址替换为本地地址（`localhost:端口`），并执行，用于把线上/远程 API 请求转发到本地服务（如本地调试、代理）。

## TLDR 浏览器F12->复制curl->运行脚本xclip -o | ./curl_to_local.sh 8000 即可调用本地服务!

## 依赖

- Bash
- `curl`
- 可选：`xclip`（用于从剪贴板读取 curl 命令）

## 用法

### 方式一：管道 + 端口（从 stdin 读 curl）

从剪贴板粘贴完整 curl 命令并指定本地端口：

```bash
xclip -o | ./curl_to_local.sh 8000
```

或从文件/其他命令管道传入：

```bash
cat saved_curl.txt | ./curl_to_local.sh 8000
```

### 方式二：参数形式（端口 + `--` + 完整 curl）

在脚本后直接写端口、`--`，再写完整的 curl 命令：

```bash
./curl_to_local.sh 8000 -- curl 'https://api.example.com/v1/users' -H 'Authorization: Bearer xxx'
```

### 端口默认值

若不传端口，默认使用 **8000**：

```bash
xclip -o | ./curl_to_local.sh
# 等价于
xclip -o | ./curl_to_local.sh 8000
```

## 行为说明

1. **输入要求**
   - 输入必须是一行以 `curl` 开头的完整 curl 命令。
   - 命令中必须包含 `http://` 或 `https://` 的 URL。

2. **替换规则**
   - 将 URL 中的 **host 部分**（`http(s)://` 后到第一个 `/` 或空格/引号前的部分）替换为 `localhost:<端口>`。
   - 本地请求会改为使用 **http**（即 `https://localhost:...` 会变成 `http://localhost:...`）。

3. **执行**
   - 替换后的命令会先打印出来（带 `>>> Executing ...` 提示），再通过 `eval` 执行。

## 示例

原始 curl（从浏览器开发者工具复制）：

```bash
curl 'https://api.example.com/v1/items?id=1' -H 'Cookie: session=abc'
```

执行：

```bash
echo "curl 'https://api.example.com/v1/items?id=1' -H 'Cookie: session=abc'" | ./curl_to_local.sh 8080
```

实际执行的是：

```bash
curl 'http://localhost:8080/v1/items?id=1' -H 'Cookie: session=abc'
```

即：仅 host 被换成 `localhost:8080`，路径、查询参数和请求头保持不变。

## 错误提示

- **usage**：未提供有效输入时，会打印用法提示。
- **Error: input must be a curl command**：输入不是以 `curl` 开头的命令。
- **Error: no http(s) URL in command**：命令中没有检测到 `http://` 或 `https://`。

## 典型场景

- 浏览器里复制 “Copy as cURL”，在本地起一个同路径的 API 服务（如端口 8000），用本脚本把请求打到本地调试。
- 把线上环境的请求快速改成指向本机某个端口的代理或 mock 服务。

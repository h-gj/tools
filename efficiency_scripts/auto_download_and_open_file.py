"""自动下载并打开文件

有时候需要调试excel或者pdf样式，需要每次postman请求接口，然后下载保存，然后再打开，比较繁琐。
可以使用这个脚本，运行即可自动下载并打开文件。
"""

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

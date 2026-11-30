# 发版与 PyPI 发布

本项目的发布目标是 **PyPI + GitHub Release**，发布到 PyPI 之后 NoneBot 插件商店才装得到。

## 一次性准备

```bash
pip install build twine
```

PyPI 凭证二选一（**不要把 token 提交进仓库**）：

- 环境变量：`export TWINE_PASSWORD=pypi-...`
- 或写文件（推荐，权限 600）：
  ```bash
  install -m 600 /dev/null ~/.pypi_token
  echo 'pypi-...' > ~/.pypi_token
  ```

> 首次发布项目时必须用**账号级** token（项目还不存在，建不了项目级 token）；
> 首次成功后建议改建成只含本项目的项目级 token，并 revoke 账号级 token。

## 发版步骤

```bash
# 1. 改版本号（pyproject.toml 的 [project] version）
# 2. 一键构建 + 校验 + 上传 + 验证
./scripts/release.sh 0.1.1

# 3. 打 tag 并推
git tag -a v0.1.1 -m "v0.1.1"
git push origin main --tags

# 4. 建 GitHub Release（网页或用 API），正文写本版变更
```

`scripts/release.sh` 做的事：确认版本号一致 → 清理旧产物 → `python -m build` →
`twine check`（必须 PASSED）→ `twine upload` → 查 PyPI JSON 确认版本已生效。

## 发完检查

```bash
# 官方源能装（本机 pip 若配了国内镜像，新包要等镜像同步，会 404）
pip install --no-deps --target /tmp/_t -i https://pypi.org/simple nonebot-plugin-lyric-relay

# 元数据
curl -sS https://pypi.org/pypi/nonebot-plugin-lyric-relay/json | python3 -c \
  "import json,sys;d=json.load(sys.stdin);print(d['info']['name'],d['info']['version'])"
```

## 常见错误

| 现象 | 原因 | 处置 |
|---|---|---|
| 装不上，`No matching distribution found` | 走了国内镜像（清华），还没同步 | 加 `-i https://pypi.org/simple` 验证 |
| `ValueError: Unknown classifier` | pyproject 里写了 PyPI 不认的 classifier | 删掉；`Framework :: NoneBot` **不是**合法 classifier |
| `File already exists` | 同版本号重复上传 | 改版本号；PyPI 不允许覆盖已发布版本 |
| `403 The user isn't allowed to upload` | 用了别的项目的项目级 token | 首次发布用账号级 token |
| `twine check` FAILED | README/元数据有问题 | 修 `README.md` 或 `pyproject.toml` |

## 插件商店更新

PyPI 发布后，商店里的信息由 NoneBot 的 Issue 驱动（首次发布时提交的那个 `Plugin: ...` Issue）：

- 只是发新版：商店通常会自动读取 PyPI 最新版本，无需操作；
- 改了元信息（描述、标签、配置项）：在该 Issue 里更新，或重新走
  <https://nonebot.dev/store/plugins> 的「发布插件」表单；
- Issue 里有「插件测试」勾选框，勾上（或取消再勾）可重新触发 NoneFlow 自动检查。

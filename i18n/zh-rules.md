# PVE Flutter 客户端 简体中文化 —— 统一规范与术语表

## 一、只翻什么（用户可见文本）

允许翻译的位置（且仅限这些位置）：

- `Text('...')`、`SelectableText('...')`、`TextSpan(text: '...')`、`RichText` 内的文字
- `label:`、`labelText:`、`hintText:`、`helperText:`、`counterText:`、`tooltip:`、`semanticsLabel:`
- `AppBar(title: Text('...'))`、`Dialog` 的 `title`/`content` 文本、`SnackBar(content: Text('...'))`
- 按钮文案、菜单项文案（`PopupMenuItem`、`DropdownMenuItem` 显示文字）、`Tab(text:)`、`DataColumn(label:)`
- 空状态、加载中、错误提示等给用户看的句子
- 欢迎页/引导页文案、设置页条目名与说明

## 二、绝对不翻什么（翻错会导致功能崩溃）

1. `import` / `export` / `part` 里的包路径
2. API 字段名、枚举值、请求参数值：`'lxc'`、`'qemu'`、`'node'`、`'onboot'`、`'protection'`、`'kvm'`、`'acpi'`、`'digest'`、`'tablet'`、`'localtime'`、`'freeze'`、`'name'`、`'type'`、`'storage'`、`'cpu'`、`'mem'`、`'disk'`、`'maxcpu'`、`'status'`、`'uptime'`、`'hostname'` 等所有作为**数据键/取值**出现的字符串
3. `Map` 的 key、`switch/case` 分支值、`==` 比较右侧、`setState`/逻辑分支判断用的字符串
4. URL、正则、设备路径、MIME 类型、`SharedPreferences` 的 key、JSON key、HTTP 方法
5. 产品名：`Proxmox`、`Proxmox VE`、`Proxmox Virtual Environment`（可保留英文品牌 + 局部如 "Virtual Environment" 译为「虚拟化环境」仅在纯展示标题处）
6. 日志/异常的内部标识、类名、`toString` 中被解析的格式串

**判据**：拿不准时，问自己「这个字符串如果是中文，会不会让某个 `map[...]`、`==`、`switch` 找不到值？」会 → 保留英文。

## 三、术语表（统一使用，勿自创）

| 英文 | 中文 |
|---|---|
| Node | 节点 |
| Cluster | 集群 |
| Guest | 客户机 |
| Virtual Machine / VM / QEMU | 虚拟机 |
| LXC Container / Container | LXC 容器 / 容器 |
| Datacenter | 数据中心 |
| Server | 服务器 |
| Storage | 存储 |
| Disk | 磁盘 |
| Snapshot | 快照 |
| Backup | 备份 |
| Restore | 还原 |
| Template | 模板 |
| ISO image | ISO 镜像 |
| Task | 任务 |
| Log | 日志 |
| Console | 控制台 |
| Shell | 命令行 |
| Start / Stop / Shutdown / Reboot / Reset | 启动 / 停止 / 关机 / 重启 / 重置 |
| Suspend / Resume | 挂起 / 恢复 |
| Migrate / Migration | 迁移 |
| Clone | 克隆 |
| CPU / vCPU | CPU / vCPU（不译） |
| Memory | 内存 |
| Swap | 交换分区 |
| Usage | 使用率 |
| Network / Bridge / Firewall | 网络 / 网桥 / 防火墙 |
| User / Group / Permission / Role | 用户 / 组 / 权限 / 角色 |
| API Token | API 令牌 |
| Login / Logout | 登录 / 退出登录 |
| Username / Password | 用户名 / 密码 |
| Realm | 认证域 |
| Two-Factor / TFA | 双因素认证 |
| HA / High Availability | 高可用 |
| Pool | 资源池 |
| Subscription | 订阅 |
| APT / Updates | 软件包更新 / 更新 |
| Settings / Options / Advanced | 设置 / 选项 / 高级 |
| Cancel / OK / Close / Continue / Yes / No | 取消 / 确定 / 关闭 / 继续 / 是 / 否 |
| Save / Delete / Edit / Add / Remove | 保存 / 删除 / 编辑 / 添加 / 移除 |
| Refresh / Retry / Apply / Search / Filter / Select | 刷新 / 重试 / 应用 / 搜索 / 筛选 / 选择 |
| Loading / Warning / Error / Info | 加载中 / 警告 / 错误 / 提示 |
| Documentation / Forum / Privacy Policy | 文档 / 论坛 / 隐私政策 |
| Help | 帮助 |
| Status / Uptime | 状态 / 运行时间 |
| Name / ID | 名称 / ID |
| Source / Destination | 源 / 目标 |
| Type / Mode | 类型 / 模式 |
| Time / Date | 时间 / 日期 |
| Size / Free / Used | 容量 / 可用 / 已用 |

## 四、技术约束（违反会编译失败）

1. 保留字符串插值 `$var`、`${expr}` 原样；保留 `\n`、`\'`、`\\` 等转义
2. 不改变引号类型（单引号还是单引号，三引号还是三引号）；中文里若出现单引号，请改用中文引号「」或双引号，避免破坏字符串
3. 不改变代码结构、不改 import 顺序、不新增/删除文件、不改 `const`/`final`、不格式化整文件
4. 只允许逐处精准替换，禁止全局 sed 批量替换（会误伤 API 键值）
5. 中文占位更短，不必为了对齐补空格；数字与单位之间保留空格（如 `8 GiB`）
6. 句末不加英文句点；中文句子用「。」；简短按钮 2–4 字

## 五、自检（每个文件改完必做）

用绝对路径的 dart：

```bash
/home/user/dev/flutter_dir/flutter/bin/cache/dart-sdk/bin/dart format --output=none --set-exit-if-changed=false <文件绝对路径>
```

- 若输出 `Could not format because the source could not be parsed`，说明引号/转义被破坏，必须立即改回可解析状态
- **禁止**运行 `flutter build`、`gradle`、`flutter pub get`、`git checkout`、`git clean`（会与并行的构建任务冲突）
- 不要编辑 `*.g.dart`、`android/` 下文件、`pubspec.yaml`

# 香橙 · 网络工程方向个人主页

在线访问：**https://anzi0101.github.io/**

零依赖静态作品集站点，双击 `index.html` 即可离线打开，无需构建工具。

---

## 作品与工具清单

| 编号 | 名称 | 入口 | 说明 |
| --- | --- | --- | --- |
| ① | **IPv4 子网计算器 & 同网段判断** | [index.html#tools](https://anzi0101.github.io/#tools) | 纯原生 JS 位运算实现，已覆盖 `/0`、`/22`、`/30`、`/31`、`/32` 边界场景 |
| ② | **抓包分析报告（DNS / TCP / HTTP）** | [works/packet-analysis.html](https://anzi0101.github.io/works/packet-analysis.html) | 标准协议逐层拆解（RFC 脱敏示例地址），附 Wireshark 排障过滤表达式 |
| ③ | **局域网批量巡检脚本（PowerShell）** | [works/net-healthcheck.ps1](https://anzi0101.github.io/works/net-healthcheck.ps1) | 只读无破坏：批量 Ping + TCP 端口存活探测，自动导出 CSV 与 HTML 报表 |

### 本地运行巡检脚本示例

```powershell
.\works\net-healthcheck.ps1 -Targets "127.0.0.1","192.168.1.1" -Ports 22,80,443,3389
```

---

## 目录结构

```text
.
├── index.html                  # 主页与在线工具箱（单文件零依赖）
├── works/
│   ├── packet-analysis.html    # 作品 ②：抓包分析报告
│   └── net-healthcheck.ps1     # 作品 ③：批量巡检脚本
└── README.md
```

---

## 联系方式

- 邮箱：`528445518@qq.com`
- 现居：河北 衡水（可服从调剂）
- 方向：网络运维 / 信息化中心 / 银行科技岗 / 网络安全基础运维

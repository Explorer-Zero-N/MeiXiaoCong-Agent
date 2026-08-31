# 煤小聪 (MeixiaoCong) - 煤炭智能知识专家系统

![MeixiaoCong Banner](apps/static/admin/theme/default.jpg)

**煤小聪** 是一款专为煤炭行业量身定制的智能知识专家系统。它继承并增强了优秀的开源企业级智能体知识库平台 **[MaxKB](https://github.com/1panel-dev/maxkb)** 的底层能力。

系统秉承“开箱即用，专业精准”的理念，致力于解决煤炭企业 AI 落地面临的专业技术门槛高、模型训练成本高等痛点，全面保留了强大的 RAG 检索增强生成和复杂工作流（Workflow）编排能力，并在前端 UI 交互和内置场景引擎中深度融入了煤炭行业的应用特征。

---

## ⚖️ 衍生与合规声明 (Modification Notice)

本项目为 **[1Panel-dev/MaxKB](https://github.com/1panel-dev/maxkb)** 的衍生修改版本。为严格遵守上游项目的 **GPL-3.0 (GNU General Public License v3.0)** 开源协议，特此作以下声明：

1. **开源继承**：本项目同样基于 **GPL-3.0** 协议完全开源，允许任何个人或企业免费使用、修改和分发，但任何基于本项目的二次修改和分发也必须开源，并沿用 GPL-3.0 协议。
2. **原作者署名**：系统底层核心框架及后端逻辑的原版权归属于 [飞致云 FIT2CLOUD / 1Panel 团队](https://github.com/1panel-dev) 所有。
3. **主要修改说明**：相较于上游 MaxKB 源码，本项目（煤小聪）主要进行了以下修改与增强：
   - 深度重构了前端 UI 界面（基于 `ui/` 目录），全面适配煤炭行业的视觉风格与交互逻辑。
   - 优化了断网/局域网环境下的离线部署流程，新增 `installer/build-offline.sh` 等全自动构建脚本。
   - 调整了后台系统的特定文字标识及引导说明。

感谢 MaxKB 团队为开源社区做出的卓越贡献！

---

## 🌟 核心亮点

- **专属行业打磨**：专为煤炭企业量身定制的交互式后台和智能体界面，提供一站式行业智能问答。
- **开箱即用的离线构建**：内置经过高度优化的国内网络构建脚本，在任何机器上均可摆脱网络封锁，快速全自动打包。
- **RAG 检索增强生成**：一键导入煤炭矿井安全标准、操作规范等海量文档，自动切分与向量化，降低幻觉，回答更精准。
- **灵活的 AI 编排**：内置强大的工作流引擎与函数库，轻松应对复杂的故障排查分析、多节点汇报生成场景。
- **模型中立接入**：全面支持 OpenAI、DeepSeek、腾讯混元、通义千问等主流大模型，提供针对私有化部署的无缝集成。

## 🚀 快速启动（离线版）

本系统提供了一整套专门针对网络受限/离线机房环境设计的极速构建方案，无需繁琐依赖，两行命令即可拉起：

1. **一键构建本地镜像：**
   ```bash
   bash installer/build-offline.sh
   ```
2. **一键拉起系统：**
   ```bash
   bash installer/load-offline.sh
   ```
   *启动后访问 `http://<服务器IP>:3000/admin/` 即可进入管理后台。*
   *(默认账号：`admin` / 密码：`MaxKB@123..`)*

## 🛠️ 技术栈

- **前端**：[Vue.js 3](https://cn.vuejs.org/) + TypeScript + Vite
- **后端**：[Python 3.11](https://www.python.org/) + Django 5 / DRF
- **LLM 编排**：[LangChain](https://www.langchain.com/) + LangGraph
- **向量存储**：[PostgreSQL 17](https://www.postgresql.org/) (带 pgvector 插件)

## 📄 License

This project is licensed under the [GNU General Public License v3.0 (GPL-3.0)](LICENSE).

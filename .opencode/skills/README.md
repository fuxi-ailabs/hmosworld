# ArkTS 代码生成 Skills

一套面向 LLM（Claude、DeepSeek-Coder、Gemini 等）的 ArkTS/HarmonyOS 开发教学 skills，帮助模型学会编写符合规范的 ArkTS 代码。

## Skills 一览

### 代码生成类 Skills

| Skill | 用途 | 触发场景示例 |
|-------|------|------------|
| **arkts-pattern-library** | 综合业务功能模式（Hub） | "做个搜索功能"、"实现列表详情页"、"下拉刷新列表" |
| **arkts-project-scaffolder** | 项目结构与配置（Hub） | "从零搭建一个新闻 App"、"新建 HarmonyOS 项目" |
| **arkts-knowledge-verifier** | 知识验证与路由（Hub） | "ArkTS 能用 any 吗"、"这个 API 对不对"、"检查代码兼容性" |
| **arkts-component-builder** | UI 组件与布局 | "帮我写个商品列表页"、"做个卡片网格组件" |
| **arkts-state-manager** | 状态管理 | "父子组件怎么传值"、"全局状态怎么共享" |
| **arkts-navigation-builder** | 页面导航与路由 | "做个底部 Tab 导航"、"列表跳详情页" |
| **arkts-data-layer** | 数据模型与网络请求 | "写个网络请求服务"、"实现分页加载数据源" |
| **arkts-animation-builder** | 动画与交互效果 | "加个点击展开动画"、"做个左滑删除效果" |

### 代码分析类 Skills（Codebase）

| Skill | 领域 | 核心能力 | 典型触发词 |
|-------|------|---------|-----------|
| **arkts-codebase-locator** | 功能定位 | 8 类功能定位（页面、数据、UI、API、逻辑、配置、事件、权限）、DAG 探索、完整调用链分析 | "登录功能在哪实现""导出逻辑在哪""增加参数在哪" |
| **arkts-codebase-debug** | 缺陷诊断 | 9 类缺陷分析（UI 渲染、数据绑定、事件处理、路由、网络、生命周期、动画、性能、组件通信）、可疑点定位、修复建议 | "按钮点击没反应""报错怎么办""为什么数据不更新" |
| **arkts-codebase-config** | 配置管理 | 功能开关、权限配置、module.json5/app.json5、常量配置、FeatureFlag、默认值和覆盖路径 | "这个能力受哪个 flag 控制""权限在哪里配置""如何开启这个功能" |
| **arkts-codebase-explainer** | 功能解释 | 交互行为、数据流转、生命周期、资源管理、动画效果、线程并发、状态管理、性能优化、架构设计 | "点击后会发生什么""为什么会重试""图片滚动怎么实现" |
| **arkts-codebase-modifier** | 功能修改 | UI 组件扩展、状态数据流增强、API 扩展、页面功能新增、多媒体集成、交互逻辑调整、动画增强、硬件交互、性能优化 | "给列表增加长按删除""新增视频播放""增加注册流程验证" |

3 个 Hub skill（pattern-library、project-scaffolder、knowledge-verifier）包含**跨 skill 编排协议**，被触发后会引导模型读取其他 skill 的 reference 文件来生成完整方案。详见下方"Skill 路由与编排"节。

## 目录结构

```
arkts-skills/
├── arkts-pattern-library/              # 综合业务功能模式库（Hub）
│   ├── SKILL.md                        #   核心指令（<500行）
│   ├── evals.json                      #   测试用例
│   └── references/                     #   详细参考模板（按需加载）
│       ├── list-detail-pattern.md      #     列表详情页完整方案
│       ├── search-pattern.md           #     搜索功能完整方案
│       ├── auth-pattern.md             #     登录状态管理方案
│       └── performance-patterns.md     #     7 种性能优化模式
├── arkts-project-scaffolder/           # 项目脚手架（Hub）
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── single-module-template.md   #     最小可运行项目所有文件
│       ├── multi-module-template.md    #     多模块架构完整模板
│       └── config-reference.md         #     所有配置文件字段说明
├── arkts-knowledge-verifier/           # 知识验证与路由（Hub）
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── api12-baseline.md           #     API 12 基线规则
│       ├── api13-21-changes.md         #     API 13~21 增量变化
│       ├── migration-patterns.md       #     迁移代码对照
│       ├── arkts-vs-typescript.md      #     ArkTS 与 TypeScript 关键差异
│       ├── verification-index.md       #     全 skill 体系知识查找索引
│       └── skill-routing-guide.md      #     Skill 路由与编排指南
├── arkts-component-builder/            # UI 组件生成器
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── layout-patterns.md          #     6 种布局容器完整模板
│       ├── common-components.md        #     16 个常用组件速查
│       └── responsive-design.md        #     响应式设计与折叠屏适配
├── arkts-state-manager/                # 状态管理生成器
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── state-decorators.md         #     12 个状态装饰器完整语法
│       ├── update-patterns.md          #     各数据类型的正确更新方式
│       └── global-state.md             #     AppStorage/Preferences/LocalStorage
├── arkts-navigation-builder/           # 导航路由生成器
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── nav-patterns.md             #     6 种导航模式完整模板
│       └── tab-navigation.md           #     5 种 Tab 导航模式
├── arkts-data-layer/                   # 数据层生成器
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── model-patterns.md           #     7 种数据模型模式
│       ├── datasource-patterns.md      #     IDataSource 完整实现
│       └── network-service.md          #     HTTP 封装与离线方案
├── arkts-animation-builder/            # 动画效果生成器
│   ├── SKILL.md
│   ├── evals.json
│   └── references/
│       ├── explicit-animation.md       #     8 种 animateTo 示例
│       ├── transition-patterns.md      #     8 种转场动画模板
│       └── gesture-animation.md        #     6 种手势动画模式
├── *.skill                             # 打包好的分发文件
└── README.md
```

---

## 使用方式

### 方式一：在 opencode 中使用（推荐）

[opencode](https://github.com/anomalyco/opencode) 是一个开源的终端 AI 编码助手，支持 Claude、OpenAI、Gemini 等多家模型。它**原生支持 `SKILL.md` 格式**，我们的 8 个 skill 可以直接使用，无需任何改造。

#### 方案 A：放入 skills 目录（推荐，按需加载）

opencode 内置 `skill` 工具，会自动发现 skills 目录下的 `SKILL.md` 文件。Agent 根据 description 判断相关性，**按需加载**而非全部注入上下文，不会撑爆上下文窗口。

**全局安装**（所有项目可用）：

```bash
# 一行搞定：复制到 opencode 全局 skills 目录
cp -r arkts-*/  ~/.config/opencode/skills/
```

**项目级安装**（仅当前项目）：

```bash
# 复制到项目的 .opencode/skills 目录
mkdir -p your-project/.opencode/skills
cp -r arkts-*/  your-project/.opencode/skills/
```

opencode 的 skills 搜索路径（按优先级）：

| 级别 | 路径 | 说明 |
|------|------|------|
| 项目级 | `.opencode/skills/<name>/SKILL.md` | 当前项目专用 |
| 项目级 | `.claude/skills/<name>/SKILL.md` | 兼容 Claude Code |
| 项目级 | `.agents/skills/<name>/SKILL.md` | 兼容 agents 格式 |
| 全局 | `~/.config/opencode/skills/<name>/SKILL.md` | 所有项目可用 |
| 全局 | `~/.claude/skills/<name>/SKILL.md` | 兼容 Claude Code |

安装后，opencode 的 agent 会在 `skill` 工具中看到所有可用 skill。当 agent 判断某个 skill 与当前任务相关时，会自动调用 `skill({ name: "arkts-component-builder" })` 按需加载。

**验证安装**：启动 opencode 后，向 agent 提 ArkTS 相关问题，它应该能自动发现并使用对应 skill。如果没有出现，检查：
1. 目录名是否与 SKILL.md 中的 `name` 字段一致
2. SKILL.md 是否包含 `name` 和 `description` frontmatter
3. 权限配置是否阻止了 skill 加载

**权限控制**（可选）：在 `opencode.json` 中设置：

```json
{
  "permission": {
    "skill": {
      "arkts-*": "allow"
    }
  }
}
```

#### 方案 B：通过 AGENTS.md 加载核心规则

opencode 使用 `AGENTS.md`（类似 Claude Code 的 `CLAUDE.md`）作为项目级指令文件。可以在其中写入最关键的 ArkTS 规则：

```bash
# 在 HarmonyOS 项目根目录创建 AGENTS.md
cat > your-project/AGENTS.md << 'EOF'
# ArkTS 项目规则

## 代码规范
- 使用 `@Component struct`（不是 class）
- `build()` 内只放 UI 描述，不放逻辑语句
- 使用 `@kit.*` 导入（不要用 `@ohos.*`）
- 导航使用 `Navigation` + `NavPathStack`（不要用 `@ohos.router`）
- `@Prop` 必须初始化默认值
- 禁止使用 `any` / `unknown` 类型

## 目标 API 版本
本项目基于 API 12+（HarmonyOS 5.0.0+），生成代码前先读取 `build-profile.json5` 的 `compatibleSdkVersion` 确认。

## 可用 Skills
项目的 `.opencode/skills/` 目录包含 8 个 ArkTS 代码生成 skill，遇到 ArkTS 开发需求时请使用对应 skill。
EOF
```

opencode 启动时自动加载 `AGENTS.md`，也兼容 `CLAUDE.md`（作为 fallback）。

#### 方案 C：通过 instructions 配置加载（始终在线）

在 `opencode.json` 中用 `instructions` 字段将核心 skill 作为始终加载的指令：

```json
{
  "instructions": [
    "arkts-skills/arkts-knowledge-verifier/SKILL.md"
  ]
}
```

支持 glob 模式，但不建议全部加载（会占用上下文）。

#### 方案 D：通过自定义命令按需触发

将 skill 放入 commands 目录，在对话中通过 `/` 命令手动加载：

```bash
# 项目级命令
mkdir -p .opencode/commands
cp arkts-component-builder/SKILL.md   .opencode/commands/arkts-ui.md
cp arkts-state-manager/SKILL.md        .opencode/commands/arkts-state.md
cp arkts-navigation-builder/SKILL.md   .opencode/commands/arkts-nav.md
cp arkts-data-layer/SKILL.md           .opencode/commands/arkts-data.md
cp arkts-pattern-library/SKILL.md      .opencode/commands/arkts-patterns.md
cp arkts-animation-builder/SKILL.md    .opencode/commands/arkts-anim.md
cp arkts-project-scaffolder/SKILL.md   .opencode/commands/arkts-scaffold.md
cp arkts-knowledge-verifier/SKILL.md   .opencode/commands/arkts-verify.md
```

在 opencode 中使用：

```
/arkts-ui        # 加载 UI 组件 skill
/arkts-state     # 加载状态管理 skill
/arkts-nav       # 加载导航 skill
/arkts-patterns  # 加载业务模式 skill
```

全局命令放 `~/.config/opencode/commands/`，所有项目通用。

#### 方案对比

| 方案 | 加载方式 | 优点 | 缺点 |
|------|---------|------|------|
| **A: skills 目录** | Agent 自动按需加载 | 不占启动上下文，最智能 | 依赖 agent 判断是否调用 |
| **B: AGENTS.md** | 启动时全量加载 | 核心规则始终在线 | 只适合写精简规则 |
| **C: instructions** | 启动时全量加载 | 可指向外部文件 | 占用上下文窗口 |
| **D: 自定义命令** | 手动 `/` 命令触发 | 完全可控 | 需要手动触发 |

**推荐组合**：方案 A（8 个 skill 全部放入 skills 目录）+ 方案 B（AGENTS.md 写入核心 ArkTS 规则）。这样 agent 自动按需加载 skill，同时核心防幻觉规则始终在线。

---

### 方式二：Claude Code 安装

每个 skill 已打包为 `.skill` 文件，可直接安装到 Claude Code：

```bash
# 安装单个 skill
claude install /path/to/arkts-skills/arkts-component-builder.skill

# 安装全部 8 个
for f in /path/to/arkts-skills/*.skill; do claude install "$f"; done
```

安装后，当你向 Claude 提出 ArkTS 相关问题时，对应的 skill 会自动触发。

---

### 方式三：作为 System Prompt 喂给其他 LLM

将 `SKILL.md` 的内容直接放入 LLM 的 system prompt 中：

```python
# 示例：用 DeepSeek API
with open("arkts-component-builder/SKILL.md") as f:
    skill_content = f.read()

response = client.chat.completions.create(
    model="deepseek-coder",
    messages=[
        {"role": "system", "content": skill_content},
        {"role": "user", "content": "帮我写一个商品列表页"}
    ]
)
```

**推荐加载组合**（按上下文窗口大小选择）：

| 上下文预算 | 加载组合 | 覆盖能力 |
|-----------|---------|---------|
| 有限（<16K） | knowledge-verifier + component-builder + state-manager | 80% 的 UI 编写需求 |
| 中等（16-32K） | 上述 + navigation-builder + data-layer | 完整页面开发 |
| 充足（>32K） | 全部 8 个 skill | 完整应用开发 |

---

### 方式四：作为 RAG 知识库

将所有 `SKILL.md` 和 `references/*.md` 文件导入向量数据库，根据用户问题检索相关内容：

```
arkts-skills/
├── **/*.md  →  切分后导入向量数据库
```

检索时优先匹配 `SKILL.md`（核心规则），需要详细模板时再检索 `references/` 中的文件。

---

### 方式五：复制粘贴到任意 AI 对话

直接将 `SKILL.md` 内容粘贴到 ChatGPT、Gemini、通义千问等任何 AI 的对话框中，然后提问即可。

---

## Skill 路由与编排

### 问题背景

Claude Code / opencode 一次对话通常只触发一个 skill。但很多用户请求需要多个 skill 协作（例如"做个商品列表页"需要 UI + 数据层 + 导航）。本项目通过 **Hub-and-Spoke 三层机制**解决这个问题。

### Layer A — 自动路由（谁被触发）

每个 skill 的 YAML description 包含**优先级声明**，帮助系统选择正确的入口：

| 你说... | 触发的 Skill | 为什么 |
|---------|-------------|--------|
| "帮我做个商品列表页" | **pattern-library** | 完整业务功能，优先 pattern-library |
| "写个 Text 组件" | **component-builder** | 单个 UI 组件 |
| "@State 怎么用" | **state-manager** | 单个装饰器问题 |
| "从零搭建新闻 App" | **project-scaffolder** | 从零搭建，优先 project-scaffolder |
| "ArkTS 能用 any 吗" | **knowledge-verifier** | 知识验证问题 |
| "给按钮加动画" | **animation-builder** | 纯动画效果 |

**分类规则**：完整业务功能 → pattern-library、从零搭建项目 → project-scaffolder、单个技术点/组件 → 对应专项 skill、验证/检查 → knowledge-verifier。

### Layer B — 编排协议（触发后如何协调多 skill）

3 个 Hub skill 包含编排指令，被触发后引导模型读取其他 skill 的 reference 文件：

| Hub Skill | 编排能力 | 适用场景 |
|-----------|---------|---------|
| **pattern-library** | Multi-Skill 编排协议：场景路由表 + 生成顺序 | 列表详情页、搜索、登录、设置等业务功能 |
| **project-scaffolder** | 完整项目编排指南：6 步生成序列 | 从零搭建完整应用 |
| **knowledge-verifier** | Skill 路由决策树：请求分类 + 综合回答 | 跨领域问题、不确定该用哪个 skill |

辅助 skill（component-builder、navigation-builder、state-manager、animation-builder）包含"跨 Skill 协作"表，指向相关 skill。

### Layer C — 路由参考文件

`arkts-knowledge-verifier/references/skill-routing-guide.md` 提供完整的请求分类矩阵、场景路由表、判断规则和输出合并协议。任何 skill 都可以读取此文件获取路由信息。

---

## 设计原理

### 三级渐进加载（Progressive Disclosure）

```
Level 1: YAML description（~100 词）→ 决定是否触发 skill
Level 2: SKILL.md body（<500 行）  → 核心规则 + 决策树 + 常见错误
Level 3: references/（按需加载）   → 完整代码模板
```

### Skill 间关系

```
                    ┌─────────────────────────────┐
                    │  arkts-knowledge-verifier    │ ← 知识验证兜底
                    │  (任何 skill 不确定时查这里)    │
                    └──────────────┬──────────────┘
                                   │
         ┌─────────────────────────┼─────────────────────────┐
         │                         │                         │
┌────────┴────────┐  ┌────────────┴────────────┐  ┌────────┴────────┐
│ project-scaffolder│  │   pattern-library       │  │ 各专项 skill     │
│ (从零建项目入口)   │  │   (完整业务功能入口)      │  │ (单技术点入口)    │
└────────┬────────┘  └────────────┬────────────┘  └────────┬────────┘
         │                         │                         │
         │              ┌──────────┼──────────┐              │
         │              │          │          │              │
         ▼              ▼          ▼          ▼              ▼
    配置文件骨架    component  state    navigation      animateTo
    EntryAbility    -builder  -manager  -builder       transition
    模块结构                                             手势动画
                         ↕          ↕
                      data-layer ←→ animation-builder
```

### 写作风格

- **祈使句**而非被动语态（"使用 @Component struct" 而非 "应该被声明为 struct"）
- **解释"为什么"**而非堆砌规则（帮助模型理解意图，而非死记硬背）
- **"错误 vs 正确"对比**（预判 LLM 容易犯的错，直接纠正）
- **决策树**（根据场景引导模型选择正确方案）

### 与已有 Skills 的关系

这 8 个 skill 聚焦**代码生成**，与 `/Users/chenjiamin/.claude/skills_arkts/` 下已有的 6 个**代码分析** skill 互补：

| 类型 | Skills | 用途 |
|------|--------|------|
| 分析类（已有） | arkts-assistant, bug-analyzer 等 | 理解代码、定位问题、诊断 bug |
| 生成类（本套） | component-builder, state-manager 等 | 编写新代码、搭建项目、实现功能 |

---

## 验证与测试

### 结构验证

```bash
# 使用 skill-creator 的验证脚本
cd ~/.claude/skills/skill-creator
python scripts/quick_validate.py /path/to/arkts-skills/arkts-component-builder
```

### Eval 测试

每个 skill 的 `evals.json` 包含 2-3 个测试用例，可用于评估 skill 效果：

```bash
# 使用 skill-creator 的 eval 运行脚本
python scripts/run_eval.py /path/to/arkts-skills/arkts-component-builder
```

### 打包

```bash
# 使用 skill-creator 的打包脚本
cd ~/.claude/skills/skill-creator
python -m scripts.package_skill /path/to/arkts-skills/arkts-component-builder
```

---

## 代码模板来源

Skills 中的代码模板提取自以下真实 HarmonyOS 项目：

| 项目 | 提取内容 |
|------|---------|
| [hmosworld](../hmosworld-v1/) | 多模块架构、状态管理、导航、数据层、响应式设计 |
| [animation-collection](../animation-collection/) | 动画效果、手势交互、UI 组件 |
| [hello](../hello/) | 基础项目结构、配置文件模板 |

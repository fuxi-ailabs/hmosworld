---
name: arkts-data-layer
description: 生成 ArkTS/HarmonyOS 数据层代码。当用户需要创建数据模型、网络请求服务、IDataSource 数据源、LazyDataSource、BasicDataSource 实现、EventHub 事件通信、HTTP 请求、Promise/async-await 异步处理、Preferences 数据持久化、文件读写、JSON 解析、或任何与数据获取/存储/传输相关的代码时，务必触发此 skill。即使用户只是说"怎么请求接口"或"存一下数据"，也应触发。如果用户需要的是完整业务功能（如下拉刷新列表、列表详情页），应优先触发 arkts-pattern-library。
---

# ArkTS Data Layer — 数据层生成器

## API 版本

本 skill 的代码模板基于 **API 12+**（HarmonyOS 5.0.0+）。数据层相关的导入变化：

- HTTP 请求：`import { http } from '@kit.NetworkKit'`（不要用 `@ohos.net.http`）
- 网络状态：`import { connection } from '@kit.NetworkKit'`（不要用 `@ohos.net.connection`）
- 本地存储：`import { preferences } from '@kit.ArkData'`（不要用 `@ohos.data.preferences`）
- Ability：`import { common } from '@kit.AbilityKit'`（不要用 `@ohos.app.ability.common`）

生成代码前，先确认用户的目标 API 版本。检查方法：读取 `build-profile.json5` 的 `compatibleSdkVersion` 字段。遇到版本兼容性或其他不确定的 ArkTS 知识点（如属性、语法、权限等），参阅 arkts-knowledge-verifier skill。

---

## 数据层架构

ArkTS 应用的数据层通常包含三个层次：

```
UI 层（@Component）
    ↓ 使用 @State/@ObjectLink 持有
Model 层（@Observed class）
    ↓ 调用方法获取数据
Service 层（网络请求/本地存储）
    ↓ 返回 Promise<T>
外部（HTTP API / Preferences / 文件系统）
```

---

## 1. 数据模型（Model）

### @Observed 类标准骨架

所有需要驱动 UI 刷新的数据类都要加 `@Observed`：

```typescript
@Observed
export class ArticleModel {
  id: string
  title: string
  content: string
  author: string
  coverUrl: string
  likeCount: number
  isLiked: boolean
  createTime: number

  constructor(data?: Partial<ArticleModel>) {
    this.id = data?.id ?? ''
    this.title = data?.title ?? ''
    this.content = data?.content ?? ''
    this.author = data?.author ?? ''
    this.coverUrl = data?.coverUrl ?? ''
    this.likeCount = data?.likeCount ?? 0
    this.isLiked = data?.isLiked ?? false
    this.createTime = data?.createTime ?? 0
  }
}
```

**为什么要 Partial 构造函数**：网络返回的 JSON 字段可能不完整，Partial 允许只传部分字段，其余用默认值兜底，避免 undefined 导致 UI 崩溃。

### 从 JSON 构建模型

```typescript
// 工具函数：安全解析 JSON 到模型
static fromJson(json: Record<string, Object>): ArticleModel {
  return new ArticleModel({
    id: json['id'] as string,
    title: json['title'] as string,
    content: json['content'] as string,
    likeCount: json['like_count'] as number ?? 0,
  })
}

// 批量解析
static fromJsonArray(jsonArray: Object[]): ArticleModel[] {
  return (jsonArray as Record<string, Object>[]).map(
    item => ArticleModel.fromJson(item)
  )
}
```

---

## 2. IDataSource / BasicDataSource（列表数据源）

LazyForEach 要求数据源实现 `IDataSource` 接口。直接实现比较繁琐，所以通常封装一个 `BasicDataSource` 基类。

### BasicDataSource 完整实现

```typescript
export class BasicDataSource<T> implements IDataSource {
  private listeners: DataChangeListener[] = []
  private dataArray: T[] = []

  // IDataSource 接口方法
  totalCount(): number {
    return this.dataArray.length
  }

  getData(index: number): T {
    return this.dataArray[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index = this.listeners.indexOf(listener)
    if (index >= 0) {
      this.listeners.splice(index, 1)
    }
  }

  // 数据操作方法
  addData(index: number, data: T): void {
    this.dataArray.splice(index, 0, data)
    this.notifyDataAdd(index)
  }

  pushData(data: T): void {
    this.dataArray.push(data)
    this.notifyDataAdd(this.dataArray.length - 1)
  }

  pushDataArray(dataArray: T[]): void {
    const startIndex = this.dataArray.length
    this.dataArray.push(...dataArray)
    // 逐个通知，确保 UI 正确更新
    for (let i = startIndex; i < this.dataArray.length; i++) {
      this.notifyDataAdd(i)
    }
  }

  deleteData(index: number): void {
    this.dataArray.splice(index, 1)
    this.notifyDataDelete(index)
  }

  reloadData(dataArray: T[]): void {
    this.dataArray = dataArray
    this.notifyDataReload()
  }

  // 通知方法
  private notifyDataAdd(index: number): void {
    this.listeners.forEach(listener => listener.onDataAdd(index))
  }

  private notifyDataDelete(index: number): void {
    this.listeners.forEach(listener => listener.onDataDelete(index))
  }

  private notifyDataReload(): void {
    this.listeners.forEach(listener => listener.onDataReloaded())
  }
}
```

### 使用 BasicDataSource

```typescript
@Component
struct ArticleListPage {
  private dataSource: BasicDataSource<ArticleModel> = new BasicDataSource()

  aboutToAppear(): void {
    this.loadArticles()
  }

  async loadArticles(): Promise<void> {
    const articles = await ArticleService.getList(1, 20)
    this.dataSource.reloadData(articles)
  }

  build() {
    List() {
      LazyForEach(this.dataSource, (item: ArticleModel) => {
        ListItem() {
          ArticleCard({ article: item })
        }
      }, (item: ArticleModel) => item.id)
    }
    .cachedCount(5)  // 预加载 5 个屏幕外的项
  }
}
```

---

## 3. 网络请求

### HTTP 请求封装

```typescript
import { http } from '@kit.NetworkKit'

export class HttpUtil {
  private static BASE_URL: string = 'https://api.example.com'

  static async get<T>(path: string, params?: Record<string, string>): Promise<T> {
    let url = `${HttpUtil.BASE_URL}${path}`
    if (params) {
      const query = Object.entries(params)
        .map(([k, v]) => `${k}=${encodeURIComponent(v)}`)
        .join('&')
      url += `?${query}`
    }

    const request = http.createHttp()
    try {
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        },
        readTimeout: 10000,
        connectTimeout: 10000,
      })

      if (response.responseCode === 200) {
        return JSON.parse(response.result as string) as T
      } else {
        throw new Error(`HTTP ${response.responseCode}`)
      }
    } finally {
      request.destroy()
    }
  }

  static async post<T>(path: string, body: object): Promise<T> {
    const url = `${HttpUtil.BASE_URL}${path}`
    const request = http.createHttp()
    try {
      const response = await request.request(url, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: JSON.stringify(body),
        readTimeout: 10000,
        connectTimeout: 10000,
      })

      if (response.responseCode === 200) {
        return JSON.parse(response.result as string) as T
      } else {
        throw new Error(`HTTP ${response.responseCode}`)
      }
    } finally {
      request.destroy()
    }
  }
}
```

### Service 层使用

```typescript
export class ArticleService {
  static async getList(page: number, size: number): Promise<ArticleModel[]> {
    interface ApiResponse {
      code: number
      data: Object[]
    }
    const res = await HttpUtil.get<ApiResponse>('/articles', {
      page: page.toString(),
      size: size.toString()
    })
    if (res.code === 0) {
      return ArticleModel.fromJsonArray(res.data)
    }
    return []
  }

  static async getDetail(id: string): Promise<ArticleModel | null> {
    interface ApiResponse {
      code: number
      data: Record<string, Object>
    }
    const res = await HttpUtil.get<ApiResponse>(`/articles/${id}`)
    if (res.code === 0) {
      return ArticleModel.fromJson(res.data)
    }
    return null
  }
}
```

### 网络状态检测

```typescript
import { connection } from '@kit.NetworkKit'

async function checkNetwork(): Promise<boolean> {
  try {
    const hasNet = await connection.hasDefaultNet()
    return hasNet
  } catch {
    return false
  }
}
```

**注意**：网络请求需要在 `module.json5` 中声明权限：
```json5
"requestPermissions": [
  { "name": "ohos.permission.INTERNET" }
]
```

---

## 4. EventHub 事件通信

适用于没有直接父子关系的组件间通信：

```typescript
import { common } from '@kit.AbilityKit'

// 发送事件
const context = getContext(this) as common.UIAbilityContext
context.eventHub.emit('cartUpdated', { count: 5 })

// 接收事件
aboutToAppear(): void {
  const context = getContext(this) as common.UIAbilityContext
  context.eventHub.on('cartUpdated', (data: Record<string, number>) => {
    this.cartCount = data.count
  })
}

// 取消订阅（防止内存泄漏）
aboutToDisappear(): void {
  const context = getContext(this) as common.UIAbilityContext
  context.eventHub.off('cartUpdated')
}
```

**事件名称建议定义为常量**：

```typescript
export class EventConstants {
  static readonly CART_UPDATED = 'cartUpdated'
  static readonly LOGIN_STATE_CHANGED = 'loginStateChanged'
  static readonly THEME_CHANGED = 'themeChanged'
}
```

---

## 5. Preferences 本地持久化

适合存储少量键值对数据（用户设置、搜索历史等）：

```typescript
import { preferences } from '@kit.ArkData'

export class PreferencesUtil {
  private static readonly STORE_NAME = 'app_preferences'
  private static prefs: preferences.Preferences | null = null

  // 初始化（在 EntryAbility.onCreate 中调用）
  static async init(context: Context): Promise<void> {
    PreferencesUtil.prefs = await preferences.getPreferences(context, PreferencesUtil.STORE_NAME)
  }

  static async put(key: string, value: preferences.ValueType): Promise<void> {
    if (!PreferencesUtil.prefs) return
    await PreferencesUtil.prefs.put(key, value)
    await PreferencesUtil.prefs.flush()
  }

  static async get(key: string, defaultValue: preferences.ValueType): Promise<preferences.ValueType> {
    if (!PreferencesUtil.prefs) return defaultValue
    return await PreferencesUtil.prefs.get(key, defaultValue)
  }

  static async delete(key: string): Promise<void> {
    if (!PreferencesUtil.prefs) return
    await PreferencesUtil.prefs.delete(key)
    await PreferencesUtil.prefs.flush()
  }

  static async has(key: string): Promise<boolean> {
    if (!PreferencesUtil.prefs) return false
    return await PreferencesUtil.prefs.has(key)
  }
}
```

**初始化**：在 `EntryAbility.onCreate()` 中调用 `PreferencesUtil.init(this.context)`，之后即可在任何地方使用 `put/get/delete/has`。

---

## 常见错误 vs 正确写法

### 错误 1：HTTP 请求没有 destroy

```typescript
// 错误 — 内存泄漏
const request = http.createHttp()
const response = await request.request(url, options)
// 忘记 destroy

// 正确 — 用 try-finally 确保清理
const request = http.createHttp()
try {
  const response = await request.request(url, options)
  return response
} finally {
  request.destroy()
}
```

### 错误 2：BasicDataSource 通知方式错误

```typescript
// 错误 — 批量添加后只通知一次 reload
pushDataArray(items: T[]): void {
  this.dataArray.push(...items)
  this.notifyDataReload()  // 整体刷新，性能差
}

// 正确 — 逐个通知 add（或根据场景选择 reload）
pushDataArray(items: T[]): void {
  const start = this.dataArray.length
  this.dataArray.push(...items)
  for (let i = start; i < this.dataArray.length; i++) {
    this.notifyDataAdd(i)
  }
}
```

### 错误 3：Preferences 没有 flush

```typescript
// 错误 — 数据只在内存中，应用退出丢失
await prefs.put('key', 'value')

// 正确 — put 后必须 flush
await prefs.put('key', 'value')
await prefs.flush()
```

### 错误 4：EventHub 没有取消订阅

```typescript
// 错误 — 组件销毁后仍然接收事件，可能崩溃
aboutToAppear() {
  context.eventHub.on('event', (data) => { this.data = data })
}
// 没有 aboutToDisappear + off

// 正确
private handler = (data: SomeType) => { this.data = data }

aboutToAppear() {
  context.eventHub.on('event', this.handler)
}
aboutToDisappear() {
  context.eventHub.off('event', this.handler)
}
```

---

## 生成检查清单

- [ ] 数据模型类添加了 @Observed（如果需要驱动 UI）
- [ ] 构造函数使用 Partial + 默认值防御
- [ ] HTTP 请求有 destroy 清理
- [ ] module.json5 声明了 INTERNET 权限
- [ ] async/await 正确使用
- [ ] Preferences 写入后调用了 flush
- [ ] EventHub 在 aboutToDisappear 中取消订阅
- [ ] BasicDataSource 通知方法与操作匹配

---

## References

- `references/model-patterns.md` — 完整的 Model 模式示例（带 fromJson、单例等）
- `references/datasource-patterns.md` — LazyDataSource / BasicDataSource 完整实现
- `references/network-service.md` — 网络请求封装、拦截器、错误处理完整模板（使用 @kit.NetworkKit）
- 遇到版本兼容性或其他不确定的 ArkTS 知识点（如属性、语法、权限等），参阅 **arkts-knowledge-verifier** skill

# 手势 + 动画组合完整参考

## 1. 卡片滑动（Tinder 风格 PanGesture 卡片切换）

```typescript
// Tinder 风格的左右滑动卡片：拖动时卡片跟手旋转，松手后判断方向飞出或弹回
@Component
struct SwipeCard {
  @State offsetX: number = 0
  @State offsetY: number = 0
  @State rotateAngle: number = 0
  @State cardOpacity: number = 1
  @State currentIndex: number = 0
  private cards: string[] = ['卡片 A', '卡片 B', '卡片 C', '卡片 D', '卡片 E']
  private colors: string[] = ['#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7']

  build() {
    Column() {
      Stack() {
        // 下一张卡片（底层）
        if (this.currentIndex + 1 < this.cards.length) {
          Column() {
            Text(this.cards[this.currentIndex + 1])
              .fontSize(24)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
          }
          .width(280)
          .height(380)
          .backgroundColor(this.colors[(this.currentIndex + 1) % this.colors.length])
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .scale({ x: 0.95, y: 0.95 })
        }

        // 当前卡片（顶层，可拖动）
        if (this.currentIndex < this.cards.length) {
          Column({ space: 12 }) {
            Text(this.cards[this.currentIndex])
              .fontSize(28)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
            Text('← 左滑拒绝  右滑喜欢 →')
              .fontSize(12)
              .fontColor('#FFFFFFAA')
          }
          .width(280)
          .height(380)
          .backgroundColor(this.colors[this.currentIndex % this.colors.length])
          .borderRadius(20)
          .justifyContent(FlexAlign.Center)
          .shadow({ radius: 16, color: '#33000000', offsetY: 4 })
          .translate({ x: this.offsetX, y: this.offsetY })
          .rotate({ angle: this.rotateAngle })
          .opacity(this.cardOpacity)
          .gesture(
            PanGesture()
              .onActionUpdate((event: GestureEvent) => {
                this.offsetX = event.offsetX
                this.offsetY = event.offsetY
                // 拖动时跟随旋转，最大 15 度
                this.rotateAngle = event.offsetX * 0.05
              })
              .onActionEnd((event: GestureEvent) => {
                let velocityX = event.velocity
                // 判断是否超过阈值
                if (Math.abs(this.offsetX) > 120 || Math.abs(velocityX) > 800) {
                  // 飞出
                  let direction = this.offsetX > 0 ? 1 : -1
                  animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
                    this.offsetX = direction * 500
                    this.rotateAngle = direction * 30
                    this.cardOpacity = 0
                  })
                  // 重置并切换到下一张
                  setTimeout(() => {
                    this.offsetX = 0
                    this.offsetY = 0
                    this.rotateAngle = 0
                    this.cardOpacity = 1
                    this.currentIndex++
                  }, 300)
                } else {
                  // 弹回原位
                  animateTo({
                    duration: 400,
                    curve: curves.springMotion(0.5, 0.8)
                  }, () => {
                    this.offsetX = 0
                    this.offsetY = 0
                    this.rotateAngle = 0
                  })
                }
              })
          )
        }
      }

      if (this.currentIndex >= this.cards.length) {
        Text('没有更多卡片了')
          .fontSize(18)
          .fontColor('#999999')
          .margin({ top: 40 })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F5F5F5')
  }
}
```

## 2. 下拉刷新自定义动画

```typescript
// 自定义下拉刷新：拖动时显示加载指示器，松手后触发刷新
@Component
struct PullToRefreshCustom {
  @State pullDistance: number = 0
  @State isRefreshing: boolean = false
  @State rotateAngle: number = 0
  @State items: string[] = ['项目 1', '项目 2', '项目 3', '项目 4', '项目 5']
  private threshold: number = 80
  private timer: number = -1

  // 模拟刷新
  private startRefresh(): void {
    this.isRefreshing = true
    // 旋转动画
    this.startSpinning()
    // 模拟网络请求
    setTimeout(() => {
      this.isRefreshing = false
      if (this.timer !== -1) {
        clearInterval(this.timer)
        this.timer = -1
      }
      animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
        this.pullDistance = 0
        this.rotateAngle = 0
      })
      // 添加新数据
      this.items.splice(0, 0, `新项目 ${Date.now() % 1000}`)
    }, 2000)
  }

  private startSpinning(): void {
    this.timer = setInterval(() => {
      this.rotateAngle = (this.rotateAngle + 10) % 360
    }, 16)
  }

  build() {
    Column() {
      // 刷新指示器区域
      Column() {
        if (this.pullDistance > 10 || this.isRefreshing) {
          Column() {
            Text('↻')
              .fontSize(28)
              .rotate({ angle: this.isRefreshing ? this.rotateAngle : this.pullDistance * 3 })
            Text(this.isRefreshing ? '刷新中...' :
              (this.pullDistance >= this.threshold ? '释放刷新' : '下拉刷新'))
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
        }
      }
      .width('100%')
      .height(Math.min(this.pullDistance, 120))
      .justifyContent(FlexAlign.Center)

      // 列表内容
      List({ space: 8 }) {
        ForEach(this.items, (item: string) => {
          ListItem() {
            Row() {
              Text(item)
                .fontSize(16)
            }
            .width('100%')
            .height(56)
            .padding({ left: 16 })
            .backgroundColor(Color.White)
            .borderRadius(8)
          }
        }, (item: string, index: number) => `${item}_${index}`)
      }
      .width('90%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ top: 10 })
    .gesture(
      PanGesture({ direction: PanDirection.Vertical })
        .onActionUpdate((event: GestureEvent) => {
          if (!this.isRefreshing && event.offsetY > 0) {
            // 阻尼效果：拉得越远阻力越大
            this.pullDistance = event.offsetY * 0.5
          }
        })
        .onActionEnd(() => {
          if (!this.isRefreshing) {
            if (this.pullDistance >= this.threshold) {
              animateTo({ duration: 200 }, () => {
                this.pullDistance = 60
              })
              this.startRefresh()
            } else {
              animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
                this.pullDistance = 0
              })
            }
          }
        })
    )
  }
}
```

## 3. 捏合缩放（PinchGesture + scale）

```typescript
// 图片捏合缩放 + 双击还原
@Component
struct PinchZoomImage {
  @State scaleValue: number = 1
  @State lastScale: number = 1
  @State offsetX: number = 0
  @State offsetY: number = 0
  @State lastOffsetX: number = 0
  @State lastOffsetY: number = 0

  build() {
    Column() {
      Text('捏合缩放 / 双击还原')
        .fontSize(16)
        .fontColor('#999999')
        .margin({ bottom: 20 })

      Stack() {
        Image($r('app.media.icon'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Contain)
          .scale({ x: this.scaleValue, y: this.scaleValue })
          .translate({ x: this.offsetX, y: this.offsetY })
      }
      .width('90%')
      .height(400)
      .backgroundColor('#F0F0F0')
      .borderRadius(12)
      .clip(true)
      .gesture(
        GestureGroup(GestureMode.Parallel,
          // 捏合手势：缩放
          PinchGesture({ fingers: 2 })
            .onActionUpdate((event: GestureEvent) => {
              let newScale = this.lastScale * event.scale
              // 限制缩放范围 0.5x ~ 5x
              this.scaleValue = Math.max(0.5, Math.min(5, newScale))
            })
            .onActionEnd(() => {
              this.lastScale = this.scaleValue
              // 如果缩放太小则弹回 1
              if (this.scaleValue < 1) {
                animateTo({
                  duration: 300,
                  curve: curves.springMotion(0.6, 0.9)
                }, () => {
                  this.scaleValue = 1
                  this.lastScale = 1
                  this.offsetX = 0
                  this.offsetY = 0
                  this.lastOffsetX = 0
                  this.lastOffsetY = 0
                })
              }
            }),
          // 拖动手势：平移（仅在放大时）
          PanGesture()
            .onActionUpdate((event: GestureEvent) => {
              if (this.scaleValue > 1) {
                this.offsetX = this.lastOffsetX + event.offsetX
                this.offsetY = this.lastOffsetY + event.offsetY
              }
            })
            .onActionEnd(() => {
              this.lastOffsetX = this.offsetX
              this.lastOffsetY = this.offsetY
            }),
          // 双击手势：还原
          TapGesture({ count: 2 })
            .onAction(() => {
              animateTo({
                duration: 300,
                curve: curves.springMotion(0.6, 0.9)
              }, () => {
                this.scaleValue = 1
                this.lastScale = 1
                this.offsetX = 0
                this.offsetY = 0
                this.lastOffsetX = 0
                this.lastOffsetY = 0
              })
            })
        )
      )
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
```

## 4. 长按 + 拖拽重排序

```typescript
// 长按激活拖拽，拖动排列列表项
@Component
struct LongPressDragReorder {
  @State items: string[] = ['苹果', '香蕉', '橙子', '葡萄', '西瓜', '草莓']
  @State dragIndex: number = -1
  @State dragOffsetY: number = 0
  @State itemScales: number[] = [1, 1, 1, 1, 1, 1]

  build() {
    Column({ space: 0 }) {
      Text('长按拖拽排序')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      ForEach(this.items, (item: string, index: number) => {
        Row() {
          Text('≡')
            .fontSize(20)
            .fontColor('#CCCCCC')
            .margin({ right: 12 })
          Text(item)
            .fontSize(16)
          Blank()
          Text(`#${index + 1}`)
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('90%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(this.dragIndex === index ? '#E3F2FD' : Color.White)
        .borderRadius(8)
        .margin({ bottom: 6 })
        .shadow({
          radius: this.dragIndex === index ? 12 : 2,
          color: '#1A000000',
          offsetY: this.dragIndex === index ? 4 : 1
        })
        .scale({ x: this.itemScales[index], y: this.itemScales[index] })
        .zIndex(this.dragIndex === index ? 100 : 0)
        .translate({ y: this.dragIndex === index ? this.dragOffsetY : 0 })
        .gesture(
          GestureGroup(GestureMode.Sequence,
            // 先长按激活
            LongPressGesture({ repeat: false })
              .onAction(() => {
                this.dragIndex = index
                animateTo({ duration: 200 }, () => {
                  this.itemScales[index] = 1.05
                })
              }),
            // 再拖动
            PanGesture()
              .onActionUpdate((event: GestureEvent) => {
                this.dragOffsetY = event.offsetY
                // 计算应该交换的目标位置
                let targetIndex = index + Math.round(event.offsetY / 62)
                targetIndex = Math.max(0, Math.min(this.items.length - 1, targetIndex))
                if (targetIndex !== this.dragIndex && targetIndex !== index) {
                  animateTo({ duration: 200 }, () => {
                    let dragItem = this.items.splice(this.dragIndex, 1)[0]
                    this.items.splice(targetIndex, 0, dragItem)
                    this.dragIndex = targetIndex
                    this.dragOffsetY = 0
                  })
                }
              })
              .onActionEnd(() => {
                animateTo({
                  duration: 300,
                  curve: curves.springMotion(0.6, 0.9)
                }, () => {
                  this.dragOffsetY = 0
                  if (this.dragIndex >= 0 && this.dragIndex < this.itemScales.length) {
                    this.itemScales[this.dragIndex] = 1
                  }
                  this.dragIndex = -1
                })
              })
          )
        )
      }, (item: string) => item)
    }
    .width('100%')
    .height('100%')
    .padding({ top: 20 })
    .backgroundColor('#F5F5F5')
    .justifyContent(FlexAlign.Start)
  }
}
```

## 5. 双击点赞（带心形动画）

```typescript
// 双击图片弹出心形点赞动画
@Component
struct DoubleTapLike {
  @State isLiked: boolean = false
  @State showHeart: boolean = false
  @State heartScale: number = 0
  @State heartOpacity: number = 0
  @State likeCount: number = 128

  build() {
    Column({ space: 16 }) {
      // 图片区域（可双击点赞）
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#E0E0E0')

        Image($r('app.media.icon'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)

        // 心形动画
        if (this.showHeart) {
          Text('♥')
            .fontSize(80)
            .fontColor(Color.White)
            .scale({ x: this.heartScale, y: this.heartScale })
            .opacity(this.heartOpacity)
        }
      }
      .width('100%')
      .height(350)
      .clip(true)
      .gesture(
        TapGesture({ count: 2 })
          .onAction(() => {
            if (!this.isLiked) {
              this.isLiked = true
              this.likeCount++
            }
            // 显示心形动画
            this.showHeart = true
            this.heartScale = 0
            this.heartOpacity = 1
            // 心形弹出
            animateTo({
              duration: 400,
              curve: curves.springMotion(0.4, 0.7)
            }, () => {
              this.heartScale = 1.2
            })
            // 心形消失
            setTimeout(() => {
              animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
                this.heartScale = 1.5
                this.heartOpacity = 0
              })
              setTimeout(() => {
                this.showHeart = false
              }, 300)
            }, 600)
          })
      )

      // 点赞按钮
      Row({ space: 8 }) {
        Text(this.isLiked ? '♥' : '♡')
          .fontSize(24)
          .fontColor(this.isLiked ? Color.Red : '#333333')
          .onClick(() => {
            animateTo({ duration: 200 }, () => {
              this.isLiked = !this.isLiked
              this.likeCount += this.isLiked ? 1 : -1
            })
          })
        Text(`${this.likeCount}`)
          .fontSize(16)
          .fontColor('#333333')
      }
      .width('100%')
      .padding({ left: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
```

## 6. 滑动删除（列表项侧滑显示操作按钮）

```typescript
// 列表项向左滑动露出删除按钮
@Component
struct SwipeToDelete {
  @State items: string[] = ['消息 1: 你好', '消息 2: 明天见', '消息 3: 收到', '消息 4: 好的', '消息 5: 谢谢']
  @State offsets: number[] = [0, 0, 0, 0, 0]

  build() {
    Column({ space: 8 }) {
      Text('滑动删除')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 12 })

      ForEach(this.items, (item: string, index: number) => {
        // 外层容器裁剪
        Row() {
          // 内容区
          Row() {
            Column({ space: 4 }) {
              Text(item)
                .fontSize(16)
              Text('2024-01-15 10:30')
                .fontSize(12)
                .fontColor('#999999')
            }
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .height(70)
          .padding({ left: 16 })
          .backgroundColor(Color.White)
          .translate({ x: this.offsets[index] })
          .gesture(
            PanGesture({ direction: PanDirection.Horizontal })
              .onActionUpdate((event: GestureEvent) => {
                let newOffset = event.offsetX
                // 限制只能左滑，最多滑 80
                if (newOffset < 0) {
                  this.offsets[index] = Math.max(-80, newOffset)
                } else {
                  this.offsets[index] = 0
                }
              })
              .onActionEnd(() => {
                // 超过 40 则展开，否则收回
                if (this.offsets[index] < -40) {
                  animateTo({
                    duration: 200,
                    curve: Curve.EaseOut
                  }, () => {
                    this.offsets[index] = -80
                  })
                } else {
                  animateTo({
                    duration: 200,
                    curve: Curve.EaseOut
                  }, () => {
                    this.offsets[index] = 0
                  })
                }
              })
          )

          // 删除按钮（在右侧固定位置）
          Row() {
            Text('删除')
              .fontSize(14)
              .fontColor(Color.White)
          }
          .width(80)
          .height(70)
          .backgroundColor(Color.Red)
          .justifyContent(FlexAlign.Center)
          .position({ x: '100%', y: 0 })
          .translate({ x: this.offsets[index] })
          .onClick(() => {
            // 滑出删除
            animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
              this.offsets[index] = -400
            })
            setTimeout(() => {
              animateTo({ duration: 200 }, () => {
                this.items.splice(index, 1)
                this.offsets.splice(index, 1)
              })
            }, 300)
          })
        }
        .width('90%')
        .height(70)
        .borderRadius(8)
        .clip(true)
        .shadow({ radius: 2, color: '#0D000000', offsetY: 1 })
      }, (item: string, index: number) => `${item}_${index}`)
    }
    .width('100%')
    .height('100%')
    .padding({ top: 20 })
    .backgroundColor('#F5F5F5')
  }
}
```

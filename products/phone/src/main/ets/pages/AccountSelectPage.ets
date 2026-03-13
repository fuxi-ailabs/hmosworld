/*
 * Copyright (c) 2023 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { ACCOUNT_LIST } from '@ohos/login/src/main/ets/constants/LoginConstants';
import { CommonConstants } from '@ohos/utils';

@Component
export struct AccountSelectPage {
  @State selectedUsername: string = '';
  @Consume('navPathStack') navPathStack: NavPathStack;

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text($r('app.string.account_select_title'))
          .fontSize($r('app.float.large_text_size'))
          .fontColor($r('sys.color.ohos_id_color_text_primary'))
          .fontWeight(FontWeight.Medium)
      }
      .width(CommonConstants.FULL_PERCENT)
      .justifyContent(FlexAlign.Start)
      .padding({ top: $r('app.float.xxl_padding_margin'), left: $r('app.float.xxl_padding_margin') })
      .margin({ bottom: $r('app.float.xxl_padding_margin') })

      // 账户选择列表
      Column() {
        List() {
          ForEach(ACCOUNT_LIST, (item: string, index?: number) => {
            ListItem() {
              Row() {
                Text(item)
                  .fontSize($r('app.float.account_list_font_size'))
                  .fontWeight(FontWeight.Normal)
                  .fontColor($r('sys.color.ohos_id_color_text_primary'))
                  .height($r('app.float.account_list_font_height'))
                Text($r('app.string.account_select_hint'))
                  .fontSize($r('app.float.little_text_size'))
                  .fontColor($r('sys.color.ohos_id_color_text_secondary'))
                  .margin({ left: $r('app.float.sm_padding_margin') })
              }
              .width(CommonConstants.FULL_PERCENT)
              .justifyContent(FlexAlign.SpaceBetween)
              .padding({
                left: $r('app.float.md_padding_margin'),
                right: $r('app.float.md_padding_margin'),
                top: $r('app.float.md_padding_margin'),
                bottom: $r('app.float.md_padding_margin')
              })
              .backgroundColor(this.selectedUsername === item ? $r('app.color.selected_account_background_color') :
              $r('sys.color.ohos_id_color_background'))
              .borderRadius($r('app.float.show_list_border_radius'))
              .onClick(() => {
                this.selectedUsername = item;
              })
              .transition(
                TransitionEffect.OPACITY
                  .animation({
                    duration: 300,
                    curve: Curve.Ease
                  })
                  .combine(TransitionEffect.translate({ y: 0 }))
              )
            }
          })
        }
        .divider({
          strokeWidth: $r('app.float.line_height'),
          color: $r('app.color.account_line_background_color'),
          startMargin: $r('app.float.md_padding_margin'),
          endMargin: $r('app.float.md_padding_margin')
        })
        .scrollBar(BarState.Off)
        .width(CommonConstants.FULL_PERCENT)
      }
      .borderRadius($r('app.float.show_list_border_radius'))
      .width(CommonConstants.FULL_PERCENT)
      .backgroundColor($r('sys.color.ohos_id_color_background'))
      .padding($r('app.float.account_list_padding'))
      .transition(
        TransitionEffect.OPACITY
          .animation({
            duration: 300,
            curve: Curve.Ease
          })
          .combine(TransitionEffect.translate({ y: 0 }))
      )
      .margin({ left: $r('app.float.xxl_padding_margin'), right: $r('app.float.xxl_padding_margin') })

      // 底部按钮区域
      Row({ space: CommonConstants.SPACE_12 }) {
        Button($r('app.string.button_cancel'))
          .backgroundColor($r('app.color.safe_cancel_button_bg'))
          .fontColor($r('app.color.theme_blue_color'))
          .layoutWeight(1)
          .onClick(() => {
            this.navPathStack.pop();
          })
        Button($r('app.string.button_confirm'))
          .backgroundColor($r('app.color.theme_blue_color'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .enabled(this.selectedUsername !== '')
          .onClick(() => {
            // 这里可以添加确认选择账户的逻辑
            this.navPathStack.pop();
          })
      }
      .width(CommonConstants.FULL_PERCENT)
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: $r('app.float.xxl_padding_margin'), bottom: $r('app.float.xxl_padding_margin') })
    }
    .width(CommonConstants.FULL_PERCENT)
    .height(CommonConstants.FULL_PERCENT)
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }
}
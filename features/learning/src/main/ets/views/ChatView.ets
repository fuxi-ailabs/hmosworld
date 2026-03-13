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

import { ChatModel } from '../model/ChatModel';
import { ChatConversation } from '../model/ChatConversation';
import { ChatConversationItem } from '../components/ChatConversationItem';
import { ChatConstants } from '../constants/ChatConstants';
import { Logger } from '@ohos/utils';

const TAG = '[ChatView]';

/**
 * Chat conversation list view builder.
 */
@Builder
export function ChatViewBuilder() {
  ChatView();
}

/**
 * Chat conversation list view.
 */
@Component
export struct ChatView {
  @Consume('appPathStack') appPathStack: NavPathStack;
  @State chatModel: ChatModel = ChatModel.getInstance();
  @State isRefreshing: boolean = false;

  aboutToAppear(): void {
    this.chatModel.init();
    Logger.info(TAG, 'aboutToAppear');
  }

  build() {
    Column() {
      // Navigation bar
      this.buildNavigationBar()

      // Conversation list
      if (this.chatModel.conversationList.length === 0) {
        this.buildEmptyView()
      } else {
        this.buildConversationList()
      }
    }
    .width(ChatConstants.FULL_PERCENT)
    .height(ChatConstants.FULL_PERCENT)
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
  }

  /**
   * Build navigation bar.
   */
  @Builder
  buildNavigationBar() {
    Row() {
      Text($r('app.string.chat_title'))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('sys.color.ohos_id_color_foreground'))
        .margin({ left: 16 })
    }
    .width(ChatConstants.FULL_PERCENT)
    .height(56)
    .backgroundColor($r('sys.color.ohos_id_color_foreground'))
    .justifyContent(FlexAlign.Start)
  }

  /**
   * Build conversation list.
   */
  @Builder
  buildConversationList() {
    List({ space: ChatConstants.LIST_SPACE }) {
      ForEach(this.chatModel.conversationList, (conversation: ChatConversation, index: number) => {
        ListItem() {
          ChatConversationItem({
            conversation: conversation,
            onItemClick: (conv: ChatConversation) => {
              this.jumpToDetail(conv);
            }
          })
        }
      }, (conversation: ChatConversation) => conversation.id)
    }
    .width(ChatConstants.FULL_PERCENT)
    .layoutWeight(1)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .scrollBar(BarState.Off)
    .onScrollIndex((start: number, end: number) => {
      Logger.debug(TAG, `Scroll index: start=${start}, end=${end}`);
    })
  }

  /**
   * Build empty view.
   */
  @Builder
  buildEmptyView() {
    Column() {
      Image($r('sys.media.ohos_ic_public_empty'))
        .width(120)
        .height(120)
        .fillColor($r('sys.color.ohos_id_color_tertiary'))

      Text($r('app.string.chat_empty_hint'))
        .fontSize(14)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ top: 16 })
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * Jump to chat detail view.
   */
  private jumpToDetail(conversation: ChatConversation): void {
    Logger.info(TAG, 'Jump to detail: ' + conversation.id);
    this.appPathStack.pushPathByName('ChatDetailView', {
      conversationId: conversation.id,
      targetUserId: conversation.targetUserId,
      targetUserName: conversation.targetUserName
    });
  }
}

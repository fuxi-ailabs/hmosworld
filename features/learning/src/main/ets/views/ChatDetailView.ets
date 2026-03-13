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

import { BusinessError } from '@kit.BasicServicesKit';
import { ChatModel } from '../model/ChatModel';
import { ChatMessage } from '../model/ChatMessage';
import { ChatMessageItem } from '../components/ChatMessageItem';
import { ChatInputView } from '../components/ChatInputView';
import { ChatConstants } from '../constants/ChatConstants';
import LazyDataSource from '@ohos/utils';

const TAG = '[ChatDetailView]';

/**
 * Chat detail view - displays messages for a conversation.
 */
@Builder
export function ChatDetailView() {
  ChatDetailContent();
}

@Component
struct ChatDetailContent {
  @Consume('appPathStack') appPathStack: NavPathStack;
  @State chatModel: ChatModel = ChatModel.getInstance();
  @State messageDataSource: LazyDataSource<ChatMessage> = new LazyDataSource<ChatMessage>();
  @State inputText: string = '';

  private conversationId: string = '';
  private targetUserId: string = '';
  private targetUserName: string = '';
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    // Get conversation info from params
    const params = this.appPathStack.getParamByName('ChatDetailView') as Record<string, Object>;
    if (params) {
      this.conversationId = params.conversationId as string || '';
      this.targetUserId = params.targetUserId as string || '';
      this.targetUserName = params.targetUserName as string || '';
    }

    // Load messages
    this.loadMessages();

    Logger.info(TAG, `aboutToAppear: conversationId=${this.conversationId}, targetUserName=${this.targetUserName}`);
  }

  aboutToDisappear(): void {
    this.chatModel.clearCurrentMessages();
    Logger.info(TAG, 'aboutToDisappear');
  }

  build() {
    NavDestination() {
      Column() {
        // Navigation bar
        this.buildNavigationBar()

        // Message list
        this.buildMessageList()

        // Input area
        ChatInputView({
          inputText: $inputText,
          onSendMessage: (text: string, type: string, fileUri?: string) => {
            this.handleSendMessage(text, type, fileUri);
          }
        })
      }
      .width(ChatConstants.FULL_PERCENT)
      .height(ChatConstants.FULL_PERCENT)
      .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      Logger.info(TAG, 'NavDestination onReady');
    })
  }

  /**
   * Build navigation bar.
   */
  @Builder
  buildNavigationBar() {
    Row() {
      // Back button
      Button($r('sys.media.ohos_ic_public_arrow_left'))
        .width(36)
        .height(36)
        .backgroundColor(Color.Transparent)
        .margin({ left: 8 })
        .onClick(() => {
          this.appPathStack.pop();
        })

      // User name
      Text(this.targetUserName || $r('app.string.chat_detail_title'))
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('sys.color.ohos_id_color_foreground'))
        .margin({ left: 8 })
        .layoutWeight(1)
    }
    .width(ChatConstants.FULL_PERCENT)
    .height(56)
    .backgroundColor($r('sys.color.ohos_id_color_foreground'))
  }

  /**
   * Build message list.
   */
  @Builder
  buildMessageList() {
    List({ scroller: this.scroller }) {
      LazyForEach(this.messageDataSource, (message: ChatMessage, index: number) => {
        ListItem() {
          ChatMessageItem({ message: message })
        }
      }, (message: ChatMessage) => message.id)
    }
    .width(ChatConstants.FULL_PERCENT)
    .layoutWeight(1)
    .padding({ top: 8, bottom: 8 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  /**
   * Load messages for the conversation.
   */
  private async loadMessages(): Promise<void> {
    if (!this.conversationId) {
      Logger.error(TAG, 'Conversation ID is empty');
      return;
    }

    try {
      await this.chatModel.getMessages(this.conversationId);
      this.messageDataSource.pushArrayData(this.chatModel.currentMessages);

      // Mark messages as read
      await this.chatModel.markAsRead(this.conversationId);

      // Scroll to bottom
      setTimeout(() => {
        this.scrollToBottom();
      }, 100);
    } catch (error) {
      Logger.error(TAG, 'Load messages failed: ' + JSON.stringify(error));
    }
  }

  /**
   * Handle sending a message.
   */
  private async handleSendMessage(text: string, type: string, fileUri?: string): Promise<void> {
    if (!this.conversationId) {
      Logger.error(TAG, 'Conversation ID is empty');
      return;
    }

    try {
      const message: ChatMessage | null = await this.chatModel.sendMessage(
        this.conversationId,
        text,
        type,
        fileUri
      );

      if (message) {
        // Add message to list
        this.chatModel.currentMessages = new ObservedArray<ChatMessage>([...this.chatModel.currentMessages, message]);
        this.messageDataSource.pushData(message);

        // Scroll to bottom
        setTimeout(() => {
          this.scrollToBottom();
        }, 100);
      }
    } catch (error) {
      Logger.error(TAG, 'Send message failed: ' + JSON.stringify(error));
    }
  }

  /**
   * Scroll message list to bottom.
   */
  private scrollToBottom(): void {
    const total: number = this.messageDataSource.totalCount();
    if (total > 0) {
      this.scroller.scrollToIndex(total - 1);
    }
  }
}

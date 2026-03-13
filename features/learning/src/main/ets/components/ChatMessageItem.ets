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

import { ChatMessage } from '../model/ChatMessage';
import { ChatConstants } from '../constants/ChatConstants';

const TAG = '[ChatMessageItem]';

/**
 * Chat message list item component.
 */
@Component
@Reusable
export struct ChatMessageItem {
  @ObjectLink message: ChatMessage;

  build() {
    Row() {
      if (this.message.isSelf) {
        // Self message - right aligned
        this.buildSelfMessage();
      } else {
        // Other's message - left aligned
        this.buildOtherMessage();
      }
    }
    .width(ChatConstants.FULL_PERCENT)
    .padding({
      left: this.message.isSelf ? 60 : 12,
      right: this.message.isSelf ? 12 : 60,
      top: 8,
      bottom: 8
    })
  }

  /**
   * Build self message (right aligned).
   */
  @Builder
  buildSelfMessage() {
    Row() {
      // Message time
      Text(this.formatTime(this.message.sendTime))
        .fontSize(10)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ left: 8 })

      Blank()

      // Message content
      this.buildMessageContent()

      // Avatar placeholder
      Image($r('app.media.icon'))
        .width(ChatConstants.AVATAR_SIZE)
        .height(ChatConstants.AVATAR_SIZE)
        .borderRadius(ChatConstants.AVATAR_SIZE / 2)
        .margin({ left: 8 })
    }
    .width(ChatConstants.FULL_PERCENT)
  }

  /**
   * Build other's message (left aligned).
   */
  @Builder
  buildOtherMessage() {
    Row() {
      // Avatar placeholder
      Image($r('app.media.icon'))
        .width(ChatConstants.AVATAR_SIZE)
        .height(ChatConstants.AVATAR_SIZE)
        .borderRadius(ChatConstants.AVATAR_SIZE / 2)
        .margin({ right: 8 })

      // Message content
      this.buildMessageContent()

      Blank()

      // Message time
      Text(this.formatTime(this.message.sendTime))
        .fontSize(10)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ right: 8 })
    }
    .width(ChatConstants.FULL_PERCENT)
  }

  /**
   * Build message content based on message type.
   */
  @Builder
  buildMessageContent() {
    if (this.message.messageType === 'TEXT') {
      this.buildTextMessage();
    } else if (this.message.messageType === 'IMAGE') {
      this.buildImageMessage();
    } else if (this.message.messageType === 'FILE') {
      this.buildFileMessage();
    }
  }

  /**
   * Build text message.
   */
  @Builder
  buildTextMessage() {
    Text(this.message.content)
      .fontSize(14)
      .fontColor(this.message.isSelf ? $r('sys.color.ohos_id_color_foreground') :
        $r('sys.color.ohos_id_color_foreground'))
      .padding(ChatConstants.MESSAGE_PADDING)
      .borderRadius(ChatConstants.MESSAGE_BORDER_RADIUS)
      .maxWidth(ChatConstants.MESSAGE_MAX_WIDTH)
      .backgroundColor(this.message.isSelf ? $r('app.color.chat_self_message_bg') :
        $r('app.color.chat_other_message_bg'))
  }

  /**
   * Build image message.
   */
  @Builder
  buildImageMessage() {
    Image(this.message.content)
      .width(ChatConstants.IMAGE_THUMB_WIDTH)
      .height(ChatConstants.IMAGE_THUMB_HEIGHT)
      .borderRadius(ChatConstants.MESSAGE_BORDER_RADIUS)
      .objectFit(ImageFit.Cover)
      .onClick(() => {
        // TODO: Open image preview
      })
  }

  /**
   * Build file message.
   */
  @Builder
  buildFileMessage() {
    Column() {
      Row() {
        Image($r('sys.media.ohos_ic_public_file'))
          .width(32)
          .height(32)
          .margin({ right: 8 })

        Text(this.getFileName(this.message.content))
          .fontSize(14)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }

      Text(this.message.content)
        .fontSize(10)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .margin({ top: 4 })
    }
    .padding(ChatConstants.MESSAGE_PADDING)
    .borderRadius(ChatConstants.MESSAGE_BORDER_RADIUS)
    .maxWidth(ChatConstants.MESSAGE_MAX_WIDTH)
    .backgroundColor(this.message.isSelf ? $r('app.color.chat_self_message_bg') :
      $r('app.color.chat_other_message_bg'))
  }

  /**
   * Format message time.
   */
  private formatTime(time: string): string {
    if (!time) {
      return '';
    }

    try {
      const date: Date = new Date(time);
      const hours: number = date.getHours();
      const minutes: number = date.getMinutes();
      return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}`;
    } catch (error) {
      Logger.error(TAG, 'Format time failed: ' + JSON.stringify(error));
      return '';
    }
  }

  /**
   * Get file name from URI.
   */
  private getFileName(uri: string): string {
    if (!uri) {
      return 'Unknown File';
    }

    try {
      const parts: string[] = uri.split('/');
      return parts[parts.length - 1] || 'Unknown File';
    } catch (error) {
      Logger.error(TAG, 'Get file name failed: ' + JSON.stringify(error));
      return 'Unknown File';
    }
  }
}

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

import { ChatConversation } from '../model/ChatConversation';
import { ChatConstants } from '../constants/ChatConstants';

const TAG = '[ChatConversationItem]';

/**
 * Chat conversation list item component.
 */
@Component
@Reusable
export struct ChatConversationItem {
  @ObjectLink conversation: ChatConversation;
  onItemClick?: (conversation: ChatConversation) => void;

  build() {
    Row() {
      // User avatar
      this.buildAvatar()

      // Conversation info
      this.buildConversationInfo()

      // Time and unread count
      this.buildRightInfo()
    }
    .width(ChatConstants.FULL_PERCENT)
    .height(ChatConstants.LIST_ITEM_HEIGHT)
    .padding({
      left: 16,
      right: 16
    })
    .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
    .borderRadius(8)
    .onClick(() => {
      if (this.onItemClick) {
        this.onItemClick(this.conversation);
      }
    })
  }

  /**
   * Build user avatar.
   */
  @Builder
  buildAvatar() {
    Image(this.conversation.targetUserAvatar || $r('app.media.icon'))
      .width(ChatConstants.AVATAR_SIZE)
      .height(ChatConstants.AVATAR_SIZE)
      .borderRadius(ChatConstants.AVATAR_SIZE / 2)
      .objectFit(ImageFit.Cover)
      .margin({ right: 12 })
  }

  /**
   * Build conversation info.
   */
  @Builder
  buildConversationInfo() {
    Column() {
      // User name
      Text(this.conversation.targetUserName)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('sys.color.ohos_id_color_foreground'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      // Last message
      Row() {
        this.buildMessageTypeIcon()
        Text(this.conversation.lastMessage)
          .fontSize(14)
          .fontColor($r('sys.color.ohos_id_color_text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
  }

  /**
   * Build message type icon.
   */
  @Builder
  buildMessageTypeIcon() {
    if (this.conversation.lastMessageType === 'IMAGE') {
      Image($r('sys.media.ohos_ic_public_image'))
        .width(16)
        .height(16)
        .margin({ right: 4 })
        .fillColor($r('sys.color.ohos_id_color_text_secondary'))
    } else if (this.conversation.lastMessageType === 'FILE') {
      Image($r('sys.media.ohos_ic_public_file'))
        .width(16)
        .height(16)
        .margin({ right: 4 })
        .fillColor($r('sys.color.ohos_id_color_text_secondary'))
    }
  }

  /**
   * Build right info (time and unread count).
   */
  @Builder
  buildRightInfo() {
    Column() {
      // Message time
      Text(this.formatTime(this.conversation.lastMessageTime))
        .fontSize(12)
        .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
        .margin({ bottom: 4 })

      // Unread count
      if (this.conversation.unreadCount > 0) {
        Text(this.formatUnreadCount(this.conversation.unreadCount))
          .fontSize(10)
          .fontColor($r('sys.color.ohos_id_color_foreground_contrary'))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(10)
          .backgroundColor($r('sys.color.ohos_id_color_primary'))
      }
    }
    .alignItems(HorizontalAlign.End)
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
      const now: Date = new Date();
      const diffDays: number = Math.floor((now.getTime() - date.getTime()) / (1000 * 60 * 60 * 24));

      if (diffDays === 0) {
        // Today - show time only
        const hours: number = date.getHours();
        const minutes: number = date.getMinutes();
        return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}`;
      } else if (diffDays === 1) {
        // Yesterday
        return 'Yesterday';
      } else if (diffDays < 7) {
        // Within a week - show weekday
        const weekdays: string[] = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
        return weekdays[date.getDay()];
      } else {
        // More than a week - show date
        const month: number = date.getMonth() + 1;
        const day: number = date.getDate();
        return `${month}/${day}`;
      }
    } catch (error) {
      Logger.error(TAG, 'Format time failed: ' + JSON.stringify(error));
      return '';
    }
  }

  /**
   * Format unread count.
   */
  private formatUnreadCount(count: number): string {
    if (count > 99) {
      return '99+';
    }
    return count.toString();
  }
}

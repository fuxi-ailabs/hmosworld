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

import { MessageType } from './MessageType';

/**
 * Chat conversation entity class.
 */
@Observed
export class ChatConversation {
  id: string = '';
  userId: string = '';
  targetUserId: string = '';
  targetUserName: string = '';
  targetUserAvatar: string = '';
  lastMessage: string = '';
  lastMessageType: MessageType = MessageType.TEXT;
  lastMessageTime: string = '';
  unreadCount: number = 0;

  constructor(conversation?: Partial<ChatConversation>) {
    if (conversation) {
      this.id = conversation.id || '';
      this.userId = conversation.userId || '';
      this.targetUserId = conversation.targetUserId || '';
      this.targetUserName = conversation.targetUserName || '';
      this.targetUserAvatar = conversation.targetUserAvatar || '';
      this.lastMessage = conversation.lastMessage || '';
      this.lastMessageType = conversation.lastMessageType || MessageType.TEXT;
      this.lastMessageTime = conversation.lastMessageTime || '';
      this.unreadCount = conversation.unreadCount || 0;
    }
  }
}

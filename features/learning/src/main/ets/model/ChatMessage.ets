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
 * Chat message entity class.
 */
@Observed
export class ChatMessage {
  id: string = '';
  conversationId: string = '';
  senderId: string = '';
  receiverId: string = '';
  content: string = '';
  messageType: MessageType = MessageType.TEXT;
  sendTime: string = '';
  isRead: boolean = false;
  isSelf: boolean = false;

  constructor(message?: Partial<ChatMessage>) {
    if (message) {
      this.id = message.id || '';
      this.conversationId = message.conversationId || '';
      this.senderId = message.senderId || '';
      this.receiverId = message.receiverId || '';
      this.content = message.content || '';
      this.messageType = message.messageType || MessageType.TEXT;
      this.sendTime = message.sendTime || '';
      this.isRead = message.isRead || false;
      this.isSelf = message.isSelf || false;
    }
  }
}

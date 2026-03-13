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

import { ChatMessage } from './ChatMessage';
import { ChatConversation } from './ChatConversation';
import { ChatNetFunc } from '../service/ChatNetFunc';
import { ObservedArray, Logger } from '@ohos/utils';

const TAG = '[ChatModel]';

/**
 * Chat business model singleton.
 */
export class ChatModel {
  private static readonly INSTANCE: ChatModel = new ChatModel();
  private chatNetFunc: ChatNetFunc = new ChatNetFunc();
  conversationList: ObservedArray<ChatConversation> = new ObservedArray<ChatConversation>();
  currentMessages: ObservedArray<ChatMessage> = new ObservedArray<ChatMessage>();

  private constructor() {
  }

  public static getInstance(): ChatModel {
    return ChatModel.INSTANCE;
  }

  /**
   * Initialize chat model and load conversation list.
   */
  public async init(): Promise<void> {
    await this.getConversations();
  }

  /**
   * Get conversation list.
   */
  public async getConversations(): Promise<void> {
    const userId: string = AppStorage.get<string>('userId') as string;
    if (!userId) {
      return;
    }

    try {
      const conversations: ChatConversation[] = await this.chatNetFunc.getConversations(userId);
      this.conversationList = new ObservedArray<ChatConversation>(conversations);
    } catch (error) {
      Logger.error(TAG, 'Get conversations failed: ' + JSON.stringify(error));
    }
  }

  /**
   * Get messages for a specific conversation.
   */
  public async getMessages(conversationId: string): Promise<void> {
    try {
      const messages: ChatMessage[] = await this.chatNetFunc.getMessages(conversationId);
      this.currentMessages = new ObservedArray<ChatMessage>(messages);
    } catch (error) {
      Logger.error(TAG, 'Get messages failed: ' + JSON.stringify(error));
    }
  }

  /**
   * Send a message.
   */
  public async sendMessage(conversationId: string, content: string, messageType: string, fileUri?: string):
    Promise<ChatMessage | null> {
    const userId: string = AppStorage.get<string>('userId') as string;
    if (!userId) {
      Logger.error(TAG, 'User ID not found');
      return null;
    }

    try {
      const message: ChatMessage = await this.chatNetFunc.sendMessage(
        conversationId,
        userId,
        content,
        messageType,
        fileUri
      );
      return message;
    } catch (error) {
      Logger.error(TAG, 'Send message failed: ' + JSON.stringify(error));
      return null;
    }
  }

  /**
   * Receive a new message.
   */
  public receiveMessage(message: ChatMessage): void {
    this.currentMessages = new ObservedArray<ChatMessage>([...this.currentMessages, message]);

    // Update conversation list
    const conversation: ChatConversation | undefined = this.conversationList.find(
      (conv: ChatConversation) => conv.id === message.conversationId
    );
    if (conversation) {
      conversation.lastMessage = message.content;
      conversation.lastMessageType = message.messageType;
      conversation.lastMessageTime = message.sendTime;
      if (!message.isSelf) {
        conversation.unreadCount++;
      }
    }
  }

  /**
   * Mark messages as read.
   */
  public async markAsRead(conversationId: string): Promise<void> {
    try {
      await this.chatNetFunc.markAsRead(conversationId);

      // Update local unread count
      const conversation: ChatConversation | undefined = this.conversationList.find(
        (conv: ChatConversation) => conv.id === conversationId
      );
      if (conversation) {
        conversation.unreadCount = 0;
      }
    } catch (error) {
      Logger.error(TAG, 'Mark as read failed: ' + JSON.stringify(error));
    }
  }

  /**
   * Get conversation by ID.
   */
  public getConversationById(conversationId: string): ChatConversation | undefined {
    return this.conversationList.find((conv: ChatConversation) => conv.id === conversationId);
  }

  /**
   * Clear current messages.
   */
  public clearCurrentMessages(): void {
    this.currentMessages = new ObservedArray<ChatMessage>();
  }
}

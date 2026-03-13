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
import { http } from '@kit.NetworkKit';
import { Logger } from '@ohos/utils';
import { ChatMessage } from '../model/ChatMessage';
import { ChatConversation } from '../model/ChatConversation';
import { ChatConstants } from '../constants/ChatConstants';
import { ChatTrigger } from './ChatTrigger';
import { GetConversationsParams, GetMessagesParams, SendMessageParams, MarkAsReadParams }
  from './ChatParams';

const TAG = '[ChatNetFunc]';

export interface ApiResponse<T> {
  code: number;
  message: string;
  data: T;
}

/**
 * Chat network service class.
 */
export class ChatNetFunc {
  /**
   * Get conversation list.
   */
  public getConversations(userId: string): Promise<ChatConversation[]> {
    const params: GetConversationsParams = {
      userId: userId
    };
    return new Promise((resolve: (list: ChatConversation[]) => void, reject: (error: BusinessError) => void) => {
      Request.call(ChatTrigger.GET_CONVERSATIONS, params)
        .then((result: Object) => {
          Logger.info(TAG, 'getConversations success: ' + JSON.stringify(result));
          const response = result as ApiResponse<ChatConversation[]>;
          if (response && response.code === 0) {
            resolve(response.data);
          } else {
            reject(new BusinessError(response ? response.code : -1, response ? response.message : 'Unknown error'));
          }
        })
        .catch((error: BusinessError) => {
          Logger.error(TAG, 'getConversations error: ' + JSON.stringify(error));
          reject(error);
        });
    });
  }

  /**
   * Get messages for a conversation.
   */
  public getMessages(conversationId: string): Promise<ChatMessage[]> {
    const params: GetMessagesParams = {
      conversationId: conversationId,
      pageNum: 1,
      pageSize: ChatConstants.DEFAULT_PAGE_SIZE
    };
    return new Promise((resolve: (list: ChatMessage[]) => void, reject: (error: BusinessError) => void) => {
      Request.call(ChatTrigger.GET_MESSAGES, params)
        .then((result: Object) => {
          Logger.info(TAG, 'getMessages success: ' + JSON.stringify(result));
          const response = result as ApiResponse<ChatMessage[]>;
          if (response && response.code === 0) {
            resolve(response.data);
          } else {
            reject(new BusinessError(response ? response.code : -1, response ? response.message : 'Unknown error'));
          }
        })
        .catch((error: BusinessError) => {
          Logger.error(TAG, 'getMessages error: ' + JSON.stringify(error));
          reject(error);
        });
    });
  }

  /**
   * Send a message.
   */
  public sendMessage(
    conversationId: string,
    senderId: string,
    content: string,
    messageType: string,
    fileUri?: string
  ): Promise<ChatMessage> {
    const params: SendMessageParams = {
      conversationId: conversationId,
      senderId: senderId,
      content: content,
      messageType: messageType,
      fileUri: fileUri
    };
    return new Promise((resolve: (message: ChatMessage) => void, reject: (error: BusinessError) => void) => {
      Request.call(ChatTrigger.SEND_MESSAGE, params)
        .then((result: Object) => {
          Logger.info(TAG, 'sendMessage success: ' + JSON.stringify(result));
          const response = result as ApiResponse<ChatMessage>;
          if (response && response.code === 0) {
            resolve(response.data);
          } else {
            reject(new BusinessError(response ? response.code : -1, response ? response.message : 'Unknown error'));
          }
        })
        .catch((error: BusinessError) => {
          Logger.error(TAG, 'sendMessage error: ' + JSON.stringify(error));
          reject(error);
        });
    });
  }

  /**
   * Mark messages as read.
   */
  public markAsRead(conversationId: string): Promise<void> {
    const userId: string = AppStorage.get<string>('userId') as string;
    const params: MarkAsReadParams = {
      conversationId: conversationId,
      userId: userId
    };
    return new Promise((resolve: () => void, reject: (error: BusinessError) => void) => {
      Request.call(ChatTrigger.MARK_AS_READ, params)
        .then(() => {
          Logger.info(TAG, 'markAsRead success');
          resolve();
        })
        .catch((error: BusinessError) => {
          Logger.error(TAG, 'markAsRead error: ' + JSON.stringify(error));
          reject(error);
        });
    });
  }
}

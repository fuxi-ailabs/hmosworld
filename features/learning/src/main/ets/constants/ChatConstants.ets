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

/**
 * Chat constants configuration.
 */
export class ChatConstants {
  public static readonly FULL_PERCENT: string = '100%';
  public static readonly HALF_PERCENT: string = '50%';

  // Message type constants
  public static readonly MESSAGE_TYPE_TEXT: string = 'TEXT';
  public static readonly MESSAGE_TYPE_IMAGE: string = 'IMAGE';
  public static readonly MESSAGE_TYPE_FILE: string = 'FILE';

  // Pagination configuration
  public static readonly DEFAULT_PAGE_SIZE: number = 20;
  public static readonly MAX_PAGE_SIZE: number = 100;

  // UI constants
  public static readonly AVATAR_SIZE: number = 48;
  public static readonly MESSAGE_MAX_WIDTH: number = 280;
  public static readonly MESSAGE_MIN_WIDTH: number = 60;
  public static readonly MESSAGE_PADDING: number = 12;
  public static readonly MESSAGE_BORDER_RADIUS: number = 12;
  public static readonly LIST_ITEM_HEIGHT: number = 72;
  public static readonly LIST_SPACE: number = 8;

  // Image size constants
  public static readonly IMAGE_THUMB_WIDTH: number = 120;
  public static readonly IMAGE_THUMB_HEIGHT: number = 120;
  public static readonly IMAGE_MAX_SIZE: number = 10 * 1024 * 1024; // 10MB

  // File size constants
  public static readonly FILE_MAX_SIZE: number = 50 * 1024 * 1024; // 50MB

  // Time format constants
  public static readonly TIME_FORMAT_SHORT: string = 'HH:mm';
  public static readonly TIME_FORMAT_LONG: string = 'yyyy-MM-dd HH:mm';
}

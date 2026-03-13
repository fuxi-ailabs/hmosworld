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
import { document } from '@kit.ArkTS';
import { picker } from '@kit.CoreFileKit';
import { Logger } from '@ohos/utils';
import { ChatConstants } from '../constants/ChatConstants';

const TAG = '[ChatInputView]';

/**
 * Chat input view component.
 */
@Component
export struct ChatInputView {
  @Link inputText: string;
  onSendMessage?: (text: string, type: string, fileUri?: string) => void;

  @State isSending: boolean = false;

  build() {
    Row() {
      // File button
      this.buildActionButton($r('sys.media.ohos_ic_public_file'), () => {
        this.selectFile();
      })

      // Image button
      this.buildActionButton($r('sys.media.ohos_ic_public_image'), () => {
        this.selectImage();
      })

      // Text input
      TextInput({ placeholder: $r('app.string.chat_input_placeholder'), text: this.inputText })
        .layoutWeight(1)
        .height(40)
        .margin({ left: 8, right: 8 })
        .backgroundColor($r('sys.color.ohos_id_color_sub_background'))
        .borderRadius(20)
        .type(InputType.Normal)
        .onChange((value: string) => {
          this.inputText = value;
        })

      // Send button
      Button($r('app.string.chat_send'))
        .enabled(this.inputText.trim().length > 0 && !this.isSending)
        .width(60)
        .height(36)
        .fontSize(14)
        .borderRadius(18)
        .backgroundColor($r('sys.color.ohos_id_color_primary'))
        .onClick(() => {
          this.sendMessage();
        })
    }
    .width(ChatConstants.FULL_PERCENT)
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor($r('sys.color.ohos_id_color_foreground'))
  }

  /**
   * Build action button.
   */
  @Builder
  buildActionButton(icon: Resource, action: () => void) {
    Button(icon)
      .width(36)
      .height(36)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        action();
      })
  }

  /**
   * Send text message.
   */
  private sendMessage(): void {
    if (this.isSending) {
      return;
    }

    const text: string = this.inputText.trim();
    if (text.length === 0) {
      return;
    }

    if (this.onSendMessage) {
      this.isSending = true;
      this.onSendMessage(text, 'TEXT');
      this.inputText = '';
      this.isSending = false;
    }
  }

  /**
   * Select file from device.
   */
  private async selectFile(): Promise<void> {
    try {
      const documentPicker = new document.DocumentViewPicker();
      const result = await documentPicker.select();

      if (result && result.length > 0) {
        const fileUri: string = result[0];
        Logger.info(TAG, 'Selected file: ' + fileUri);

        if (this.onSendMessage) {
          const fileName: string = this.getFileName(fileUri);
          this.onSendMessage(fileName, 'FILE', fileUri);
        }
      }
    } catch (error) {
      Logger.error(TAG, 'Select file failed: ' + JSON.stringify(error));
    }
  }

  /**
   * Select image from gallery.
   */
  private async selectImage(): Promise<void> {
    try {
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      const photoPicker = new picker.PhotoViewPicker();
      const photoPickerResult = await photoPicker.select(photoSelectOptions);

      if (photoPickerResult && photoPickerResult.photoUris && photoPickerResult.photoUris.length > 0) {
        const imageUri: string = photoPickerResult.photoUris[0];
        Logger.info(TAG, 'Selected image: ' + imageUri);

        if (this.onSendMessage) {
          this.onSendMessage(imageUri, 'IMAGE', imageUri);
        }
      }
    } catch (error) {
      Logger.error(TAG, 'Select image failed: ' + JSON.stringify(error));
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

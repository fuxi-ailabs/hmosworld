/*
 * Copyright (c) 2023 Huawei Device Co., Ltd.
 * Licensed under the Apache License,Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { display } from '@kit.ArkUI';
import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { image } from '@kit.ImageKit';
import { ConferenceView } from '@ohos/conference';
import { AudioPlayerService, AudioPlayerStatus } from '@ohos/audioplayer';
import { MapView } from '@ohos/challenge';
import { DiscoverView } from '@ohos/discover';
import { LearningView } from '@ohos/learning';
import {
  BreakpointSystem,
  BreakpointTypeEnum,
  ContinueModel,
  DarkModeUtil,
  FileUtil,
  GlobalContext,
  Logger,
  ResourcesType,
  TimePickerUtil,
  WebUtil,
  WindowUtil
} from '@ohos/utils';
import { LearningResource, MineView, ProfileConstants, UserData, UserModel } from '@ohos/mine';
import { AppConstants } from '../constants/AppConstants';
import { CustomTabBar } from '../components/CustomTabBar';
import { TabBarType } from '../model/TabBarModel';

const TAG = '[MainPage]';
const context = (getContext(this) as common.UIAbilityContext);

@Entry
@Component
struct MainPage {
  @State currentIndex: TabBarType = TabBarType.DISCOVER;
  @State webViewController?: WebviewController = undefined;
  @State learnedId: string = '';
  @StorageLink('currentBreakpoint') currentBreakpoint: string = BreakpointTypeEnum.MD;
  private breakpointSystem: BreakpointSystem = new BreakpointSystem();
  @Provide('appPathStack') appPathStack: NavPathStack = new NavPathStack();
  @Provide('minePathStack') minePathStack: new NavPathStack();
  @Provide('discoverPathStack') discoverPathStack: new NavPathStack();
  @Provide('settingPathStack') settingPathStack: new NavPathStack();
  @State timePicker: TimePickerUtil = TimePickerUtil.now();
  @State showTimePicker: boolean = false;
  @State currentTimePicker: TimePickerUtil = TimePickerUtil.now();
  private timeIntervalId: number = 0;

  aboutToAppear() {
    this.timePicker = TimePickerUtil.now();
    this.currentTimePicker = TimePickerUtil.now();
    // 启动实时时钟定时器
    this.timeIntervalId = setInterval(() => {
      this.currentTimePicker = TimePickerUtil.now();
    }, 1000);
    WebUtil.createNWeb(WebUtil.WebUrls.ACTIVITY_URL, this.getUIContext());
    WebUtil.createNWeb(WebUtil.WebUrls.CHALLENGE_URL, this.getUIContext());
    this.breakpointSystem.register();
    try {
      if (canIUse('SystemCapability.Window.SessionManager')) {
        if (display.isFoldable()) {
          this.changeOrientation(display.getFoldStatus());
          display.on('foldStatusChange', (status: display.FoldStatus) => {
            this.changeOrientation(status);
          });
        }
      }
    } catch (exception) {
      Logger.error(TAG, 'Is not fold able device error: ' + JSON.stringify(exception));
    }
    WindowUtil.setMissionContinueActive(context, true);

    if (ContinueModel.getInstance().isContinue) {
      let userData: UserData = ContinueModel.getInstance().data.userData as UserData;
      this.currentIndex = ContinueModel.getInstance().data.mainTabIndex as number;
      UserModel.getInstance().saveDistributedUserData(userData);
    }
    this.createProfile()
  }

  async createProfile() {
    let isDisProfileAccess = fileIo.accessSync(ProfileConstants.DISTRIBUTED_PROFILE_PATH);
    Logger.info(TAG, 'isDisProfileAccess:' + isDisProfileAccess);
    if (isDisProfileAccess) {
      FileUtil.copyFile(ProfileConstants.DISTRIBUTED_PROFILE_PATH, ProfileConstants.LOCAL_PROFILE_PATH)
    }
    let isLocalProfileAccess = fileIo.accessSync(ProfileConstants.LOCAL_PROFILE_PATH);
    Logger.info(TAG, 'isLocalProfileAccess:' + isLocalProfileAccess);
    if (isLocalProfileAccess) {
      let imageSource: image.ImageSource = image.createImageSource(ProfileConstants.LOCAL_PROFILE_PATH);
      imageSource.createPixelMap((err, pixelMap) => {
        if (!err) {
          AppStorage.setOrCreate('profilePixelMap', pixelMap);
        }
        Logger.error(TAG, `LOCAL_PROFILE_PATH : ${JSON.stringify(err)}`);
      });
    }
  }

  changeOrientation(status: display.FoldStatus) {
    if (status !== display.FoldStatus.FOLD_STATUS_FOLDED) {
      AppStorage.setOrCreate('foldExpanded', true);
      WindowUtil.setMainWindowRestricted(getContext(this));
    } else {
      AppStorage.setOrCreate('foldExpanded', false);
      WindowUtil.setMainWindowPortrait(getContext(this));
    }
  }

  aboutToDisappear() {
    // 清除实时时钟定时器
    clearInterval(this.timeIntervalId);
    this.breakpointSystem.unregister();
    try {
      display.off('foldStatusChange');
      display.off('change');
    } catch (exception) {
      Logger.error(TAG, 'Failed to unregister callback. Code: ' + JSON.stringify(exception));
    }
    WindowUtil.setMissionContinueActive(context, false);
  }

  onPageShow() {
    DarkModeUtil.getInstance().checkDarkModeSetting();
    let jumpArticleId: string = GlobalContext.getContext().getObject('articleId') as string;
    if (jumpArticleId) {
      GlobalContext.getContext().deleteObject('articleId');
      let article: LearningResource = new LearningResource();
      article.id = jumpArticleId;
      article.webUrl = GlobalContext.getContext().getObject('webUrl') as string;
      article.type = GlobalContext.getContext().getObject('type') as ResourcesType;
      this.appPathStack.pushPathByName('DiscoverArticleDetail',
        new Object({
          articleDetail: article,
          onDestinationBack: () => {
            this.appPathStack.pop();
            return false;
          }
        }));
    }
    if (this.currentIndex === TabBarType.MINE) {
      WindowUtil.updateStatusBarColor(getContext(this), true);
    } else {
      WindowUtil.updateStatusBarColor(getContext(this),
        AppStorage.get('currentColorMode') === ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    }
    Logger.info(TAG, 'onPageShow');
    if (AppStorage.get<boolean>('getHomeResource')) {
      this.currentIndex = TabBarType.DISCOVER;
    }
  }

  onBackPress(): boolean | void {
    if (this.currentIndex === TabBarType.ACTIVITY) {
      let webview = WebUtil.getController(WebUtil.WebUrls.ACTIVITY_URL);
      if (webview?.accessBackward()) {
        webview.backward();
      }
      return true;
    }
  }

  showDatePickerDialog(): void {
    this.showTimePicker = true;
  }

  onDateSelected(selectedDate: Date): void {
    this.timePicker.setDate(selectedDate);
  }

  build() {
    Navigation(this.appPathStack) {
      Stack() {
        // 添加实时时钟显示区域
        Column() {
          // 时钟显示区域
          Column() {
            // 数字时钟
            Text(this.currentTimePicker.getFormattedTime())
              .fontSize(48)
              .fontColor($r('sys.color.ohos_id_color_text_primary'))
              .fontWeight(FontWeight.Bold)
            
            // 公历日期
            Text(this.currentTimePicker.getFormattedDate())
              .fontSize(18)
              .fontColor($r('sys.color.ohos_id_color_text_secondary'))
              .margin({ top: 8 })
            
            // 农历日期
            Text(this.currentTimePicker.getFormattedLunarDate())
              .fontSize(16)
              .fontColor($r('sys.color.ohos_id_color_text_secondary'))
              .margin({ top: 4 })
            
            // 星期
            Text(this.currentTimePicker.getWeekdayName())
              .fontSize(14)
              .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
              .margin({ top: 4 })
          }
          .width('100%')
          .padding(20)
          .justifyContent(FlexAlign.Center)
          
          // 将原有的内容放在下方
          Flex({
            direction: this.currentBreakpoint === BreakpointTypeEnum.LG ? FlexDirection.RowReverse : FlexDirection.Column,
          }) {
            Tabs({ index: this.currentIndex }) {
              TabContent() {
                DiscoverView()
              }

              TabContent() {
                LearningView({ learnedId: $learnedId })
              }

              TabContent() {
                if (canIUse('SystemCapability.Map.Core')) {
                  MapView()
                }
              }

              TabContent() {
                ConferenceView()
              }

              TabContent() {
                MineView()
              }
            }
            .layoutWeight(1)
            .barHeight(0)
            .scrollable(false)
            .onChange((index) => {
              this.currentIndex = index;
              ContinueModel.getInstance().data.mainTabIndex = index;

              if (AppStorage.get('audioPlayerStatus') !== AudioPlayerStatus.IDLE) {
                AudioPlayerService.getInstance().stop().then(() => {
                  AudioPlayerService.destroy();
                });
              }
            })

            CustomTabBar({ currentIndex: $currentIndex })
          }
        }
        .width(AppConstants.FULL_PERCENT)
        .height(AppConstants.FULL_PERCENT)
        .backgroundColor((this.currentBreakpoint === BreakpointTypeEnum.LG && this.currentIndex === TabBarType.MINE) ?
        $r('app.color.clear_color') : $r('sys.color.ohos_id_color_sub_background'))
      }
    }
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }
}
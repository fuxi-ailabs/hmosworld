/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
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

import { i18n } from '@kit.LocalizationKit';
import Logger from './Logger';

const TAG = '[TimePickerUtil]';

/**
 * TimePicker Utility Class
 * Encapsulates time information including Gregorian calendar, Lunar calendar [待验证], and time details.
 * Provides convenient methods like getYear(), getMonth(), etc.
 */
export class TimePickerUtil {
  private selectedDate: Date = new Date();

  /**
   * Constructor - initializes with current date
   */
  constructor(date?: Date) {
    if (date) {
      this.selectedDate = date;
    }
  }

  /**
   * Sets the selected date
   * @param date The date to set
   */
  setDate(date: Date): void {
    this.selectedDate = date;
  }

  /**
   * Gets the selected date
   * @returns The current Date object
   */
  getDate(): Date {
    return this.selectedDate;
  }

  /**
   * Gets the year (Gregorian calendar)
   * @returns Year (e.g., 2025)
   */
  getYear(): number {
    return this.selectedDate.getFullYear();
  }

  /**
   * Gets the month (Gregorian calendar, 1-12)
   * @returns Month (1 = January, 12 = December)
   */
  getMonth(): number {
    return this.selectedDate.getMonth() + 1;
  }

  /**
   * Gets the day (Gregorian calendar, 1-31)
   * @returns Day of the month
   */
  getDay(): number {
    return this.selectedDate.getDate();
  }

  /**
   * Gets the weekday (Gregorian calendar)
   * @returns Weekday (0 = Sunday, 1 = Monday, ..., 6 = Saturday)
   */
  getWeekday(): number {
    return this.selectedDate.getDay();
  }

  /**
   * Gets the weekday name (localized)
   * @returns Weekday name (e.g., "星期一", "Monday")
   */
  getWeekdayName(): string {
    const weekday = this.getWeekday();
    try {
      const dateFormat = new i18n.DateTimeFormat('zh-CN', { weekday: 'long' });
      return dateFormat.format(this.selectedDate);
    } catch (error) {
      Logger.warn(TAG, 'Failed to get weekday name: ' + JSON.stringify(error));
      const weekdays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
      return weekdays[weekday];
    }
  }

  /**
   * Gets the hour (0-23)
   * @returns Hour of the day
   */
  getHour(): number {
    return this.selectedDate.getHours();
  }

  /**
   * Gets the minute (0-59)
   * @returns Minute of the hour
   */
  getMinute(): number {
    return this.selectedDate.getMinutes();
  }

  /**
   * Gets the second (0-59)
   * @returns Second of the minute
   */
  getSecond(): number {
    return this.selectedDate.getSeconds();
  }

  /**
   * Gets formatted date string (Gregorian calendar)
   * @returns Formatted date string (e.g., "2025年03月13日")
   */
  getFormattedDate(): string {
    try {
      const dateFormat = new i18n.DateTimeFormat('zh-CN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
      });
      return dateFormat.format(this.selectedDate);
    } catch (error) {
      Logger.warn(TAG, 'Failed to format date: ' + JSON.stringify(error));
      return `${this.getYear()}年${String(this.getMonth()).padStart(2, '0')}月${String(this.getDay()).padStart(2, '0')}日`;
    }
  }

  /**
   * Gets formatted time string
   * @returns Formatted time string (e.g., "14:30:45")
   */
  getFormattedTime(): string {
    return `${String(this.getHour()).padStart(2, '0')}:${String(this.getMinute()).padStart(2, '0')}:${String(this.getSecond()).padStart(2, '0')}`;
  }

  /**
   * Gets formatted date and time string
   * @returns Formatted date and time string (e.g., "2025年03月13日 14:30:45")
   */
  getFormattedDateTime(): string {
    return `${this.getFormattedDate()} ${this.getFormattedTime()}`;
  }

  /**
   * Gets Lunar calendar year [待验证]
   * Note: HarmonyOS may not provide native Lunar calendar support.
   * This is a placeholder method that may require third-party library or custom algorithm.
   * @returns Lunar calendar year (e.g., "乙巳")
   */
  getLunarYear(): string {
    // [待验证] Verify if HarmonyOS provides native Lunar calendar support
    // If not, consider using a third-party library like 'lunar-javascript'
    Logger.warn(TAG, 'Lunar calendar support is not verified yet');
    return this.getLunarYearByAlgorithm();
  }

  /**
   * Gets Lunar calendar month [待验证]
   * @returns Lunar calendar month (e.g., "二月", "闰二月")
   */
  getLunarMonth(): string {
    // [待验证] Verify if HarmonyOS provides native Lunar calendar support
    Logger.warn(TAG, 'Lunar calendar support is not verified yet');
    return this.getLunarMonthByAlgorithm();
  }

  /**
   * Gets Lunar calendar day [待验证]
   * @returns Lunar calendar day (e.g., "初五", "十五")
   */
  getLunarDay(): string {
    // [待验证] Verify if HarmonyOS provides native Lunar calendar support
    Logger.warn(TAG, 'Lunar calendar support is not verified yet');
    return this.getLunarDayByAlgorithm();
  }

  /**
   * Gets formatted Lunar calendar date [待验证]
   * @returns Formatted Lunar date (e.g., "乙巳年二月十四")
   */
  getFormattedLunarDate(): string {
    return `${this.getLunarYear()}年${this.getLunarMonth()}${this.getLunarDay()}`;
  }

  /**
   * Calculates Lunar year using algorithm [待验证]
   * @private
   */
  private getLunarYearByAlgorithm(): string {
    // Simplified algorithm placeholder
    // In production, use a proper Lunar calendar library
    const lunarAnimals = ['鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'];
    const offset = this.getYear() - 1900;
    const animalIndex = offset % 12;
    const heavenlyStems = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
    const earthlyBranches = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
    const stemIndex = (offset - 3) % 10;
    const branchIndex = (offset - 3) % 12;
    return heavenlyStems[stemIndex >= 0 ? stemIndex : stemIndex + 10] +
      earthlyBranches[branchIndex >= 0 ? branchIndex : branchIndex + 12];
  }

  /**
   * Calculates Lunar month using algorithm [待验证]
   * @private
   */
  private getLunarMonthByAlgorithm(): string {
    // Simplified algorithm placeholder
    // In production, use a proper Lunar calendar library
    const lunarMonths = ['正', '二', '三', '四', '五', '六', '七', '八', '九', '十', '冬', '腊'];
    const monthIndex = (this.getMonth() - 1 + Math.floor(this.getDay() / 30)) % 12;
    return lunarMonths[monthIndex] + '月';
  }

  /**
   * Calculates Lunar day using algorithm [待验证]
   * @private
   */
  private getLunarDayByAlgorithm(): string {
    // Simplified algorithm placeholder
    // In production, use a proper Lunar calendar library
    const day = this.getDay();
    if (day <= 10) {
      return '初' + ['一', '二', '三', '四', '五', '六', '七', '八', '九', '十'][day - 1];
    } else if (day < 20) {
      return '十' + (day === 10 ? '' : ['一', '二', '三', '四', '五', '六', '七', '八', '九'][day - 11]);
    } else if (day === 20) {
      return '二十';
    } else if (day < 30) {
      return '廿' + ['一', '二', '三', '四', '五', '六', '七', '八', '九'][day - 21];
    } else {
      return '三十';
    }
  }

  /**
   * Checks if the current month is a leap month in Lunar calendar [待验证]
   * @returns true if it's a leap month, false otherwise
   */
  isLunarLeapMonth(): boolean {
    // [待验证] Verify if HarmonyOS provides native Lunar calendar support
    Logger.warn(TAG, 'Lunar calendar support is not verified yet');
    return false;
  }

  /**
   * Creates a TimePickerUtil instance with current date
   * @returns TimePickerUtil instance
   */
  static now(): TimePickerUtil {
    return new TimePickerUtil(new Date());
  }

  /**
   * Creates a TimePickerUtil instance from a timestamp
   * @param timestamp Unix timestamp in milliseconds
   * @returns TimePickerUtil instance
   */
  static fromTimestamp(timestamp: number): TimePickerUtil {
    return new TimePickerUtil(new Date(timestamp));
  }

  /**
   * Creates a TimePickerUtil instance from year, month, day, hour, minute, second
   * @param year Year (e.g., 2025)
   * @param month Month (1-12)
   * @param day Day (1-31)
   * @param hour Hour (0-23), default 0
   * @param minute Minute (0-59), default 0
   * @param second Second (0-59), default 0
   * @returns TimePickerUtil instance
   */
  static fromParts(
    year: number,
    month: number,
    day: number,
    hour: number = 0,
    minute: number = 0,
    second: number = 0
  ): TimePickerUtil {
    return new TimePickerUtil(new Date(year, month - 1, day, hour, minute, second));
  }
}

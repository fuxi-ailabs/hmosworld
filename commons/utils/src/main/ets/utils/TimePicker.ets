/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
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

import { default as Logger } from './Logger';

const TAG = '[TimePicker]';

class LunarInfo {
  lunarYear: number;
  lunarMonth: number;
  lunarDay: number;
  isLeapMonth: boolean;

  constructor(lunarYear: number, lunarMonth: number, lunarDay: number, isLeapMonth: boolean) {
    this.lunarYear = lunarYear;
    this.lunarMonth = lunarMonth;
    this.lunarDay = lunarDay;
    this.isLeapMonth = isLeapMonth;
  }
}

class TimePicker {
  private static instance: TimePicker | null = null;
  private currentDate: Date;
  private lunarCalendar: number[];

  private constructor() {
    this.currentDate = new Date();
    this.lunarCalendar = [
      0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
      0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
      0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
      0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
      0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
      0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5d0, 0x14573, 0x052d0, 0x0a9a8, 0x0e950, 0x06aa0,
      0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
      0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b5a0, 0x195a6,
      0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
      0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x055c0, 0x0ab60, 0x096d5, 0x092e0,
      0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
      0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
      0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
      0x05aa0, 0x076a3, 0x096d0, 0x04bd7, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
      0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0
    ];
  }

  static getInstance(): TimePicker {
    if (!TimePicker.instance) {
      TimePicker.instance = new TimePicker();
    }
    return TimePicker.instance;
  }

  setDate(date: Date): void {
    this.currentDate = date;
  }

  getYear(): number {
    return this.currentDate.getFullYear();
  }

  getMonth(): number {
    return this.currentDate.getMonth() + 1;
  }

  getDay(): number {
    return this.currentDate.getDate();
  }

  getWeekday(): number {
    return this.currentDate.getDay();
  }

  getWeekdayString(): string {
    const weekdays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    return weekdays[this.getWeekday()];
  }

  getCurrentTime(): string {
    const year = this.getYear();
    const month = this.getMonth();
    const day = this.getDay();
    const hours = this.getHours();
    const minutes = this.getMinutes();
    const seconds = this.getSeconds();
    return `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')} ${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  }

  getHours(): number {
    return this.currentDate.getHours();
  }

  getMinutes(): number {
    return this.currentDate.getMinutes();
  }

  getSeconds(): number {
    return this.currentDate.getSeconds();
  }

  getMilliseconds(): number {
    return this.currentDate.getMilliseconds();
  }

  getTimestamp(): number {
    return this.currentDate.getTime();
  }

  private lunarYearDays(year: number): number {
    let i: number;
    let sum = 348;
    for (i = 0x8000; i > 0x8; i >>= 1) {
      sum += (this.lunarCalendar[year - 1900] & i) ? 1 : 0;
    }
    return (sum + this.leapDays(year));
  }

  private leapDays(year: number): number {
    if (this.leapMonth(year)) {
      return ((this.lunarCalendar[year - 1900] & 0x10000) ? 30 : 29);
    }
    return 0;
  }

  private leapMonth(year: number): number {
    return (this.lunarCalendar[year - 1900] & 0xf);
  }

  private monthDays(year: number, month: number): number {
    return ((this.lunarCalendar[year - 1900] & (0x10000 >> month)) ? 30 : 29);
  }

  private solarDays(y: number, m: number): number {
    let i: number;
    if (m > 12) {
      y++;
      m -= 12;
    }
    if (m < 1) {
      y--;
      m += 12;
    }
    if (m === 2) {
      i = (y % 100 !== 0 && y % 4 === 0 || y % 400 === 0) ? 29 : 28;
    } else {
      i = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1];
    }
    return i;
  }

  private toLunar(date: Date): LunarInfo {
    const solarYear = date.getFullYear();
    const solarMonth = date.getMonth() + 1;
    const solarDay = date.getDate();

    let offset = (Date.UTC(solarYear, solarMonth - 1, solarDay) - Date.UTC(1900, 0, 31)) / 86400000;

    let i: number;
    let leap = 0;
    let temp = 0;

    for (i = 1900; i < 2101 && offset > 0; i++) {
      temp = this.lunarYearDays(i);
      offset -= temp;
    }

    if (offset < 0) {
      offset += temp;
      i--;
    }

    const lunarYear = i;

    leap = this.leapMonth(i);
    let isLeap = false;

    for (i = 1; i < 13 && offset > 0; i++) {
      if (leap > 0 && i === (leap + 1) && isLeap === false) {
        --i;
        isLeap = true;
        temp = this.leapDays(lunarYear);
      } else {
        temp = this.monthDays(lunarYear, i);
      }

      if (isLeap === true && i === (leap + 1)) {
        isLeap = false;
      }

      offset -= temp;
    }

    if (offset === 0 && leap > 0 && i === leap + 1) {
      if (isLeap) {
        isLeap = false;
      } else {
        isLeap = true;
        --i;
      }
    }

    if (offset < 0) {
      offset += temp;
      --i;
    }

    const lunarMonth = i;
    const lunarDay = offset + 1;

    return new LunarInfo(lunarYear, lunarMonth, lunarDay, isLeap);
  }

  getLunarYear(): number {
    const lunarInfo = this.toLunar(this.currentDate);
    return lunarInfo.lunarYear;
  }

  getLunarMonth(): number {
    const lunarInfo = this.toLunar(this.currentDate);
    return lunarInfo.lunarMonth;
  }

  getLunarDay(): number {
    const lunarInfo = this.toLunar(this.currentDate);
    return lunarInfo.lunarDay;
  }

  getLunarYearString(): string {
    const lunarYear = this.getLunarYear();
    const ganzhiYear = this.getGanzhiYear(lunarYear);
    const zodiac = this.getZodiac(lunarYear);
    return `${ganzhiYear}年（${zodiac}）`;
  }

  getLunarMonthString(): string {
    const lunarMonth = this.getLunarMonth();
    const lunarDay = this.getLunarDay();
    const lunarInfo = this.toLunar(this.currentDate);

    let monthStr = '';
    if (lunarMonth === 1) monthStr = '正';
    else if (lunarMonth === 11) monthStr = '冬';
    else if (lunarMonth === 12) monthStr = '腊';
    else {
      const months = ['一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
      monthStr = months[lunarMonth - 1];
    }

    if (lunarInfo.isLeapMonth) {
      monthStr = '闰' + monthStr;
    }

    return monthStr + '月';
  }

  getLunarDayString(): string {
    const lunarDay = this.getLunarDay();
    if (lunarDay === 10) return '初十';
    if (lunarDay === 20) return '二十';
    if (lunarDay === 30) return '三十';

    const days = ['初', '十', '廿', '三'];
    const dayDigits = ['一', '二', '三', '四', '五', '六', '七', '八', '九'];

    if (lunarDay <= 10) {
      return days[0] + dayDigits[lunarDay - 1];
    } else if (lunarDay < 20) {
      return days[1] + dayDigits[lunarDay - 10 - 1];
    } else if (lunarDay < 30) {
      return days[2] + dayDigits[lunarDay - 20 - 1];
    } else {
      return days[3] + '十';
    }
  }

  getLunarDateString(): string {
    return `${this.getLunarMonthString()}${this.getLunarDayString()}`;
  }

  private getGanzhiYear(year: number): string {
    const tiangan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
    const dizhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
    const offset = (year - 4) % 60;
    const tgIndex = offset % 10;
    const dzIndex = offset % 12;
    return tiangan[tgIndex] + dizhi[dzIndex];
  }

  private getZodiac(year: number): string {
    const zodiacs = ['鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'];
    return zodiacs[(year - 4) % 12];
  }

  formatDate(format: string): string {
    const year = this.getYear();
    const month = this.getMonth();
    const day = this.getDay();
    const hours = this.getHours();
    const minutes = this.getMinutes();
    const seconds = this.getSeconds();

    return format
      .replace('yyyy', year.toString())
      .replace('MM', month.toString().padStart(2, '0'))
      .replace('M', month.toString())
      .replace('dd', day.toString().padStart(2, '0'))
      .replace('d', day.toString())
      .replace('HH', hours.toString().padStart(2, '0'))
      .replace('H', hours.toString())
      .replace('mm', minutes.toString().padStart(2, '0'))
      .replace('m', minutes.toString())
      .replace('ss', seconds.toString().padStart(2, '0'))
      .replace('s', seconds.toString());
  }

  parseDate(dateStr: string): Date {
    try {
      return new Date(dateStr);
    } catch (error) {
      Logger.error(TAG, `Failed to parse date: ${dateStr}, error: ${JSON.stringify(error)}`);
      return new Date();
    }
  }
}

export default TimePicker.getInstance();

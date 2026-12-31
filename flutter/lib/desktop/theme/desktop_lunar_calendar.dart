import 'dart:math' as math;

/// 农历日期结构（支持 1900–2100 年精确公历转农历）
class ChineseLunarDate {
  final int year;
  final int month;
  final int day;
  final bool isLeapMonth;

  const ChineseLunarDate({
    required this.year,
    required this.month,
    required this.day,
    required this.isLeapMonth,
  });

  static const List<String> _monthNames = [
    '正月',
    '二月',
    '三月',
    '四月',
    '五月',
    '六月',
    '七月',
    '八月',
    '九月',
    '十月',
    '冬月',
    '腊月',
  ];

  static const List<String> _dayTens = ['初', '十', '廿', '三'];
  static const List<String> _dayOnes = [
    '十',
    '一',
    '二',
    '三',
    '四',
    '五',
    '六',
    '七',
    '八',
    '九',
  ];

  String get monthLabel =>
      '${isLeapMonth ? '闰' : ''}${_monthNames[(month - 1).clamp(0, 11)]}';

  String get dayLabel {
    if (day == 10) return '初十';
    if (day == 20) return '二十';
    if (day == 30) return '三十';
    final ten = (day ~/ 10).clamp(0, 3);
    final one = day % 10;
    return '${_dayTens[ten]}${_dayOnes[one]}';
  }

  /// 例如：正月初一、闰六月十五、冬月廿三
  String get shortLabel => '$monthLabel$dayLabel';

  @override
  String toString() => '$year-$monthLabel$dayLabel';
}

/// 二十四节气枚举（按公历年内顺序：小寒 0 .. 冬至 23）
enum SolarTerm {
  xiaohan('term_xiaohan', '小寒', 285),
  dahan('term_dahan', '大寒', 300),
  lichun('term_lichun', '立春', 315),
  yushui('term_yushui', '雨水', 330),
  jingzhe('term_jingzhe', '惊蛰', 345),
  chunfen('term_chunfen', '春分', 0),
  qingming('term_qingming', '清明', 15),
  guyu('term_guyu', '谷雨', 30),
  lixia('term_lixia', '立夏', 45),
  xiaoman('term_xiaoman', '小满', 60),
  mangzhong('term_mangzhong', '芒种', 75),
  xiazhi('term_xiazhi', '夏至', 90),
  xiaoshu('term_xiaoshu', '小暑', 105),
  dashu('term_dashu', '大暑', 120),
  liqiu('term_liqiu', '立秋', 135),
  chushu('term_chushu', '处暑', 150),
  bailu('term_bailu', '白露', 165),
  qiufen('term_qiufen', '秋分', 180),
  hanlu('term_hanlu', '寒露', 195),
  shuangjiang('term_shuangjiang', '霜降', 210),
  lidong('term_lidong', '立冬', 225),
  xiaoxue('term_xiaoxue', '小雪', 240),
  daxue('term_daxue', '大雪', 255),
  dongzhi('term_dongzhi', '冬至', 270);

  final String themeId;
  final String zhName;
  final int solarLongitude;

  const SolarTerm(this.themeId, this.zhName, this.solarLongitude);
}

enum MeteorologicalSeason {
  spring,
  summer,
  autumn,
  winter,
}

class UpcomingCalendarEvent {
  final String themeId;
  final String name;
  final DateTime date;
  final int daysUntil;

  const UpcomingCalendarEvent({
    required this.themeId,
    required this.name,
    required this.date,
    required this.daysUntil,
  });
}

/// 离线中国农历 + 二十四节气（Meeus 太阳视黄经算法，UTC+8 北京时间）+ 节假日推算引擎。
class DesktopLunarCalendar {
  DesktopLunarCalendar._();

  // 1900–2100 年香港天文台标准压缩农历表（201 项）
  static const List<int> _lunarInfo = [
    0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
    0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
    0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
    0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
    0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
    0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5b0, 0x14573, 0x052b0, 0x0a9a8, 0x0e950, 0x06aa0,
    0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
    0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b6a0, 0x195a6,
    0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
    0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x055c0, 0x0ab60, 0x096d5, 0x092e0,
    0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
    0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
    0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
    0x05aa0, 0x076a3, 0x096d0, 0x04afb, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
    0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0,
    0x14b63, 0x09370, 0x049f8, 0x04970, 0x064b0, 0x168a6, 0x0ea50, 0x06b20, 0x1a6c4, 0x0aae0,
    0x0a2e0, 0x0d2e3, 0x0c960, 0x0d557, 0x0d4a0, 0x0da50, 0x05d55, 0x056a0, 0x0a6d0, 0x055d4,
    0x052d0, 0x0a9b8, 0x0a950, 0x0b4a0, 0x0b6a6, 0x0ad50, 0x055a0, 0x0aba4, 0x0a5b0, 0x052b0,
    0x0b273, 0x06930, 0x07337, 0x06aa0, 0x0ad50, 0x14b55, 0x04b60, 0x0a570, 0x054e4, 0x0d160,
    0x0e968, 0x0d520, 0x0daa0, 0x16aa6, 0x056d0, 0x04ae0, 0x0a9d4, 0x0a2d0, 0x0d150, 0x0f252,
    0x0d520,
  ];

  static final Map<int, Map<SolarTerm, DateTime>> _termYearCache = {};

  static int _leapMonth(int lunarYear) => _lunarInfo[lunarYear - 1900] & 0xf;

  static int _leapDays(int lunarYear) {
    if (_leapMonth(lunarYear) == 0) return 0;
    return (_lunarInfo[lunarYear - 1900] & 0x10000) != 0 ? 30 : 29;
  }

  static int _monthDays(int lunarYear, int lunarMonth) =>
      (_lunarInfo[lunarYear - 1900] & (0x10000 >> lunarMonth)) != 0 ? 30 : 29;

  static int _yearDays(int lunarYear) {
    int total = 348;
    final info = _lunarInfo[lunarYear - 1900];
    for (int bit = 0x8000; bit > 0x8; bit >>= 1) {
      if ((info & bit) != 0) total += 1;
    }
    return total + _leapDays(lunarYear);
  }

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 将公历日期转换为农历日期（有效范围 1900-01-31 至 2100-12-31）。
  static ChineseLunarDate solarToLunar(DateTime solar) {
    final targetUtc = DateTime.utc(solar.year, solar.month, solar.day);
    final baseUtc = DateTime.utc(1900, 1, 31);
    int offset = targetUtc.difference(baseUtc).inDays;
    if (offset < 0) {
      return const ChineseLunarDate(
        year: 1900,
        month: 1,
        day: 1,
        isLeapMonth: false,
      );
    }

    int year = 1900;
    while (year < 2100) {
      final yd = _yearDays(year);
      if (offset < yd) break;
      offset -= yd;
      year++;
    }

    final lm = _leapMonth(year);
    for (int m = 1; m <= 12; m++) {
      final md = _monthDays(year, m);
      if (offset < md) {
        return ChineseLunarDate(
          year: year,
          month: m,
          day: offset + 1,
          isLeapMonth: false,
        );
      }
      offset -= md;
      if (lm == m) {
        final ld = _leapDays(year);
        if (offset < ld) {
          return ChineseLunarDate(
            year: year,
            month: m,
            day: offset + 1,
            isLeapMonth: true,
          );
        }
        offset -= ld;
      }
    }

    return ChineseLunarDate(
      year: year,
      month: 12,
      day: (offset + 1).clamp(1, 30),
      isLeapMonth: false,
    );
  }

  /// 是否为除夕（无论腊月为大月三十还是小月廿九，判断次日是否为正月初一均 100% 精确）。
  static bool isChineseNewYearsEve(DateTime date) {
    final nextDay = DateTime(date.year, date.month, date.day + 1);
    final nextLunar = solarToLunar(nextDay);
    return !nextLunar.isLeapMonth &&
        nextLunar.month == 1 &&
        nextLunar.day == 1;
  }

  /// 感恩节：每年 11 月第四个星期四。
  static DateTime thanksgivingDate(int year) {
    final nov1 = DateTime(year, 11, 1);
    final offset = (DateTime.thursday - nov1.weekday + 7) % 7;
    return DateTime(year, 11, 1 + offset + 21);
  }

  static double _sunApparentLongitude(double jde) {
    final t = (jde - 2451545.0) / 36525.0;
    final l0 = (280.46646 + 36000.76983 * t + 0.0003032 * t * t) % 360.0;
    final m = (357.52911 + 35999.05029 * t - 0.0001537 * t * t) % 360.0;
    final mRad = m * math.pi / 180.0;
    final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(mRad) +
        (0.019993 - 0.000101 * t) * math.sin(2.0 * mRad) +
        0.000289 * math.sin(3.0 * mRad);
    final trueLon = l0 + c;
    final omega = (125.04 - 1934.136 * t) * math.pi / 180.0;
    final appLon = trueLon - 0.00569 - 0.00478 * math.sin(omega);
    final norm = appLon % 360.0;
    return norm < 0 ? norm + 360.0 : norm;
  }

  static double _gregorianToJd(int year, int month, int day) {
    int y = year;
    int m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  static DateTime _jdUtcToBeijingDate(double jdUtc) {
    final jd = jdUtc + 8.0 / 24.0 + 0.5;
    final z = jd.floor();
    int a;
    if (z < 2299161) {
      a = z;
    } else {
      final alpha = ((z - 1867216.25) / 36524.25).floor();
      a = z + 1 + alpha - (alpha ~/ 4);
    }
    final b = a + 1524;
    final c = ((b - 122.1) / 365.25).floor();
    final d = (365.25 * c).floor();
    final e = ((b - d) / 30.6001).floor();
    final day = b - d - (30.6001 * e).floor();
    final month = e < 14 ? e - 1 : e - 13;
    final year = month > 2 ? c - 4716 : c - 4715;
    return DateTime(year, month, day);
  }

  /// 计算指定公历年份全部 24 节气对应的北京时间公历日期（缓存按年复用）。
  static Map<SolarTerm, DateTime> solarTermsForYear(int year) {
    final cached = _termYearCache[year];
    if (cached != null) return cached;

    final result = <SolarTerm, DateTime>{};
    for (int idx = 0; idx < SolarTerm.values.length; idx++) {
      final term = SolarTerm.values[idx];
      final approxMonth = idx ~/ 2 + 1;
      final approxDay = idx.isEven ? 6 : 21;
      double jd = _gregorianToJd(year, approxMonth, approxDay);
      for (int iter = 0; iter < 8; iter++) {
        final lon = _sunApparentLongitude(jd);
        double diff = (term.solarLongitude - lon + 540.0) % 360.0 - 180.0;
        if (diff < -180.0) diff += 360.0;
        jd += diff * 365.2422 / 360.0;
        if (diff.abs() < 1e-6) break;
      }
      // 扣除现代 ΔT ≈ 69 秒得到 UT，并转为 UTC+8 北京时间日历日期
      final jdUt = jd - 69.0 / 86400.0;
      result[term] = _jdUtcToBeijingDate(jdUt);
    }
    _termYearCache[year] = result;
    return result;
  }

  /// 返回某公历日命中的精确节气（当天非交节气日则返回 null）。
  static SolarTerm? exactSolarTerm(DateTime date) {
    final d = dateOnly(date);
    final terms = solarTermsForYear(d.year);
    for (final entry in terms.entries) {
      if (entry.value.year == d.year &&
          entry.value.month == d.month &&
          entry.value.day == d.day) {
        return entry.key;
      }
    }
    return null;
  }

  /// 返回某公历日所处的当前节气时令（即使不是交节当天，也返回最近已交的节气）。
  static SolarTerm currentSolarTermPeriod(DateTime date) {
    final d = dateOnly(date);
    final terms = solarTermsForYear(d.year);
    SolarTerm? current;
    for (final term in SolarTerm.values) {
      final td = terms[term]!;
      if (!td.isAfter(d)) {
        current = term;
      } else {
        break;
      }
    }
    return current ?? SolarTerm.dongzhi;
  }

  /// 返回按节气划分的中国四季（立春入春、立夏入夏、立秋入秋、立冬入冬）。
  static MeteorologicalSeason seasonForDate(DateTime date) {
    final period = currentSolarTermPeriod(date);
    final idx = period.index;
    if (idx >= SolarTerm.lichun.index && idx < SolarTerm.lixia.index) {
      return MeteorologicalSeason.spring;
    }
    if (idx >= SolarTerm.lixia.index && idx < SolarTerm.liqiu.index) {
      return MeteorologicalSeason.summer;
    }
    if (idx >= SolarTerm.liqiu.index && idx < SolarTerm.lidong.index) {
      return MeteorologicalSeason.autumn;
    }
    return MeteorologicalSeason.winter;
  }

  /// 根据优先级解析指定日期命中的节日/节气主题 ID（平日返回 null，交由每日轮换画廊处理）。
  ///
  /// 优先级：
  /// 1. 中国传统节日正日（除夕、春节初一、元宵、龙抬头、清明、端午、七夕、中元、中秋、重阳、腊八、小年）
  /// 2. 二十四节气精确交节当日
  /// 3. 春节初二～初三、重要公历佳节（跨年夜、元旦、劳动节、国庆节）
  /// 4. 精选西方节日（仅圣诞节、平安夜、感恩节、万圣节、情人节）
  static String? matchSpecialThemeId(DateTime date) {
    final d = dateOnly(date);
    final lunar = solarToLunar(d);
    final term = exactSolarTerm(d);

    // 1. 中国传统节日正日
    if (isChineseNewYearsEve(d)) return 'fest_chuxi';
    if (!lunar.isLeapMonth) {
      if (lunar.month == 1 && lunar.day == 1) return 'fest_spring';
      if (lunar.month == 1 && lunar.day == 15) return 'fest_lantern';
      if (lunar.month == 2 && lunar.day == 2) return 'fest_longtaitou';
      if (lunar.month == 5 && lunar.day == 5) return 'fest_dragon_boat';
      if (lunar.month == 7 && lunar.day == 7) return 'fest_qixi';
      if (lunar.month == 7 && lunar.day == 15) return 'fest_zhongyuan';
      if (lunar.month == 8 && lunar.day == 15) return 'fest_mid_autumn';
      if (lunar.month == 9 && lunar.day == 9) return 'fest_chongyang';
      if (lunar.month == 12 && lunar.day == 8) return 'fest_laba';
      if (lunar.month == 12 && lunar.day == 23) return 'fest_xiaonian';
    }
    if (term == SolarTerm.qingming) return SolarTerm.qingming.themeId;

    // 2. 二十四节气精确当日
    if (term != null) return term.themeId;

    // 3. 春节初二～初三 & 重要公历节日
    if (!lunar.isLeapMonth &&
        lunar.month == 1 &&
        lunar.day >= 2 &&
        lunar.day <= 3) {
      return 'fest_spring';
    }
    if (d.month == 1 && d.day == 1) return 'fest_new_year';
    if (d.month == 5 && d.day == 1) return 'fest_labor';
    if (d.month == 10 && d.day == 1) return 'fest_national';
    if (d.month == 12 && d.day == 31) return 'fest_new_years_eve';

    // 4. 精选西方节日（仅情人节、万圣节、感恩节、平安夜、圣诞节）
    if (d.month == 2 && d.day == 14) return 'fest_valentine';
    if (d.month == 10 && d.day == 31) return 'fest_halloween';
    final tg = thanksgivingDate(d.year);
    if (d.month == tg.month && d.day == tg.day) return 'fest_thanksgiving';
    if (d.month == 12 && d.day == 24) return 'fest_christmas_eve';
    if (d.month == 12 && d.day == 25) return 'fest_christmas';

    return null;
  }

  /// 查找从给定日期之后（不含当天）最近到来的一个节日或节气，用于皮肤工坊预告。
  static UpcomingCalendarEvent? findNextUpcomingEvent(
    DateTime fromDate, {
    required String Function(String themeId) resolveName,
    int maxLookaheadDays = 40,
  }) {
    final start = dateOnly(fromDate);
    for (int offset = 1; offset <= maxLookaheadDays; offset++) {
      final candidate = DateTime(start.year, start.month, start.day + offset);
      final id = matchSpecialThemeId(candidate);
      if (id != null) {
        return UpcomingCalendarEvent(
          themeId: id,
          name: resolveName(id),
          date: candidate,
          daysUntil: offset,
        );
      }
    }
    return null;
  }
}

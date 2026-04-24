import { Habit, HabitRecord, StreakInfo, HabitFrequency } from '../model/Habit';
import { DailyStatistics, WeeklyStatistics, MonthlyStatistics, HabitStatistics, HabitTrend, OverallStatistics } from '../model/Statistics';
import { StorageManager } from '../utils/StorageManager';
import { formatDate, parseDate, getDayOfWeek, getWeekStartDate, getWeekEndDate } from '../utils/DateUtils';
import { HabitManager } from './HabitManager';

export class StatisticsManager {
  private static instance: StatisticsManager;
  private storage: StorageManager;
  private habitManager: HabitManager;

  private constructor() {
    this.storage = StorageManager.getInstance();
    this.habitManager = HabitManager.getInstance();
  }

  static getInstance(): StatisticsManager {
    if (!StatisticsManager.instance) {
      StatisticsManager.instance = new StatisticsManager();
    }
    return StatisticsManager.instance;
  }

  findMaxStreak(streaks: StreakInfo[], field: 'currentStreak' | 'longestStreak'): number {
    if (streaks.length === 0) {
      return 0;
    }
    let max = 0;
    for (let i = 0; i < streaks.length; i++) {
      if (field === 'currentStreak') {
        if (streaks[i].currentStreak > max) {
          max = streaks[i].currentStreak;
        }
      } else {
        if (streaks[i].longestStreak > max) {
          max = streaks[i].longestStreak;
        }
      }
    }
    return max;
  }

  arrayContains(arr: number[], value: number): boolean {
    for (let i = 0; i < arr.length; i++) {
      if (arr[i] === value) {
        return true;
      }
    }
    return false;
  }

  stringArrayContains(arr: string[], value: string): boolean {
    for (let i = 0; i < arr.length; i++) {
      if (arr[i] === value) {
        return true;
      }
    }
    return false;
  }

  async getDailyStatistics(date: Date): Promise<DailyStatistics> {
    const dateStr = formatDate(date);
    const habits = await this.habitManager.getActiveHabits();
    const records = await this.habitManager.getHabitRecords();

    const dayOfWeek = getDayOfWeek(date);
    const dayHabits: Habit[] = [];

    for (let i = 0; i < habits.length; i++) {
      const habit = habits[i];
      let shouldInclude = false;

      if (habit.frequency === HabitFrequency.DAILY) {
        shouldInclude = true;
      } else if (habit.frequency === HabitFrequency.WEEKLY) {
        shouldInclude = dayOfWeek === 1;
      } else if (habit.frequency === HabitFrequency.CUSTOM) {
        shouldInclude = this.arrayContains(habit.customDays, dayOfWeek);
      }

      if (shouldInclude) {
        dayHabits.push(habit);
      }
    }

    const dayRecords: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      if (records[i].date === dateStr && records[i].completed) {
        dayRecords.push(records[i]);
      }
    }

    const completedHabitIds: string[] = [];
    for (let i = 0; i < dayRecords.length; i++) {
      completedHabitIds.push(dayRecords[i].habitId);
    }

    let completedHabits = 0;
    for (let i = 0; i < dayHabits.length; i++) {
      if (this.stringArrayContains(completedHabitIds, dayHabits[i].id)) {
        completedHabits++;
      }
    }

    const totalHabits = dayHabits.length;
    const completionRate = totalHabits > 0 ? (completedHabits / totalHabits) * 100 : 0;

    let expEarned = 0;
    let coinsEarned = 0;
    for (let i = 0; i < dayRecords.length; i++) {
      expEarned += dayRecords[i].expEarned;
      coinsEarned += dayRecords[i].coinsEarned;
    }

    const result: DailyStatistics = {
      date: dateStr,
      totalHabits,
      completedHabits,
      completionRate,
      expEarned,
      coinsEarned
    };

    return result;
  }

  async getWeeklyStatistics(date: Date): Promise<WeeklyStatistics> {
    const weekStart = getWeekStartDate(date);
    const weekEnd = getWeekEndDate(date);

    const dailyBreakdown: DailyStatistics[] = [];
    const records = await this.habitManager.getHabitRecords();
    const habits = await this.habitManager.getActiveHabits();
    const streaks = await this.habitManager.getStreaks();

    let currentDate = new Date(weekStart.getTime());
    while (currentDate <= weekEnd) {
      const dailyStats = await this.getDailyStatistics(currentDate);
      dailyBreakdown.push(dailyStats);
      currentDate = new Date(currentDate.setDate(currentDate.getDate() + 1));
    }

    const totalHabits = habits.length;

    const weekRecords: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      const recordDate = parseDate(records[i].date);
      if (recordDate >= weekStart && recordDate <= weekEnd && records[i].completed) {
        weekRecords.push(records[i]);
      }
    }

    const completedHabits = weekRecords.length;

    let daysWithCompletion = 0;
    for (let i = 0; i < dailyBreakdown.length; i++) {
      if (dailyBreakdown[i].completedHabits > 0) {
        daysWithCompletion++;
      }
    }

    let avgCompletionRate = 0;
    if (dailyBreakdown.length > 0) {
      let sum = 0;
      for (let i = 0; i < dailyBreakdown.length; i++) {
        sum += dailyBreakdown[i].completionRate;
      }
      avgCompletionRate = sum / dailyBreakdown.length;
    }

    const topHabits: HabitStatistics[] = [];
    for (let i = 0; i < habits.length; i++) {
      const habit = habits[i];

      let habitRecordsCount = 0;
      for (let j = 0; j < weekRecords.length; j++) {
        if (weekRecords[j].habitId === habit.id) {
          habitRecordsCount++;
        }
      }

      let streakInfo: StreakInfo | null = null;
      for (let j = 0; j < streaks.length; j++) {
        if (streaks[j].habitId === habit.id) {
          streakInfo = streaks[j];
          break;
        }
      }

      const habitStat: HabitStatistics = {
        habitId: habit.id,
        habitName: habit.name,
        totalCompletions: habitRecordsCount,
        completionRate: habitRecordsCount > 0 ? 100 : 0,
        currentStreak: streakInfo ? streakInfo.currentStreak : 0,
        longestStreak: streakInfo ? streakInfo.longestStreak : 0
      };

      topHabits.push(habitStat);
    }

    for (let i = 0; i < topHabits.length - 1; i++) {
      for (let j = 0; j < topHabits.length - i - 1; j++) {
        if (topHabits[j].totalCompletions < topHabits[j + 1].totalCompletions) {
          const temp = topHabits[j];
          topHabits[j] = topHabits[j + 1];
          topHabits[j + 1] = temp;
        }
      }
    }

    const limitedTopHabits: HabitStatistics[] = [];
    for (let i = 0; i < Math.min(5, topHabits.length); i++) {
      limitedTopHabits.push(topHabits[i]);
    }

    const result: WeeklyStatistics = {
      startDate: formatDate(weekStart),
      endDate: formatDate(weekEnd),
      totalHabits,
      completedHabits,
      completionRate: totalHabits > 0 ? (completedHabits / (totalHabits * 7)) * 100 : 0,
      totalDaysActive: daysWithCompletion,
      avgCompletionRate,
      dailyBreakdown,
      topHabits: limitedTopHabits
    };

    return result;
  }

  async getMonthlyStatistics(year: number, month: number): Promise<MonthlyStatistics> {
    const monthStart = new Date(year, month - 1, 1);
    const monthEnd = new Date(year, month, 0);

    const weeklyBreakdown: WeeklyStatistics[] = [];
    const records = await this.habitManager.getHabitRecords();
    const habits = await this.habitManager.getActiveHabits();
    const streaks = await this.habitManager.getStreaks();

    let currentWeekStart = getWeekStartDate(monthStart);
    while (currentWeekStart <= monthEnd) {
      const weekStats = await this.getWeeklyStatistics(currentWeekStart);
      weeklyBreakdown.push(weekStats);
      currentWeekStart = new Date(currentWeekStart.setDate(currentWeekStart.getDate() + 7));
    }

    const monthRecords: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      const recordDate = parseDate(records[i].date);
      if (recordDate.getFullYear() === year &&
          recordDate.getMonth() === month - 1 &&
          records[i].completed) {
        monthRecords.push(records[i]);
      }
    }

    const completedHabits = monthRecords.length;
    const totalHabits = habits.length;

    const uniqueDates: string[] = [];
    for (let i = 0; i < monthRecords.length; i++) {
      const date = monthRecords[i].date;
      let found = false;
      for (let j = 0; j < uniqueDates.length; j++) {
        if (uniqueDates[j] === date) {
          found = true;
          break;
        }
      }
      if (!found) {
        uniqueDates.push(date);
      }
    }
    const daysWithCompletion = uniqueDates.length;

    const maxStreak = this.findMaxStreak(streaks, 'longestStreak');

    const habitTrends: HabitTrend[] = [];
    for (let i = 0; i < habits.length; i++) {
      const habit = habits[i];

      const weeklyData: number[] = [];
      for (let j = 0; j < weeklyBreakdown.length; j++) {
        const week = weeklyBreakdown[j];
        let count = 0;
        for (let k = 0; k < week.dailyBreakdown.length; k++) {
          if (week.dailyBreakdown[k].completedHabits > 0) {
            count++;
          }
        }
        weeklyData.push(count);
      }

      let trendDirection = 'stable';
      if (weeklyData.length >= 2) {
        const halfLen = Math.floor(weeklyData.length / 2);
        let firstSum = 0;
        for (let j = 0; j < halfLen; j++) {
          firstSum += weeklyData[j];
        }
        const firstAvg = firstSum / halfLen;

        let secondSum = 0;
        for (let j = halfLen; j < weeklyData.length; j++) {
          secondSum += weeklyData[j];
        }
        const secondCount = weeklyData.length - halfLen;
        const secondAvg = secondCount > 0 ? secondSum / secondCount : 0;

        if (secondAvg > firstAvg + 0.5) {
          trendDirection = 'up';
        } else if (secondAvg < firstAvg - 0.5) {
          trendDirection = 'down';
        }
      }

      const trend: HabitTrend = {
        habitId: habit.id,
        habitName: habit.name,
        weeklyData,
        trendDirection
      };
      habitTrends.push(trend);
    }

    const result: MonthlyStatistics = {
      year,
      month,
      totalHabits,
      completedHabits,
      completionRate: totalHabits > 0 && monthEnd.getDate() > 0
        ? (completedHabits / (totalHabits * monthEnd.getDate())) * 100
        : 0,
      totalDaysActive: daysWithCompletion,
      longestStreak: maxStreak,
      weeklyBreakdown,
      habitTrends
    };

    return result;
  }

  async getHabitStatistics(habitId: string): Promise<HabitStatistics> {
    const habits = await this.habitManager.getHabits();

    let targetHabit: Habit | null = null;
    for (let i = 0; i < habits.length; i++) {
      if (habits[i].id === habitId) {
        targetHabit = habits[i];
        break;
      }
    }

    if (!targetHabit) {
      const result: HabitStatistics = {
        habitId,
        habitName: '未知',
        totalCompletions: 0,
        completionRate: 0,
        currentStreak: 0,
        longestStreak: 0
      };
      return result;
    }

    const records = await this.habitManager.getRecordsByHabitId(habitId);
    const streaks = await this.habitManager.getStreaks();

    let completedCount = 0;
    for (let i = 0; i < records.length; i++) {
      if (records[i].completed) {
        completedCount++;
      }
    }

    let streakInfo: StreakInfo | null = null;
    for (let i = 0; i < streaks.length; i++) {
      if (streaks[i].habitId === habitId) {
        streakInfo = streaks[i];
        break;
      }
    }

    const result: HabitStatistics = {
      habitId,
      habitName: targetHabit.name,
      totalCompletions: completedCount,
      completionRate: completedCount > 0 ? 100 : 0,
      currentStreak: streakInfo ? streakInfo.currentStreak : 0,
      longestStreak: streakInfo ? streakInfo.longestStreak : 0
    };

    return result;
  }

  async getOverallStatistics(): Promise<OverallStatistics> {
    const records = await this.habitManager.getHabitRecords();
    const streaks = await this.habitManager.getStreaks();

    const completedRecords: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      if (records[i].completed) {
        completedRecords.push(records[i]);
      }
    }

    const uniqueDates: string[] = [];
    for (let i = 0; i < completedRecords.length; i++) {
      const date = completedRecords[i].date;
      let found = false;
      for (let j = 0; j < uniqueDates.length; j++) {
        if (uniqueDates[j] === date) {
          found = true;
          break;
        }
      }
      if (!found) {
        uniqueDates.push(date);
      }
    }

    const currentStreak = this.findMaxStreak(streaks, 'currentStreak');
    const longestStreak = this.findMaxStreak(streaks, 'longestStreak');

    const todayStats = await this.habitManager.getTodayCompletionStats();

    const result: OverallStatistics = {
      totalDaysActive: uniqueDates.length,
      totalHabitsCompleted: completedRecords.length,
      currentStreak,
      longestStreak,
      avgCompletionRate: todayStats.rate
    };

    return result;
  }
}

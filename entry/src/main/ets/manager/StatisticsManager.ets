import { Habit, HabitRecord, StreakInfo } from '../model/Habit';
import { DailyStatistics, WeeklyStatistics, MonthlyStatistics, HabitStatistics, HabitTrend } from '../model/Statistics';
import { StorageManager } from '../utils/StorageManager';
import { DateUtils } from '../utils/DateUtils';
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

  async getDailyStatistics(date: Date): Promise<DailyStatistics> {
    const dateStr = DateUtils.formatDate(date);
    const habits = await this.habitManager.getActiveHabits();
    const records = await this.habitManager.getHabitRecords();

    const dayOfWeek = DateUtils.getDayOfWeek(date);
    const dayHabits = habits.filter(habit => {
      switch (habit.frequency) {
        case 'daily':
          return true;
        case 'weekly':
          return dayOfWeek === 1;
        case 'custom':
          return habit.customDays.includes(dayOfWeek);
        default:
          return false;
      }
    });

    const dayRecords = records.filter(r => r.date === dateStr && r.completed);
    const completedHabitIds = dayRecords.map(r => r.habitId);

    const totalHabits = dayHabits.length;
    const completedHabits = dayHabits.filter(h => completedHabitIds.includes(h.id)).length;
    const completionRate = totalHabits > 0 ? (completedHabits / totalHabits) * 100 : 0;

    const expEarned = dayRecords.reduce((sum, r) => sum + r.expEarned, 0);
    const coinsEarned = dayRecords.reduce((sum, r) => sum + r.coinsEarned, 0);

    return {
      date: dateStr,
      totalHabits,
      completedHabits,
      completionRate,
      expEarned,
      coinsEarned
    };
  }

  async getWeeklyStatistics(date: Date): Promise<WeeklyStatistics> {
    const weekStart = DateUtils.getWeekStartDate(date);
    const weekEnd = DateUtils.getWeekEndDate(date);

    const dailyBreakdown: DailyStatistics[] = [];
    const records = await this.habitManager.getHabitRecords();
    const habits = await this.habitManager.getActiveHabits();
    const streaks = await this.habitManager.getStreaks();

    let currentDate = new Date(weekStart);
    while (currentDate <= weekEnd) {
      const dailyStats = await this.getDailyStatistics(currentDate);
      dailyBreakdown.push(dailyStats);
      currentDate.setDate(currentDate.getDate() + 1);
    }

    const totalHabits = habits.length;
    const weekRecords = records.filter(r => {
      const recordDate = DateUtils.parseDate(r.date);
      return recordDate >= weekStart && recordDate <= weekEnd && r.completed;
    });

    const completedHabits = weekRecords.length;
    const daysWithCompletion = dailyBreakdown.filter(d => d.completedHabits > 0).length;
    const avgCompletionRate = dailyBreakdown.length > 0
      ? dailyBreakdown.reduce((sum, d) => sum + d.completionRate, 0) / dailyBreakdown.length
      : 0;

    const topHabits: HabitStatistics[] = [];
    for (const habit of habits) {
      const habitRecords = weekRecords.filter(r => r.habitId === habit.id);
      const streak = streaks.find(s => s.habitId === habit.id);

      topHabits.push({
        habitId: habit.id,
        habitName: habit.name,
        totalCompletions: habitRecords.length,
        completionRate: habitRecords.length > 0 ? 100 : 0,
        currentStreak: streak?.currentStreak || 0,
        longestStreak: streak?.longestStreak || 0
      });
    }

    topHabits.sort((a, b) => b.totalCompletions - a.totalCompletions);

    return {
      startDate: DateUtils.formatDate(weekStart),
      endDate: DateUtils.formatDate(weekEnd),
      totalHabits,
      completedHabits,
      completionRate: totalHabits > 0 ? (completedHabits / (totalHabits * 7)) * 100 : 0,
      totalDaysActive: daysWithCompletion,
      avgCompletionRate,
      dailyBreakdown,
      topHabits: topHabits.slice(0, 5)
    };
  }

  async getMonthlyStatistics(year: number, month: number): Promise<MonthlyStatistics> {
    const monthStart = new Date(year, month - 1, 1);
    const monthEnd = new Date(year, month, 0);

    const weeklyBreakdown: WeeklyStatistics[] = [];
    const records = await this.habitManager.getHabitRecords();
    const habits = await this.habitManager.getActiveHabits();
    const streaks = await this.habitManager.getStreaks();

    let currentWeekStart = DateUtils.getWeekStartDate(monthStart);
    while (currentWeekStart <= monthEnd) {
      const weekStats = await this.getWeeklyStatistics(currentWeekStart);
      weeklyBreakdown.push(weekStats);
      currentWeekStart.setDate(currentWeekStart.getDate() + 7);
    }

    const monthRecords = records.filter(r => {
      const recordDate = DateUtils.parseDate(r.date);
      return recordDate.getFullYear() === year &&
             recordDate.getMonth() === month - 1 &&
             r.completed;
    });

    const completedHabits = monthRecords.length;
    const totalHabits = habits.length;

    const daysWithCompletion = new Set(monthRecords.map(r => r.date)).size;
    const maxStreak = streaks.length > 0
      ? Math.max(...streaks.map(s => s.longestStreak))
      : 0;

    const habitTrends: HabitTrend[] = [];
    for (const habit of habits) {
      const weeklyData: number[] = weeklyBreakdown.map(week => {
        return week.dailyBreakdown.reduce((sum, day) => {
          return sum + (day.completedHabits > 0 ? 1 : 0);
        }, 0);
      });

      let trendDirection: 'up' | 'down' | 'stable' = 'stable';
      if (weeklyData.length >= 2) {
        const firstHalf = weeklyData.slice(0, Math.floor(weeklyData.length / 2));
        const secondHalf = weeklyData.slice(Math.floor(weeklyData.length / 2));
        const firstAvg = firstHalf.reduce((a, b) => a + b, 0) / firstHalf.length;
        const secondAvg = secondHalf.reduce((a, b) => a + b, 0) / secondHalf.length;

        if (secondAvg > firstAvg + 0.5) {
          trendDirection = 'up';
        } else if (secondAvg < firstAvg - 0.5) {
          trendDirection = 'down';
        }
      }

      habitTrends.push({
        habitId: habit.id,
        habitName: habit.name,
        weeklyData,
        trendDirection
      });
    }

    return {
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
  }

  async getHabitStatistics(habitId: string): Promise<HabitStatistics> {
    const habits = await this.habitManager.getHabits();
    const habit = habits.find(h => h.id === habitId);

    if (!habit) {
      return {
        habitId,
        habitName: '未知',
        totalCompletions: 0,
        completionRate: 0,
        currentStreak: 0,
        longestStreak: 0
      };
    }

    const records = await this.habitManager.getRecordsByHabitId(habitId);
    const completedRecords = records.filter(r => r.completed);
    const streaks = await this.habitManager.getStreaks();
    const streak = streaks.find(s => s.habitId === habitId);

    const totalCompletions = completedRecords.length;

    return {
      habitId,
      habitName: habit.name,
      totalCompletions,
      completionRate: totalCompletions > 0 ? 100 : 0,
      currentStreak: streak?.currentStreak || 0,
      longestStreak: streak?.longestStreak || 0
    };
  }

  async getOverallStatistics(): Promise<{
    totalDaysActive: number;
    totalHabitsCompleted: number;
    currentStreak: number;
    longestStreak: number;
    avgCompletionRate: number;
  }> {
    const records = await this.habitManager.getHabitRecords();
    const streaks = await this.habitManager.getStreaks();
    const habits = await this.habitManager.getActiveHabits();

    const completedRecords = records.filter(r => r.completed);
    const totalDaysActive = new Set(completedRecords.map(r => r.date)).size;
    const totalHabitsCompleted = completedRecords.length;

    const currentStreak = streaks.length > 0
      ? Math.max(...streaks.map(s => s.currentStreak))
      : 0;

    const longestStreak = streaks.length > 0
      ? Math.max(...streaks.map(s => s.longestStreak))
      : 0;

    const todayStats = await this.habitManager.getTodayCompletionStats();
    const avgCompletionRate = todayStats.rate;

    return {
      totalDaysActive,
      totalHabitsCompleted,
      currentStreak,
      longestStreak,
      avgCompletionRate
    };
  }
}

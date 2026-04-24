import { Habit, HabitRecord, StreakInfo, HabitFrequency, DifficultyLevel } from '../model/Habit';
import { StorageManager } from '../utils/StorageManager';
import { DateUtils } from '../utils/DateUtils';
import { IdGenerator } from '../utils/IdGenerator';

export class HabitManager {
  private static instance: HabitManager;
  private storage: StorageManager;

  private constructor() {
    this.storage = StorageManager.getInstance();
  }

  static getInstance(): HabitManager {
    if (!HabitManager.instance) {
      HabitManager.instance = new HabitManager();
    }
    return HabitManager.instance;
  }

  async getHabits(): Promise<Habit[]> {
    return this.storage.getHabits();
  }

  async getActiveHabits(): Promise<Habit[]> {
    const habits = await this.getHabits();
    return habits.filter(h => h.isActive);
  }

  async getTodayHabits(): Promise<Habit[]> {
    const habits = await this.getActiveHabits();
    const today = new Date();
    const todayWeekDay = DateUtils.getDayOfWeek(today);

    return habits.filter(habit => {
      switch (habit.frequency) {
        case HabitFrequency.DAILY:
          return true;
        case HabitFrequency.WEEKLY:
          return todayWeekDay === 1;
        case HabitFrequency.CUSTOM:
          return habit.customDays.includes(todayWeekDay);
        default:
          return false;
      }
    });
  }

  async createHabit(habitData: {
    name: string;
    description: string;
    icon: string;
    color: string;
    frequency: HabitFrequency;
    customDays: number[];
    reminderTime: string;
    difficulty: DifficultyLevel;
  }): Promise<Habit> {
    const habits = await this.getHabits();

    let baseExp = 10;
    let baseCoins = 5;

    switch (habitData.difficulty) {
      case DifficultyLevel.EASY:
        baseExp = 10;
        baseCoins = 5;
        break;
      case DifficultyLevel.MEDIUM:
        baseExp = 20;
        baseCoins = 10;
        break;
      case DifficultyLevel.HARD:
        baseExp = 30;
        baseCoins = 15;
        break;
    }

    const newHabit: Habit = {
      id: IdGenerator.generateHabitId(),
      name: habitData.name,
      description: habitData.description,
      icon: habitData.icon,
      color: habitData.color,
      frequency: habitData.frequency,
      customDays: habitData.customDays,
      reminderTime: habitData.reminderTime,
      difficulty: habitData.difficulty,
      baseExp,
      baseCoins,
      createdAt: Date.now(),
      isActive: true
    };

    habits.push(newHabit);
    await this.storage.saveHabits(habits);

    return newHabit;
  }

  async updateHabit(habitId: string, updates: Partial<Habit>): Promise<Habit | null> {
    const habits = await this.getHabits();
    const index = habits.findIndex(h => h.id === habitId);

    if (index === -1) return null;

    habits[index] = { ...habits[index], ...updates };
    await this.storage.saveHabits(habits);

    return habits[index];
  }

  async deleteHabit(habitId: string): Promise<void> {
    const habits = await this.getHabits();
    const filteredHabits = habits.filter(h => h.id !== habitId);
    await this.storage.saveHabits(filteredHabits);

    const records = await this.getHabitRecords();
    const filteredRecords = records.filter(r => r.habitId !== habitId);
    await this.storage.saveHabitRecords(filteredRecords);

    const streaks = await this.getStreaks();
    const filteredStreaks = streaks.filter(s => s.habitId !== habitId);
    await this.storage.saveStreaks(filteredStreaks);
  }

  async getHabitRecords(): Promise<HabitRecord[]> {
    return this.storage.getHabitRecords();
  }

  async getTodayRecords(): Promise<HabitRecord[]> {
    const records = await this.getHabitRecords();
    const todayStr = DateUtils.formatDate(new Date());
    return records.filter(r => r.date === todayStr);
  }

  async getRecordsByHabitId(habitId: string): Promise<HabitRecord[]> {
    const records = await this.getHabitRecords();
    return records.filter(r => r.habitId === habitId);
  }

  async getStreaks(): Promise<StreakInfo[]> {
    return this.storage.getStreaks();
  }

  async getStreakByHabitId(habitId: string): Promise<StreakInfo | null> {
    const streaks = await this.getStreaks();
    return streaks.find(s => s.habitId === habitId) || null;
  }

  async completeHabit(habitId: string): Promise<{ record: HabitRecord; streakInfo: StreakInfo }> {
    const habits = await this.getHabits();
    const habit = habits.find(h => h.id === habitId);

    if (!habit) {
      throw new Error('Habit not found');
    }

    const todayStr = DateUtils.formatDate(new Date());

    const records = await this.getHabitRecords();
    const existingRecord = records.find(r => r.habitId === habitId && r.date === todayStr);

    if (existingRecord && existingRecord.completed) {
      throw new Error('Habit already completed today');
    }

    const streaks = await this.getStreaks();
    let streakInfo = streaks.find(s => s.habitId === habitId);

    if (!streakInfo) {
      streakInfo = {
        habitId,
        currentStreak: 0,
        longestStreak: 0,
        lastCompletedDate: ''
      };
    }

    let expEarned = habit.baseExp;
    let coinsEarned = habit.baseCoins;

    if (streakInfo.lastCompletedDate === todayStr) {
    } else if (DateUtils.isYesterday(streakInfo.lastCompletedDate) || streakInfo.lastCompletedDate === '') {
      streakInfo.currentStreak += 1;
      if (streakInfo.currentStreak > streakInfo.longestStreak) {
        streakInfo.longestStreak = streakInfo.currentStreak;
      }
    } else {
      streakInfo.currentStreak = 1;
    }

    streakInfo.lastCompletedDate = todayStr;

    if (streakInfo.currentStreak >= 7) {
      expEarned = Math.floor(expEarned * 1.5);
      coinsEarned = Math.floor(coinsEarned * 1.5);
    } else if (streakInfo.currentStreak >= 3) {
      expEarned = Math.floor(expEarned * 1.2);
      coinsEarned = Math.floor(coinsEarned * 1.2);
    }

    const newRecord: HabitRecord = {
      id: IdGenerator.generateRecordId(),
      habitId,
      date: todayStr,
      completed: true,
      expEarned,
      coinsEarned,
      completedAt: Date.now()
    };

    records.push(newRecord);

    const streakIndex = streaks.findIndex(s => s.habitId === habitId);
    if (streakIndex === -1) {
      streaks.push(streakInfo);
    } else {
      streaks[streakIndex] = streakInfo;
    }

    await this.storage.saveHabitRecords(records);
    await this.storage.saveStreaks(streaks);

    return { record: newRecord, streakInfo };
  }

  async isHabitCompletedToday(habitId: string): Promise<boolean> {
    const todayRecords = await this.getTodayRecords();
    return todayRecords.some(r => r.habitId === habitId && r.completed);
  }

  async getTodayCompletionStats(): Promise<{ total: number; completed: number; rate: number }> {
    const todayHabits = await this.getTodayHabits();
    const todayRecords = await this.getTodayRecords();

    const completedIds = todayRecords
      .filter(r => r.completed)
      .map(r => r.habitId);

    const completed = todayHabits.filter(h => completedIds.includes(h.id)).length;
    const total = todayHabits.length;
    const rate = total > 0 ? (completed / total) * 100 : 0;

    return { total, completed, rate };
  }
}

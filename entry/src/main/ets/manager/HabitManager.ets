import { Habit, HabitRecord, StreakInfo, HabitFrequency, DifficultyLevel, CreateHabitData, HabitUpdates, CompleteHabitResult, TodayCompletionStats } from '../model/Habit';
import { StorageManager } from '../utils/StorageManager';
import { isToday, isYesterday, getDayOfWeek } from '../utils/DateUtils';
import { generateHabitId, generateRecordId } from '../utils/IdGenerator';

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
    const result: Habit[] = [];
    for (let i = 0; i < habits.length; i++) {
      if (habits[i].isActive) {
        result.push(habits[i]);
      }
    }
    return result;
  }

  async getTodayHabits(): Promise<Habit[]> {
    const habits = await this.getActiveHabits();
    const today = new Date();
    const todayWeekDay = getDayOfWeek(today);
    const result: Habit[] = [];

    for (let i = 0; i < habits.length; i++) {
      const habit = habits[i];
      let shouldInclude = false;

      if (habit.frequency === HabitFrequency.DAILY) {
        shouldInclude = true;
      } else if (habit.frequency === HabitFrequency.WEEKLY) {
        shouldInclude = todayWeekDay === 1;
      } else if (habit.frequency === HabitFrequency.CUSTOM) {
        for (let j = 0; j < habit.customDays.length; j++) {
          if (habit.customDays[j] === todayWeekDay) {
            shouldInclude = true;
            break;
          }
        }
      }

      if (shouldInclude) {
        result.push(habit);
      }
    }

    return result;
  }

  async createHabit(habitData: CreateHabitData): Promise<Habit> {
    const habits = await this.getHabits();

    let baseExp = 10;
    let baseCoins = 5;

    if (habitData.difficulty === DifficultyLevel.EASY) {
      baseExp = 10;
      baseCoins = 5;
    } else if (habitData.difficulty === DifficultyLevel.MEDIUM) {
      baseExp = 20;
      baseCoins = 10;
    } else if (habitData.difficulty === DifficultyLevel.HARD) {
      baseExp = 30;
      baseCoins = 15;
    }

    let customDays: number[] = [];
    if (habitData.frequency === HabitFrequency.DAILY) {
      customDays = [1, 2, 3, 4, 5, 6, 7];
    } else if (habitData.frequency === HabitFrequency.WEEKLY) {
      customDays = [1];
    } else if (habitData.frequency === HabitFrequency.CUSTOM) {
      customDays = habitData.customDays;
    }

    const newHabit: Habit = {
      id: generateHabitId(),
      name: habitData.name,
      description: habitData.description,
      icon: habitData.icon,
      color: habitData.color,
      frequency: habitData.frequency,
      customDays,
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

  applyHabitUpdates(habit: Habit, updates: HabitUpdates): Habit {
    const result: Habit = {
      id: habit.id,
      name: updates.name !== undefined ? updates.name : habit.name,
      description: updates.description !== undefined ? updates.description : habit.description,
      icon: updates.icon !== undefined ? updates.icon : habit.icon,
      color: updates.color !== undefined ? updates.color : habit.color,
      frequency: updates.frequency !== undefined ? updates.frequency : habit.frequency,
      customDays: updates.customDays !== undefined ? updates.customDays : habit.customDays,
      reminderTime: updates.reminderTime !== undefined ? updates.reminderTime : habit.reminderTime,
      difficulty: updates.difficulty !== undefined ? updates.difficulty : habit.difficulty,
      baseExp: updates.baseExp !== undefined ? updates.baseExp : habit.baseExp,
      baseCoins: updates.baseCoins !== undefined ? updates.baseCoins : habit.baseCoins,
      createdAt: habit.createdAt,
      isActive: updates.isActive !== undefined ? updates.isActive : habit.isActive
    };
    return result;
  }

  async updateHabit(habitId: string, updates: HabitUpdates): Promise<Habit | null> {
    const habits = await this.getHabits();
    let targetIndex = -1;

    for (let i = 0; i < habits.length; i++) {
      if (habits[i].id === habitId) {
        targetIndex = i;
        break;
      }
    }

    if (targetIndex === -1) {
      return null;
    }

    habits[targetIndex] = this.applyHabitUpdates(habits[targetIndex], updates);
    await this.storage.saveHabits(habits);

    return habits[targetIndex];
  }

  async deleteHabit(habitId: string): Promise<void> {
    const habits = await this.getHabits();
    const filteredHabits: Habit[] = [];
    for (let i = 0; i < habits.length; i++) {
      if (habits[i].id !== habitId) {
        filteredHabits.push(habits[i]);
      }
    }
    await this.storage.saveHabits(filteredHabits);

    const records = await this.getHabitRecords();
    const filteredRecords: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      if (records[i].habitId !== habitId) {
        filteredRecords.push(records[i]);
      }
    }
    await this.storage.saveHabitRecords(filteredRecords);

    const streaks = await this.getStreaks();
    const filteredStreaks: StreakInfo[] = [];
    for (let i = 0; i < streaks.length; i++) {
      if (streaks[i].habitId !== habitId) {
        filteredStreaks.push(streaks[i]);
      }
    }
    await this.storage.saveStreaks(filteredStreaks);
  }

  async getHabitRecords(): Promise<HabitRecord[]> {
    return this.storage.getHabitRecords();
  }

  async getTodayRecords(): Promise<HabitRecord[]> {
    const records = await this.getHabitRecords();
    const result: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      if (isToday(records[i].date)) {
        result.push(records[i]);
      }
    }
    return result;
  }

  async getRecordsByHabitId(habitId: string): Promise<HabitRecord[]> {
    const records = await this.getHabitRecords();
    const result: HabitRecord[] = [];
    for (let i = 0; i < records.length; i++) {
      if (records[i].habitId === habitId) {
        result.push(records[i]);
      }
    }
    return result;
  }

  async getStreaks(): Promise<StreakInfo[]> {
    return this.storage.getStreaks();
  }

  async getStreakByHabitId(habitId: string): Promise<StreakInfo | null> {
    const streaks = await this.getStreaks();
    for (let i = 0; i < streaks.length; i++) {
      if (streaks[i].habitId === habitId) {
        return streaks[i];
      }
    }
    return null;
  }

  formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  async completeHabit(habitId: string): Promise<CompleteHabitResult> {
    const habits = await this.getHabits();
    let habit: Habit | null = null;

    for (let i = 0; i < habits.length; i++) {
      if (habits[i].id === habitId) {
        habit = habits[i];
        break;
      }
    }

    if (!habit) {
      throw new Error('Habit not found');
    }

    const todayStr = this.formatDate(new Date());
    const records = await this.getHabitRecords();

    let existingRecord: HabitRecord | null = null;
    for (let i = 0; i < records.length; i++) {
      if (records[i].habitId === habitId && records[i].date === todayStr) {
        existingRecord = records[i];
        break;
      }
    }

    if (existingRecord && existingRecord.completed) {
      throw new Error('Habit already completed today');
    }

    const streaks = await this.getStreaks();
    let streakInfo: StreakInfo | null = null;

    for (let i = 0; i < streaks.length; i++) {
      if (streaks[i].habitId === habitId) {
        streakInfo = streaks[i];
        break;
      }
    }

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
    } else if (isYesterday(streakInfo.lastCompletedDate) || streakInfo.lastCompletedDate === '') {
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
      id: generateRecordId(),
      habitId,
      date: todayStr,
      completed: true,
      expEarned,
      coinsEarned,
      completedAt: Date.now()
    };

    records.push(newRecord);

    let streakIndex = -1;
    for (let i = 0; i < streaks.length; i++) {
      if (streaks[i].habitId === habitId) {
        streakIndex = i;
        break;
      }
    }

    if (streakIndex === -1) {
      streaks.push(streakInfo);
    } else {
      streaks[streakIndex] = streakInfo;
    }

    await this.storage.saveHabitRecords(records);
    await this.storage.saveStreaks(streaks);

    const result: CompleteHabitResult = {
      record: newRecord,
      streakInfo
    };

    return result;
  }

  async isHabitCompletedToday(habitId: string): Promise<boolean> {
    const todayRecords = await this.getTodayRecords();
    for (let i = 0; i < todayRecords.length; i++) {
      if (todayRecords[i].habitId === habitId && todayRecords[i].completed) {
        return true;
      }
    }
    return false;
  }

  async getTodayCompletionStats(): Promise<TodayCompletionStats> {
    const todayHabits = await this.getTodayHabits();
    const todayRecords = await this.getTodayRecords();

    const completedIds: string[] = [];
    for (let i = 0; i < todayRecords.length; i++) {
      if (todayRecords[i].completed) {
        completedIds.push(todayRecords[i].habitId);
      }
    }

    let completed = 0;
    for (let i = 0; i < todayHabits.length; i++) {
      for (let j = 0; j < completedIds.length; j++) {
        if (todayHabits[i].id === completedIds[j]) {
          completed++;
          break;
        }
      }
    }

    const total = todayHabits.length;
    const rate = total > 0 ? (completed / total) * 100 : 0;

    const result: TodayCompletionStats = {
      total,
      completed,
      rate
    };

    return result;
  }
}

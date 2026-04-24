import preferences from '@ohos.data.preferences';
import { Habit, HabitRecord, StreakInfo } from '../model/Habit';
import { User, Achievement, LevelConfig } from '../model/User';

const STORE_NAME = 'HabitTrackerStore';

const KEY_USER = 'user';
const KEY_HABITS = 'habits';
const KEY_HABIT_RECORDS = 'habitRecords';
const KEY_STREAKS = 'streaks';
const KEY_ACHIEVEMENTS = 'achievements';
const KEY_LEVEL_CONFIGS = 'levelConfigs';

export class StorageManager {
  private static instance: StorageManager;
  private preferences: preferences.Preferences | null = null;
  private context: Context | null = null;

  private constructor() {}

  static getInstance(): StorageManager {
    if (!StorageManager.instance) {
      StorageManager.instance = new StorageManager();
    }
    return StorageManager.instance;
  }

  async init(context: Context): Promise<void> {
    this.context = context;
    try {
      this.preferences = await preferences.getPreferences(context, STORE_NAME);
    } catch (err) {
      console.error(`Failed to init preferences: ${err}`);
    }
  }

  async getUser(): Promise<User | null> {
    if (!this.preferences) return null;
    try {
      const value = await this.preferences.get(KEY_USER, '');
      if (value) {
        return JSON.parse(value as string) as User;
      }
    } catch (err) {
      console.error(`Failed to get user: ${err}`);
    }
    return null;
  }

  async saveUser(user: User): Promise<void> {
    if (!this.preferences) return;
    try {
      await this.preferences.put(KEY_USER, JSON.stringify(user));
      await this.preferences.flush();
    } catch (err) {
      console.error(`Failed to save user: ${err}`);
    }
  }

  async getHabits(): Promise<Habit[]> {
    if (!this.preferences) return [];
    try {
      const value = await this.preferences.get(KEY_HABITS, '[]');
      return JSON.parse(value as string) as Habit[];
    } catch (err) {
      console.error(`Failed to get habits: ${err}`);
      return [];
    }
  }

  async saveHabits(habits: Habit[]): Promise<void> {
    if (!this.preferences) return;
    try {
      await this.preferences.put(KEY_HABITS, JSON.stringify(habits));
      await this.preferences.flush();
    } catch (err) {
      console.error(`Failed to save habits: ${err}`);
    }
  }

  async getHabitRecords(): Promise<HabitRecord[]> {
    if (!this.preferences) return [];
    try {
      const value = await this.preferences.get(KEY_HABIT_RECORDS, '[]');
      return JSON.parse(value as string) as HabitRecord[];
    } catch (err) {
      console.error(`Failed to get habit records: ${err}`);
      return [];
    }
  }

  async saveHabitRecords(records: HabitRecord[]): Promise<void> {
    if (!this.preferences) return;
    try {
      await this.preferences.put(KEY_HABIT_RECORDS, JSON.stringify(records));
      await this.preferences.flush();
    } catch (err) {
      console.error(`Failed to save habit records: ${err}`);
    }
  }

  async getStreaks(): Promise<StreakInfo[]> {
    if (!this.preferences) return [];
    try {
      const value = await this.preferences.get(KEY_STREAKS, '[]');
      return JSON.parse(value as string) as StreakInfo[];
    } catch (err) {
      console.error(`Failed to get streaks: ${err}`);
      return [];
    }
  }

  async saveStreaks(streaks: StreakInfo[]): Promise<void> {
    if (!this.preferences) return;
    try {
      await this.preferences.put(KEY_STREAKS, JSON.stringify(streaks));
      await this.preferences.flush();
    } catch (err) {
      console.error(`Failed to save streaks: ${err}`);
    }
  }

  async getAchievements(): Promise<Achievement[]> {
    if (!this.preferences) return [];
    try {
      const value = await this.preferences.get(KEY_ACHIEVEMENTS, '[]');
      return JSON.parse(value as string) as Achievement[];
    } catch (err) {
      console.error(`Failed to get achievements: ${err}`);
      return [];
    }
  }

  async saveAchievements(achievements: Achievement[]): Promise<void> {
    if (!this.preferences) return;
    try {
      await this.preferences.put(KEY_ACHIEVEMENTS, JSON.stringify(achievements));
      await this.preferences.flush();
    } catch (err) {
      console.error(`Failed to save achievements: ${err}`);
    }
  }

  async getLevelConfigs(): Promise<LevelConfig[]> {
    if (!this.preferences) return [];
    try {
      const value = await this.preferences.get(KEY_LEVEL_CONFIGS, '[]');
      return JSON.parse(value as string) as LevelConfig[];
    } catch (err) {
      console.error(`Failed to get level configs: ${err}`);
      return [];
    }
  }

  async saveLevelConfigs(configs: LevelConfig[]): Promise<void> {
    if (!this.preferences) return;
    try {
      await this.preferences.put(KEY_LEVEL_CONFIGS, JSON.stringify(configs));
      await this.preferences.flush();
    } catch (err) {
      console.error(`Failed to save level configs: ${err}`);
    }
  }
}

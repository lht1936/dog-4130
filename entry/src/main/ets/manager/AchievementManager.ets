import { Achievement, AchievementType, AchievementRequirement, AchievementDef, AchievementProgress } from '../model/User';
import { StreakInfo, HabitRecord } from '../model/Habit';
import { StorageManager } from '../utils/StorageManager';
import { HabitManager } from './HabitManager';
import { UserManager } from './UserManager';

const DEFAULT_ACHIEVEMENTS: AchievementDef[] = [
  {
    id: 'ach_first_habit',
    name: '迈出第一步',
    description: '创建第一个习惯',
    icon: '🚀',
    type: AchievementType.HABITS,
    requirement: { type: 'create_habit', value: 1 }
  },
  {
    id: 'ach_streak_3',
    name: '三天坚持',
    description: '连续打卡3天',
    icon: '🔥',
    type: AchievementType.STREAK,
    requirement: { type: 'streak', value: 3 }
  },
  {
    id: 'ach_streak_7',
    name: '一周达人',
    description: '连续打卡7天',
    icon: '⭐',
    type: AchievementType.STREAK,
    requirement: { type: 'streak', value: 7 }
  },
  {
    id: 'ach_streak_14',
    name: '两周坚持',
    description: '连续打卡14天',
    icon: '💎',
    type: AchievementType.STREAK,
    requirement: { type: 'streak', value: 14 }
  },
  {
    id: 'ach_streak_30',
    name: '一月之星',
    description: '连续打卡30天',
    icon: '👑',
    type: AchievementType.STREAK,
    requirement: { type: 'streak', value: 30 }
  },
  {
    id: 'ach_completion_10',
    name: '小有成就',
    description: '完成10次习惯打卡',
    icon: '🎯',
    type: AchievementType.COMPLETION,
    requirement: { type: 'total_completions', value: 10 }
  },
  {
    id: 'ach_completion_50',
    name: '习惯成自然',
    description: '完成50次习惯打卡',
    icon: '💪',
    type: AchievementType.COMPLETION,
    requirement: { type: 'total_completions', value: 50 }
  },
  {
    id: 'ach_completion_100',
    name: '百次达人',
    description: '完成100次习惯打卡',
    icon: '🏆',
    type: AchievementType.COMPLETION,
    requirement: { type: 'total_completions', value: 100 }
  },
  {
    id: 'ach_level_3',
    name: '渐入佳境',
    description: '达到3级',
    icon: '📈',
    type: AchievementType.LEVEL,
    requirement: { type: 'level', value: 3 }
  },
  {
    id: 'ach_level_5',
    name: '熟能生巧',
    description: '达到5级',
    icon: '🌟',
    type: AchievementType.LEVEL,
    requirement: { type: 'level', value: 5 }
  },
  {
    id: 'ach_level_10',
    name: '登峰造极',
    description: '达到10级',
    icon: '🏅',
    type: AchievementType.LEVEL,
    requirement: { type: 'level', value: 10 }
  },
  {
    id: 'ach_habits_3',
    name: '多管齐下',
    description: '同时进行3个习惯',
    icon: '🎨',
    type: AchievementType.HABITS,
    requirement: { type: 'active_habits', value: 3 }
  },
  {
    id: 'ach_habits_5',
    name: '习惯大师',
    description: '同时进行5个习惯',
    icon: '🦸',
    type: AchievementType.HABITS,
    requirement: { type: 'active_habits', value: 5 }
  }
];

export class AchievementManager {
  private static instance: AchievementManager;
  private storage: StorageManager;
  private habitManager: HabitManager;
  private userManager: UserManager;

  private constructor() {
    this.storage = StorageManager.getInstance();
    this.habitManager = HabitManager.getInstance();
    this.userManager = UserManager.getInstance();
  }

  static getInstance(): AchievementManager {
    if (!AchievementManager.instance) {
      AchievementManager.instance = new AchievementManager();
    }
    return AchievementManager.instance;
  }

  convertDefToAchievement(def: AchievementDef): Achievement {
    const result: Achievement = {
      id: def.id,
      name: def.name,
      description: def.description,
      icon: def.icon,
      type: def.type,
      requirement: def.requirement,
      unlocked: false,
      unlockedAt: 0
    };
    return result;
  }

  async initAchievements(): Promise<void> {
    const existingAchievements = await this.storage.getAchievements();
    if (existingAchievements.length === 0) {
      const achievements: Achievement[] = [];
      for (let i = 0; i < DEFAULT_ACHIEVEMENTS.length; i++) {
        achievements.push(this.convertDefToAchievement(DEFAULT_ACHIEVEMENTS[i]));
      }
      await this.storage.saveAchievements(achievements);
    }
  }

  async getAchievements(): Promise<Achievement[]> {
    return this.storage.getAchievements();
  }

  async getUnlockedAchievements(): Promise<Achievement[]> {
    const achievements = await this.getAchievements();
    const result: Achievement[] = [];
    for (let i = 0; i < achievements.length; i++) {
      if (achievements[i].unlocked) {
        result.push(achievements[i]);
      }
    }
    return result;
  }

  async getLockedAchievements(): Promise<Achievement[]> {
    const achievements = await this.getAchievements();
    const result: Achievement[] = [];
    for (let i = 0; i < achievements.length; i++) {
      if (!achievements[i].unlocked) {
        result.push(achievements[i]);
      }
    }
    return result;
  }

  findMaxLongestStreak(streaks: StreakInfo[]): number {
    if (streaks.length === 0) {
      return 0;
    }
    let max = 0;
    for (let i = 0; i < streaks.length; i++) {
      if (streaks[i].longestStreak > max) {
        max = streaks[i].longestStreak;
      }
    }
    return max;
  }

  countCompletedRecords(records: HabitRecord[]): number {
    let count = 0;
    for (let i = 0; i < records.length; i++) {
      if (records[i].completed) {
        count++;
      }
    }
    return count;
  }

  async checkAndUnlockAchievements(): Promise<Achievement[]> {
    const achievements = await this.getAchievements();
    const newlyUnlocked: Achievement[] = [];

    const user = await this.userManager.getUser();
    const streaks = await this.habitManager.getStreaks();
    const records = await this.habitManager.getHabitRecords();
    const activeHabits = await this.habitManager.getActiveHabits();

    const maxStreak = this.findMaxLongestStreak(streaks);
    const totalCompletions = this.countCompletedRecords(records);

    for (let i = 0; i < achievements.length; i++) {
      const achievement = achievements[i];
      if (achievement.unlocked) {
        continue;
      }

      let shouldUnlock = false;
      const reqType = achievement.requirement.type;
      const reqValue = achievement.requirement.value;

      if (reqType === 'streak') {
        shouldUnlock = maxStreak >= reqValue;
      } else if (reqType === 'total_completions') {
        shouldUnlock = totalCompletions >= reqValue;
      } else if (reqType === 'level') {
        shouldUnlock = user.level >= reqValue;
      } else if (reqType === 'active_habits' || reqType === 'create_habit') {
        shouldUnlock = activeHabits.length >= reqValue;
      }

      if (shouldUnlock) {
        achievement.unlocked = true;
        achievement.unlockedAt = Date.now();
        newlyUnlocked.push(achievement);
      }
    }

    if (newlyUnlocked.length > 0) {
      await this.storage.saveAchievements(achievements);
    }

    return newlyUnlocked;
  }

  async unlockAchievement(achievementId: string): Promise<boolean> {
    const achievements = await this.getAchievements();
    let targetAchievement: Achievement | null = null;

    for (let i = 0; i < achievements.length; i++) {
      if (achievements[i].id === achievementId) {
        targetAchievement = achievements[i];
        break;
      }
    }

    if (!targetAchievement || targetAchievement.unlocked) {
      return false;
    }

    targetAchievement.unlocked = true;
    targetAchievement.unlockedAt = Date.now();
    await this.storage.saveAchievements(achievements);

    return true;
  }

  async getAchievementProgress(): Promise<AchievementProgress[]> {
    const achievements = await this.getAchievements();
    const user = await this.userManager.getUser();
    const streaks = await this.habitManager.getStreaks();
    const records = await this.habitManager.getHabitRecords();
    const activeHabits = await this.habitManager.getActiveHabits();

    const maxStreak = this.findMaxLongestStreak(streaks);
    const totalCompletions = this.countCompletedRecords(records);

    const result: AchievementProgress[] = [];

    for (let i = 0; i < achievements.length; i++) {
      const achievement = achievements[i];
      let progress = 0;
      const total = achievement.requirement.value;
      const reqType = achievement.requirement.type;

      if (reqType === 'streak') {
        progress = maxStreak;
      } else if (reqType === 'total_completions') {
        progress = totalCompletions;
      } else if (reqType === 'level') {
        progress = user.level;
      } else if (reqType === 'active_habits' || reqType === 'create_habit') {
        progress = activeHabits.length;
      }

      const progressItem: AchievementProgress = {
        achievement,
        progress: Math.min(progress, total),
        total
      };
      result.push(progressItem);
    }

    return result;
  }
}

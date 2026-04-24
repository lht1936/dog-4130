import { Achievement, AchievementType, AchievementRequirement } from '../model/User';
import { StorageManager } from '../utils/StorageManager';
import { HabitManager } from './HabitManager';
import { UserManager } from './UserManager';

const DEFAULT_ACHIEVEMENTS: Omit<Achievement, 'unlocked' | 'unlockedAt'>[] = [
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

  async initAchievements(): Promise<void> {
    const existingAchievements = await this.storage.getAchievements();
    if (existingAchievements.length === 0) {
      const achievements: Achievement[] = DEFAULT_ACHIEVEMENTS.map(a => ({
        ...a,
        unlocked: false,
        unlockedAt: 0
      }));
      await this.storage.saveAchievements(achievements);
    }
  }

  async getAchievements(): Promise<Achievement[]> {
    return this.storage.getAchievements();
  }

  async getUnlockedAchievements(): Promise<Achievement[]> {
    const achievements = await this.getAchievements();
    return achievements.filter(a => a.unlocked);
  }

  async getLockedAchievements(): Promise<Achievement[]> {
    const achievements = await this.getAchievements();
    return achievements.filter(a => !a.unlocked);
  }

  async checkAndUnlockAchievements(): Promise<Achievement[]> {
    const achievements = await this.getAchievements();
    const lockedAchievements = achievements.filter(a => !a.unlocked);
    const newlyUnlocked: Achievement[] = [];

    const user = await this.userManager.getUser();
    const streaks = await this.habitManager.getStreaks();
    const records = await this.habitManager.getHabitRecords();
    const activeHabits = await this.habitManager.getActiveHabits();

    const maxStreak = streaks.length > 0
      ? Math.max(...streaks.map(s => s.longestStreak))
      : 0;

    const totalCompletions = records.filter(r => r.completed).length;

    for (const achievement of lockedAchievements) {
      let shouldUnlock = false;

      switch (achievement.requirement.type) {
        case 'streak':
          shouldUnlock = maxStreak >= achievement.requirement.value;
          break;
        case 'total_completions':
          shouldUnlock = totalCompletions >= achievement.requirement.value;
          break;
        case 'level':
          shouldUnlock = user.level >= achievement.requirement.value;
          break;
        case 'active_habits':
          shouldUnlock = activeHabits.length >= achievement.requirement.value;
          break;
        case 'create_habit':
          shouldUnlock = activeHabits.length >= achievement.requirement.value;
          break;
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
    const achievement = achievements.find(a => a.id === achievementId);

    if (!achievement || achievement.unlocked) {
      return false;
    }

    achievement.unlocked = true;
    achievement.unlockedAt = Date.now();
    await this.storage.saveAchievements(achievements);

    return true;
  }

  async getAchievementProgress(): Promise<{ achievement: Achievement; progress: number; total: number }[]> {
    const achievements = await this.getAchievements();
    const user = await this.userManager.getUser();
    const streaks = await this.habitManager.getStreaks();
    const records = await this.habitManager.getHabitRecords();
    const activeHabits = await this.habitManager.getActiveHabits();

    const maxStreak = streaks.length > 0
      ? Math.max(...streaks.map(s => s.longestStreak))
      : 0;

    const totalCompletions = records.filter(r => r.completed).length;

    return achievements.map(achievement => {
      let progress = 0;
      const total = achievement.requirement.value;

      switch (achievement.requirement.type) {
        case 'streak':
          progress = maxStreak;
          break;
        case 'total_completions':
          progress = totalCompletions;
          break;
        case 'level':
          progress = user.level;
          break;
        case 'active_habits':
        case 'create_habit':
          progress = activeHabits.length;
          break;
      }

      return {
        achievement,
        progress: Math.min(progress, total),
        total
      };
    });
  }
}

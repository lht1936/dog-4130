import { User, LevelConfig } from '../model/User';
import { StorageManager } from '../utils/StorageManager';
import { IdGenerator } from '../utils/IdGenerator';

const DEFAULT_LEVEL_CONFIGS: LevelConfig[] = [
  { level: 1, expRequired: 0, title: '新手' },
  { level: 2, expRequired: 100, title: '学徒' },
  { level: 3, expRequired: 250, title: '入门者' },
  { level: 4, expRequired: 500, title: '实践者' },
  { level: 5, expRequired: 800, title: '熟练者' },
  { level: 6, expRequired: 1200, title: '达人' },
  { level: 7, expRequired: 1700, title: '专家' },
  { level: 8, expRequired: 2300, title: '大师' },
  { level: 9, expRequired: 3000, title: '宗师' },
  { level: 10, expRequired: 4000, title: '传奇' }
];

export class UserManager {
  private static instance: UserManager;
  private storage: StorageManager;

  private constructor() {
    this.storage = StorageManager.getInstance();
  }

  static getInstance(): UserManager {
    if (!UserManager.instance) {
      UserManager.instance = new UserManager();
    }
    return UserManager.instance;
  }

  async initLevelConfigs(): Promise<void> {
    const existingConfigs = await this.storage.getLevelConfigs();
    if (existingConfigs.length === 0) {
      await this.storage.saveLevelConfigs(DEFAULT_LEVEL_CONFIGS);
    }
  }

  async getLevelConfigs(): Promise<LevelConfig[]> {
    const configs = await this.storage.getLevelConfigs();
    if (configs.length === 0) {
      return DEFAULT_LEVEL_CONFIGS;
    }
    return configs;
  }

  async getUser(): Promise<User> {
    let user = await this.storage.getUser();

    if (!user) {
      user = {
        id: IdGenerator.generateId(),
        nickname: '习惯达人',
        avatar: '',
        level: 1,
        exp: 0,
        expToNextLevel: 100,
        coins: 0,
        totalDays: 0,
        totalHabitsCompleted: 0,
        createdAt: Date.now()
      };
      await this.storage.saveUser(user);
    }

    return user;
  }

  async updateUser(updates: Partial<User>): Promise<User> {
    const user = await this.getUser();
    const updatedUser = { ...user, ...updates };
    await this.storage.saveUser(updatedUser);
    return updatedUser;
  }

  async addExp(expAmount: number): Promise<{ user: User; leveledUp: boolean; oldLevel: number; newLevel: number }> {
    const user = await this.getUser();
    const levelConfigs = await this.getLevelConfigs();

    let newExp = user.exp + expAmount;
    let newLevel = user.level;
    let expToNextLevel = user.expToNextLevel;
    let leveledUp = false;
    const oldLevel = user.level;

    for (let i = newLevel; i < levelConfigs.length; i++) {
      const nextConfig = levelConfigs[i];
      if (newExp >= nextConfig.expRequired) {
        newLevel = i + 1;
        leveledUp = true;
      } else {
        expToNextLevel = nextConfig.expRequired - newExp;
        break;
      }
    }

    if (newLevel >= levelConfigs.length) {
      expToNextLevel = 0;
    }

    const updatedUser = await this.updateUser({
      exp: newExp,
      level: newLevel,
      expToNextLevel
    });

    return {
      user: updatedUser,
      leveledUp,
      oldLevel,
      newLevel
    };
  }

  async addCoins(coinsAmount: number): Promise<User> {
    const user = await this.getUser();
    return this.updateUser({
      coins: user.coins + coinsAmount
    });
  }

  async incrementTotalDays(): Promise<User> {
    const user = await this.getUser();
    return this.updateUser({
      totalDays: user.totalDays + 1
    });
  }

  async incrementTotalHabitsCompleted(): Promise<User> {
    const user = await this.getUser();
    return this.updateUser({
      totalHabitsCompleted: user.totalHabitsCompleted + 1
    });
  }

  async getCurrentLevelConfig(): Promise<LevelConfig> {
    const user = await this.getUser();
    const levelConfigs = await this.getLevelConfigs();
    return levelConfigs[user.level - 1] || levelConfigs[0];
  }

  async getExpProgress(): Promise<number> {
    const user = await this.getUser();
    const levelConfigs = await this.getLevelConfigs();
    const currentConfig = levelConfigs[user.level - 1];
    const nextConfig = levelConfigs[user.level];

    if (!nextConfig || nextConfig.expRequired === 0) {
      return 100;
    }

    const expInCurrentLevel = user.exp - currentConfig.expRequired;
    const expNeeded = nextConfig.expRequired - currentConfig.expRequired;

    return (expInCurrentLevel / expNeeded) * 100;
  }
}

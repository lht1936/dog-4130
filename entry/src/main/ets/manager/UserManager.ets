import { User, LevelConfig, UserUpdates, AddExpResult } from '../model/User';
import { StorageManager } from '../utils/StorageManager';
import { generateId } from '../utils/IdGenerator';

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
        id: generateId(),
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

  applyUpdates(user: User, updates: UserUpdates): User {
    const result: User = {
      id: user.id,
      nickname: updates.nickname !== undefined ? updates.nickname : user.nickname,
      avatar: updates.avatar !== undefined ? updates.avatar : user.avatar,
      level: updates.level !== undefined ? updates.level : user.level,
      exp: updates.exp !== undefined ? updates.exp : user.exp,
      expToNextLevel: updates.expToNextLevel !== undefined ? updates.expToNextLevel : user.expToNextLevel,
      coins: updates.coins !== undefined ? updates.coins : user.coins,
      totalDays: updates.totalDays !== undefined ? updates.totalDays : user.totalDays,
      totalHabitsCompleted: updates.totalHabitsCompleted !== undefined ? updates.totalHabitsCompleted : user.totalHabitsCompleted,
      createdAt: user.createdAt
    };
    return result;
  }

  async updateUser(updates: UserUpdates): Promise<User> {
    const user = await this.getUser();
    const updatedUser = this.applyUpdates(user, updates);
    await this.storage.saveUser(updatedUser);
    return updatedUser;
  }

  async addExp(expAmount: number): Promise<AddExpResult> {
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

    const result: AddExpResult = {
      user: updatedUser,
      leveledUp,
      oldLevel,
      newLevel
    };

    return result;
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

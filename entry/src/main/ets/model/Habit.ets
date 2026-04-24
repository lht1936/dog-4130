export enum HabitFrequency {
  DAILY = 'daily',
  WEEKLY = 'weekly',
  CUSTOM = 'custom'
}

export enum DifficultyLevel {
  EASY = 'easy',
  MEDIUM = 'medium',
  HARD = 'hard'
}

export interface Habit {
  id: string;
  name: string;
  description: string;
  icon: string;
  color: string;
  frequency: HabitFrequency;
  customDays: number[];
  reminderTime: string;
  difficulty: DifficultyLevel;
  baseExp: number;
  baseCoins: number;
  createdAt: number;
  isActive: boolean;
}

export interface HabitRecord {
  id: string;
  habitId: string;
  date: string;
  completed: boolean;
  expEarned: number;
  coinsEarned: number;
  completedAt: number;
}

export interface StreakInfo {
  habitId: string;
  currentStreak: number;
  longestStreak: number;
  lastCompletedDate: string;
}

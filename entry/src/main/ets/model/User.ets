export interface User {
  id: string;
  nickname: string;
  avatar: string;
  level: number;
  exp: number;
  expToNextLevel: number;
  coins: number;
  totalDays: number;
  totalHabitsCompleted: number;
  createdAt: number;
}

export interface UserUpdates {
  nickname?: string;
  avatar?: string;
  level?: number;
  exp?: number;
  expToNextLevel?: number;
  coins?: number;
  totalDays?: number;
  totalHabitsCompleted?: number;
}

export interface AddExpResult {
  user: User;
  leveledUp: boolean;
  oldLevel: number;
  newLevel: number;
}

export interface AchievementDef {
  id: string;
  name: string;
  description: string;
  icon: string;
  type: AchievementType;
  requirement: AchievementRequirement;
}

export interface AchievementProgress {
  achievement: Achievement;
  progress: number;
  total: number;
}

export interface Achievement {
  id: string;
  name: string;
  description: string;
  icon: string;
  type: AchievementType;
  requirement: AchievementRequirement;
  unlocked: boolean;
  unlockedAt: number;
}

export enum AchievementType {
  STREAK = 'streak',
  COMPLETION = 'completion',
  LEVEL = 'level',
  HABITS = 'habits',
  SPECIAL = 'special'
}

export interface AchievementRequirement {
  type: string;
  value: number;
  habitType?: string;
}

export interface LevelConfig {
  level: number;
  expRequired: number;
  title: string;
}

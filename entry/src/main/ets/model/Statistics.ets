export interface DailyStatistics {
  date: string;
  totalHabits: number;
  completedHabits: number;
  completionRate: number;
  expEarned: number;
  coinsEarned: number;
}

export interface WeeklyStatistics {
  startDate: string;
  endDate: string;
  totalHabits: number;
  completedHabits: number;
  completionRate: number;
  totalDaysActive: number;
  avgCompletionRate: number;
  dailyBreakdown: DailyStatistics[];
  topHabits: HabitStatistics[];
}

export interface MonthlyStatistics {
  year: number;
  month: number;
  totalHabits: number;
  completedHabits: number;
  completionRate: number;
  totalDaysActive: number;
  longestStreak: number;
  weeklyBreakdown: WeeklyStatistics[];
  habitTrends: HabitTrend[];
}

export interface HabitStatistics {
  habitId: string;
  habitName: string;
  totalCompletions: number;
  completionRate: number;
  currentStreak: number;
  longestStreak: number;
}

export interface HabitTrend {
  habitId: string;
  habitName: string;
  weeklyData: number[];
  trendDirection: string;
}

export interface OverallStatistics {
  totalDaysActive: number;
  totalHabitsCompleted: number;
  currentStreak: number;
  longestStreak: number;
  avgCompletionRate: number;
}

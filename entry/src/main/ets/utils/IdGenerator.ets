export class IdGenerator {
  private static counter: number = 0;

  static generateId(): string {
    const timestamp = Date.now().toString(36);
    const random = Math.random().toString(36).substring(2, 8);
    this.counter = (this.counter + 1) % 1000;
    const counterStr = this.counter.toString(36).padStart(3, '0');
    return `${timestamp}-${random}-${counterStr}`;
  }

  static generateHabitId(): string {
    return `habit_${this.generateId()}`;
  }

  static generateRecordId(): string {
    return `record_${this.generateId()}`;
  }

  static generateAchievementId(): string {
    return `achievement_${this.generateId()}`;
  }
}

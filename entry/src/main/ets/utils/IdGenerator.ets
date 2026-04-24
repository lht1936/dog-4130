let idCounter: number = 0;

export function generateId(): string {
  const timestamp = Date.now().toString(36);
  const random = Math.random().toString(36).substring(2, 8);
  idCounter = (idCounter + 1) % 1000;
  const counterStr = idCounter.toString(36).padStart(3, '0');
  return `${timestamp}-${random}-${counterStr}`;
}

export function generateHabitId(): string {
  return `habit_${generateId()}`;
}

export function generateRecordId(): string {
  return `record_${generateId()}`;
}

export function generateAchievementId(): string {
  return `achievement_${generateId()}`;
}

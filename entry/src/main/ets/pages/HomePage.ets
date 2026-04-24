import router from '@ohos.router';
import { Habit, HabitFrequency, DifficultyLevel } from '../model/Habit';
import { User } from '../model/User';
import { HabitManager } from '../manager/HabitManager';
import { UserManager } from '../manager/UserManager';
import { AchievementManager } from '../manager/AchievementManager';
import { DateUtils } from '../utils/DateUtils';

@Entry
@Component
struct HomePage {
  @State todayHabits: Habit[] = [];
  @State user: User | null = null;
  @State completedHabits: number = 0;
  @State totalHabits: number = 0;
  @State completionRate: number = 0;
  @State isLoading: boolean = true;
  @State currentStreak: number = 0;
  @State expProgress: number = 0;

  private habitManager: HabitManager = HabitManager.getInstance();
  private userManager: UserManager = UserManager.getInstance();
  private achievementManager: AchievementManager = AchievementManager.getInstance();

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.isLoading = true;

    try {
      this.user = await this.userManager.getUser();
      this.expProgress = await this.userManager.getExpProgress();

      this.todayHabits = await this.habitManager.getTodayHabits();
      const stats = await this.habitManager.getTodayCompletionStats();

      this.completedHabits = stats.completed;
      this.totalHabits = stats.total;
      this.completionRate = stats.rate;

      const streaks = await this.habitManager.getStreaks();
      this.currentStreak = streaks.length > 0
        ? Math.max(...streaks.map(s => s.currentStreak))
        : 0;

    } catch (err) {
      console.error(`Failed to load data: ${err}`);
    } finally {
      this.isLoading = false;
    }
  }

  getDifficultyColor(difficulty: DifficultyLevel): string {
    switch (difficulty) {
      case DifficultyLevel.EASY:
        return '#4CAF50';
      case DifficultyLevel.MEDIUM:
        return '#FF9800';
      case DifficultyLevel.HARD:
        return '#F44336';
      default:
        return '#9E9E9E';
    }
  }

  getDifficultyText(difficulty: DifficultyLevel): string {
    switch (difficulty) {
      case DifficultyLevel.EASY:
        return '简单';
      case DifficultyLevel.MEDIUM:
        return '中等';
      case DifficultyLevel.HARD:
        return '困难';
      default:
        return '';
    }
  }

  async completeHabit(habit: Habit): Promise<void> {
    try {
      const { record, streakInfo } = await this.habitManager.completeHabit(habit.id);

      await this.userManager.addExp(record.expEarned);
      await this.userManager.addCoins(record.coinsEarned);
      await this.userManager.incrementTotalHabitsCompleted();

      await this.achievementManager.checkAndUnlockAchievements();

      await this.loadData();

    } catch (err) {
      console.error(`Failed to complete habit: ${err}`);
    }
  }

  goToCreateHabit(): void {
    router.pushUrl({
      url: 'pages/CreateHabitPage'
    });
  }

  goToStatistics(): void {
    router.pushUrl({
      url: 'pages/StatisticsPage'
    });
  }

  goToProfile(): void {
    router.pushUrl({
      url: 'pages/ProfilePage'
    });
  }

  getTodayDateText(): string {
    const now = new Date();
    const weekDay = DateUtils.getDayName(DateUtils.getDayOfWeek(now));
    const month = now.getMonth() + 1;
    const day = now.getDate();
    return `${month}月${day}日 ${weekDay}`;
  }

  build() {
    Column() {
      this.HeaderSection()

      this.UserCard()

      this.TodayProgress()

      this.HabitListSection()

      this.BottomNav()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ bottom: 80 })
  }

  @Builder
  HeaderSection() {
    Row() {
      Column() {
        Text('习惯追踪')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text(this.getTodayDateText())
          .fontSize(14)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Image($r('app.media.startIcon'))
        .width(40)
        .height(40)
        .borderRadius(20)
        .onClick(() => {
          this.goToProfile();
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  UserCard() {
    if (this.user) {
      Row() {
        Column() {
          Text(`Lv.${this.user.level}`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')

          Text('经验值')
            .fontSize(12)
            .fontColor('#E0E0E0')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Center)

        Blank()

        Column() {
          Progress({ value: this.expProgress, total: 100 })
            .width(120)
            .height(8)
            .color('#FFFFFF')
            .style(ProgressStyle.Ring)

          Text(`${Math.floor(this.user.exp)} / ${this.user.exp + this.user.expToNextLevel}`)
            .fontSize(12)
            .fontColor('#E0E0E0')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Center)

        Blank()

        Column() {
          Text(this.user.coins.toString())
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFD700')

          Text('金币')
            .fontSize(12)
            .fontColor('#E0E0E0')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .padding(20)
      .margin({ left: 16, right: 16, top: 16 })
      .borderRadius(16)
      .linearGradient({
        direction: GradientDirection.LeftRight,
        colors: [['#667eea', 0], ['#764ba2', 1]]
      })
    }
  }

  @Builder
  TodayProgress() {
    Row() {
      Column() {
        Text(this.completedHabits.toString())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#667eea')

        Text('已完成')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Center)

      Divider()
        .vertical(true)
        .height(40)
        .color('#E0E0E0')

      Column() {
        Text(`${this.totalHabits}`)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text('今日任务')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Center)

      Divider()
        .vertical(true)
        .height(40)
        .color('#E0E0E0')

      Column() {
        Text(`${this.currentStreak}`)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B6B')

        Text('连续天数')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .padding(20)
    .margin({ left: 16, right: 16, top: 16 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  HabitListSection() {
    Column() {
      Row() {
        Text('今日习惯')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        Text('查看统计')
          .fontSize(14)
          .fontColor('#667eea')
          .onClick(() => {
            this.goToStatistics();
          })
      }
      .width('100%')
      .margin({ bottom: 12 })

      if (this.isLoading) {
        LoadingProgress()
          .width(50)
          .height(50)
          .margin({ top: 50 })
      } else if (this.todayHabits.length === 0) {
        Column() {
          Text('还没有习惯')
            .fontSize(16)
            .fontColor('#999999')

          Text('点击下方按钮创建第一个习惯')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 8 })

          Button('创建习惯')
            .width(150)
            .height(44)
            .margin({ top: 20 })
            .fontSize(16)
            .backgroundColor('#667eea')
            .onClick(() => {
              this.goToCreateHabit();
            })
        }
        .width('100%')
        .padding({ top: 50 })
        .alignItems(HorizontalAlign.Center)
      } else {
        List() {
          ForEach(this.todayHabits, (habit: Habit, index: number) => {
            ListItem() {
              this.HabitItem(habit)
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding(16)
    .layoutWeight(1)
  }

  @Builder
  HabitItem(habit: Habit) {
    Row() {
      Text(habit.icon)
        .fontSize(32)
        .margin({ right: 16 })

      Column() {
        Text(habit.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Row() {
          Text(this.getDifficultyText(habit.difficulty))
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor(this.getDifficultyColor(habit.difficulty))
            .borderRadius(4)

          if (habit.reminderTime) {
            Text(`提醒: ${habit.reminderTime}`)
              .fontSize(12)
              .fontColor('#999999')
              .margin({ left: 8 })
          }
        }
        .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column() {
        Text(`+${habit.baseExp}经验`)
          .fontSize(12)
          .fontColor('#667eea')

        Text(`+${habit.baseCoins}金币`)
          .fontSize(12)
          .fontColor('#FFD700')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.End)
      .margin({ right: 12 })

      Button('打卡')
        .width(60)
        .height(36)
        .fontSize(14)
        .backgroundColor('#667eea')
        .onClick(() => {
          this.completeHabit(habit);
        })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 8 })
    .borderRadius(12)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  BottomNav() {
    Row() {
      Column() {
        Text('🏠')
          .fontSize(24)

        Text('首页')
          .fontSize(12)
          .fontColor('#667eea')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)

      Column() {
        Button() {
          Text('+')
            .fontSize(32)
            .fontColor('#FFFFFF')
        }
        .width(56)
        .height(56)
        .borderRadius(28)
        .backgroundColor('#667eea')
        .onClick(() => {
          this.goToCreateHabit();
        })
        .margin({ bottom: 20 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)

      Column() {
        Text('👤')
          .fontSize(24)

        Text('我的')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .onClick(() => {
        this.goToProfile();
      })
    }
    .width('100%')
    .height(80)
    .padding({ bottom: 20 })
    .backgroundColor('#FFFFFF')
    .position({ x: 0, y: '100%' })
    .translate({ x: 0, y: -80 })
  }
}

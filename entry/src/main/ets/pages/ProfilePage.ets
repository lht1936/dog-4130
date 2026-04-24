import router from '@ohos.router';
import { User, Achievement } from '../model/User';
import { UserManager } from '../manager/UserManager';
import { AchievementManager } from '../manager/AchievementManager';
import { HabitManager } from '../manager/HabitManager';
import { StatisticsManager } from '../manager/StatisticsManager';

@Entry
@Component
struct ProfilePage {
  @State user: User | null = null;
  @State unlockedAchievements: Achievement[] = [];
  @State lockedAchievements: Achievement[] = [];
  @State showAllAchievements: boolean = false;
  @State isLoading: boolean = true;
  @State expProgress: number = 0;
  @State overallStats: {
    totalDaysActive: number;
    totalHabitsCompleted: number;
    currentStreak: number;
    longestStreak: number;
    avgCompletionRate: number;
  } | null = null;

  private userManager: UserManager = UserManager.getInstance();
  private achievementManager: AchievementManager = AchievementManager.getInstance();
  private statisticsManager: StatisticsManager = StatisticsManager.getInstance();

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.isLoading = true;

    try {
      this.user = await this.userManager.getUser();
      this.expProgress = await this.userManager.getExpProgress();

      const unlockedAchievements = await this.achievementManager.getUnlockedAchievements();
      const lockedAchievements = await this.achievementManager.getLockedAchievements();

      this.unlockedAchievements = unlockedAchievements;
      this.lockedAchievements = lockedAchievements;

      this.overallStats = await this.statisticsManager.getOverallStatistics();

    } catch (err) {
      console.error(`Failed to load profile: ${err}`);
    } finally {
      this.isLoading = false;
    }
  }

  goBack(): void {
    router.back();
  }

  getLevelTitle(): string {
    if (!this.user) return '';

    const level = this.user.level;
    if (level <= 3) return '新手';
    if (level <= 5) return '实践者';
    if (level <= 7) return '达人';
    if (level <= 9) return '大师';
    return '传奇';
  }

  build() {
    Column() {
      this.HeaderSection()

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            this.UserProfileCard()

            this.StatisticsCard()

            this.AchievementsSection()
          }
          .padding(16)
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  HeaderSection() {
    Row() {
      Text('返回')
        .fontSize(16)
        .fontColor('#667eea')
        .onClick(() => {
          this.goBack();
        })

      Blank()

      Text('个人中心')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Blank()

      Text('')
        .width(40)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  UserProfileCard() {
    if (this.user) {
      Column() {
        Row() {
          Column() {
            Text('👤')
              .fontSize(48)
          }
          .width(80)
          .height(80)
          .justifyContent(FlexAlign.Center)
          .borderRadius(40)
          .backgroundColor('#E8EBFC')
          .margin({ right: 16 })

          Column() {
            Text(this.user.nickname)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')

            Row() {
              Text(`Lv.${this.user.level}`)
                .fontSize(14)
                .fontColor('#667eea')
                .fontWeight(FontWeight.Medium)

              Text(this.getLevelTitle())
                .fontSize(12)
                .fontColor('#999999')
                .margin({ left: 8 })
            }
            .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .margin({ bottom: 16 })

        Column() {
          Row() {
            Text('经验值进度')
              .fontSize(14)
              .fontColor('#666666')

            Blank()

            Text(`${Math.floor(this.user.exp)} / ${this.user.exp + this.user.expToNextLevel}`)
              .fontSize(12)
              .fontColor('#999999')
          }
          .margin({ bottom: 8 })

          Progress({ value: this.expProgress, total: 100 })
            .width('100%')
            .height(8)
            .color('#667eea')
            .style(ProgressStyle.Ring)
        }

        Row() {
          Column() {
            Text(this.user.coins.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD700')

            Text('金币')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Divider()
            .vertical(true)
            .height(40)
            .color('#E0E0E0')

          Column() {
            Text(this.user.totalDays.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')

            Text('活跃天数')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Divider()
            .vertical(true)
            .height(40)
            .color('#E0E0E0')

          Column() {
            Text(this.user.totalHabitsCompleted.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#667eea')

            Text('完成习惯')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .margin({ top: 20 })
      }
      .width('100%')
      .padding(20)
      .margin({ top: 16 })
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
    }
  }

  @Builder
  StatisticsCard() {
    if (this.overallStats) {
      Column() {
        Row() {
          Text('统计概览')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Blank()
        }
        .margin({ bottom: 16 })

        Grid() {
          GridItem() {
            this.StatItem(
              `${this.overallStats.currentStreak}天`,
              '当前连续',
              '#FF6B6B',
              '🔥'
            )
          }
          .rowStart(0)
          .rowEnd(0)
          .columnStart(0)
          .columnEnd(0)

          GridItem() {
            this.StatItem(
              `${this.overallStats.longestStreak}天`,
              '最长连续',
              '#FFD700',
              '🏆'
            )
          }
          .rowStart(0)
          .rowEnd(0)
          .columnStart(1)
          .columnEnd(1)

          GridItem() {
            this.StatItem(
              `${this.overallStats.totalDaysActive}天`,
              '总活跃天数',
              '#4CAF50',
              '📅'
            )
          }
          .rowStart(1)
          .rowEnd(1)
          .columnStart(0)
          .columnEnd(0)

          GridItem() {
            this.StatItem(
              `${this.overallStats.totalHabitsCompleted}次`,
              '总完成次数',
              '#667eea',
              '✅'
            )
          }
          .rowStart(1)
          .rowEnd(1)
          .columnStart(1)
          .columnEnd(1)
        }
        .columnsTemplate('1fr 1fr')
        .rowsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .width('100%')
        .height(200)
      }
      .width('100%')
      .padding(20)
      .margin({ top: 16 })
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
    }
  }

  @Builder
  StatItem(value: string, label: string, color: string, icon: string) {
    Column() {
      Text(icon)
        .fontSize(24)
        .margin({ bottom: 4 })

      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(label)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 2 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F5F5F5')
    .borderRadius(12)
  }

  @Builder
  AchievementsSection() {
    Column() {
      Row() {
        Text('成就徽章')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Blank()

        Text(`${this.unlockedAchievements.length}/${this.unlockedAchievements.length + this.lockedAchievements.length}`)
          .fontSize(12)
          .fontColor('#999999')
      }
      .margin({ bottom: 16 })

      if (this.unlockedAchievements.length > 0) {
        Text('已解锁')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ bottom: 12 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.unlockedAchievements, (achievement: Achievement) => {
            this.AchievementItem(achievement, true)
          })
        }
        .width('100%')
      }

      if (this.lockedAchievements.length > 0) {
        Row() {
          Text('待解锁')
            .fontSize(14)
            .fontColor('#666666')

          Blank()

          Text(this.showAllAchievements ? '收起' : '查看全部')
            .fontSize(12)
            .fontColor('#667eea')
            .onClick(() => {
              this.showAllAchievements = !this.showAllAchievements;
            })
        }
        .margin({ top: 16, bottom: 12 })

        if (this.showAllAchievements) {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.lockedAchievements, (achievement: Achievement) => {
              this.AchievementItem(achievement, false)
            })
          }
          .width('100%')
        } else if (this.lockedAchievements.length > 0) {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.lockedAchievements.slice(0, 4), (achievement: Achievement) => {
              this.AchievementItem(achievement, false)
            })
          }
          .width('100%')
        }
      }
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16, bottom: 100 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  AchievementItem(achievement: Achievement, unlocked: boolean) {
    Column() {
      Text(achievement.icon)
        .fontSize(32)
        .opacity(unlocked ? 1 : 0.3)

      Text(achievement.name)
        .fontSize(12)
        .fontColor(unlocked ? '#333333' : '#999999')
        .margin({ top: 4 })
        .textAlign(TextAlign.Center)
        .maxLines(2)
    }
    .width(70)
    .height(90)
    .justifyContent(FlexAlign.Center)
    .padding(8)
    .margin({ bottom: 12 })
    .borderRadius(12)
    .backgroundColor(unlocked ? '#F8F9FF' : '#F5F5F5')
    .border({ width: unlocked ? 1 : 0, color: '#667eea' })
  }
}

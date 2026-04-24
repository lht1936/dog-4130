import router from '@ohos.router';
import { WeeklyStatistics, MonthlyStatistics, DailyStatistics } from '../model/Statistics';
import { StatisticsManager } from '../manager/StatisticsManager';
import { DateUtils } from '../utils/DateUtils';

@Entry
@Component
struct StatisticsPage {
  @State currentTab: number = 0;
  @State weeklyStats: WeeklyStatistics | null = null;
  @State monthlyStats: MonthlyStatistics | null = null;
  @State overallStats: {
    totalDaysActive: number;
    totalHabitsCompleted: number;
    currentStreak: number;
    longestStreak: number;
    avgCompletionRate: number;
  } | null = null;
  @State isLoading: boolean = true;
  @State selectedMonth: number = new Date().getMonth() + 1;
  @State selectedYear: number = new Date().getFullYear();

  private statisticsManager: StatisticsManager = StatisticsManager.getInstance();

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.isLoading = true;

    try {
      const today = new Date();
      this.weeklyStats = await this.statisticsManager.getWeeklyStatistics(today);
      this.monthlyStats = await this.statisticsManager.getMonthlyStatistics(
        this.selectedYear,
        this.selectedMonth
      );
      this.overallStats = await this.statisticsManager.getOverallStatistics();

    } catch (err) {
      console.error(`Failed to load statistics: ${err}`);
    } finally {
      this.isLoading = false;
    }
  }

  goBack(): void {
    router.back();
  }

  getCompletionRateColor(rate: number): string {
    if (rate >= 80) return '#4CAF50';
    if (rate >= 50) return '#FF9800';
    return '#F44336';
  }

  getDayName(dateStr: string): string {
    const date = DateUtils.parseDate(dateStr);
    return DateUtils.getDayName(DateUtils.getDayOfWeek(date));
  }

  getMonthName(month: number): string {
    return DateUtils.getMonthName(month);
  }

  build() {
    Column() {
      this.HeaderSection()

      this.TabSection()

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
        if (this.currentTab === 0) {
          this.WeeklyStatisticsSection()
        } else if (this.currentTab === 1) {
          this.MonthlyStatisticsSection()
        } else {
          this.OverallStatisticsSection()
        }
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

      Text('统计分析')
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
  TabSection() {
    Row() {
      ForEach(['周统计', '月统计', '总览'], (tab: string, index: number) => {
        Column() {
          Text(tab)
            .fontSize(14)
            .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === index ? '#667eea' : '#666666')

          if (this.currentTab === index) {
            Divider()
              .width(24)
              .height(3)
              .borderRadius(1.5)
              .color('#667eea')
              .margin({ top: 4 })
          }
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentTab = index;
        })
      })
    }
    .width('100%')
    .height(48)
    .backgroundColor('#FFFFFF')
    .margin({ top: 1 })
  }

  @Builder
  WeeklyStatisticsSection() {
    if (this.weeklyStats) {
      Scroll() {
        Column() {
          this.StatsSummaryCard(
            `本周 (${this.weeklyStats.startDate.slice(5)} ~ ${this.weeklyStats.endDate.slice(5)})`,
            this.weeklyStats.completedHabits,
            this.weeklyStats.totalDaysActive,
            this.weeklyStats.avgCompletionRate
          )

          this.DailyCompletionChart()

          this.TopHabitsSection()
        }
        .padding(16)
      }
      .width('100%')
      .layoutWeight(1)
    }
  }

  @Builder
  MonthlyStatisticsSection() {
    if (this.monthlyStats) {
      Scroll() {
        Column() {
          this.StatsSummaryCard(
            `${this.selectedYear}年${this.getMonthName(this.selectedMonth)}`,
            this.monthlyStats.completedHabits,
            this.monthlyStats.totalDaysActive,
            this.monthlyStats.completionRate
          )

          this.MonthlyStreakCard()

          this.HabitTrendsSection()
        }
        .padding(16)
      }
      .width('100%')
      .layoutWeight(1)
    }
  }

  @Builder
  OverallStatisticsSection() {
    if (this.overallStats) {
      Scroll() {
        Column() {
          this.OverallSummaryCard()

          this.StreakCard()

          this.CompletionStatsCard()
        }
        .padding(16)
      }
      .width('100%')
      .layoutWeight(1)
    }
  }

  @Builder
  StatsSummaryCard(title: string, completed: number, activeDays: number, rate: number) {
    Column() {
      Row() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Blank()
      }
      .margin({ bottom: 16 })

      Row() {
        Column() {
          Text(completed.toString())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#667eea')

          Text('完成次数')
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
          Text(activeDays.toString())
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')

          Text('活跃天数')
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
          Text(`${Math.floor(rate)}%`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getCompletionRateColor(rate))

          Text('完成率')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  DailyCompletionChart() {
    if (this.weeklyStats) {
      Column() {
        Row() {
          Text('每日完成情况')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Blank()
        }
        .margin({ bottom: 16 })

        Flex({ justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.weeklyStats.dailyBreakdown, (day: DailyStatistics) => {
            Column() {
              Column() {
                Blank()

                Column()
                  .width(24)
                  .height(`${Math.min(day.completionRate, 100)}%`)
                  .borderRadius(12)
                  .backgroundColor(day.completionRate > 0 ? '#667eea' : '#E0E0E0')
              }
              .width(24)
              .height(80)
              .backgroundColor('#F5F5F5')
              .borderRadius(12)

              Text(this.getDayName(day.date).slice(0, 1))
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 8 })

              Text(day.completedHabits.toString())
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(day.completedHabits > 0 ? '#667eea' : '#999999')
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Center)
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .margin({ top: 16 })
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
    }
  }

  @Builder
  TopHabitsSection() {
    if (this.weeklyStats && this.weeklyStats.topHabits.length > 0) {
      Column() {
        Row() {
          Text('本周Top习惯')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Blank()
        }
        .margin({ bottom: 12 })

        List() {
          ForEach(this.weeklyStats.topHabits, (habit, index: number) => {
            ListItem() {
              Row() {
                Text(`${index + 1}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(index === 0 ? '#FFD700' : index === 1 ? '#C0C0C0' : '#CD7F32')
                  .width(24)

                Text(habit.habitName)
                  .fontSize(14)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Text(`${habit.totalCompletions}次`)
                  .fontSize(14)
                  .fontColor('#667eea')
                  .fontWeight(FontWeight.Medium)

                if (habit.currentStreak > 0) {
                  Text(`🔥${habit.currentStreak}`)
                    .fontSize(12)
                    .fontColor('#FF6B6B')
                    .margin({ left: 8 })
                }
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
            }
          })
        }
        .width('100%')
        .height(this.weeklyStats.topHabits.length * 56)
      }
      .width('100%')
      .padding(20)
      .margin({ top: 16, bottom: 100 })
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
    }
  }

  @Builder
  MonthlyStreakCard() {
    if (this.monthlyStats) {
      Column() {
        Row() {
          Text('最长连续打卡')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Blank()

          Text(`${this.monthlyStats.longestStreak}天`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B6B')
        }
        .margin({ bottom: 16 })

        Row() {
          Column() {
            Text('🔥')
              .fontSize(32)

            Text('连续打卡')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .alignItems(HorizontalAlign.Center)

          Blank()

          Column() {
            Text(this.monthlyStats.totalDaysActive.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')

            Text('本月活跃')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .alignItems(HorizontalAlign.Center)

          Blank()

          Column() {
            Text(this.monthlyStats.completedHabits.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#667eea')

            Text('完成次数')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .margin({ top: 16 })
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
    }
  }

  @Builder
  HabitTrendsSection() {
    if (this.monthlyStats && this.monthlyStats.habitTrends.length > 0) {
      Column() {
        Row() {
          Text('习惯趋势')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Blank()
        }
        .margin({ bottom: 12 })

        List() {
          ForEach(this.monthlyStats.habitTrends, (trend) => {
            ListItem() {
              Row() {
                Text(trend.habitName)
                  .fontSize(14)
                  .fontColor('#333333')
                  .layoutWeight(1)

                Text(
                  trend.trendDirection === 'up' ? '📈 上升' :
                  trend.trendDirection === 'down' ? '📉 下降' : '➡️ 稳定'
                )
                  .fontSize(12)
                  .fontColor(
                    trend.trendDirection === 'up' ? '#4CAF50' :
                    trend.trendDirection === 'down' ? '#F44336' : '#999999'
                  )
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
            }
          })
        }
        .width('100%')
        .height(this.monthlyStats.habitTrends.length * 56)
      }
      .width('100%')
      .padding(20)
      .margin({ top: 16, bottom: 100 })
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
    }
  }

  @Builder
  OverallSummaryCard() {
    if (this.overallStats) {
      Column() {
        Row() {
          Text('总览统计')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          Blank()
        }
        .margin({ bottom: 16 })

        Grid() {
          GridItem() {
            this.StatItem(this.overallStats.totalDaysActive.toString(), '活跃天数', '#667eea')
          }
          .rowStart(0)
          .rowEnd(0)
          .columnStart(0)
          .columnEnd(0)

          GridItem() {
            this.StatItem(this.overallStats.totalHabitsCompleted.toString(), '完成次数', '#4CAF50')
          }
          .rowStart(0)
          .rowEnd(0)
          .columnStart(1)
          .columnEnd(1)

          GridItem() {
            this.StatItem(`${this.overallStats.currentStreak}天`, '当前连续', '#FF6B6B')
          }
          .rowStart(1)
          .rowEnd(1)
          .columnStart(0)
          .columnEnd(0)

          GridItem() {
            this.StatItem(`${this.overallStats.longestStreak}天`, '最长连续', '#FFD700')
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
  StatItem(value: string, label: string, color: string) {
    Column() {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(label)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F5F5F5')
    .borderRadius(12)
  }

  @Builder
  StreakCard() {
    Column() {
      Row() {
        Text('连续打卡记录')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Blank()
      }
      .margin({ bottom: 16 })

      Row() {
        Column() {
          Text('🔥')
            .fontSize(48)

          if (this.overallStats && this.overallStats.currentStreak > 0) {
            Text(`${this.overallStats.currentStreak}天`)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B6B')
              .margin({ top: 8 })

            Text('当前连续')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          } else {
            Text('开始你的第一个习惯吧！')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ top: 16 })
          }
        }
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  CompletionStatsCard() {
    Column() {
      Row() {
        Text('完成趋势')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')

        Blank()
      }
      .margin({ bottom: 16 })

      Text('持续坚持，培养好习惯！')
        .fontSize(14)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .margin({ top: 20, bottom: 20 })
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16, bottom: 100 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }
}

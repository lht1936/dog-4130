import router from '@ohos.router';
import { HabitFrequency, DifficultyLevel, WeekDayOption, CreateHabitData } from '../model/Habit';
import { HabitManager } from '../manager/HabitManager';
import { AchievementManager } from '../manager/AchievementManager';

@Entry
@Component
struct CreateHabitPage {
  @State habitName: string = '';
  @State description: string = '';
  @State selectedFrequency: HabitFrequency = HabitFrequency.DAILY;
  @State selectedDays: number[] = [];
  @State reminderTime: string = '';
  @State selectedDifficulty: DifficultyLevel = DifficultyLevel.MEDIUM;
  @State selectedIcon: string = '🏃';
  @State selectedColor: string = '#667eea';
  @State isLoading: boolean = false;

  private habitManager: HabitManager = HabitManager.getInstance();
  private achievementManager: AchievementManager = AchievementManager.getInstance();

  private iconOptions: string[] = ['🏃', '📖', '💪', '🧘', '✍️', '🎯', '🌅', '💧', '🥗', '🎨', '🎵', '💻', '📚', '🌙', '💰'];
  private colorOptions: string[] = ['#667eea', '#764ba2', '#f093fb', '#f5576c', '#4facfe', '#00f2fe', '#43e97b', '#38f9d7', '#fa709a', '#fee140'];

  private weekDays: WeekDayOption[] = [
    { value: 1, label: '周一' },
    { value: 2, label: '周二' },
    { value: 3, label: '周三' },
    { value: 4, label: '周四' },
    { value: 5, label: '周五' },
    { value: 6, label: '周六' },
    { value: 7, label: '周日' }
  ];

  goBack(): void {
    router.back();
  }

  toggleDay(day: number): void {
    const index = this.selectedDays.indexOf(day);
    if (index > -1) {
      this.selectedDays.splice(index, 1);
    } else {
      this.selectedDays.push(day);
    }
  }

  getFrequencyText(frequency: HabitFrequency): string {
    switch (frequency) {
      case HabitFrequency.DAILY:
        return '每天';
      case HabitFrequency.WEEKLY:
        return '每周一';
      case HabitFrequency.CUSTOM:
        return '自定义';
      default:
        return '';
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

  async createHabit(): Promise<void> {
    if (this.habitName.trim().length === 0) {
      return;
    }

    this.isLoading = true;

    try {
      let customDays: number[] = [];
      if (this.selectedFrequency === HabitFrequency.DAILY) {
        customDays = [1, 2, 3, 4, 5, 6, 7];
      } else if (this.selectedFrequency === HabitFrequency.WEEKLY) {
        customDays = [1];
      } else if (this.selectedFrequency === HabitFrequency.CUSTOM) {
        customDays = this.selectedDays;
      }

      const habitData: CreateHabitData = {
        name: this.habitName.trim(),
        description: this.description.trim(),
        icon: this.selectedIcon,
        color: this.selectedColor,
        frequency: this.selectedFrequency,
        customDays,
        reminderTime: this.reminderTime,
        difficulty: this.selectedDifficulty
      };

      await this.habitManager.createHabit(habitData);

      await this.achievementManager.checkAndUnlockAchievements();

      this.goBack();

    } catch (err) {
      console.error(`Failed to create habit: ${err}`);
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      this.HeaderSection()

      Scroll() {
        Column() {
          this.IconSelectionSection()

          this.BasicInfoSection()

          this.FrequencySection()

          this.ReminderSection()

          this.DifficultySection()
        }
        .padding(16)
      }
      .layoutWeight(1)
      .width('100%')

      this.CreateButton()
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

      Text('创建习惯')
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
  IconSelectionSection() {
    Column() {
      Text('选择图标')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.iconOptions, (icon: string) => {
          Column() {
            Text(icon)
              .fontSize(32)
          }
          .width(48)
          .height(48)
          .justifyContent(FlexAlign.Center)
          .borderRadius(12)
          .backgroundColor(this.selectedIcon === icon ? '#E8EBFC' : '#F5F5F5')
          .border({ width: this.selectedIcon === icon ? 2 : 0, color: '#667eea' })
          .margin({ bottom: 12 })
          .onClick(() => {
            this.selectedIcon = icon;
          })
        })
      }
      .width('100%')

      Text('选择颜色')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ top: 16, bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.colorOptions, (color: string) => {
          Column()
            .width(40)
            .height(40)
            .borderRadius(20)
            .backgroundColor(color)
            .border({ width: this.selectedColor === color ? 3 : 0, color: '#FFFFFF' })
            .margin({ bottom: 12 })
            .onClick(() => {
              this.selectedColor = color;
            })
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

  @Builder
  BasicInfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      Column() {
        Text('习惯名称')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ bottom: 8 })

        TextInput({ text: this.habitName, placeholder: '例如：早起、跑步、阅读' })
          .width('100%')
          .height(44)
          .fontSize(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .onChange((value: string) => {
            this.habitName = value;
          })
      }
      .margin({ bottom: 16 })

      Column() {
        Text('描述（选填）')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ bottom: 8 })

        TextArea({ text: this.description, placeholder: '添加一些描述...' })
          .width('100%')
          .height(80)
          .fontSize(16)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .onChange((value: string) => {
            this.description = value;
          })
      }
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  FrequencySection() {
    Column() {
      Text('频率设置')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      Row() {
        ForEach([HabitFrequency.DAILY, HabitFrequency.WEEKLY, HabitFrequency.CUSTOM], (frequency: HabitFrequency) => {
          Column() {
            Text(this.getFrequencyText(frequency))
              .fontSize(14)
              .fontColor(this.selectedFrequency === frequency ? '#FFFFFF' : '#666666')
          }
          .width('30%')
          .height(40)
          .justifyContent(FlexAlign.Center)
          .borderRadius(8)
          .backgroundColor(this.selectedFrequency === frequency ? '#667eea' : '#F5F5F5')
          .onClick(() => {
            this.selectedFrequency = frequency;
          })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      if (this.selectedFrequency === HabitFrequency.CUSTOM) {
        Column() {
          Text('选择星期')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 16, bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.weekDays, (day: WeekDayOption) => {
              Column() {
                Text(day.label)
                  .fontSize(14)
                  .fontColor(this.selectedDays.includes(day.value) ? '#FFFFFF' : '#666666')
              }
              .width(40)
              .height(40)
              .justifyContent(FlexAlign.Center)
              .borderRadius(8)
              .backgroundColor(this.selectedDays.includes(day.value) ? '#667eea' : '#F5F5F5')
              .onClick(() => {
                this.toggleDay(day.value);
              })
            })
          }
          .width('100%')
        }
      }
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  ReminderSection() {
    Column() {
      Text('提醒时间（选填）')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      Row() {
        Text(this.reminderTime || '设置提醒时间')
          .fontSize(16)
          .fontColor(this.reminderTime ? '#333333' : '#999999')

        Blank()

        Text('⏰')
          .fontSize(20)
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .borderRadius(8)
      .backgroundColor('#F5F5F5')
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  DifficultySection() {
    Column() {
      Text('难度等级')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ bottom: 16 })

      Row() {
        ForEach([DifficultyLevel.EASY, DifficultyLevel.MEDIUM, DifficultyLevel.HARD], (difficulty: DifficultyLevel) => {
          Column() {
            Text(this.getDifficultyText(difficulty))
              .fontSize(14)
              .fontColor(this.selectedDifficulty === difficulty ? '#FFFFFF' : '#666666')
          }
          .width('30%')
          .height(40)
          .justifyContent(FlexAlign.Center)
          .borderRadius(8)
          .backgroundColor(this.selectedDifficulty === difficulty ? this.getDifficultyColor(difficulty) : '#F5F5F5')
          .onClick(() => {
            this.selectedDifficulty = difficulty;
          })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Column() {
        Row() {
          Text('奖励预览')
            .fontSize(14)
            .fontColor('#666666')

          Blank()
        }
        .margin({ top: 16, bottom: 12 })

        Row() {
          Column() {
            Text('经验值')
              .fontSize(12)
              .fontColor('#999999')

            Text(`+${this.selectedDifficulty === DifficultyLevel.EASY ? 10 : this.selectedDifficulty === DifficultyLevel.MEDIUM ? 20 : 30}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#667eea')
          }
          .alignItems(HorizontalAlign.Center)

          Blank()

          Column() {
            Text('金币')
              .fontSize(12)
              .fontColor('#999999')

            Text(`+${this.selectedDifficulty === DifficultyLevel.EASY ? 5 : this.selectedDifficulty === DifficultyLevel.MEDIUM ? 10 : 15}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD700')
          }
          .alignItems(HorizontalAlign.Center)

          Blank()

          Column() {
            Text('连击加成')
              .fontSize(12)
              .fontColor('#999999')

            Text('最高50%')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FF6B6B')
          }
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .padding(16)
      .margin({ top: 16 })
      .borderRadius(8)
      .backgroundColor('#F5F5F5')
    }
    .width('100%')
    .padding(20)
    .margin({ top: 16, bottom: 100 })
    .borderRadius(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  CreateButton() {
    Column() {
      Button(this.isLoading ? '创建中...' : '创建习惯')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(this.habitName.trim().length > 0 ? '#667eea' : '#CCCCCC')
        .enabled(this.habitName.trim().length > 0 && !this.isLoading)
        .onClick(() => {
          this.createHabit();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .position({ x: 0, y: '100%' })
    .translate({ x: 0, y: -80 })
  }
}

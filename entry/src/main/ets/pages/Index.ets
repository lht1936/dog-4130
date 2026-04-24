import router from '@ohos.router';
import { StorageManager } from '../utils/StorageManager';
import { UserManager } from '../manager/UserManager';
import { AchievementManager } from '../manager/AchievementManager';

@Entry
@Component
struct Index {
  @State isInitialized: boolean = false;

  aboutToAppear(): void {
    this.initApp();
  }

  async initApp(): Promise<void> {
    try {
      const context = getContext(this);
      await StorageManager.getInstance().init(context);
      await UserManager.getInstance().initLevelConfigs();
      await AchievementManager.getInstance().initAchievements();

      this.isInitialized = true;

      router.replaceUrl({
        url: 'pages/HomePage'
      });

    } catch (err) {
      console.error(`Failed to init app: ${err}`);
      this.isInitialized = true;
    }
  }

  build() {
    Column() {
      if (!this.isInitialized) {
        LoadingProgress()
          .width(50)
          .height(50)

        Text('加载中...')
          .fontSize(16)
          .fontColor('#999999')
          .margin({ top: 16 })
      } else {
        Text('习惯追踪')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#667eea')
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#F5F5F5')
  }
}
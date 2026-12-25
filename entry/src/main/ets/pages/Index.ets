import { common } from '@kit.AbilityKit'
import { display } from '@kit.ArkUI'
import { deviceInfo } from '@kit.BasicServicesKit'
import { fileIo } from '@kit.CoreFileKit'
import { image } from '@kit.ImageKit'
import {
  hdsMaterial,
  HdsNavigation,
  HdsNavigationTitleMode,
  HdsSideMenu,
  HdsSideMenuMainItem,
  HdsTabs,
  HdsTabsController
} from '@kit.UIDesignKit'
import { importAccounts } from '../common/Account'
import { getFlushPreference, getTempPreference } from '../common/Preference'
import { getPreferType } from '../common/Prefertype'
import Accountlist from './Accountlist'
import Cleardata from './Cleardata'
import Home from './Home'
import Homeweb from './Homeweb'
import Me from './Me'
import Notice from './Notice'
import Uploaderrorlog from './Uploaderrorlog'

@Entry
@ComponentV2
struct Index {
  @Provider() isShowAccountlistSheet: boolean = false
  @Provider() isShowUploaderrorlogSheet: boolean = false
  @Local errorType: string = ''
  @Local errorObject: string = ''
  @Local backgroundImagePixelMap: PixelMap | undefined = undefined
  @Local preferType: SheetType = SheetType.CENTER
  @Local index: number = 0
  @Local isShowCleardataSheet: boolean = false
  @Local isShowNoticeSheet: boolean = false
  UIContext = this.getUIContext()
  context = this.UIContext.getHostContext() as common.UIAbilityContext
  controller = new HdsTabsController()

  onBackPress() {
    if (this.index === 1) {
      const homeweb = getTempPreference(this.context, 'back', 'homeweb', false) as boolean
      if (homeweb) {
        this.context.eventHub.emit('backHomeweb')
      }
      return homeweb
    }
    return false
  }

  async getBackgroundImage() {
    const backgroundImagePath = this.context.filesDir + '/media/backgroundimage.png'
    const res = fileIo.accessSync(backgroundImagePath)
    if (res) {
      const backgroundImageSource = image.createImageSource(backgroundImagePath)
      const backgroundImagePixelMap = await backgroundImageSource.createPixelMap()
      await backgroundImageSource.release()
      return backgroundImagePixelMap
    }
    return
  }

  @Builder
  tabBuilder(index: number, image: Resource, title: string) {
    Column() {
      Image(image)
        .fillColor(this.index === index ? $r('sys.color.icon_emphasize') : $r('sys.color.icon_secondary'))
        .height(24)
        .width(24)
      Text(title)
        .fontColor(this.index === index ? $r('sys.color.font_emphasize') : '')
        .fontSize($r('sys.float.ohos_id_text_size_body3'))
        .margin({
          top: 4
        })
    }
  }

  @Builder
  CleardataSheetBuilder() {
    Cleardata()
  }

  @Builder
  NoticeSheetBuilder() {
    Notice()
  }

  @Builder
  AccountlistSheetBuilder() {
    Accountlist()
  }

  @Builder
  UploaderrorlogSheetBuilder() {
    Uploaderrorlog({
      errorType: this.errorType,
      errorObject: this.errorObject
    })
  }

  build() {
    Column() {
      if (deviceInfo.deviceType !== '2in1') {
        HdsTabs({
          controller: this.controller
        }) {
          TabContent() {
            HdsNavigation() {
              Home()
                .padding({
                  top: 56
                })
            }
            .hideBackButton(true)
            .mode(NavigationMode.Stack)
            .padding({
              top: 36
            })
            .recoverable(true)
            .titleBar({
              content: {
                title: {
                  mainTitle: '首页'
                }
              }
            })
            .titleMode(HdsNavigationTitleMode.MINI)
          }
          .tabBar(this.tabBuilder(0, $r('app.media.home'), '首页'))
          .bindSheet(this.isShowAccountlistSheet!!, this.AccountlistSheetBuilder(), {
            height: SheetSize.FIT_CONTENT,
            preferType: this.preferType,
            showClose: false
          })

          TabContent() {
            HdsNavigation() {
              Homeweb()
            }
            .hideBackButton(true)
            .mode(NavigationMode.Stack)
            .recoverable(true)
            .titleMode(HdsNavigationTitleMode.MINI)
          }
          .tabBar(this.tabBuilder(1, $r('app.media.web'), '网页'))

          TabContent() {
            HdsNavigation() {
              Me()
            }
            .hideBackButton(true)
            .mode(NavigationMode.Stack)
            .padding({
              top: 36
            })
            .recoverable(true)
            .titleBar({
              content: {
                title: {
                  mainTitle: '我的'
                }
              }
            })
            .titleMode(HdsNavigationTitleMode.MINI)
          }
          .tabBar(this.tabBuilder(2, $r('app.media.me'), '我的'))
          .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
            preferType: this.preferType,
            title: {
              title: '消息通知'
            }
          })
        }
        .barBackgroundBlurStyle(BlurStyle.Regular)
        .barFloatingStyle({
          barBottomMargin: 24,
          adaptToHandedness: true,
          thermoCtrl: true,
          systemMaterialEffect: {
            materialType: hdsMaterial.MaterialType.ADAPTIVE,
            materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
          }
        })
        .barOverlap(true)
        .barPosition(BarPosition.End)
        .barWidth(240)
        .scrollable(false)
        .vertical(this.preferType === SheetType.BOTTOM ? false : true)
        .onChange(index => {
          this.index = index
        })
        .onAnimationStart((index, targetIndex) => {
          if (targetIndex !== 2) {
            this.context.eventHub.emit('refreshHome')
          }
          if (targetIndex === 2) {
            this.context.eventHub.emit('refreshMe')
          }
        })
        .bindSheet(this.isShowUploaderrorlogSheet!!, this.UploaderrorlogSheetBuilder(), {
          height: SheetSize.FIT_CONTENT,
          preferType: this.preferType,
          title: {
            title: '上传故障日志'
          },
          onDisappear: () => {
            this.errorType = ''
            this.errorObject = ''
          }
        })
      }
      if (deviceInfo.deviceType === '2in1') {
        Row() {
          HdsSideMenu({
            items: [
              new HdsSideMenuMainItem({
                icon: $r('app.media.home_tab'),
                label: '首页'
              }),
              new HdsSideMenuMainItem({
                icon: $r('app.media.web_tab'),
                label: '网页'
              }),
              new HdsSideMenuMainItem({
                icon: $r('app.media.me_tab'),
                label: '我的'
              })
            ],
            selectedIndex: 0,
            $selectedIndex: (index) => {
              this.index = index
              if (index !== 2) {
                this.context.eventHub.emit('refreshHome')
              }
              if (index === 2) {
                this.context.eventHub.emit('refreshMe')
              }
            }
          })
            .padding({
              top: $r('sys.float.ohos_id_default_padding_top')
            })
            .width(240)
            .bindSheet(this.isShowNoticeSheet!!, this.NoticeSheetBuilder(), {
              preferType: this.preferType,
              title: {
                title: '消息通知'
              }
            })
          Divider()
            .vertical(true)
            .bindSheet(this.isShowAccountlistSheet!!, this.AccountlistSheetBuilder(), {
              height: SheetSize.FIT_CONTENT,
              preferType: this.preferType,
              showClose: false
            })
          if (this.index === 0) {
            Home()
              .layoutWeight(1)
          }
          if (this.index === 1) {
            Homeweb()
              .layoutWeight(1)
          }
          if (this.index === 2) {
            Me()
              .layoutWeight(1)
          }
        }
        .alignItems(VerticalAlign.Top)
        .bindSheet(this.isShowUploaderrorlogSheet!!, this.UploaderrorlogSheetBuilder(), {
          height: SheetSize.FIT_CONTENT,
          preferType: this.preferType,
          title: {
            title: '上传故障日志'
          },
          onDisappear: () => {
            this.errorType = ''
            this.errorObject = ''
          }
        })
      }
    }
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('sys.color.background_secondary'))
    .backgroundImage(this.backgroundImagePixelMap)
    .backgroundImageSize(ImageSize.FILL)
    .onAppear(async () => {
      this.context.eventHub.on('clearData', () => {
        if (!this.isShowCleardataSheet) {
          this.isShowCleardataSheet = true
        }
      })
      this.context.eventHub.on('notice', () => {
        if (!this.isShowNoticeSheet) {
          this.isShowNoticeSheet = true
        }
      })
      this.context.eventHub.on('accountList', () => {
        if (!this.isShowAccountlistSheet) {
          this.isShowAccountlistSheet = true
        }
      })
      this.context.eventHub.on('wantUri', async (wantUri: string) => {
        await importAccounts(this.context, wantUri)
      })
      const promptAction = this.UIContext.getPromptAction()
      this.context.eventHub.on('dialog', async (title: string, message: string) => {
        await promptAction.showDialog({
          title: title,
          message: message,
          buttons: [
            {
              text: '确定',
              color: $r('sys.color.font_emphasize')
            }
          ]
        })
      })
      this.context.eventHub.on('uploadErrorLog', (errorType: string, errorObject: string) => {
        this.errorType = errorType
        this.errorObject = errorObject
        this.isShowUploaderrorlogSheet = true
      })
      this.preferType = getPreferType(this.UIContext)
      display.on('change', () => {
        setTimeout(() => {
          this.preferType = getPreferType(this.UIContext)
        }, 200)
      })
      this.context.eventHub.on('refreshIndex', async () => {
        this.backgroundImagePixelMap = await this.getBackgroundImage()
      })
      this.backgroundImagePixelMap = await this.getBackgroundImage()
      const defaultUseWeb = getFlushPreference(this.context, 'commonSetting', 'defaultUseWeb', false)
      if (defaultUseWeb) {
        setTimeout(() => {
          this.controller.changeIndex(1)
        }, 100)
      }
    })
    .onDisAppear(() => {
      this.context.eventHub.off('refreshIndex')
      this.context.eventHub.off('uploadErrorLog')
      this.context.eventHub.off('dialog')
      this.context.eventHub.off('wantUri')
      this.context.eventHub.off('accountList')
      this.context.eventHub.off('notice')
      this.context.eventHub.off('clearData')
      display.off('change')
    })
    .bindSheet(this.isShowCleardataSheet!!, this.CleardataSheetBuilder(), {
      preferType: this.preferType
    })
  }
}
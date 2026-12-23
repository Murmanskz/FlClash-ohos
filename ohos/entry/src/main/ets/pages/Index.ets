import common from '@ohos.app.ability.common'
import { FlutterPage } from '@ohos/flutter_ohos'
import { HdsTabs, HdsTabsController, hdsMaterial } from '@kit.UIDesignKit'

let storage = LocalStorage.getShared()
const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS'

interface ProbeTab {
  icon: Resource
  label: string
}

const PROBE_TABS: ProbeTab[] = [
  { icon: $r('sys.media.ohos_ic_public_clock'), label: 'Dashboard' },
  { icon: $r('sys.media.wifi_router_fill'), label: 'Proxies' },
  { icon: $r('sys.media.ohos_ic_public_clock'), label: 'Profiles' },
]

@Entry(storage)
@Component
struct Index {
  private context = getContext(this) as common.UIAbilityContext
  private tabsController: HdsTabsController = new HdsTabsController()
  @LocalStorageLink('viewId') viewId: string = ''

  build() {
    Stack() {
      FlutterPage({ viewId: this.viewId })
      HdsTabs({ controller: this.tabsController }) {
        ForEach(PROBE_TABS, (tab: ProbeTab) => {
          TabContent() {
            Column()
              .width('100%')
              .height('100%')
              .hitTestBehavior(HitTestMode.None)
          }
          .tabBar(new BottomTabBarStyle(tab.icon, tab.label))
        })
      }
      .barOverlap(true)
      .vertical(false)
      .barPosition(BarPosition.End)
      .scrollable(false)
      .backgroundColor(Color.Transparent)
      .barFloatingStyle({
        barBottomMargin: 28,
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        }
      })
      // 验证项：页签栏外的触摸必须穿透到下层 FlutterPage。
      .hitTestBehavior(HitTestMode.Transparent)
      .onChange((index: number) => {
        console.info(`HdsTabs probe selected <= ${index}`)
      })
    }
    .width('100%')
    .height('100%')
  }

  onBackPress(): boolean {
    this.context.eventHub.emit(EVENT_BACK_PRESS)
    return true
  }
}

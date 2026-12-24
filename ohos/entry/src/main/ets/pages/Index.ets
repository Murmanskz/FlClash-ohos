
import common from '@ohos.app.ability.common'
import { motion } from '@kit.MultimodalAwarenessKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { FlutterPage } from '@ohos/flutter_ohos'
import { SymbolGlyphModifier, curves } from '@kit.ArkUI'
import { HdsTabs, HdsTabsController, hdsMaterial } from '@kit.UIDesignKit'
import {
  EVENT_NAVIGATION_SELECT,
  EVENT_NAVIGATION_TOGGLE,
  NAVIGATION_STATE_KEY,
  NavigationState,
  parseNavigationState,
} from '../plugins/NavigationPlugin'

let storage = LocalStorage.getShared()
const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS'
const TABS_HEIGHT = 128
// HdsTabs 宽度小于 440vp 时，页签栏和迷你栏整体居中；更宽时只居中页签栏，迷你栏贴右边。
const CENTERED_GROUP_MAX_WIDTH = 439

// $r 只接受字面量资源名，所以按页签逐个列出。
function tabSymbolResource(label: string, selected: boolean): Resource {
  switch (label) {
    case 'proxies':
      return selected ? $r('sys.symbol.paperplane_fill') : $r('sys.symbol.paperplane')
    case 'profiles':
      return selected ? $r('sys.symbol.doc_plaintext_fill') : $r('sys.symbol.doc_plaintext')
    case 'tools':
      return selected ? $r('sys.symbol.wrench_and_screwdriver_fill') : $r('sys.symbol.wrench_and_screwdriver')
    default:
      return selected ? $r('sys.symbol.square_fill_grid_2x2') : $r('sys.symbol.square_grid_2x2')
  }
}

function tabSymbol(label: string, selected: boolean): SymbolGlyphModifier {
  return new SymbolGlyphModifier(tabSymbolResource(label, selected))
    .fontColor([selected ? $r('sys.color.ohos_id_color_activated') : $r('sys.color.ohos_id_color_bottom_tab_icon_off')])
}

@Entry(storage)
@Component
struct Index {
  private context = getContext(this) as common.UIAbilityContext
  private tabsController: HdsTabsController = new HdsTabsController()
  @LocalStorageLink('viewId') viewId: string = ''
  @StorageProp(NAVIGATION_STATE_KEY) @Watch('onNavigationChange') navigationJson: string = ''
  @State navigation: NavigationState = new NavigationState()
  @State tabsWidth: number = CENTERED_GROUP_MAX_WIDTH

  aboutToAppear(): void {
    this.onNavigationChange()
  }

  onNavigationChange(): void {
    const next = parseNavigationState(this.navigationJson)
    this.getUIContext().animateTo({ curve: curves.springMotion(0.42, 0.86) }, () => {
      this.navigation = next
    })
  }

  private probeHand(): void {
    const toast = (message: string) => this.getUIContext().getPromptAction().showToast({ message, duration: 2500 })
    toast(`跟手开关 adaptToHandedness = ${this.navigation.smartReach}`)
    try {
      motion.on('operatingHandChanged', (status: motion.OperatingHandStatus) => toast(`操作手 = ${status}（1 左，2 右）`))
    } catch (err) {
      toast(`操作手订阅失败 code=${(err as BusinessError).code}`)
    }
    try {
      motion.on('holdingHandChanged', (status: motion.HoldingHandStatus) => toast(`握持手 = ${status}`))
    } catch (err) {
      toast(`握持手订阅失败 code=${(err as BusinessError).code}`)
    }
  }

  onPageShow(): void {
    setTimeout(() => this.probeHand(), 3000)
  }

  @Builder
  startBuilder() {
    Column() {
      SymbolGlyph(this.navigation.start === 2 ? $r('sys.symbol.pause_fill') : $r('sys.symbol.play_fill'))
        .fontSize(24)
        .fontColor([$r('sys.color.ohos_id_color_activated')])
        .symbolEffect(new ReplaceSymbolEffect(EffectScope.WHOLE), this.navigation.start)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.context.eventHub.emit(EVENT_NAVIGATION_TOGGLE)
    })
  }

  build() {
    Stack() {
      FlutterPage({ viewId: this.viewId })
      HdsTabs({ controller: this.tabsController, index: this.navigation.index }) {
        ForEach(this.navigation.labels, (label: string, index: number) => {
          TabContent() {
            Column()
              .width('100%')
              .height('100%')
              .hitTestBehavior(HitTestMode.None)
          }
          .backgroundColor(Color.Transparent)
          .tabBar(new BottomTabBarStyle({
            normal: tabSymbol(label, false),
            selected: tabSymbol(label, true),
          }, this.navigation.titles[index] ?? label))
        }, (label: string, index: number) => `${label}:${this.navigation.titles[index]}`)
      }
      // 只占底部一条，内容区不能盖住上层 FlutterPage。
      .width(this.tabsWidth)
      .height(TABS_HEIGHT)
      .barOverlap(true)
      .vertical(false)
      .barPosition(BarPosition.End)
      .scrollable(false)
      .animationDuration(0)
      .backgroundColor(Color.Transparent)
      .barFloatingStyle({
        barBottomMargin: 28,
        adaptToHandedness: this.navigation.smartReach,
        systemMaterialEffect: {
          materialType: hdsMaterial.MaterialType.ADAPTIVE,
          materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
        },
        miniBar: this.navigation.start === 0 ? undefined : {
          miniBarBuilder: () => this.startBuilder()
        }
      })
      // 页签栏以外的触摸必须穿透到下层 FlutterPage。
      .hitTestBehavior(HitTestMode.Transparent)
      .visibility(this.navigation.visible && this.navigation.labels.length > 0 ? Visibility.Visible : Visibility.None)
      .onChange((index: number) => {
        const label = this.navigation.labels[index]
        if (label !== undefined && index !== this.navigation.index) {
          this.context.eventHub.emit(EVENT_NAVIGATION_SELECT, label)
        }
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Bottom)
    .onAreaChange((_: Area, area: Area) => {
      this.tabsWidth = Math.min(Number(area.width), CENTERED_GROUP_MAX_WIDTH)
    })
  }

  onBackPress(): boolean {
    this.context.eventHub.emit(EVENT_BACK_PRESS)
    return true
  }
}

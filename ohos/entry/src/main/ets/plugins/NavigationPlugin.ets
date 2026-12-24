import {
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos'
import EntryAbility from '../entryability/EntryAbility'

export const NAVIGATION_STATE_KEY = 'navigationState'
export const EVENT_NAVIGATION_SELECT = 'EVENT_NAVIGATION_SELECT'
export const EVENT_NAVIGATION_TOGGLE = 'EVENT_NAVIGATION_TOGGLE'

export class NavigationState {
  visible: boolean = false
  labels: string[] = []
  titles: string[] = []
  index: number = 0
  // 0：不显示启停按钮；1：已停止；2：运行中。
  start: number = 0
  smartReach: boolean = false
}

export function parseNavigationState(data: string): NavigationState {
  return data ? JSON.parse(data) as NavigationState : new NavigationState()
}

export default class NavigationPlugin implements FlutterPlugin, MethodCallHandler {
  private parent: EntryAbility
  private channel: MethodChannel | undefined
  private onSelect = (label: string) => {
    this.channel?.invokeMethod('select', label)
  }
  private onToggle = () => {
    this.channel?.invokeMethod('toggleRunning', null)
  }

  constructor(entryAbility: EntryAbility) {
    this.parent = entryAbility
  }

  getUniqueClassName(): string {
    return 'NavigationPlugin'
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), 'com.follow.clash/navigation')
    this.channel.setMethodCallHandler(this)
    this.parent.context.eventHub.on(EVENT_NAVIGATION_SELECT, this.onSelect)
    this.parent.context.eventHub.on(EVENT_NAVIGATION_TOGGLE, this.onToggle)
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.parent.context.eventHub.off(EVENT_NAVIGATION_SELECT, this.onSelect)
    this.parent.context.eventHub.off(EVENT_NAVIGATION_TOGGLE, this.onToggle)
    if (this.channel != null) {
      this.channel.setMethodCallHandler(null)
    }
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'update':
        AppStorage.setOrCreate(NAVIGATION_STATE_KEY, call.args as string)
        result.success(true)
        break
      default:
        result.notImplemented()
    }
  }
}

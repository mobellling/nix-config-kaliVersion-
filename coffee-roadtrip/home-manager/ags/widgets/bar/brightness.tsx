import { bind, exec, execAsync, Variable } from "astal"
import { Gtk } from "astal/gtk3"
import Icon from "../../lib/icons"

// brightness slider
// from https://github.com/gitmeED331/agsv2

function GetBrightness() {
  try {
    const value = exec(["coffee-brightness", "get"]).trim()
    return /^\d+(\.\d+)?$/.test(value) ? Number(value) / 100 : null
  } catch {
    return null
  }
}

export default function Brightness() {
  const initialBrightness = GetBrightness()
  let pending: number | null = null
  let writing = false
  const currentBrightness = Variable(initialBrightness ?? 0)

  if (initialBrightness !== null) {
    currentBrightness.poll(1000, () =>
      writing ? currentBrightness.get() : GetBrightness() ?? currentBrightness.get())
  }

  async function setBrightness(value: number) {
    pending = Math.max(1, Math.round(value * 100))
    if (writing) return
    writing = true
    try {
      while (pending !== null) {
        const level = pending
        pending = null
        try {
          await execAsync(["coffee-brightness", "set", String(level)])
        } catch (error) {
          console.error(error)
        }
      }
      const actual = GetBrightness()
      if (actual !== null) currentBrightness.set(actual)
    } finally {
      writing = false
    }
  }

  // toggle for wlsunset
  const WlSunset = <button
    className="wlsunset-toggle"
    onClicked={() => execAsync(["sh", `${SRC}/scripts/wlsunset-toggle.sh`]).catch(console.error)}
    cursor="pointer"
    tooltipText="切换夜间色温" >
      <icon icon={Icon.wlsunset} />
  </button>

  const Label = <label
    label={bind(currentBrightness).as((i) => (`${Math.floor(i * 100)}%`))} />

  const Slider = <slider
    widthRequest={56}
    tooltipText="屏幕亮度"
    cursor="pointer"
    valign={Gtk.Align.CENTER}
    hexpand
    value={bind(currentBrightness)}
    onDragged={({value}) => { void setBrightness(value) }} />

  return <box className="brightness" onDestroy={() => currentBrightness.drop()}>
    {initialBrightness !== null ? <box valign={Gtk.Align.CENTER}>{Slider}{Label}</box> : null}
    {WlSunset}
  </box>
}

import { bind, exec, execAsync, Variable, monitorFile } from "astal"
import { Gtk } from "astal/gtk3"
import Icon from "../../lib/icons"

// brightness slider
// from https://github.com/gitmeED331/agsv2

function GetBrightness() {
  try {
    const current = Number(exec("brightnessctl get"))
    const max = Number(exec("brightnessctl max"))
    return max > 0 ? current / max : 0
  } catch {
    return 0
  }
}

export default function Brightness() {
  const currentBrightness = Variable(GetBrightness())
  const myDevice = exec("sh -c 'ls -w1 /sys/class/backlight | head -1'").trim()
  const monitor = myDevice
    ? monitorFile(`/sys/class/backlight/${myDevice}/brightness`, () => currentBrightness.set(GetBrightness()))
    : null

  // toggle for wlsunset
  const WlSunset = <button
    className="wlsunset-toggle"
    onClicked={() => execAsync(["sh", `${SRC}/scripts/wlsunset-toggle.sh`]).catch(console.error)}
    cursor="pointer"
    tooltipText="Toggle wlsunset" >
      <icon icon={Icon.wlsunset} />
  </button>

  const Label = <label
    label={bind(currentBrightness).as((i) => (`${Math.floor(i * 100)}%`))} />

  // FIX: slider value does not change immediately
  const Slider = <slider
    cursor="pointer"
    valign={Gtk.Align.CENTER}
    hexpand
    value={bind(currentBrightness)}
    onDragged={({value}) => {
      execAsync(`brightnessctl set ${Math.floor(value * 100)}% -q`)
        .then(() => currentBrightness.set(value))
        .catch(console.error)
      }
    } />

  const Revealer = <revealer
    transitionDuration={250}
    transitionType={Gtk.RevealerTransitionType.SLIDE_LEFT} >
      <box hexpand valign={Gtk.Align.CENTER} >
        {Slider}
        {Label}
      </box>
  </revealer>

  const BrightnessBox = <eventbox
    onHover={() => Revealer.revealChild = true}
    onHoverLost={() => Revealer.revealChild = false} >
      <box className="brightness-revealer" >
        {Revealer}
      </box>
  </eventbox>

  return <box className="brightness" onDestroy={() => monitor?.cancel()}>
    {WlSunset}
    {myDevice ? BrightnessBox : null}
  </box>
}

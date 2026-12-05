import { execAsync, bind } from "astal"
import { Gtk } from "astal/gtk3"
import Network from "gi://AstalNetwork"

export default function Wifi() {
  const network = Network.get_default()
  const wifi = network?.wifi
  const openNetwork = () => execAsync("nm-connection-editor").catch(console.error)

  if (!wifi) {
    return <button className="network" cursor="pointer" onClicked={openNetwork}>
      <icon icon={network?.wired ? "network-wired-symbolic" : "network-offline-symbolic"} />
    </button>
  }

  const Icon = <button cursor="pointer" onClicked={openNetwork}>
    <icon className="wifi" icon={bind(wifi, "iconName")} />
  </button>

  const Revealer = <revealer
    transitionDuration={250}
    transitionType={Gtk.RevealerTransitionType.SLIDE_LEFT}>
      <label label={bind(wifi, "ssid").as(name => name || "")} />
  </revealer>

  return <box
    className="network"
    tooltipText={bind(wifi, "strength").as(strength => `${strength}%`)}>
    <eventbox
      onHover={() => Revealer.revealChild = true}
      onHoverLost={() => Revealer.revealChild = false}>
      <box>{Icon}{Revealer}</box>
    </eventbox>
  </box>
}

import
  ../fetches/[
    getNames, getDistro, getKernel, getDesktop, getShell, getUptime, getPackages
  ]
from std/strutils import split


func processName(username: string, hostname: string): string {.inline.} =
  if hostname == "":
    return username

  return username & '@' & hostname


func processDistro(distro: string, version: string): string {.inline.} =
  if distro == "":
    return version

  if version == "":
    return distro

  return distro & ' ' & version


proc fetchResults*(): tuple[values: array[10, string], distroid: string] =
  let (distro, id, idLike, version) = getDistro()
  let shownDistro = if id == "kali": "kali" else: distro
  let kernel = getKernel()
  let shownKernel = if id == "kali": kernel.split({'+', '-'})[0] else: kernel

  # Empty strings as padding to align with the group names and palette
  return ([
    "",
    processName(getUsername(), getHostname()),
    processDistro(shownDistro, version),
    shownKernel,
    getDesktop(),
    getShell(),
    getUptime(),
    getPackages(idLike),
    "",
    ""
  ], id)

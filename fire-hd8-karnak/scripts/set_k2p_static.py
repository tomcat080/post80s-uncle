#!/usr/bin/env python3
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

SERIAL = "G0W0T9059253F3WA"
EXPECTED = {
    "ipaddress": "172.16.11.97",
    "gateway": "172.16.10.1",
    "network_prefix_length": "21",
    "dns1": "114.114.114.114",
    "dns2": "223.5.5.5",
}
ORDER = list(EXPECTED)
UI_XML = "/sdcard/k2p-static-ui.xml"
LOCAL_XML = "/Volumes/mac/TARGET-20261126/FireHD8-8th/tools/wifi-static/k2p-static-final.xml"


def adb(*args, check=True, timeout=60):
    p = subprocess.run(["adb", "-s", SERIAL, *args], text=True, capture_output=True, timeout=timeout)
    if check and p.returncode != 0:
        raise RuntimeError(f"adb {' '.join(args)} failed: {p.stdout} {p.stderr}")
    return p.stdout


def tap(x, y):
    adb("shell", "input", "tap", str(int(x)), str(int(y)))
    time.sleep(0.9)


def dump():
    adb("shell", "uiautomator", "dump", UI_XML)
    adb("pull", UI_XML, LOCAL_XML)
    root = ET.parse(LOCAL_XML).getroot()
    nodes = {}
    for node in root.iter("node"):
        rid = node.attrib.get("resource-id", "").split("/")[-1]
        if rid:
            nodes[rid] = node
    return root, nodes


def center(node):
    m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.attrib["bounds"])
    x1, y1, x2, y2 = map(int, m.groups())
    return (x1 + x2) // 2, (y1 + y2) // 2


def click_node(node):
    tap(*center(node))


def find_text(root, text):
    for node in root.iter("node"):
        if node.attrib.get("text") == text:
            return node
    return None


def fill(value):
    cmd = (
        "input keyevent 123; sleep 0.1; "
        "for i in $(seq 1 60); do input keyevent 67; sleep 0.01; done; "
        f"input text {value!r}"
    )
    adb("shell", cmd, timeout=30)
    time.sleep(0.5)


def ensure_edit_dialog():
    adb("shell", "input", "keyevent", "KEYCODE_WAKEUP")
    time.sleep(0.4)
    adb("shell", "input", "swipe", "400", "900", "400", "250", "200")
    time.sleep(0.8)
    adb("shell", "am", "start", "-a", "android.settings.WIFI_SETTINGS")
    time.sleep(2)

    for _ in range(8):
        root, nodes = dump()
        if "password" in nodes and "advanced_options_layout" in nodes:
            return root, nodes
        modify = None
        for node in root.iter("node"):
            if node.attrib.get("content-desc") == "修改":
                modify = node
                break
        if modify is not None:
            click_node(modify)
            continue
        # WiFi list: K2P gear is the clickable settings icon at right side.
        tap(724, 349)
        time.sleep(1.5)
    raise RuntimeError("could not open K2P edit dialog")


def main():
    root, nodes = ensure_edit_dialog()

    if "ip_settings" not in nodes:
        click_node(nodes["advanced_options_layout"])
        time.sleep(1)
        root, nodes = dump()

    if "ip_settings" in nodes:
        click_node(nodes["ip_settings"])
        time.sleep(1)
        root, _ = dump()
        static = find_text(root, "静态")
        if static is None:
            raise RuntimeError("static option not found")
        click_node(static)
        time.sleep(1.5)

    root, nodes = dump()
    if "ipaddress" not in nodes:
        raise RuntimeError("static fields did not appear")

    click_node(nodes["ipaddress"])
    fill(EXPECTED[ORDER[0]])
    for rid in ORDER[1:]:
        adb("shell", "input", "keyevent", "61")
        time.sleep(0.5)
        fill(EXPECTED[rid])

    time.sleep(1)
    root, nodes = dump()
    actual = {rid: nodes[rid].attrib.get("text", "") if rid in nodes else "<missing>" for rid in ORDER}
    print("actual:", actual)
    if actual != EXPECTED:
        print("Values do not match; not saving.", file=sys.stderr)
        sys.exit(2)

    # IME action/down arrow hides keyboard; then save.
    adb("shell", "input", "keyevent", "66")
    time.sleep(0.8)
    root, nodes = dump()
    if "button1" not in nodes or nodes["button1"].attrib.get("enabled") != "true":
        # Try keyboard hide arrow.
        tap(500, 1245)
        time.sleep(1)
        root, nodes = dump()
    save = nodes.get("button1")
    if save is None or save.attrib.get("enabled") != "true":
        raise RuntimeError("save button unavailable")
    click_node(save)
    time.sleep(12)

    print(adb("shell", "ip", "-f", "inet", "addr", "show", "wlan0"))
    print(adb("shell", "ip", "route", "show", "wlan0"))
    print(adb("shell", "dumpsys", "connectivity"))


if __name__ == "__main__":
    main()

// Keeps the default microphone on one device (argument: its name) while it is plugged in. Output is left alone.
import CoreAudio
import Foundation

let wanted = CommandLine.arguments[1]
let system = AudioObjectID(kAudioObjectSystemObject)

func address(_ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}

func devices() -> [AudioDeviceID] {
    var a = address(kAudioHardwarePropertyDevices), size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(system, &a, 0, nil, &size) == noErr else { return [] }
    var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(system, &a, 0, nil, &size, &ids) == noErr else { return [] }
    return ids
}

func isWantedInput(_ id: AudioDeviceID) -> Bool {
    var a = address(kAudioObjectPropertyName), name: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    guard AudioObjectGetPropertyData(id, &a, 0, nil, &size, &name) == noErr,
          name?.takeRetainedValue() as String? == wanted else { return false }
    var streams = address(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput)
    return AudioObjectGetPropertyDataSize(id, &streams, 0, nil, &size) == noErr && size > 0
}

func enforce() {
    guard var mic = devices().first(where: isWantedInput) else { return }
    var a = address(kAudioHardwarePropertyDefaultInputDevice), current = AudioDeviceID(0)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    AudioObjectGetPropertyData(system, &a, 0, nil, &size, &current)
    if current != mic { AudioObjectSetPropertyData(system, &a, 0, nil, size, &mic) }
}

for selector in [kAudioHardwarePropertyDevices, kAudioHardwarePropertyDefaultInputDevice] {
    var a = address(selector)
    guard AudioObjectAddPropertyListenerBlock(system, &a, .main, { _, _ in enforce() }) == noErr else { exit(1) }
}
enforce()
RunLoop.main.run()

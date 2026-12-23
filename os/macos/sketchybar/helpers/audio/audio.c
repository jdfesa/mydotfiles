// The default sound devices, for the bar:
//   audio watch <sketchybar>                  triggers audio_change with the name,
//                                             level and mute of both, at the start
//                                             and on every change
//   audio level input|output <0-100>
//   audio mute input|output on|off|toggle
// No command of macOS reads the mute of an input, and "set volume" takes it off.
#include <AudioToolbox/AudioToolbox.h>
#include <CoreAudio/CoreAudio.h>
#include <math.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

extern char **environ;

static const char *sketchybar;
static AudioObjectPropertyListenerBlock changed;
static struct direction {
  AudioObjectPropertySelector default_device;
  AudioObjectPropertyScope scope;
  AudioDeviceID device;
} input = {kAudioHardwarePropertyDefaultInputDevice, kAudioObjectPropertyScopeInput, 0},
  output = {kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeOutput, 0};

static bool get(AudioObjectID object, AudioObjectPropertySelector selector, AudioObjectPropertyScope scope, void *value, UInt32 size) {
  AudioObjectPropertyAddress address = {selector, scope, kAudioObjectPropertyElementMain};
  return AudioObjectHasProperty(object, &address) && AudioObjectGetPropertyData(object, &address, 0, NULL, &size, value) == noErr;
}

static bool set(AudioObjectID object, AudioObjectPropertySelector selector, AudioObjectPropertyScope scope, const void *value, UInt32 size) {
  AudioObjectPropertyAddress address = {selector, scope, kAudioObjectPropertyElementMain};
  return AudioObjectHasProperty(object, &address) && AudioObjectSetPropertyData(object, &address, 0, NULL, size, value) == noErr;
}

static void listen_to(AudioObjectID object, AudioObjectPropertySelector selector, AudioObjectPropertyScope scope, bool on) {
  AudioObjectPropertyAddress address = {selector, scope, kAudioObjectPropertyElementMain};
  if (on) AudioObjectAddPropertyListenerBlock(object, &address, dispatch_get_main_queue(), changed);
  else AudioObjectRemovePropertyListenerBlock(object, &address, dispatch_get_main_queue(), changed);
}

// Follows the default device: only its changes matter.
static void update(struct direction *d) {
  AudioDeviceID device = 0;
  get(kAudioObjectSystemObject, d->default_device, kAudioObjectPropertyScopeGlobal, &device, sizeof device);
  if (device == d->device) return;
  for (int on = 0; on <= 1; on++) {
    if (d->device) {
      listen_to(d->device, kAudioHardwareServiceDeviceProperty_VirtualMainVolume, d->scope, on);
      listen_to(d->device, kAudioDevicePropertyMute, d->scope, on);
    }
    d->device = device;
  }
}

// Writes KEY=name, KEY_VOLUME=0-100 and KEY_MUTED=0 or 1. The level is empty for
// a device without one.
static void describe(const struct direction *d, const char *key, char lines[3][300]) {
  CFStringRef name = NULL;
  Float32 volume;
  UInt32 muted = 0;
  snprintf(lines[0], 300, "%s=", key);
  if (d->device && get(d->device, kAudioObjectPropertyName, kAudioObjectPropertyScopeGlobal, &name, sizeof name) && name) {
    CFStringGetCString(name, lines[0] + strlen(lines[0]), 256, kCFStringEncodingUTF8);
    CFRelease(name);
  }
  snprintf(lines[1], 300, "%s_VOLUME=", key);
  if (get(d->device, kAudioHardwareServiceDeviceProperty_VirtualMainVolume, d->scope, &volume, sizeof volume))
    snprintf(lines[1] + strlen(lines[1]), 8, "%.0f", round(volume * 100));
  get(d->device, kAudioDevicePropertyMute, d->scope, &muted, sizeof muted);
  snprintf(lines[2], 300, "%s_MUTED=%d", key, muted != 0);
}

static void report(void) {
  static char last[6][300];
  char now[6][300] = {{0}};
  update(&input);
  update(&output);
  describe(&input, "INPUT", now);
  describe(&output, "OUTPUT", now + 3);
  if (!memcmp(last, now, sizeof now)) return;
  memcpy(last, now, sizeof now);
  char *arguments[] = {(char *)sketchybar, "--trigger", "audio_change", last[0], last[1], last[2], last[3], last[4], last[5], NULL};
  posix_spawnp(&(pid_t){0}, sketchybar, NULL, NULL, arguments, environ);
}

static void watch(void) {
  // SbarLua gives what it starts one minute to end.
  alarm(0);
  signal(SIGCHLD, SIG_IGN);

  // One report for the several changes that a slider or a new device causes.
  static bool waiting;
  changed = ^(UInt32 count, const AudioObjectPropertyAddress *addresses) {
    if (waiting) return;
    waiting = true;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
      waiting = false;
      report();
    });
  };
  listen_to(kAudioObjectSystemObject, kAudioHardwarePropertyDefaultInputDevice, kAudioObjectPropertyScopeGlobal, true);
  listen_to(kAudioObjectSystemObject, kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal, true);
  report();

  // It ends with the bar that started it.
  dispatch_source_t bar = dispatch_source_create(DISPATCH_SOURCE_TYPE_PROC, (uintptr_t)getppid(), DISPATCH_PROC_EXIT, dispatch_get_main_queue());
  dispatch_source_set_event_handler(bar, ^{ _exit(0); });
  dispatch_resume(bar);
  dispatch_main();
}

int main(int argc, char **argv) {
  if (argc == 3 && !strcmp(argv[1], "watch")) {
    sketchybar = argv[2];
    watch();
  }
  if (argc != 4 || (strcmp(argv[2], "input") && strcmp(argv[2], "output")))
    return fprintf(stderr, "usage: audio watch <sketchybar> | level input|output <0-100> | mute input|output on|off|toggle\n"), 2;

  struct direction *d = strcmp(argv[2], "input") ? &output : &input;
  get(kAudioObjectSystemObject, d->default_device, kAudioObjectPropertyScopeGlobal, &d->device, sizeof d->device);
  bool done = false;
  if (!strcmp(argv[1], "level")) {
    Float32 level = fmin(fmax(atof(argv[3]), 0), 100) / 100;
    done = set(d->device, kAudioHardwareServiceDeviceProperty_VirtualMainVolume, d->scope, &level, sizeof level);
  } else if (!strcmp(argv[1], "mute")) {
    UInt32 muted = 0;
    get(d->device, kAudioDevicePropertyMute, d->scope, &muted, sizeof muted);
    muted = strcmp(argv[3], "toggle") ? !strcmp(argv[3], "on") : !muted;
    done = set(d->device, kAudioDevicePropertyMute, d->scope, &muted, sizeof muted);
  }
  if (!done) return fprintf(stderr, "audio: the %s did not take the %s\n", argv[2], argv[1]), 1;
  return 0;
}

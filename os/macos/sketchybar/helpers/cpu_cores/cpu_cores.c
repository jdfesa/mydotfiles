// Per-core CPU usage over half a second, the core temperatures from the SMC
// and the load averages, one line each, for the CPU panel:
//   usage 4 0 2 ...
//   temps 43 43 ...
//   load 2.55 1.81 1.36
// macOS has no command that gives either without root.
#include <IOKit/IOKitLib.h>
#include <mach/mach.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

typedef struct { char major, minor, build, reserved[1]; uint16_t release; } Vers;
typedef struct { uint16_t version, length; uint32_t cpuPLimit, gpuPLimit, memPLimit; } PLimit;
typedef struct { uint32_t dataSize, dataType; char dataAttributes; } KeyInfo;
typedef struct {
  uint32_t key; Vers vers; PLimit pLimitData; KeyInfo keyInfo;
  char result, status, data8; uint32_t data32; unsigned char bytes[32];
} SMCParam;

static io_connect_t smc;

// A temperature key in sp78 (signed 8.8 fixed point), or -1.
static double smc_temperature(const char *k) {
  SMCParam in = {0}, out = {0};
  size_t size = sizeof out;
  in.key = (uint32_t)k[0] << 24 | (uint32_t)k[1] << 16 | (uint32_t)k[2] << 8 | (uint32_t)k[3];
  in.data8 = 9;  // read key info
  if (IOConnectCallStructMethod(smc, 2, &in, sizeof in, &out, &size) || out.result) return -1;
  in.keyInfo.dataSize = out.keyInfo.dataSize;
  in.data8 = 5;  // read bytes
  memset(&out, 0, sizeof out);
  if (IOConnectCallStructMethod(smc, 2, &in, sizeof in, &out, &size) || out.result) return -1;
  return (int16_t)(out.bytes[0] << 8 | out.bytes[1]) / 256.0;
}

static natural_t ticks(processor_info_array_t *info) {
  natural_t count;
  mach_msg_type_number_t size;
  host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &count, info, &size);
  return count;
}

int main(void) {
  processor_info_array_t before, after;
  natural_t count = ticks(&before);
  usleep(500000);
  ticks(&after);

  printf("usage");
  for (natural_t i = 0; i < count; i++) {
    unsigned *a = (unsigned *)&before[i * CPU_STATE_MAX], *b = (unsigned *)&after[i * CPU_STATE_MAX];
    double busy = (b[CPU_STATE_USER] - a[CPU_STATE_USER]) + (b[CPU_STATE_SYSTEM] - a[CPU_STATE_SYSTEM])
                  + (b[CPU_STATE_NICE] - a[CPU_STATE_NICE]);
    double total = busy + (b[CPU_STATE_IDLE] - a[CPU_STATE_IDLE]);
    printf(" %.0f", total > 0 ? busy / total * 100 : 0);
  }

  // Intel Macs and their SMC emulators expose one sensor per physical core.
  printf("\ntemps");
  io_service_t service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"));
  if (service && IOServiceOpen(service, mach_task_self(), 0, &smc) == KERN_SUCCESS) {
    char key[5];
    for (int i = 0; i < 32; i++) {
      snprintf(key, sizeof key, "TC%XC", i);
      double t = smc_temperature(key);
      if (t <= 0) break;
      printf(" %.0f", t);
    }
    IOServiceClose(smc);
  }
  double load[3] = {0};
  getloadavg(load, 3);
  printf("\nload %.2f %.2f %.2f\n", load[0], load[1], load[2]);
  return 0;
}

// Builds with the host compiler: drops the 8051 storage classes SMK uses.
#define __xdata
#define __code
#define __data
#define __bit _Bool
#define __critical
#include <stdint.h>
#include <stdbool.h>
